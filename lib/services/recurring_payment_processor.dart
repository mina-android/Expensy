// lib/services/recurring_payment_processor.dart
// note: Shared recurring payment processor for both foreground AppProvider and background Workmanager worker.

import 'package:uuid/uuid.dart';
import '../database/app_database.dart';
import '../models/models.dart';
import 'exchange_rate_service.dart';

class AutoPayBatchResult {
  final List<String> processedIds;
  final List<CompletedInstallmentCelebration> completedInstallments;
  final Set<String> blockedIds;

  const AutoPayBatchResult({
    this.processedIds = const [],
    this.completedInstallments = const [],
    this.blockedIds = const {},
  });
}

class RecurringPaymentProcessor {
  final AppDatabase db;
  static const _uuid = Uuid();

  RecurringPaymentProcessor(this.db);

  /// Checks if a payment is due based on nextDate, endDate, and autoPayTime.
  static bool isPaymentDue(RecurringPayment r, DateTime now) {
    if (!r.autoPayEnabled || r.isPaused) return false;
    if (r.isEnded || r.isInstallmentEnded) return false;

    final today = DateTime(now.year, now.month, now.day);
    final dueDate = DateTime(r.nextDate.year, r.nextDate.month, r.nextDate.day);

    if (dueDate.isBefore(today)) return true;
    if (dueDate.isAtSameMomentAs(today)) {
      final parts = r.autoPayTime.split(':');
      final targetHour = int.tryParse(parts[0]) ?? 9;
      final targetMinute = parts.length > 1 ? (int.tryParse(parts[1]) ?? 0) : 0;
      final currentMinutes = now.hour * 60 + now.minute;
      final targetMinutes = targetHour * 60 + targetMinute;
      return currentMinutes >= targetMinutes;
    }
    return false;
  }

  /// Calculates the exact DateTime occurrence for a given nextDate and autoPayTime.
  static DateTime occurrenceDateFor(RecurringPayment r) {
    final parts = r.autoPayTime.split(':');
    final hour = int.tryParse(parts[0]) ?? 9;
    final minute = parts.length > 1 ? (int.tryParse(parts[1]) ?? 0) : 0;
    return DateTime(
      r.nextDate.year,
      r.nextDate.month,
      r.nextDate.day,
      hour,
      minute,
    );
  }

  /// Processes all due recurring payments with auto-pay enabled.
  /// Runs inside a database transaction per payment for idempotency and atomicity.
  /// Handles debit-card balance redirection to parent bank account and auto-deletes
  /// completed expense installments while preserving their logged transactions.
  Future<AutoPayBatchResult> processDuePaymentsBatch({
    DateTime? nowOverride,
    String defaultCurrency = 'EGP',
  }) async {
    final now = nowOverride ?? DateTime.now();
    final recurringList = await db.getRecurring();
    final accountsList = await db.getAccounts();
    final categoriesList = await db.getCategories();
    final processedIds = <String>[];
    final completedInstallments = <CompletedInstallmentCelebration>[];
    final blockedIds = <String>{};

    final accountMap = {for (final a in accountsList) a.id: a};
    final catMap = {for (final c in categoriesList) c.id: c};

    for (var r in recurringList) {
      if (!r.autoPayEnabled || r.isPaused) continue;
      if (r.isEnded || r.isInstallmentEnded) continue;

      int catchUpCycles = 0;
      const maxCycles = 24;

      while (catchUpCycles < maxCycles) {
        if (!isPaymentDue(r, now)) break;

        final occurrence = occurrenceDateFor(r);

        if (r.isTransfer) {
          final toId = r.toAccountId;
          if (toId == null || toId.isEmpty || toId == r.accountId) {
            blockedIds.add(r.id);
            break;
          }

          final fromAcc = accountMap[r.accountId];
          final toAcc = accountMap[toId];
          final fromBalId = (fromAcc != null &&
                  fromAcc.isDebit &&
                  fromAcc.linkedAccountId != null &&
                  fromAcc.linkedAccountId!.isNotEmpty)
              ? fromAcc.linkedAccountId!
              : r.accountId;
          final toBalId = (toAcc != null &&
                  toAcc.isDebit &&
                  toAcc.linkedAccountId != null &&
                  toAcc.linkedAccountId!.isNotEmpty)
              ? toAcc.linkedAccountId!
              : toId;
          if (fromBalId == toBalId) {
            blockedIds.add(r.id);
            break;
          }

          final fromBalAcc = accountMap[fromBalId] ?? fromAcc;
          final toBalAcc = accountMap[toBalId] ?? toAcc;
          final fromCurrency = fromBalAcc?.currency ?? defaultCurrency;
          final toCurrency = toBalAcc?.currency ?? defaultCurrency;

          double? creditAmount;
          if (r.toAmount != null && r.toAmount! > 0) {
            creditAmount = r.toAmount!;
          } else if (fromCurrency == toCurrency) {
            creditAmount = r.amount;
          } else {
            final er = ExchangeRateService();
            final rates = await er.getRates();
            if (rates.isNotEmpty) {
              creditAmount =
                  er.convert(r.amount, fromCurrency, toCurrency, rates);
            }
          }
          if (creditAmount == null || creditAmount <= 0) {
            blockedIds.add(r.id);
            break;
          }

          final transferGroupId = _uuid.v4();
          final debitId = _uuid.v4();
          final outTx = AppTransaction(
            id: debitId,
            type: 'expense',
            amount: r.amount,
            description: '${r.name} (Transfer out)',
            accountId: fromBalId,
            paidViaAccountId: fromBalId != r.accountId ? r.accountId : null,
            categoryId: 'sys_transfer',
            date: occurrence,
            note: r.notes,
            currency: fromCurrency,
            transferGroupId: transferGroupId,
          );
          final inTx = AppTransaction(
            id: _uuid.v4(),
            type: 'income',
            amount: creditAmount,
            description: '${r.name} (Transfer in)',
            accountId: toBalId,
            paidViaAccountId: toBalId != toId ? toId : null,
            categoryId: 'sys_transfer',
            date: occurrence,
            note: r.notes,
            currency: toCurrency,
            transferGroupId: transferGroupId,
          );

          final updatedR = r.copyWith(
            nextDate: r.calcNextDate(),
            paidPayments: r.paidPayments + 1,
          );
          final isCompletedInstallment =
              updatedR.isInstallment && updatedR.isInstallmentEnded;

          final historyEntry = RecurringHistoryEntry(
            id: _uuid.v4(),
            recurringId: r.id,
            action: 'paid',
            date: occurrence,
            amount: r.amount,
            currency: fromCurrency,
            transactionId: debitId,
          );

          double? completedTotalPaid;
          final didPay = await db.transaction(() async {
            final alreadyPaid = await hasHistoryForDate(
              r.id,
              occurrence,
              action: 'paid',
            );
            if (alreadyPaid) return false;
            if (isCompletedInstallment) {
              final hist = await db.getRecurringHistory(r.id);
              final priorPaid = hist
                  .where((h) => h.action == 'paid')
                  .fold<double>(0.0, (s, h) => s + h.amount);
              completedTotalPaid = priorPaid + r.amount;
            }
            await db.applyTransferWithBalances(
              outTx,
              inTx,
              -r.amount,
              creditAmount!,
            );
            if (isCompletedInstallment) {
              await db.deleteRecurring(r.id);
              await db.deleteRecurringHistoryFor(r.id);
            } else {
              await db.insertRecurringHistory(historyEntry);
              await db.updateRecurring(updatedR);
            }
            return true;
          });

          if (!didPay) {
            blockedIds.add(r.id);
            break;
          }

          processedIds.add(r.id);
          r = updatedR;
          catchUpCycles++;

          if (isCompletedInstallment) {
            final catColor = catMap[r.categoryId]?.colorValue ?? 0xFF2E7D32;
            final totalCount = r.totalPayments ?? r.paidPayments;
            completedInstallments.add(CompletedInstallmentCelebration(
              recurringId: r.id,
              name: r.name,
              totalPaid: completedTotalPaid ?? (r.paidPayments * r.amount),
              totalPayments: totalCount,
              currency: fromCurrency,
              categoryColorValue: catColor,
              completedAt: now,
            ));
            break;
          }

          if (r.isEnded) break;
          continue;
        }

        // Determine balance-holding account (Debit Card redirect)
        final acc = accountMap[r.accountId];
        final balanceAccountId = (acc != null &&
                acc.isDebit &&
                acc.linkedAccountId != null &&
                acc.linkedAccountId!.isNotEmpty)
            ? acc.linkedAccountId!
            : r.accountId;
        final paidViaAccountId =
            (acc != null && acc.isDebit) ? r.accountId : null;
        final balAcc = accountMap[balanceAccountId] ?? acc;
        final resolvedCurrency =
            balAcc?.currency ?? acc?.currency ?? defaultCurrency;

        final txId = _uuid.v4();
        final tx = AppTransaction(
          id: txId,
          type: r.paymentType,
          amount: r.amount,
          description: '${r.name} (recurring)',
          accountId: balanceAccountId,
          paidViaAccountId: paidViaAccountId,
          categoryId: r.categoryId,
          date: occurrence,
          note: r.notes,
          currency: resolvedCurrency,
        );

        final balanceDelta = r.paymentType == 'income' ? r.amount : -r.amount;

        final updatedR = r.copyWith(
          nextDate: r.calcNextDate(),
          paidPayments: r.paidPayments + 1,
        );
        final isCompletedInstallment =
            updatedR.isInstallment && updatedR.isInstallmentEnded;

        final historyEntry = RecurringHistoryEntry(
          id: _uuid.v4(),
          recurringId: r.id,
          action: 'paid',
          date: occurrence,
          amount: r.amount,
          currency: resolvedCurrency,
          transactionId: txId,
        );

        // Execute idempotency check and payment atomically inside a DB transaction
        double? completedTotalPaid;
        final didPay = await db.transaction(() async {
          final alreadyPaid = await hasHistoryForDate(
            r.id,
            occurrence,
            action: 'paid',
          );
          if (alreadyPaid) {
            return false;
          }
          if (isCompletedInstallment) {
            final hist = await db.getRecurringHistory(r.id);
            final priorPaid = hist
                .where((h) => h.action == 'paid')
                .fold<double>(0.0, (s, h) => s + h.amount);
            completedTotalPaid = priorPaid + r.amount;
          }
          await db.applyTransactionWithBalance(tx, balanceDelta);
          if (isCompletedInstallment) {
            await db.deleteRecurring(r.id);
            await db.deleteRecurringHistoryFor(r.id);
          } else {
            await db.insertRecurringHistory(historyEntry);
            await db.updateRecurring(updatedR);
          }
          return true;
        });

        if (!didPay) {
          blockedIds.add(r.id);
          break;
        }

        processedIds.add(r.id);
        r = updatedR;
        catchUpCycles++;

        if (isCompletedInstallment) {
          final catColor = catMap[r.categoryId]?.colorValue ?? 0xFF2E7D32;
          final totalCount = r.totalPayments ?? r.paidPayments;
          completedInstallments.add(CompletedInstallmentCelebration(
            recurringId: r.id,
            name: r.name,
            totalPaid: completedTotalPaid ?? (r.paidPayments * r.amount),
            totalPayments: totalCount,
            currency: resolvedCurrency,
            categoryColorValue: catColor,
            completedAt: now,
          ));
          break;
        }

        if (r.isEnded) break;
      }
    }

    return AutoPayBatchResult(
      processedIds: processedIds,
      completedInstallments: completedInstallments,
      blockedIds: blockedIds,
    );
  }

  /// Backward-compatible wrapper returning processed recurring IDs.
  Future<List<String>> processDuePayments({
    DateTime? nowOverride,
    String defaultCurrency = 'EGP',
  }) async {
    final result = await processDuePaymentsBatch(
      nowOverride: nowOverride,
      defaultCurrency: defaultCurrency,
    );
    return result.processedIds;
  }

  /// Checks whether a recurring history entry already exists on the calendar day
  /// of [occurrence]. If [action] is specified, matches only that action ('paid'|'skipped').
  Future<bool> hasHistoryForDate(
    String recurringId,
    DateTime occurrence, {
    String? action,
  }) async {
    final startOfDay =
        DateTime(occurrence.year, occurrence.month, occurrence.day);
    final endOfDay = DateTime(
        occurrence.year, occurrence.month, occurrence.day, 23, 59, 59, 999);

    final history = await db.getRecurringHistory(recurringId);
    return history.any((h) =>
        (action == null || h.action == action) &&
        !h.date.isBefore(startOfDay) &&
        !h.date.isAfter(endOfDay));
  }
}
