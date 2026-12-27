// note: Full ledger screen with multi-criteria search, category/account/tag filtering, date grouping, and swipe actions.
// All state mutations and queries route through AppProvider to preserve UI-DB decoupling.
// Follows Material 3 and AMOLED surface conventions via popupSurfaceColor(cs) and semantic constants.
// lib/screens/transactions_screen.dart
import 'package:material_ui/material_ui.dart';
import '../l10n/app_localizations.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart' hide TextDirection;
import '../providers/app_provider.dart';
import '../providers/aggregations.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';
import '../widgets/shared_widgets.dart';
import '../widgets/fintech_components.dart';
import 'add_transaction_screen.dart';
import 'lended_person_screen.dart';
import 'savings_goal_detail_screen.dart';
import 'loan_detail_screen.dart';
import '../widgets/split_transaction_sheet.dart';
import '../widgets/app_numeric_keypad.dart';
import '../utils/haptics.dart';
import '../utils/nav_metrics.dart';
import '../utils/snackbar.dart';

// ── class TransactionsScreen ──────────────────────────────────────────────────────────
// Encapsulates UI state and rendering logic for TransactionsScreen.
class TransactionsScreen extends StatefulWidget {
  const TransactionsScreen({super.key});
  @override
  State<TransactionsScreen> createState() => _TransactionsScreenState();
}

// ── class _TransactionsScreenState ──────────────────────────────────────────────────────────
// Encapsulates UI state and rendering logic for _TransactionsScreenState.
class _TransactionsScreenState extends State<TransactionsScreen> {
  static final DateFormat _keyFmt = DateFormat('yyyy-MM-dd');

  final TextEditingController _searchCtrl = TextEditingController();
  String  _search    = '';
  String  _filter    = 'all';   // all|income|expense|transfer|lent|borrowed
  String? _accFilter;
  String  _datePreset = 'all';  // all|this_month|last_month|last_30|custom
  DateTimeRange? _customDateRange;

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  // New selections & advanced filters
  final Set<String> _selectedIds = {};
  double? _minAmount;
  double? _maxAmount;
  String? _advCategoryFilter;

  // Helper method `_toggleSelection`: handles user action or computes derived UI state.
  void _toggleSelection(String id) {
    final wasEmpty = _selectedIds.isEmpty;
    setState(() {
      if (_selectedIds.contains(id)) {
        _selectedIds.remove(id);
      } else {
        _selectedIds.add(id);
      }
    });
    if (wasEmpty != _selectedIds.isEmpty) {
      context.read<AppProvider>().setTransactionSelectionMode(_selectedIds.isNotEmpty);
    }
  }

  // Memoization cache for filtered & grouped items
  List<_TxItem>? _cachedItems;
  Map<String, List<_TxItem>>? _cachedGroups;
  List<String>? _cachedKeys;
  Map<String, double>? _cachedDayTotals;
  Object? _lastFilterSignature;

  (DateTime?, DateTime?) _activeDateBounds() {
    final now = DateTime.now();
    switch (_datePreset) {
      case 'this_month':
        return (
          DateTime(now.year, now.month, 1),
          DateTime(now.year, now.month + 1, 1),
        );
      case 'last_month':
        return (
          DateTime(now.year, now.month - 1, 1),
          DateTime(now.year, now.month, 1),
        );
      case 'last_30':
        final todayStart = DateTime(now.year, now.month, now.day);
        return (
          todayStart.subtract(const Duration(days: 29)),
          todayStart.add(const Duration(days: 1)),
        );
      case 'custom':
        if (_customDateRange == null) return (null, null);
        return (
          DateTime(
            _customDateRange!.start.year,
            _customDateRange!.start.month,
            _customDateRange!.start.day,
          ),
          DateTime(
            _customDateRange!.end.year,
            _customDateRange!.end.month,
            _customDateRange!.end.day + 1,
          ),
        );
      default:
        return (null, null);
    }
  }

  bool _inDateBounds(DateTime d, DateTime? start, DateTime? end) {
    if (start != null && d.isBefore(start)) return false;
    if (end != null && !d.isBefore(end)) return false;
    return true;
  }

  double _itemMainAmount(_TxItem item, AppProvider app) {
    if (item.isTx) {
      return app.convertToMain(item.tx!.amount, app.txCurrency(item.tx!));
    } else if (item.isLended) {
      return app.convertToMain(
        item.lended!.amount,
        app.lendedCurrency(item.lended!),
      );
    } else if (item.isContribution) {
      final goal = app.savingsGoals
          .where((g) => g.id == item.contribution!.goalId)
          .firstOrNull;
      return app.convertToMain(
        item.contribution!.amount,
        goal?.currency ?? app.settings.currency,
      );
    } else if (item.isLoanPayment) {
      final loan = app.loans
          .where((l) => l.id == item.loanPayment!.loanId)
          .firstOrNull;
      return app.convertToMain(
        item.loanPayment!.amount,
        loan?.currency ?? app.settings.currency,
      );
    }
    return 0;
  }

  void _ensureFilteredAndGrouped(AppProvider app) {
    final sortBy = app.settings.transactionsSortBy;
    final currentSignature = (
      _search,
      _filter,
      _accFilter,
      _datePreset,
      _customDateRange?.start.millisecondsSinceEpoch,
      _customDateRange?.end.millisecondsSinceEpoch,
      sortBy,
      _minAmount,
      _maxAmount,
      _advCategoryFilter,
      app.transactions,
      app.transactions.length,
      app.transactions.firstOrNull?.id,
      app.lended,
      app.savingsContributions,
      app.loanPayments,
      app.splits,
      app.exchangeRates,
      app.settings.currency,
      app.categories,
      app.accounts,
      app.savingsGoals,
      app.loans,
    );

    if (_cachedItems != null &&
        _cachedGroups != null &&
        _cachedKeys != null &&
        _cachedDayTotals != null &&
        _lastFilterSignature == currentSignature) {
      return;
    }

    final (dateStart, dateEnd) = _activeDateBounds();
    final List<_TxItem> allItems = [];

    // 1. Add matching regular transactions
    if (_filter == 'all' ||
        _filter == 'income' ||
        _filter == 'expense' ||
        _filter == 'transfer') {
      for (final t in app.transactions) {
        if (!_inDateBounds(t.date, dateStart, dateEnd)) continue;
        if (_filter == 'transfer') {
          if (!t.isTransfer) continue;
        } else if (_filter != 'all') {
          if (t.isTransfer || t.type != _filter) continue;
        }
        if (_accFilter != null &&
            t.accountId != _accFilter &&
            t.paidViaAccountId != _accFilter) {
          continue;
        }
        if (_minAmount != null && t.amount < _minAmount!) continue;
        if (_maxAmount != null && t.amount > _maxAmount!) continue;
        if (_advCategoryFilter != null) {
          final family = app.categoryFamilyIds(_advCategoryFilter!);
          final matchesTx = family.contains(t.categoryId) ||
              (app.isTransactionSplit(t.id) &&
                  app.getSplits(t.id).any((s) => family.contains(s.categoryId)));
          if (!matchesTx) continue;
        }
        if (_search.isNotEmpty) {
          final q = _search.toLowerCase();
          final cat = app
              .categoryDisplayName(t.categoryId)
              .toLowerCase();
          final acc = app
                  .accountById(t.paidViaAccountId ?? t.accountId)
                  ?.name
                  .toLowerCase() ??
              '';
          final matchesSplitCat = app.isTransactionSplit(t.id) &&
              app.getSplits(t.id).any((s) => app
                  .categoryDisplayName(s.categoryId)
                  .toLowerCase()
                  .contains(q));
          if (!t.description.toLowerCase().contains(q) &&
              !t.note.toLowerCase().contains(q) &&
              !cat.contains(q) &&
              !acc.contains(q) &&
              !matchesSplitCat) {
            continue;
          }
        }
        allItems.add(_TxItem.fromTx(t));
      }
    }

    // 2. Add matching lent & borrowed records
    if (_filter == 'all' || _filter == 'lent' || _filter == 'borrowed') {
      for (final l in app.lended) {
        if (!_inDateBounds(l.date, dateStart, dateEnd)) continue;
        if (_filter != 'all' && l.type != _filter) continue;
        if (_accFilter != null && l.accountId != _accFilter) continue;
        if (_minAmount != null && l.amount < _minAmount!) continue;
        if (_maxAmount != null && l.amount > _maxAmount!) continue;
        if (_advCategoryFilter != null) continue;
        if (_search.isNotEmpty) {
          final q = _search.toLowerCase();
          final person = app.personById(l.personId)?.name.toLowerCase() ?? '';
          final acc = l.accountId != null
              ? (app.accountById(l.accountId!)?.name.toLowerCase() ?? '')
              : '';
          final typeStr = l.type.toLowerCase();
          if (!l.notes.toLowerCase().contains(q) &&
              !person.contains(q) &&
              !acc.contains(q) &&
              !typeStr.contains(q)) {
            continue;
          }
        }
        allItems.add(_TxItem.fromLended(l));
      }
    }

    // 3. Add savings contributions
    if (_filter == 'all' || _filter == 'expense' || _filter == 'income') {
      for (final c in app.savingsContributions) {
        if (!_inDateBounds(c.date, dateStart, dateEnd)) continue;
        if (_filter == 'expense' && c.type != 'contribution') continue;
        if (_filter == 'income' && c.type != 'withdrawal') continue;
        if (_accFilter != null && c.accountId != _accFilter) continue;
        if (_minAmount != null && c.amount < _minAmount!) continue;
        if (_maxAmount != null && c.amount > _maxAmount!) continue;
        if (_advCategoryFilter != null) continue;
        if (_search.isNotEmpty) {
          final q = _search.toLowerCase();
          final goal = app.savingsGoals.where((g) => g.id == c.goalId).firstOrNull?.name.toLowerCase() ?? '';
          final note = c.note.toLowerCase();
          if (!goal.contains(q) && !note.contains(q)) continue;
        }
        allItems.add(_TxItem.fromContribution(c));
      }
    }

    // 4. Add loan payments
    if (_filter == 'all' || _filter == 'expense') {
      for (final p in app.loanPayments) {
        if (!_inDateBounds(p.date, dateStart, dateEnd)) continue;
        if (_accFilter != null && p.accountId != _accFilter) continue;
        if (_minAmount != null && p.amount < _minAmount!) continue;
        if (_maxAmount != null && p.amount > _maxAmount!) continue;
        if (_advCategoryFilter != null) continue;
        if (_search.isNotEmpty) {
          final q = _search.toLowerCase();
          final loan = app.loans.where((l) => l.id == p.loanId).firstOrNull?.name.toLowerCase() ?? '';
          final acc = p.accountId != null
              ? (app.accountById(p.accountId!)?.name.toLowerCase() ?? '')
              : '';
          if (!loan.contains(q) && !acc.contains(q) && !p.notes.toLowerCase().contains(q)) continue;
        }
        allItems.add(_TxItem.fromLoanPayment(p));
      }
    }

    // Sort according to user preference
    switch (sortBy) {
      case 'date_asc':
        allItems.sort((a, b) => a.date.compareTo(b.date));
        break;
      case 'amount_desc':
        allItems.sort(
          (a, b) => _itemMainAmount(b, app).compareTo(_itemMainAmount(a, app)),
        );
        break;
      case 'amount_asc':
        allItems.sort(
          (a, b) => _itemMainAmount(a, app).compareTo(_itemMainAmount(b, app)),
        );
        break;
      case 'date_desc':
      default:
        allItems.sort((a, b) => b.date.compareTo(a.date));
        break;
    }

    // Group by date & precompute day totals once per signature
    final excludedIds = app.excludedCategoryIds;
    final groups = <String, List<_TxItem>>{};
    final dayTotals = <String, double>{};
    for (final item in allItems) {
      final key = _keyFmt.format(item.date);
      (groups[key] ??= []).add(item);
      double delta = 0.0;
      if (item.isTx) {
        final tx = item.tx!;
        if (!FinancialAggregations.isExcludedFromTotals(tx)) {
          final cur = app.txCurrency(tx);
          double amt = 0.0;
          if (excludedIds.isEmpty) {
            amt = app.convertToMain(tx.amount, cur);
          } else if (app.isTransactionSplit(tx.id)) {
            final includedSum = app
                .getSplits(tx.id)
                .where((s) => !excludedIds.contains(s.categoryId))
                .fold(0.0, (s, item) => s + item.amount);
            amt = includedSum > 0 ? app.convertToMain(includedSum, cur) : 0.0;
          } else if (!excludedIds.contains(tx.categoryId)) {
            amt = app.convertToMain(tx.amount, cur);
          }
          if (amt > 0) {
            delta = tx.type == 'income' ? amt : -amt;
          }
        }
      } else if (item.isLended) {
        final amt = app.convertToMain(item.lended!.amount, app.lendedCurrency(item.lended!));
        delta = item.lended!.type == 'borrowed' ? amt : -amt;
      } else if (item.isContribution) {
        final goal = app.savingsGoals
            .where((g) => g.id == item.contribution!.goalId)
            .firstOrNull;
        final cCur = goal?.currency ?? app.settings.currency;
        final amt = app.convertToMain(item.contribution!.amount, cCur);
        delta = item.contribution!.type == 'withdrawal' ? amt : -amt;
      } else if (item.isLoanPayment) {
        final loan = app.loans
            .where((l) => l.id == item.loanPayment!.loanId)
            .firstOrNull;
        final lCur = loan?.currency ?? app.settings.currency;
        final amt = app.convertToMain(item.loanPayment!.amount, lCur);
        delta = -amt;
      }
      dayTotals[key] = (dayTotals[key] ?? 0.0) + delta;
    }
    final keys = groups.keys.toList();
    if (sortBy == 'date_asc') {
      keys.sort((a, b) => a.compareTo(b));
    } else if (sortBy == 'date_desc') {
      keys.sort((a, b) => b.compareTo(a));
    }

    _lastFilterSignature = currentSignature;
    _cachedItems = allItems;
    _cachedGroups = groups;
    _cachedKeys = keys;
    _cachedDayTotals = dayTotals;
  }

  // Helper method `_clearSelection`: handles user action or computes derived UI state.
  void _clearSelection() {
    if (_selectedIds.isNotEmpty) {
      setState(() => _selectedIds.clear());
      context.read<AppProvider>().setTransactionSelectionMode(false);
    }
  }

  @override
  // Builds the widget subtree using theme-adaptive colors and localization.
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final app = context.watch<AppProvider>();
    final cs  = Theme.of(context).colorScheme;
    final brightness = Theme.of(context).brightness;
    final isDark = brightness == Brightness.dark;
    final hide = app.settings.hideBalance;
    final sortBy = app.settings.transactionsSortBy;

    // ── Memoized filtered & grouped items ───────────────────────────────
    _ensureFilteredAndGrouped(app);
    final allItems = _cachedItems!;
    final groups = _cachedGroups!;
    final keys = _cachedKeys!;
    final dayTotals = _cachedDayTotals!;

    final tabGreen = tabAccentColor(1, brightness);
    final success = successColor(brightness);
    final danger = dangerColor(brightness);
    final assets = assetsColor(brightness);
    final lended = lendedAccentColor(brightness);
    final isAmountSort = sortBy == 'amount_desc' || sortBy == 'amount_asc';

    return PopScope(
      canPop: _selectedIds.isEmpty,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop && _selectedIds.isNotEmpty) {
          _clearSelection();
        }
      },
      child: Scaffold(
        appBar: null,
        body: Column(
          children: [
            // ── Edge-to-Edge Header (Normal or Selection Mode) ──────────
            if (_selectedIds.isNotEmpty)
              FintechHeader(
                title: l10n.transactions_selectedCount(_selectedIds.length),
                subtitle: l10n.transactions_selectedItemsCount(_selectedIds.length),
                leading: FintechCircleButton(
                  icon: Icons.close_rounded,
                  tooltip: l10n.transactions_clearSelection,
                  onTap: _clearSelection,
                ),
                actions: [
                  if (_selectedIds.every((id) => app.transactions.any((t) => t.id == id))) ...[
                    FintechCircleButton(
                      icon: Icons.category_outlined,
                      tooltip: l10n.transactions_changeCategory,
                      color: tabGreen.withValues(alpha: isDark ? 0.25 : 0.15),
                      iconColor: tabGreen,
                      onTap: () => _bulkChangeCategory(context, app),
                    ),
                    const SizedBox(width: 8),
                  ],
                  FintechCircleButton(
                    icon: Icons.delete_outline_rounded,
                    tooltip: l10n.transactions_deleteSelected,
                    color: danger.withValues(alpha: isDark ? 0.25 : 0.15),
                    iconColor: danger,
                    onTap: () => _bulkDelete(context, app),
                  ),
                ],
              )
            else
              FintechHeader(
                title: l10n.transactions_transactions,
                subtitle: l10n.transactions_entriesCount(allItems.length),
                actions: [
                  FintechCircleButton(
                    icon: Icons.sort_rounded,
                    tooltip: l10n.transactions_sortTooltip,
                    color: sortBy != 'date_desc'
                        ? tabGreen.withValues(alpha: isDark ? 0.25 : 0.15)
                        : null,
                    iconColor: sortBy != 'date_desc' ? tabGreen : null,
                    onPressed: () => _openSortSheet(context, app),
                  ),
                  const SizedBox(width: 8),
                  FintechCircleButton(
                    icon: Icons.filter_alt_outlined,
                    tooltip: l10n.transactions_advancedFilters,
                    color: (_minAmount != null ||
                            _maxAmount != null ||
                            _advCategoryFilter != null ||
                            _datePreset != 'all')
                        ? tabGreen.withValues(alpha: isDark ? 0.25 : 0.15)
                        : null,
                    iconColor: (_minAmount != null ||
                            _maxAmount != null ||
                            _advCategoryFilter != null ||
                            _datePreset != 'all')
                        ? tabGreen
                        : null,
                    onPressed: () => _openAdvancedFilter(context, app),
                  ),
                  const SizedBox(width: 8),
                  FintechCircleButton(
                    icon: Icons.add_rounded,
                    tooltip: l10n.home_add,
                    color: tabGreen,
                    iconColor: onColorFor(tabGreen),
                    onPressed: () => _showAddActionSheet(context),
                  ),
                ],
              ),

            // ── Modern Search Bar ───────────────────────────────────────
            FintechSearchBar(
              controller: _searchCtrl,
              hintText: l10n.transactions_searchTransactions,
              margin: const EdgeInsetsDirectional.fromSTEB(16, 2, 16, 6),
              onChanged: (v) => setState(() => _search = v),
              onClear: () => setState(() => _search = ''),
            ),

            // ── Modern Filter Pills (Types + Accounts) ──────────────────
            SizedBox(
              height: 42,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                children: [
                  for (final f in [
                    ('all',      l10n.transactions_all,              success),
                    ('income',   l10n.transactions_income,           success),
                    ('expense',  l10n.transactions_expenses,         danger),
                    ('transfer', l10n.transactions_transfers,        cs.primary),
                    ('lent',     l10n.transactions_lent,             assets),
                    ('borrowed', l10n.transactions_borrowed,         lended),
                  ])
                    Padding(
                      padding: const EdgeInsetsDirectional.only(end: 8),
                      child: FilterPill(
                        label: f.$2,
                        color: f.$3,
                        selected: _filter == f.$1,
                        onTap: () => setState(() => _filter = f.$1),
                      ),
                    ),
                  if (app.accounts.isNotEmpty)
                    for (final acc in app.accounts)
                      Padding(
                        padding: const EdgeInsetsDirectional.only(end: 8),
                        child: FilterPill(
                          label: acc.name,
                          color: Color(acc.colorValue),
                          selected: _accFilter == acc.id,
                          onTap: () => setState(() =>
                              _accFilter = _accFilter == acc.id ? null : acc.id),
                        ),
                      ),
                ],
              ),
            ),

            // ── Date-Range Preset Pills ─────────────────────────────────
            SizedBox(
              height: 38,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 3),
                children: [
                  for (final d in [
                    ('all', l10n.transactions_presetAllTime),
                    ('this_month', l10n.transactions_presetThisMonth),
                    ('last_month', l10n.transactions_presetLastMonth),
                    ('last_30', l10n.transactions_presetLast30),
                  ])
                    Padding(
                      padding: const EdgeInsetsDirectional.only(end: 8),
                      child: FilterPill(
                        height: 30,
                        label: d.$2,
                        color: tabGreen,
                        selected: _datePreset == d.$1,
                        onTap: () => setState(() => _datePreset = d.$1),
                      ),
                    ),
                  Padding(
                    padding: const EdgeInsetsDirectional.only(end: 8),
                    child: FilterPill(
                      height: 30,
                      icon: Icons.date_range_rounded,
                      label: _datePreset == 'custom' && _customDateRange != null
                          ? '${formatAppDate(_customDateRange!.start)} – ${formatAppDate(_customDateRange!.end)}'
                          : l10n.transactions_presetCustomRange,
                      color: tabGreen,
                      selected: _datePreset == 'custom',
                      onTap: () => _pickCustomDateRange(context),
                    ),
                  ),
                ],
              ),
            ),

            // ── Contained Day Ledgers (or Flat Amount-Sorted Ledger) ────
            Expanded(
              child: allItems.isEmpty
                  ? EmptyState(
                      icon: Icons.receipt_long_outlined,
                      message: l10n.transactions_noTransactions,
                      subMessage: l10n.transactions_tapPlusToAddOne,
                    )
                  : isAmountSort
                      ? ListView(
                          padding: EdgeInsets.fromLTRB(
                            0,
                            6,
                            0,
                            NavMetrics.scrollBottomPadding(context),
                          ),
                          children: [
                            FintechContainedLedger(
                              margin: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 6,
                              ),
                              dividerIndent: 66,
                              children: [
                                for (final item in allItems)
                                  _buildItemTile(context, item, app),
                              ],
                            ),
                          ],
                        )
                      : ListView.builder(
                          padding: EdgeInsets.fromLTRB(
                            0,
                            6,
                            0,
                            NavMetrics.scrollBottomPadding(context),
                          ),
                          itemCount: keys.length,
                          itemBuilder: (_, i) {
                            final key = keys[i];
                            final items = groups[key]!;
                            final date = _keyFmt.parse(key);
                            final now = DateTime.now();
                            String label;
                            if (_keyFmt.format(now) == key) {
                              label = l10n.transactions_today;
                            } else if (_keyFmt.format(
                                    now.subtract(const Duration(days: 1))) ==
                                key) {
                              label = l10n.transactions_yesterday;
                            } else {
                              label = formatAppDate(date);
                            }

                            final dayTotal = dayTotals[key] ?? 0.0;

                            return FintechContainedLedger(
                              margin: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 6,
                              ),
                              dividerIndent: 66,
                              header: Padding(
                                padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      label,
                                      style: TextStyle(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w800,
                                        letterSpacing: 0.2,
                                        color: tabGreen,
                                      ),
                                    ),
                                    Text(
                                      formatAmountMasked(
                                        dayTotal,
                                        app.settings.currency,
                                        hide,
                                        showSign: true,
                                      ),
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                        color: dayTotal > 0
                                            ? success
                                            : (dayTotal < 0
                                                ? danger
                                                : cs.onSurface
                                                    .withValues(alpha: 0.5)),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              children: [
                                for (int idx = 0; idx < items.length; idx++)
                                  _buildItemTile(context, items[idx], app),
                              ],
                            );
                          },
                        ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickCustomDateRange(BuildContext context) async {
    final now = DateTime.now();
    final initial = _customDateRange ??
        DateTimeRange(
          start: now.subtract(const Duration(days: 29)),
          end: now,
        );
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2000),
      lastDate: DateTime(now.year + 5, 12, 31),
      initialDateRange: initial,
    );
    if (picked != null && mounted) {
      setState(() {
        _customDateRange = picked;
        _datePreset = 'custom';
      });
    }
  }

  void _openSortSheet(BuildContext context, AppProvider app) {
    final cs = Theme.of(context).colorScheme;
    final tabGreen = tabAccentColor(1, Theme.of(context).brightness);
    final l10n = AppLocalizations.of(context)!;
    final current = app.settings.transactionsSortBy;
    final options = [
      ('date_desc', l10n.transactions_sortNewest, Icons.arrow_downward_rounded),
      ('date_asc', l10n.transactions_sortOldest, Icons.arrow_upward_rounded),
      ('amount_desc', l10n.transactions_sortHighest, Icons.trending_up_rounded),
      ('amount_asc', l10n.transactions_sortLowest, Icons.trending_down_rounded),
    ];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => SheetShell(
        showHandle: true,
        title: l10n.transactions_sortTitle,
        children: [
          for (final opt in options)
            ListTile(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              leading: Icon(
                opt.$3,
                color: current == opt.$1
                    ? tabGreen
                    : cs.onSurface.withValues(alpha: 0.65),
              ),
              title: Text(
                opt.$2,
                style: TextStyle(
                  fontWeight:
                      current == opt.$1 ? FontWeight.w800 : FontWeight.w600,
                  color: current == opt.$1 ? tabGreen : cs.onSurface,
                ),
              ),
              trailing: current == opt.$1
                  ? Icon(Icons.check_rounded, color: tabGreen)
                  : null,
              onTap: () {
                AppHaptics.tap(ctx, HapticStrength.selection);
                app.updateSetting('transactionsSortBy', opt.$1);
                Navigator.pop(ctx);
              },
            ),
        ],
      ),
    );
  }

  // Helper method `_showAddActionSheet`: handles user action or computes derived UI state.
  void _showAddActionSheet(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cs = Theme.of(context).colorScheme;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => SheetShell(
        showHandle: true,
        children: [
          ListTile(
            leading: Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: kDangerColor.withValues(alpha: isDark ? 0.2 : 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.arrow_upward_rounded, color: kDangerColor),
            ),
            title: Text(
              l10n.add_transaction_expense,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            trailing: Icon(
              Directionality.of(context) == TextDirection.rtl
                  ? Icons.chevron_left_rounded
                  : Icons.chevron_right_rounded,
            ),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            onTap: () {
              Navigator.pop(ctx);
              Navigator.push(
                context,
                ExpensySlideUpRoute(
                  builder: (_) =>
                      const AddTransactionScreen(initialType: 'expense'),
                ),
              );
            },
          ),
          const SizedBox(height: 8),
          ListTile(
            leading: Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: kSuccessColor.withValues(alpha: isDark ? 0.2 : 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.arrow_downward_rounded,
                  color: kSuccessColor),
            ),
            title: Text(
              l10n.add_transaction_income,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            trailing: Icon(
              Directionality.of(context) == TextDirection.rtl
                  ? Icons.chevron_left_rounded
                  : Icons.chevron_right_rounded,
            ),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            onTap: () {
              Navigator.pop(ctx);
              Navigator.push(
                context,
                ExpensySlideUpRoute(
                  builder: (_) =>
                      const AddTransactionScreen(initialType: 'income'),
                ),
              );
            },
          ),
          const SizedBox(height: 8),
          ListTile(
            leading: Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: cs.primary.withValues(alpha: isDark ? 0.2 : 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(Icons.swap_horiz_rounded, color: cs.primary),
            ),
            title: Text(
              l10n.presets_transfer,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            trailing: Icon(
              Directionality.of(context) == TextDirection.rtl
                  ? Icons.chevron_left_rounded
                  : Icons.chevron_right_rounded,
            ),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            onTap: () {
              Navigator.pop(ctx);
              Navigator.push(
                context,
                ExpensySlideUpRoute(
                  builder: (_) =>
                      const AddTransactionScreen(initialType: 'transfer'),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  // Helper method `_buildItemTile`: handles user action or computes derived UI state.
  Widget _buildItemTile(BuildContext context, _TxItem item, AppProvider app) {
    if (item.isTx) {
      final isSelected = _selectedIds.contains(item.tx!.id);
      return _TxTile(
        t: item.tx!,
        app: app,
        isSelected: isSelected,
        selectionMode: _selectedIds.isNotEmpty,
        onTap: () {
          if (_selectedIds.isNotEmpty) {
            _toggleSelection(item.tx!.id);
          } else if (app.isTransactionSplit(item.tx!.id)) {
            SplitTransactionSheet.show(
              context,
              transaction: item.tx!,
              splits: app.getSplits(item.tx!.id),
              app: app,
            );
          } else if (item.tx!.isTransfer) {
            showTransferTransactionDialog(context, item.tx!);
          } else if (item.tx!.isInvestment) {
            showCertificateTransactionDialog(context, item.tx!);
          } else {
            Navigator.push(
              context,
              ExpensySlideUpRoute(
                builder: (_) => AddTransactionScreen(existing: item.tx!),
              ),
            );
          }
        },
        onLongPress: () {
          _toggleSelection(item.tx!.id);
        },
      );
    } else if (item.isLended) {
      final isSelected = _selectedIds.contains(item.lended!.id);
      return _LendedTile(
        l: item.lended!,
        app: app,
        isSelected: isSelected,
        selectionMode: _selectedIds.isNotEmpty,
        onTap: () {
          if (_selectedIds.isNotEmpty) {
            _toggleSelection(item.lended!.id);
          } else {
            final person = app.personById(item.lended!.personId);
            if (person != null) {
              Navigator.push(
                context,
                ExpensyRoute(builder: (_) => LendedPersonScreen(person: person)),
              );
            }
          }
        },
        onLongPress: () {
          _toggleSelection(item.lended!.id);
        },
      );
    } else if (item.isContribution) {
      return _ContributionTile(c: item.contribution!, app: app);
    } else if (item.isLoanPayment) {
      final isSelected = _selectedIds.contains(item.loanPayment!.id);
      return _LoanPaymentTile(
        p: item.loanPayment!,
        app: app,
        isSelected: isSelected,
        selectionMode: _selectedIds.isNotEmpty,
        onTap: () {
          if (_selectedIds.isNotEmpty) {
            _toggleSelection(item.loanPayment!.id);
          } else {
            final loan = app.loans.where((l) => l.id == item.loanPayment!.loanId).firstOrNull;
            if (loan != null) {
              Navigator.push(
                context,
                ExpensyRoute(builder: (_) => LoanDetailScreen(loan: loan)),
              );
            }
          }
        },
        onLongPress: () {
          _toggleSelection(item.loanPayment!.id);
        },
      );
    }
    return const SizedBox.shrink();
  }

  // Helper method `_bulkDelete`: handles user action or computes derived UI state.
  Future<void> _bulkDelete(BuildContext context, AppProvider app) async {
    final idsToDelete = _selectedIds.toList();
    _clearSelection();

    int skippedInvestments = 0;
    int deletedCount = 0;
    final undoActions = <VoidCallback>[];
    for (final id in idsToDelete) {
      final tx = app.transactions.where((t) => t.id == id).firstOrNull;
      if (tx != null) {
        if (tx.isInvestment) {
          skippedInvestments++;
          continue;
        }
        undoActions.add(await app.deleteTransactionWithUndo(id));
        deletedCount++;
      } else if (app.lended.any((l) => l.id == id)) {
        undoActions.add(await app.deleteLendedWithUndo(id));
        deletedCount++;
      } else if (app.loanPayments.any((p) => p.id == id)) {
        undoActions.add(await app.deleteLoanPaymentWithUndo(id));
        deletedCount++;
      }
    }

    if (context.mounted) {
      final l10n = AppLocalizations.of(context)!;
      if (deletedCount == 0 && skippedInvestments > 0) {
        showAppSnackbar(
          context,
          l10n.transactions_certificateProtected,
        );
        return;
      }
      final msg = skippedInvestments > 0
          ? '${l10n.transactions_deletedCount(deletedCount)} (${l10n.transactions_deletedSkippedCerts(skippedInvestments)})'
          : l10n.transactions_deletedCount(deletedCount);
      showAppSnackbar(
        context,
        msg,
        onUndo: undoActions.isEmpty
            ? null
            : () {
                for (final undo in undoActions.reversed) {
                  undo();
                }
              },
      );
    }
  }

  // Helper method `_bulkChangeCategory`: handles user action or computes derived UI state.
  void _bulkChangeCategory(BuildContext context, AppProvider app) {
    final l10n = AppLocalizations.of(context)!;
    final selectedTypes = _selectedIds
        .map((id) => app.transactions.where((t) => t.id == id).firstOrNull)
        .where((tx) => tx != null && !tx.isTransfer && !tx.isInvestment)
        .map((tx) => tx!.type)
        .toSet();
    final cats = selectedTypes.length == 1
        ? app.userCategories
            .where((c) => c.type == selectedTypes.first)
            .toList()
        : app.userCategories;
    String? tempSelected;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) {
          Future<void> applyCategory(String catId) async {
            Navigator.pop(ctx);
            final targetCat = app.categoryById(catId);
            for (final id in _selectedIds.toList()) {
              final tx =
                  app.transactions.where((t) => t.id == id).firstOrNull;
              if (tx == null || tx.isTransfer || tx.isInvestment) {
                continue;
              }
              if (targetCat != null && targetCat.type != tx.type) {
                continue;
              }
              final updated = tx.copyWith(categoryId: catId);
              await app.updateTransaction(updated, tx, splits: const []);
            }
            _clearSelection();
          }

          return SheetShell(
            showHandle: true,
            title: l10n.transactions_changeCategory,
            children: [
              CategoryChipPicker(
                categories: cats,
                selectedId: tempSelected,
                onSelected: (catId) {
                  setSheetState(() => tempSelected = catId);
                  final hasChildren = cats.any((c) => c.parentId == catId);
                  if (!hasChildren ||
                      cats.any((c) => c.id == catId && c.isSubcategory)) {
                    applyCategory(catId);
                  }
                },
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: tempSelected == null
                      ? null
                      : () => applyCategory(tempSelected!),
                  child: Text(l10n.categories_saveChanges),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  // Helper method `_openAdvancedFilter`: handles user action or computes derived UI state.
  void _openAdvancedFilter(BuildContext context, AppProvider app) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => _AdvancedFilterSheet(
        initialMinAmount: _minAmount,
        initialMaxAmount: _maxAmount,
        initialCategory: _advCategoryFilter,
        app: app,
        onApply: (minAmt, maxAmt, catId) {
          setState(() {
            _minAmount = minAmt;
            _maxAmount = maxAmt;
            _advCategoryFilter = catId;
          });
        },
      ),
    );
  }
}

// ── Transaction tile ────────────────────────────────────────────────────────
class _TxTile extends StatelessWidget {
  final AppTransaction t;
  final AppProvider    app;
  final bool isSelected;
  final bool selectionMode;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  const _TxTile({
    required this.t, 
    required this.app,
    required this.isSelected,
    required this.selectionMode,
    required this.onTap,
    required this.onLongPress,
  });

  @override
  // Builds the widget subtree using theme-adaptive colors and localization.
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs    = Theme.of(context).colorScheme;
    final brightness = Theme.of(context).brightness;
    final success = successColor(brightness);
    final danger = dangerColor(brightness);
    final hide = app.settings.hideBalance;
    final cat   = app.categoryById(t.categoryId);
    final isInc = t.type == 'income';
    final acc   = app.accountById(t.paidViaAccountId ?? t.accountId);
    final accCurrency = acc?.currency ?? app.settings.currency;
    final displayCurrency = t.currency.isNotEmpty ? t.currency : accCurrency;

    final isSplit = app.isTransactionSplit(t.id);
    final splits = isSplit ? app.getSplits(t.id) : const <TransactionSplit>[];

    final isDark = brightness == Brightness.dark;

    return Material(
      color: isSelected
          ? cs.primaryContainer.withValues(alpha: 0.28)
          : Colors.transparent,
      borderRadius: BorderRadius.circular(14),
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
        leading: selectionMode
            ? Checkbox(value: isSelected, onChanged: (_) => onTap())
            : (isSplit
                ? Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: success.withValues(alpha: isDark ? 0.2 : 0.12),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(Icons.call_split_rounded,
                        color: success,
                        size: 20),
                  )
                : CategoryDot(category: cat, size: 40)),
        title: Text(
          t.description.isNotEmpty ? t.description : (cat?.name ?? t.type),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style:
              const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
        subtitle: isSplit
            ? Row(
                children: [
                  Flexible(
                    child: Text('${acc?.name ?? ''}  ·  ',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                            fontSize: 11,
                            color: cs.onSurface.withValues(alpha: 0.5))),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                    decoration: BoxDecoration(
                      color: cs.secondaryContainer.withValues(alpha: 0.6),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.call_split_rounded,
                            size: 10, color: cs.onSecondaryContainer),
                        const SizedBox(width: 2),
                        Text(
                          '${splits.length} ${l10n.split_transactions_title}',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: cs.onSecondaryContainer,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              )
            : Text(
                '${acc?.name ?? ''}  ·  ${app.categoryDisplayName(t.categoryId, fallback: cat?.name ?? '')}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                    fontSize: 11,
                    color: cs.onSurface.withValues(alpha: 0.5))),
        trailing: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
          Text(
            hide
                ? kMaskedBalance
                : (t.isTransfer
                    ? '↔ ${formatAmount(t.amount, displayCurrency)}'
                    : '${isInc ? '+' : '-'}${formatAmount(t.amount, displayCurrency)}'),
            style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w800,
                color: t.isTransfer
                    ? cs.primary
                    : (isInc ? success : danger)),
          ),
          if (t.note.isNotEmpty)
            Icon(Icons.sticky_note_2_outlined,
                size: 12, color: cs.onSurface.withValues(alpha: 0.4)),
        ]),
        onTap: onTap,
        onLongPress: onLongPress,
        dense: app.settings.compactLists,
        visualDensity: app.settings.compactLists
            ? const VisualDensity(vertical: -2)
            : VisualDensity.standard,
      ),
    );
  }
}

// ── Lent / Borrowed tile ────────────────────────────────────────────────────
class _LendedTile extends StatelessWidget {
  final LendedMoney l;
  final AppProvider app;
  final bool isSelected;
  final bool selectionMode;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  const _LendedTile({
    required this.l, 
    required this.app,
    required this.isSelected,
    required this.selectionMode,
    required this.onTap,
    required this.onLongPress,
  });

  @override
  // Builds the widget subtree using theme-adaptive colors and localization.
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final brightness = Theme.of(context).brightness;
    final hide = app.settings.hideBalance;
    final person = app.personById(l.personId);
    final acc = l.accountId != null ? app.accountById(l.accountId!) : null;
    final isLent = l.type == 'lent';
    final displayCurrency = app.lendedCurrency(l);

    final lentColor = assetsColor(brightness);
    final borrowColor = lendedAccentColor(brightness);
    final personColor = Color(
        person?.colorValue ?? (isLent ? lentColor.toARGB32() : borrowColor.toARGB32()));
    final amountColor = isLent ? lentColor : borrowColor;

    return Material(
      color: isSelected
          ? cs.primaryContainer.withValues(alpha: 0.28)
          : Colors.transparent,
      borderRadius: BorderRadius.circular(14),
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
        leading: selectionMode
            ? Checkbox(value: isSelected, onChanged: (_) => onTap())
            : Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: personColor.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(
            isLent ? Icons.arrow_upward_rounded : Icons.arrow_downward_rounded,
            color: personColor,
            size: 20,
          ),
        ),
        title: Text(
          l.notes.isNotEmpty
              ? l.notes
              : (isLent ? l10n.transactions_lentTo(person?.name ?? l10n.transactions_unknown) : l10n.transactions_borrowedFrom(person?.name ?? l10n.transactions_unknown)),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
        ),
        subtitle: Text(
          [
            if (l.notes.isNotEmpty)
              (isLent ? l10n.transactions_lentTo(person?.name ?? l10n.transactions_unknown) : l10n.transactions_borrowedFrom(person?.name ?? l10n.transactions_unknown)),
            if (acc != null) acc.name,
            isLent ? l10n.transactions_lent : l10n.transactions_borrowed,
            l.isSettled
                ? l10n.transactions_settled
                : (l.dueDate != null
                    ? l10n.transactions_due(formatAppDate(l.dueDate!))
                    : l10n.transactions_unsettled),
          ].join('  ·  '),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 11,
            color: cs.onSurface.withValues(alpha: 0.5),
          ),
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              hide
                  ? kMaskedBalance
                  : '${isLent ? '-' : '+'}${formatAmount(l.amount, displayCurrency)}',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: l.isSettled
                    ? cs.onSurface.withValues(alpha: 0.4)
                    : amountColor,
              ),
            ),
            if (l.isSettled)
              Text(l10n.transactions_settled,
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  color: cs.onSurface.withValues(alpha: 0.4),
                ),
              )
            else if (l.notes.isNotEmpty)
              Icon(
                Icons.sticky_note_2_outlined,
                size: 12,
                color: cs.onSurface.withValues(alpha: 0.4),
              ),
          ],
        ),
        onTap: onTap,
        onLongPress: onLongPress,
        dense: app.settings.compactLists,
        visualDensity: app.settings.compactLists
            ? const VisualDensity(vertical: -2)
            : VisualDensity.standard,
      ),
    );
  }
}

// ── Unified display item wrapper ────────────────────────────────────────────
class _TxItem {
  final AppTransaction? tx;
  final LendedMoney? lended;
  final SavingsContribution? contribution;
  final LoanPayment? loanPayment;
  final DateTime date;

  _TxItem.fromTx(this.tx) : lended = null, contribution = null, loanPayment = null, date = tx!.date;
  _TxItem.fromLended(this.lended) : tx = null, contribution = null, loanPayment = null, date = lended!.date;
  _TxItem.fromContribution(this.contribution) : tx = null, lended = null, loanPayment = null, date = contribution!.date;
  _TxItem.fromLoanPayment(this.loanPayment) : tx = null, lended = null, contribution = null, date = loanPayment!.date;

  bool get isTx => tx != null;
  bool get isLended => lended != null;
  bool get isContribution => contribution != null;
  bool get isLoanPayment => loanPayment != null;
}

// ── class _LoanPaymentTile ──────────────────────────────────────────────────────────
// Encapsulates UI state and rendering logic for _LoanPaymentTile.
class _LoanPaymentTile extends StatelessWidget {
  final LoanPayment p;
  final AppProvider app;
  final bool isSelected;
  final bool selectionMode;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  const _LoanPaymentTile({
    required this.p,
    required this.app,
    required this.isSelected,
    required this.selectionMode,
    required this.onTap,
    required this.onLongPress,
  });

  @override
  // Builds the widget subtree using theme-adaptive colors and localization.
  Widget build(BuildContext context) {
    final loan = app.loans.where((l) => l.id == p.loanId).firstOrNull;
    final acc = p.accountId != null ? app.accountById(p.accountId!) : null;
    final displayCurrency = p.currency.isNotEmpty
        ? p.currency
        : (acc?.currency ?? app.settings.currency);
    final loanColor = loanAccentColor(Theme.of(context).brightness);

    final cs = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context)!;

    return Material(
      color: isSelected ? cs.primaryContainer.withValues(alpha: 0.28) : Colors.transparent,
      borderRadius: BorderRadius.circular(14),
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
        leading: selectionMode
            ? Checkbox(value: isSelected, onChanged: (_) => onTap())
            : Container(
                width: 40, height: 40,
                decoration: BoxDecoration(
                    color: loanColor.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(14)),
                child: Icon(Icons.account_balance_outlined, color: loanColor, size: 20),
              ),
        title: Text(loan?.name ?? l10n.transactions_loanFallback,
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
        subtitle: Text(
          [if (acc != null) acc.name, l10n.transactions_loanPayment].join('  ·  '),
          style: TextStyle(fontSize: 11, color: cs.onSurface.withValues(alpha: 0.5)),
        ),
        trailing: Text(
          app.settings.hideBalance
              ? kMaskedBalance
              : '-${formatAmount(p.amount, displayCurrency)}',
          style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800, color: loanColor)),
        onTap: onTap,
        onLongPress: onLongPress,
        dense: app.settings.compactLists,
        visualDensity: app.settings.compactLists
            ? const VisualDensity(vertical: -2)
            : VisualDensity.standard,
      ),
    );
  }
}

// ── Contribution Tile ─────────────────────────────────────────────────────────
class _ContributionTile extends StatelessWidget {
  final SavingsContribution c;
  final AppProvider app;
  
  const _ContributionTile({required this.c, required this.app});

  @override
  // Builds the widget subtree using theme-adaptive colors and localization.
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final isContrib = c.type == 'contribution';
    final goal = app.savingsGoals.where((g) => g.id == c.goalId).firstOrNull;
    final acc = app.accountById(c.accountId);
    
    final color = goal != null ? Color(goal.colorValue) : cs.primary;
    final amountColor = isContrib
        ? dangerColor(Theme.of(context).brightness)
        : successColor(Theme.of(context).brightness); // Contrib is money OUT of account
    
    return Material(
      color: Colors.transparent,
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(
            Icons.savings_outlined,
            color: color,
            size: 20,
          ),
        ),
        title: Text(
          isContrib
              ? l10n.transactions_goalContribution
              : l10n.transactions_goalWithdrawal,
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
        ),
        subtitle: Text(
          [
            if (goal != null) goal.name,
            if (acc != null) acc.name,
            if (c.note.isNotEmpty) c.note,
          ].join('  ·  '),
          style: TextStyle(
            fontSize: 11,
            color: cs.onSurface.withValues(alpha: 0.5),
          ),
        ),
        trailing: Text(
          app.settings.hideBalance
              ? kMaskedBalance
              : '${isContrib ? '-' : '+'}${formatAmount(c.amount, goal?.currency ?? app.settings.currency)}',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: amountColor,
          ),
        ),
        onTap: () {
          if (goal != null) {
            Navigator.push(
              context,
              ExpensyRoute(builder: (_) => SavingsGoalDetailScreen(goal: goal)),
            );
          }
        },
        dense: app.settings.compactLists,
        visualDensity: app.settings.compactLists
            ? const VisualDensity(vertical: -2)
            : VisualDensity.standard,
      ),
    );
  }
}

// ── Advanced Filter Sheet ───────────────────────────────────────────────────
class _AdvancedFilterSheet extends StatefulWidget {
  final double? initialMinAmount;
  final double? initialMaxAmount;
  final String? initialCategory;
  final AppProvider app;
  final void Function(double? min, double? max, String? category) onApply;

  const _AdvancedFilterSheet({
    this.initialMinAmount,
    this.initialMaxAmount,
    this.initialCategory,
    required this.app,
    required this.onApply,
  });

  @override
  State<_AdvancedFilterSheet> createState() => _AdvancedFilterSheetState();
}

// ── class _AdvancedFilterSheetState ──────────────────────────────────────────────────────────
// Encapsulates UI state and rendering logic for _AdvancedFilterSheetState.
class _AdvancedFilterSheetState extends State<_AdvancedFilterSheet> {
  final _minCtrl = TextEditingController();
  final _maxCtrl = TextEditingController();
  String? _catId;
  TextEditingController? _activeNumericCtrl;
  bool _showKeypad = false;

  @override
  // Initializes controllers and local state from widget parameters.
  void initState() {
    super.initState();
    if (widget.initialMinAmount != null) _minCtrl.text = widget.initialMinAmount.toString();
    if (widget.initialMaxAmount != null) _maxCtrl.text = widget.initialMaxAmount.toString();
    _catId = widget.initialCategory;
  }

  @override
  // Disposes controllers and listeners to prevent memory leaks.
  void dispose() {
    _minCtrl.dispose();
    _maxCtrl.dispose();
    super.dispose();
  }

  @override
  // Builds the widget subtree using theme-adaptive colors and localization.
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final kbOpen = MediaQuery.of(context).viewInsets.bottom > 100;
    final showPad = _showKeypad && !kbOpen;

    // Render SheetShell layout container.
    return SheetShell(
      showHandle: true,
      maxHeightFactor: 0.85,
      children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(l10n.transactions_advancedFilters, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  TextButton(
                    onPressed: () {
                      widget.onApply(null, null, null);
                      Navigator.pop(context);
                    },
                    child: Text(l10n.transactions_clearAll),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(l10n.transactions_amountRange, style: const TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _minCtrl,
                      readOnly: true,
                      showCursor: true,
                      onTap: () {
                        FocusScope.of(context).unfocus();
                        setState(() {
                          _activeNumericCtrl = _minCtrl;
                          _showKeypad = true;
                        });
                      },
                      decoration: InputDecoration(
                        labelText: l10n.transactions_minAmount,
                        prefixIcon: const Icon(Icons.attach_money),
                        suffixIcon: IconButton(
                          icon: Icon(
                            showPad && _activeNumericCtrl == _minCtrl
                                ? Icons.keyboard_hide_outlined
                                : Icons.dialpad_outlined,
                            size: 20,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                          onPressed: () {
                            AppHaptics.tap(context, HapticStrength.light);
                            FocusScope.of(context).unfocus();
                            setState(() {
                              if (_showKeypad && _activeNumericCtrl == _minCtrl) {
                                _showKeypad = false;
                              } else {
                                _activeNumericCtrl = _minCtrl;
                                _showKeypad = true;
                              }
                            });
                          },
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: TextField(
                      controller: _maxCtrl,
                      readOnly: true,
                      showCursor: true,
                      onTap: () {
                        FocusScope.of(context).unfocus();
                        setState(() {
                          _activeNumericCtrl = _maxCtrl;
                          _showKeypad = true;
                        });
                      },
                      decoration: InputDecoration(
                        labelText: l10n.transactions_maxAmount,
                        prefixIcon: const Icon(Icons.attach_money),
                        suffixIcon: IconButton(
                          icon: Icon(
                            showPad && _activeNumericCtrl == _maxCtrl
                                ? Icons.keyboard_hide_outlined
                                : Icons.dialpad_outlined,
                            size: 20,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                          onPressed: () {
                            AppHaptics.tap(context, HapticStrength.light);
                            FocusScope.of(context).unfocus();
                            setState(() {
                              if (_showKeypad && _activeNumericCtrl == _maxCtrl) {
                                _showKeypad = false;
                              } else {
                                _activeNumericCtrl = _maxCtrl;
                                _showKeypad = true;
                              }
                            });
                          },
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(l10n.recurring_category, style: const TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              CategoryChipPicker(
                categories: widget.app.userCategories,
                selectedId: _catId,
                onSelected: (id) => setState(() => _catId = id),
              ),
              if (showPad && _activeNumericCtrl != null) ...[
                const SizedBox(height: 12),
                AppNumericKeypad(
                  controller: _activeNumericCtrl!,
                  compact: true,
                  onChanged: (_) => setState(() {}),
                ),
              ],
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: FilledButton(
                  onPressed: () {
                    AppHaptics.tap(context, HapticStrength.light);
                    final minAmt = ExpressionEvaluator.evaluate(_minCtrl.text);
                    final maxAmt = ExpressionEvaluator.evaluate(_maxCtrl.text);
                    widget.onApply(minAmt, maxAmt, _catId);
                    Navigator.pop(context);
                  },
                  child: Text(l10n.transactions_applyFilters),
                ),
              ),
              const SizedBox(height: 8),
      ],
    );
  }
}


