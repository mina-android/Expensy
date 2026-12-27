// lib/database/db_helper.dart
import 'app_database.dart';
import '../models/models.dart';

/// Static facade providing zero-breakage backward compatibility across the app
/// by delegating all CRUD and aggregate operations directly to [AppDatabase.instance]
/// (Drift backed by SQLite in a background isolate).
class DBHelper {
  /// Closes and discards the active database singleton so the next query opens
  /// a fresh connection (clears any cached Drift migration error after a lock).
  static Future<void> resetInstance() => AppDatabase.resetInstance();

  // ── Accounts ─────────────────────────────────────────────────────────
  static Future<List<Account>> getAccounts() =>
      AppDatabase.instance.getAccounts();

  static Future<void> insertAccount(Account a) =>
      AppDatabase.instance.insertAccount(a);

  static Future<void> updateAccount(Account a, {double? balanceDelta}) =>
      AppDatabase.instance.updateAccount(a, balanceDelta: balanceDelta);

  static Future<void> updateAccountOrder(List<String> accountIds) =>
      AppDatabase.instance.updateAccountOrder(accountIds);

  // ── Categories ───────────────────────────────────────────────────────
  static Future<List<AppCategory>> getCategories() =>
      AppDatabase.instance.getCategories();

  static Future<void> insertCategory(AppCategory c) =>
      AppDatabase.instance.insertCategory(c);

  static Future<void> updateCategory(AppCategory c) =>
      AppDatabase.instance.updateCategory(c);

  static Future<void> deleteCategory(String id) =>
      AppDatabase.instance.deleteCategory(id);

  static Future<void> updateCategoryOrder(List<String> orderedIds) =>
      AppDatabase.instance.updateCategoryOrder(orderedIds);

  static Future<void> batchImportExternal({
    required List<Account> newAccounts,
    required List<AppCategory> newCategories,
    required List<AppTransaction> newTransactions,
    required Map<String, double> accountBalanceDeltas,
  }) =>
      AppDatabase.instance.batchImportExternal(
        newAccounts: newAccounts,
        newCategories: newCategories,
        newTransactions: newTransactions,
        accountBalanceDeltas: accountBalanceDeltas,
      );

  static Future<void> batchImportSavingsGoalsAndContributions({
    required List<SavingsGoal> goals,
    required List<SavingsContribution> contributions,
  }) =>
      AppDatabase.instance.batchImportSavingsGoalsAndContributions(
        goals: goals,
        contributions: contributions,
      );

  // ── Transactions ─────────────────────────────────────────────────────
  static Future<List<AppTransaction>> getTransactions(
          {int? limit, int offset = 0}) =>
      AppDatabase.instance.getTransactions(limit: limit, offset: offset);

  static Future<List<AppTransaction>> getTransactionsForAccount(
          String accountId,
          {int? limit, int offset = 0}) =>
      AppDatabase.instance.getTransactionsForAccount(accountId,
          limit: limit, offset: offset);

  static Future<void> deleteTransaction(String id) =>
      AppDatabase.instance.deleteTransaction(id);

  // ── Recurring ────────────────────────────────────────────────────────
  static Future<List<RecurringPayment>> getRecurring() =>
      AppDatabase.instance.getRecurring();

  static Future<void> insertRecurring(RecurringPayment r) =>
      AppDatabase.instance.insertRecurring(r);

  static Future<void> updateRecurring(RecurringPayment r) =>
      AppDatabase.instance.updateRecurring(r);

  static Future<void> deleteRecurring(String id) =>
      AppDatabase.instance.deleteRecurring(id);

  // ── Wishlist ─────────────────────────────────────────────────────────
  static Future<List<WishlistItem>> getWishlist() =>
      AppDatabase.instance.getWishlist();

  static Future<void> insertWishlist(WishlistItem w) =>
      AppDatabase.instance.insertWishlist(w);

  static Future<void> updateWishlist(WishlistItem w) =>
      AppDatabase.instance.updateWishlist(w);

  static Future<void> deleteWishlist(String id) =>
      AppDatabase.instance.deleteWishlist(id);

  // ── Lended People ────────────────────────────────────────────────────
  static Future<List<LendedPerson>> getLendedPeople() =>
      AppDatabase.instance.getLendedPeople();

  static Future<void> insertLendedPerson(LendedPerson p) =>
      AppDatabase.instance.insertLendedPerson(p);

  static Future<void> updateLendedPerson(LendedPerson p) =>
      AppDatabase.instance.updateLendedPerson(p);

  static Future<void> deleteLendedPerson(String id) =>
      AppDatabase.instance.deleteLendedPerson(id);

  // ── Lended Money (per-person ledger entries) ────────────────────────────
  static Future<List<LendedMoney>> getLended() =>
      AppDatabase.instance.getLended();

  static Future<List<LendedMoney>> getLendedForPerson(String personId) =>
      AppDatabase.instance.getLendedForPerson(personId);

  static Future<void> insertLended(LendedMoney l) =>
      AppDatabase.instance.insertLended(l);

  static Future<void> updateLended(LendedMoney l) =>
      AppDatabase.instance.updateLended(l);

  static Future<void> deleteLended(String id) =>
      AppDatabase.instance.deleteLended(id);

  static Future<void> deleteLendedForPerson(String personId) =>
      AppDatabase.instance.deleteLendedForPerson(personId);

  // ── Assets ────────────────────────────────────────────────────────────
  static Future<List<AssetItem>> getAssets() =>
      AppDatabase.instance.getAssets();

  static Future<void> insertAsset(AssetItem a) =>
      AppDatabase.instance.insertAsset(a);

  static Future<void> updateAsset(AssetItem a) =>
      AppDatabase.instance.updateAsset(a);

  static Future<void> deleteAsset(String id) =>
      AppDatabase.instance.deleteAsset(id);

  // ── Budgets ───────────────────────────────────────────────────────────
  static Future<List<Budget>> getBudgets() =>
      AppDatabase.instance.getBudgets();

  static Future<void> insertBudget(Budget b) =>
      AppDatabase.instance.insertBudget(b);

  static Future<void> updateBudget(Budget b) =>
      AppDatabase.instance.updateBudget(b);

  static Future<void> deleteBudget(String id) =>
      AppDatabase.instance.deleteBudget(id);

  // ── Savings Goals ──────────────────────────────────────────────────────
  static Future<List<SavingsGoal>> getSavingsGoals() =>
      AppDatabase.instance.getSavingsGoals();

  static Future<void> insertSavingsGoal(SavingsGoal g) =>
      AppDatabase.instance.insertSavingsGoal(g);

  static Future<void> updateSavingsGoal(SavingsGoal g) =>
      AppDatabase.instance.updateSavingsGoal(g);

  static Future<void> deleteSavingsGoal(String id) =>
      AppDatabase.instance.deleteSavingsGoal(id);

  // ── Savings Contributions ─────────────────────────────────────────────
  static Future<List<SavingsContribution>> getSavingsContributionsFor(
          String goalId) =>
      AppDatabase.instance.getSavingsContributionsFor(goalId);

  static Future<List<SavingsContribution>> getAllSavingsContributions() =>
      AppDatabase.instance.getAllSavingsContributions();

  static Future<void> insertSavingsContribution(SavingsContribution c) =>
      AppDatabase.instance.insertSavingsContribution(c);

  // ── Recurring History ─────────────────────────────────────────────────
  static Future<List<RecurringHistoryEntry>> getRecurringHistory(
          String recurringId) =>
      AppDatabase.instance.getRecurringHistory(recurringId);

  static Future<List<RecurringHistoryEntry>> getAllRecurringHistory() =>
      AppDatabase.instance.getAllRecurringHistory();

  static Future<int> getRecurringHistoryCount() =>
      AppDatabase.instance.getRecurringHistoryCount();

  static Future<void> insertRecurringHistory(RecurringHistoryEntry e) =>
      AppDatabase.instance.insertRecurringHistory(e);

  static Future<void> deleteRecurringHistoryFor(String recurringId) =>
      AppDatabase.instance.deleteRecurringHistoryFor(recurringId);

  static Future<void> deleteRecurringHistoryEntry(String id) =>
      AppDatabase.instance.deleteRecurringHistoryEntry(id);

  // ── Loans ─────────────────────────────────────────────────────────────
  static Future<List<Loan>> getLoans() =>
      AppDatabase.instance.getLoans();

  static Future<void> insertLoan(Loan l) =>
      AppDatabase.instance.insertLoan(l);

  static Future<void> updateLoan(Loan l) =>
      AppDatabase.instance.updateLoan(l);

  static Future<void> deleteLoan(String id) =>
      AppDatabase.instance.deleteLoan(id);

  // ── Loan Payments ─────────────────────────────────────────────────────
  static Future<List<LoanPayment>> getLoanPayments(String loanId) =>
      AppDatabase.instance.getLoanPayments(loanId);

  static Future<List<LoanPayment>> getAllLoanPayments() =>
      AppDatabase.instance.getAllLoanPayments();

  static Future<void> insertLoanPayment(LoanPayment p) =>
      AppDatabase.instance.insertLoanPayment(p);

  static Future<void> deleteLoanPayment(String id) =>
      AppDatabase.instance.deleteLoanPayment(id);

  // ── Transaction Presets ───────────────────────────────────────────────
  static Future<List<TransactionPreset>> getPresets() =>
      AppDatabase.instance.getPresets();

  static Future<void> insertPreset(TransactionPreset p) =>
      AppDatabase.instance.insertPreset(p);

  static Future<void> updatePreset(TransactionPreset p) =>
      AppDatabase.instance.updatePreset(p);

  static Future<void> deletePreset(String id) =>
      AppDatabase.instance.deletePreset(id);

  // ── Transaction Splits ────────────────────────────────────────────────
  static Future<List<TransactionSplit>> getAllSplits() =>
      AppDatabase.instance.getAllSplits();

  static Future<List<TransactionSplit>> getSplitsForTransaction(
          String transactionId) =>
      AppDatabase.instance.getSplitsForTransaction(transactionId);

  static Future<void> saveTransactionSplits(
          String transactionId, List<TransactionSplit> splits) =>
      AppDatabase.instance.saveTransactionSplits(transactionId, splits);

  // ── Backup / Restore ──────────────────────────────────────────────────
  static Future<Map<String, dynamic>> exportAll() =>
      AppDatabase.instance.exportAll();

  static Future<Map<String, dynamic>> exportSelective(Set<String> tables) =>
      AppDatabase.instance.exportSelective(tables);

  static Future<void> importAll(Map<String, dynamic> data) =>
      AppDatabase.instance.importAll(data);

  static Future<void> importSelective(
          Map<String, dynamic> data, Set<String> tables) =>
      AppDatabase.instance.importSelective(data, tables);

  static Future<MergeRestoreResult> mergeBackup(
    Map<String, dynamic> data, {
    double Function(AppTransaction tx, Account balanceAccount)?
        resolveBalanceAmount,
  }) =>
      AppDatabase.instance.mergeBackup(
        data,
        resolveBalanceAmount: resolveBalanceAmount,
      );

  // ── Atomic Balances & Transactions ────────────────────────────────────
  static Future<void> applyTransactionWithBalance(
          AppTransaction t, double balanceDelta) =>
      AppDatabase.instance.applyTransactionWithBalance(t, balanceDelta);

  static Future<void> applyBalanceDelta(String accountId, double delta) =>
      AppDatabase.instance.applyBalanceDelta(accountId, delta);

  static Future<void> applyTransactionEdit({
    required AppTransaction updated,
    required String oldAccountId,
    required double oldDelta,
    required String newAccountId,
    required double newDelta,
  }) =>
      AppDatabase.instance.applyTransactionEdit(
        updated: updated,
        oldAccountId: oldAccountId,
        oldDelta: oldDelta,
        newAccountId: newAccountId,
        newDelta: newDelta,
      );

  static Future<void> applyDeleteTransactionWithBalance(
          String id, String accountId, double balanceDelta) =>
      AppDatabase.instance
          .applyDeleteTransactionWithBalance(id, accountId, balanceDelta);

  static Future<void> applyTransferWithBalances(
    AppTransaction outTx,
    AppTransaction inTx,
    double fromAccountDelta,
    double toAccountDelta,
  ) =>
      AppDatabase.instance.applyTransferWithBalances(
        outTx,
        inTx,
        fromAccountDelta,
        toAccountDelta,
      );

  static Future<void> deleteAccountCascade(String accountId) =>
      AppDatabase.instance.deleteAccountCascade(accountId);

  static Future<void> restoreAccountSnapshot(
    Account account,
    List<AppTransaction> transactions,
    List<TransactionSplit> splits, {
    Map<String, String> counterpartTransferGroupIds = const {},
    Map<String, String> paidViaParentAccountIds = const {},
  }) =>
      AppDatabase.instance.restoreAccountSnapshot(
        account,
        transactions,
        splits,
        counterpartTransferGroupIds: counterpartTransferGroupIds,
        paidViaParentAccountIds: paidViaParentAccountIds,
      );

  // ── Certificates ──────────────────────────────────────────────────────
  static Future<List<Certificate>> getCertificates() =>
      AppDatabase.instance.getCertificates();

  static Future<void> insertCertificate(Certificate c) =>
      AppDatabase.instance.insertCertificate(c);

  static Future<void> updateCertificate(Certificate c) =>
      AppDatabase.instance.updateCertificate(c);

  static Future<void> deleteCertificate(String id) =>
      AppDatabase.instance.deleteCertificate(id);

  // ── Net Worth Snapshots ───────────────────────────────────────────────
  static Future<List<NetWorthSnapshot>> getNetWorthSnapshots(
          {DateTime? since, int? limit}) =>
      AppDatabase.instance.getNetWorthSnapshots(since: since, limit: limit);

  static Future<NetWorthSnapshot?> getNetWorthSnapshotForDate(String date) =>
      AppDatabase.instance.getNetWorthSnapshotForDate(date);

  static Future<void> insertNetWorthSnapshot(NetWorthSnapshot snap) =>
      AppDatabase.instance.insertNetWorthSnapshot(snap);

  // ── Lended Payments (Partial Repayments) ──────────────────────────────
  static Future<List<LendedPayment>> getAllLendedPayments() =>
      AppDatabase.instance.getAllLendedPayments();

  static Future<void> insertLendedPayment(LendedPayment p) =>
      AppDatabase.instance.insertLendedPayment(p);

  static Future<void> deleteLendedPayment(String id) =>
      AppDatabase.instance.deleteLendedPayment(id);

  // ── Invoices Vault ────────────────────────────────────────────────────
  static Future<List<Invoice>> getInvoices() =>
      AppDatabase.instance.getInvoices();

  static Future<void> insertInvoice(Invoice inv) =>
      AppDatabase.instance.insertInvoice(inv);

  static Future<void> updateInvoice(Invoice inv) =>
      AppDatabase.instance.updateInvoice(inv);

  static Future<void> deleteInvoice(String id) =>
      AppDatabase.instance.deleteInvoice(id);
}

