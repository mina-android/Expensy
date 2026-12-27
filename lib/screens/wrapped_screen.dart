// note: Story-style multi-slide financial review ("Expensy Wrapped") summarizing period income, top categories, and savings habits.
// All state mutations and queries route through AppProvider to preserve UI-DB decoupling.
// Follows Material 3 and AMOLED surface conventions via popupSurfaceColor(cs) and semantic constants.
// lib/screens/wrapped_screen.dart
import 'dart:ui' as ui;
import 'package:file_picker/file_picker.dart';
import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:provider/provider.dart';
import '../l10n/app_localizations.dart';
import '../models/models.dart';
import '../providers/app_provider.dart';
import '../theme/app_theme.dart';
import '../utils/haptics.dart';
import '../utils/snackbar.dart';
import '../widgets/shared_widgets.dart';

// ── class WrappedScreen ──────────────────────────────────────────────────────────
// Encapsulates UI state and rendering logic for WrappedScreen.
class WrappedScreen extends StatefulWidget {
  final DateTime? initialMonth;

  const WrappedScreen({super.key, this.initialMonth});

  @override
  State<WrappedScreen> createState() => _WrappedScreenState();
}

// ── class _WrappedScreenState ──────────────────────────────────────────────────────────
// Encapsulates UI state and rendering logic for _WrappedScreenState.
class _WrappedScreenState extends State<WrappedScreen>
    with SingleTickerProviderStateMixin {
  late DateTime _selectedMonth;
  late final PageController _pageController;
  late final AnimationController _animController;
  final GlobalKey _receiptBoundaryKey = GlobalKey();
  int _currentPage = 0;
  static const int _slideCount = 5;
  static const int _slideDurationMs = 5000;
  bool _obscureAmounts = false;
  bool _isPaused = false;
  bool _savingReceipt = false;

  // Local memoization cache for getWrappedData(_selectedMonth)
  ExpensyWrappedData? _cachedData;
  DateTime? _cachedMonth;
  List<AppTransaction>? _cachedTxs;
  Map<String, double>? _cachedRates;
  String? _cachedCurrency;
  List<AppCategory>? _cachedCategories;
  List<TransactionSplit>? _cachedSplits;
  List<Account>? _cachedAccounts;

  @override
  // Initializes controllers and local state from widget parameters.
  void initState() {
    super.initState();
    final now = DateTime.now();
    _selectedMonth = widget.initialMonth ??
        (now.day <= 5
            ? DateTime(now.year, now.month - 1, 1)
            : DateTime(now.year, now.month, 1));
    _obscureAmounts = context.read<AppProvider>().settings.hideBalance;

    _pageController = PageController();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: _slideDurationMs),
    );

    _animController.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        if (_currentPage < _slideCount - 1) {
          _nextPage();
        }
      }
    });

    _animController.forward();
  }

  void _changeMonth(int delta) {
    AppHaptics.tap(context, HapticStrength.selection);
    setState(() {
      _selectedMonth =
          DateTime(_selectedMonth.year, _selectedMonth.month + delta, 1);
      _cachedData = null;
      _currentPage = 0;
    });
    _pageController.jumpToPage(0);
    _animController.reset();
    _animController.forward();
  }

  Future<void> _saveReceiptPng() async {
    final l10n = AppLocalizations.of(context)!;
    if (_savingReceipt) return;
    setState(() => _savingReceipt = true);
    try {
      final boundary = _receiptBoundaryKey.currentContext?.findRenderObject()
          as RenderRepaintBoundary?;
      if (boundary == null) return;
      final image = await boundary.toImage(pixelRatio: 3.0);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      image.dispose();
      if (byteData == null) return;
      final bytes = byteData.buffer.asUint8List();
      final fileName =
          'expensy_wrapped_${_selectedMonth.year}_${_selectedMonth.month.toString().padLeft(2, '0')}.png';
      final saved = await FilePickerPlatform.instance.saveFile(
        dialogTitle: l10n.wrapped_saveReceiptDialogTitle,
        fileName: fileName,
        bytes: bytes,
        mimeType: 'image/png',
      );
      if (saved != null && mounted) {
        showAppSnackbar(context, l10n.wrapped_receiptSaved);
      }
    } catch (e) {
      if (mounted) {
        showAppSnackbar(context, l10n.wrapped_receiptSaveFailed(e.toString()));
      }
    } finally {
      if (mounted) setState(() => _savingReceipt = false);
    }
  }

  @override
  // Disposes controllers and listeners to prevent memory leaks.
  void dispose() {
    _animController.dispose();
    _pageController.dispose();
    super.dispose();
  }

  // Helper method `_nextPage`: handles user action or computes derived UI state.
  void _nextPage() {
    if (_currentPage < _slideCount - 1) {
      AppHaptics.tap(context);
      _currentPage++;
      _pageController.animateToPage(
        _currentPage,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
      _animController.reset();
      if (_currentPage < _slideCount - 1) {
        _animController.forward();
      }
      setState(() {});
    }
  }

  // Helper method `_prevPage`: handles user action or computes derived UI state.
  void _prevPage() {
    if (_currentPage > 0) {
      AppHaptics.tap(context);
      _currentPage--;
      _pageController.animateToPage(
        _currentPage,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
      _animController.reset();
      _animController.forward();
      setState(() {});
    }
  }

  // Helper method `_restart`: handles user action or computes derived UI state.
  void _restart() {
    AppHaptics.tap(context);
    _currentPage = 0;
    _pageController.jumpToPage(0);
    _animController.reset();
    _animController.forward();
    setState(() {});
  }

  // Helper method `_pause`: handles user action or computes derived UI state.
  void _pause() {
    if (!_isPaused) {
      _isPaused = true;
      _animController.stop();
    }
  }

  // Helper method `_resume`: handles user action or computes derived UI state.
  void _resume() {
    if (_isPaused) {
      _isPaused = false;
      _animController.forward();
    }
  }

  // Helper method `_formatAmount`: handles user action or computes derived UI state.
  String _formatAmount(double amount, AppProvider app) {
    if (_obscureAmounts) return '***';
    return formatAmount(amount, app.settings.currency);
  }

  ExpensyWrappedData _getWrappedCached(AppProvider app) {
    if (_cachedData == null ||
        _cachedMonth != _selectedMonth ||
        !identical(_cachedTxs, app.transactions) ||
        !identical(_cachedRates, app.exchangeRates) ||
        _cachedCurrency != app.settings.currency ||
        !identical(_cachedCategories, app.categories) ||
        !identical(_cachedSplits, app.splits) ||
        !identical(_cachedAccounts, app.accounts)) {
      _cachedMonth = _selectedMonth;
      _cachedTxs = app.transactions;
      _cachedRates = app.exchangeRates;
      _cachedCurrency = app.settings.currency;
      _cachedCategories = app.categories;
      _cachedSplits = app.splits;
      _cachedAccounts = app.accounts;
      _cachedData = app.getWrappedData(_selectedMonth);
    }
    return _cachedData!;
  }

  @override
  // Builds the widget subtree using theme-adaptive colors and localization.
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final wrappedData = _getWrappedCached(app);
    final localeName = Localizations.localeOf(context).toString();
    final monthName = DateFormat.yMMMM(localeName).format(_selectedMonth);
    final shortMonthName = DateFormat.yMMM(localeName).format(_selectedMonth);
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final now = DateTime.now();
    final canGoNext = _selectedMonth.year < now.year ||
        (_selectedMonth.year == now.year && _selectedMonth.month < now.month);

    // Render Scaffold layout container.
    return Scaffold(
      backgroundColor: cs.surface,
      body: SafeArea(
        child: Stack(
          children: [
            // ── Slides PageView ──────────────────────────────────────────
            PageView(
              controller: _pageController,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                _BigPictureSlide(
                  data: wrappedData,
                  monthName: monthName,
                  formatAmount: (amt) => _formatAmount(amt, app),
                ),
                _TopCategorySlide(
                  data: wrappedData,
                  monthName: monthName,
                  formatAmount: (amt) => _formatAmount(amt, app),
                ),
                _BiggestSplurgeSlide(
                  data: wrappedData,
                  monthName: monthName,
                  formatAmount: (amt) => _formatAmount(amt, app),
                ),
                _HeroHabitSlide(
                  data: wrappedData,
                  monthName: monthName,
                ),
                _ReceiptSummarySlide(
                  data: wrappedData,
                  monthName: monthName,
                  obscureAmounts: _obscureAmounts,
                  receiptKey: _receiptBoundaryKey,
                  savingReceipt: _savingReceipt,
                  onSaveReceipt: _saveReceiptPng,
                  onToggleObscure: () async {
                    AppHaptics.tap(context);
                    if (_obscureAmounts) {
                      final ok = await confirmRevealBalances(context, app);
                      if (!ok || !mounted) return;
                    }
                    setState(() => _obscureAmounts = !_obscureAmounts);
                  },
                  onReplay: _restart,
                  formatAmount: (amt) => _formatAmount(amt, app),
                ),
              ],
            ),

            // ── Story Tap Overlay (Slides 0-3) ───────────────────────────
            if (_currentPage < _slideCount - 1)
              Positioned.fill(
                child: Row(
                  children: [
                    Expanded(
                      flex: 35,
                      child: GestureDetector(
                        behavior: HitTestBehavior.translucent,
                        onTap: _prevPage,
                        onLongPressStart: (_) => _pause(),
                        onLongPressEnd: (_) => _resume(),
                      ),
                    ),
                    Expanded(
                      flex: 65,
                      child: GestureDetector(
                        behavior: HitTestBehavior.translucent,
                        onTap: _nextPage,
                        onLongPressStart: (_) => _pause(),
                        onLongPressEnd: (_) => _resume(),
                      ),
                    ),
                  ],
                ),
              ),

              // ── Header: Progress Indicators & Close Button ───────────────
              Positioned(
                top: 10,
                left: 16,
                right: 16,
                child: Column(
                  children: [
                    Row(
                      children: List.generate(_slideCount, (index) {
                        return Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 2.5),
                            child: _ProgressSegment(
                              index: index,
                              currentIndex: _currentPage,
                              animController: _animController,
                            ),
                          ),
                        );
                      }),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            color: cs.primaryContainer.withValues(alpha: 0.8),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.auto_awesome_rounded,
                                  size: 15, color: cs.primary),
                              const SizedBox(width: 5),
                              Text(
                                l10n.wrapped_title,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                  color: cs.primary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Spacer(),
                        // Month switcher pill (RTL-safe chevrons)
                        Container(
                          decoration: BoxDecoration(
                            color: cs.surfaceContainerHighest.withValues(alpha: 0.8),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                visualDensity: VisualDensity.compact,
                                constraints: const BoxConstraints(
                                    minWidth: 32, minHeight: 32),
                                padding: EdgeInsets.zero,
                                tooltip: MaterialLocalizations.of(context)
                                    .previousPageTooltip,
                                icon: Icon(
                                  isRtl
                                      ? Icons.chevron_right_rounded
                                      : Icons.chevron_left_rounded,
                                  size: 18,
                                ),
                                onPressed: () => _changeMonth(-1),
                              ),
                              Text(
                                shortMonthName,
                                style: const TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              IconButton(
                                visualDensity: VisualDensity.compact,
                                constraints: const BoxConstraints(
                                    minWidth: 32, minHeight: 32),
                                padding: EdgeInsets.zero,
                                tooltip: MaterialLocalizations.of(context)
                                    .nextPageTooltip,
                                icon: Icon(
                                  isRtl
                                      ? Icons.chevron_left_rounded
                                      : Icons.chevron_right_rounded,
                                  size: 18,
                                ),
                                onPressed: canGoNext ? () => _changeMonth(1) : null,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 6),
                        IconButton(
                          tooltip: MaterialLocalizations.of(context)
                              .closeButtonTooltip,
                          onPressed: () => Navigator.of(context).pop(),
                          icon: const Icon(Icons.close_rounded),
                          style: IconButton.styleFrom(
                            backgroundColor:
                                cs.surfaceContainerHighest.withValues(alpha: 0.8),
                            foregroundColor: cs.onSurface,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
  }
}

// ── class _ProgressSegment ──────────────────────────────────────────────────────────
// Encapsulates UI state and rendering logic for _ProgressSegment.
class _ProgressSegment extends StatelessWidget {
  final int index;
  final int currentIndex;
  final AnimationController animController;

  const _ProgressSegment({
    required this.index,
    required this.currentIndex,
    required this.animController,
  });

  @override
  // Builds the widget subtree using theme-adaptive colors and localization.
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return ClipRRect(
      borderRadius: BorderRadius.circular(2),
      child: Container(
        height: 3.5,
        color: cs.onSurface.withValues(alpha: 0.15),
        child: AnimatedBuilder(
          animation: animController,
          builder: (context, child) {
            double value = 0.0;
            if (index < currentIndex) {
              value = 1.0;
            } else if (index == currentIndex) {
              value = currentIndex == _WrappedScreenState._slideCount - 1
                  ? 1.0
                  : animController.value;
            }
            return FractionallySizedBox(
              alignment: AlignmentDirectional.centerStart,
              widthFactor: value,
              child: Container(color: cs.primary),
            );
          },
        ),
      ),
    );
  }
}

// ── Slide 1: The Big Picture ────────────────────────────────────────────────
class _BigPictureSlide extends StatelessWidget {
  final ExpensyWrappedData data;
  final String monthName;
  final String Function(double) formatAmount;

  const _BigPictureSlide({
    required this.data,
    required this.monthName,
    required this.formatAmount,
  });

  @override
  // Builds the widget subtree using theme-adaptive colors and localization.
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;

    // Render SingleChildScrollView layout container.
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 76, 24, 32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: cs.primaryContainer,
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.account_balance_wallet_rounded,
                size: 40, color: cs.primary),
          ),
          const SizedBox(height: 24),
          Text(
            l10n.wrapped_theBigPicture,
            style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w900),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            l10n.wrapped_howMoneyMoved(monthName),
            style: TextStyle(
              fontSize: 14,
              color: cs.onSurface.withValues(alpha: 0.7),
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 36),
          _MetricCard(
            title: l10n.wrapped_totalInflow,
            amount: formatAmount(data.totalInflow),
            color: kSuccessColor,
            icon: Icons.arrow_downward_rounded,
          ),
          const SizedBox(height: 12),
          _MetricCard(
            title: l10n.wrapped_totalOutflow,
            amount: formatAmount(data.totalOutflow),
            color: kDangerColor,
            icon: Icons.arrow_upward_rounded,
          ),
          const SizedBox(height: 12),
          _MetricCard(
            title: l10n.wrapped_netSavings,
            amount: formatAmount(data.netSaved),
            color: data.netSaved >= 0 ? cs.primary : kWarningColor,
            icon: data.netSaved >= 0 ? Icons.savings_rounded : Icons.money_off_rounded,
          ),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: cs.primaryContainer.withValues(alpha: 0.6),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: cs.primary.withValues(alpha: 0.3)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.stars_rounded, color: cs.primary, size: 20),
                const SizedBox(width: 8),
                Text(
                  l10n.wrapped_savingsRate(data.savingsRate.toStringAsFixed(1)),
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    color: cs.primary,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── class _MetricCard ──────────────────────────────────────────────────────────
// Encapsulates UI state and rendering logic for _MetricCard.
class _MetricCard extends StatelessWidget {
  final String title;
  final String amount;
  final Color color;
  final IconData icon;

  const _MetricCard({
    required this.title,
    required this.amount,
    required this.color,
    required this.icon,
  });

  @override
  // Builds the widget subtree using theme-adaptive colors and localization.
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    // Render Container layout container.
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      decoration: BoxDecoration(
        color: cs.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.15),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: cs.onSurface.withValues(alpha: 0.8),
              ),
            ),
          ),
          Text(
            amount,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Slide 2: Top Spending Category ──────────────────────────────────────────
class _TopCategorySlide extends StatelessWidget {
  final ExpensyWrappedData data;
  final String monthName;
  final String Function(double) formatAmount;

  const _TopCategorySlide({
    required this.data,
    required this.monthName,
    required this.formatAmount,
  });

  @override
  // Builds the widget subtree using theme-adaptive colors and localization.
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;

    final hasTopCat =
        data.topCategoryId != null && data.topCategoryAmount > 0;
    final cat = hasTopCat ? app.categoryById(data.topCategoryId!) : null;
    final catName = hasTopCat
        ? (cat != null
            ? app.localizedCategoryName(cat, l10n)
            : l10n.insights_other)
        : '—';
    final catColor = cat != null ? Color(cat.colorValue) : cs.primary;

    // Render SingleChildScrollView layout container.
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 76, 24, 32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 88,
            height: 88,
            decoration: BoxDecoration(
              color: catColor.withValues(alpha: 0.2),
              shape: BoxShape.circle,
              border: Border.all(color: catColor, width: 2),
            ),
            child: Icon(
              Icons.pie_chart_outline_rounded,
              size: 44,
              color: catColor,
            ),
          ),
          const SizedBox(height: 24),
          Text(
            l10n.wrapped_topCategoryTitle,
            style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w900),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            l10n.wrapped_topCategorySub(catName),
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: cs.onSurface.withValues(alpha: 0.7),
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 36),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: cs.surfaceContainerHigh,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: catColor.withValues(alpha: 0.3)),
            ),
            child: Column(
              children: [
                Text(
                  formatAmount(data.topCategoryAmount),
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.w900,
                    color: catColor,
                  ),
                ),
                const SizedBox(height: 16),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: (data.topCategoryPercent / 100).clamp(0.0, 1.0),
                    minHeight: 10,
                    backgroundColor: cs.surfaceContainerHighest,
                    valueColor: AlwaysStoppedAnimation<Color>(catColor),
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: catColor.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    l10n.wrapped_topCategoryShare(
                        data.topCategoryPercent.toStringAsFixed(1)),
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      color: catColor,
                      fontSize: 13,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Slide 3: Biggest Splurge ────────────────────────────────────────────────
class _BiggestSplurgeSlide extends StatelessWidget {
  final ExpensyWrappedData data;
  final String monthName;
  final String Function(double) formatAmount;

  const _BiggestSplurgeSlide({
    required this.data,
    required this.monthName,
    required this.formatAmount,
  });

  @override
  // Builds the widget subtree using theme-adaptive colors and localization.
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;

    final splurge = data.biggestSplurge;
    final cat = (splurge != null && splurge.categoryId.isNotEmpty)
        ? app.categoryById(splurge.categoryId)
        : null;

    // Render SingleChildScrollView layout container.
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 76, 24, 32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: kWarningColor.withValues(alpha: 0.2),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.local_fire_department_rounded,
                size: 44, color: kWarningColor),
          ),
          const SizedBox(height: 24),
          Text(
            l10n.wrapped_biggestSplurgeTitle,
            style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w900),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            l10n.wrapped_biggestSplurgeSub,
            style: TextStyle(
              fontSize: 14,
              color: cs.onSurface.withValues(alpha: 0.7),
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 36),
          if (splurge != null)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: cs.surfaceContainerHigh,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                    color: kWarningColor.withValues(alpha: 0.4)),
              ),
              child: Column(
                children: [
                  Text(
                    splurge.description.isNotEmpty
                        ? splurge.description
                        : (cat != null
                            ? app.localizedCategoryName(cat, l10n)
                            : l10n.insights_other),
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    formatAmount(data.biggestSplurgeAmount),
                    style: const TextStyle(
                      fontSize: 34,
                      fontWeight: FontWeight.w900,
                      color: kWarningColor,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    '${DateFormat('EEEE, MMM d').format(splurge.date)} • ${cat != null ? app.localizedCategoryName(cat, l10n) : l10n.insights_other}',
                    style: TextStyle(
                      fontSize: 13,
                      color: cs.onSurface.withValues(alpha: 0.6),
                    ),
                  ),
                ],
              ),
            )
          else
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: cs.surfaceContainerHigh,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                children: [
                  const Icon(Icons.sentiment_very_satisfied_rounded,
                      color: kSuccessColor, size: 36),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      l10n.wrapped_noSplurge,
                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

// ── Slide 4: Hero Habit (Zero-Spend Days) ────────────────────────────────────
class _HeroHabitSlide extends StatelessWidget {
  final ExpensyWrappedData data;
  final String monthName;

  const _HeroHabitSlide({
    required this.data,
    required this.monthName,
  });

  @override
  // Builds the widget subtree using theme-adaptive colors and localization.
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;

    // Render SingleChildScrollView layout container.
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 76, 24, 32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 88,
            height: 88,
            decoration: BoxDecoration(
              color: kSuccessColor.withValues(alpha: 0.2),
              shape: BoxShape.circle,
              border: Border.all(color: kSuccessColor, width: 2),
            ),
            child: const Icon(Icons.military_tech_rounded,
                size: 48, color: kSuccessColor),
          ),
          const SizedBox(height: 24),
          Text(
            l10n.wrapped_heroHabitTitle,
            style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w900),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            l10n.wrapped_zeroSpendAchieved(data.zeroSpendDays),
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: kSuccessColor,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 36),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: cs.surfaceContainerHigh,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                  color: kSuccessColor.withValues(alpha: 0.3)),
            ),
            child: Column(
              children: [
                Text(
                  '${data.zeroSpendDays}',
                  style: const TextStyle(
                    fontSize: 48,
                    fontWeight: FontWeight.w900,
                    color: kSuccessColor,
                  ),
                ),
                Text(
                  l10n.wrapped_zeroSpendOfDays(data.totalDaysInMonth),
                  style: TextStyle(
                    fontSize: 13,
                    color: cs.onSurface.withValues(alpha: 0.6),
                  ),
                ),
                const SizedBox(height: 16),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: (data.zeroSpendDays / data.totalDaysInMonth)
                        .clamp(0.0, 1.0),
                    minHeight: 10,
                    backgroundColor: cs.surfaceContainerHighest,
                    valueColor:
                        const AlwaysStoppedAnimation<Color>(kSuccessColor),
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  l10n.wrapped_heroHabitDesc(data.zeroSpendDays),
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: cs.onSurface.withValues(alpha: 0.8),
                    height: 1.4,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Slide 5: Receipt Summary Card ───────────────────────────────────────────
class _ReceiptSummarySlide extends StatelessWidget {
  final ExpensyWrappedData data;
  final String monthName;
  final bool obscureAmounts;
  final GlobalKey receiptKey;
  final bool savingReceipt;
  final VoidCallback onSaveReceipt;
  final VoidCallback onToggleObscure;
  final VoidCallback onReplay;
  final String Function(double) formatAmount;

  const _ReceiptSummarySlide({
    required this.data,
    required this.monthName,
    required this.obscureAmounts,
    required this.receiptKey,
    required this.savingReceipt,
    required this.onSaveReceipt,
    required this.onToggleObscure,
    required this.onReplay,
    required this.formatAmount,
  });

  @override
  // Builds the widget subtree using theme-adaptive colors and localization.
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;

    final hasTopCat =
        data.topCategoryId != null && data.topCategoryAmount > 0;
    final cat = hasTopCat ? app.categoryById(data.topCategoryId!) : null;
    final topCatDisplay = hasTopCat
        ? '${cat != null ? app.localizedCategoryName(cat, l10n) : l10n.insights_other} (${formatAmount(data.topCategoryAmount)})'
        : '—';

    // Render SingleChildScrollView layout container.
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 76, 24, 32),
      child: Column(
        children: [
          // ── Receipt Card (capturable to PNG) ────────────────────────────
          RepaintBoundary(
            key: receiptKey,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: cs.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: cs.outlineVariant),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.08),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'EXPENSY',
                        style: TextStyle(
                          fontSize: 14,
                          letterSpacing: 2,
                          fontWeight: FontWeight.w900,
                          color: cs.primary,
                        ),
                      ),
                      Text(
                        monthName.toUpperCase(),
                        style: TextStyle(
                          fontSize: 12,
                          letterSpacing: 1,
                          fontWeight: FontWeight.w700,
                          color: cs.onSurface.withValues(alpha: 0.6),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    l10n.wrapped_receiptTitle,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Divider(color: cs.outlineVariant, thickness: 1),
                  const SizedBox(height: 12),
                  _ReceiptRow(
                    label: l10n.wrapped_totalInflow,
                    value: formatAmount(data.totalInflow),
                    valueColor: kSuccessColor,
                  ),
                  const SizedBox(height: 10),
                  _ReceiptRow(
                    label: l10n.wrapped_totalOutflow,
                    value: formatAmount(data.totalOutflow),
                    valueColor: kDangerColor,
                  ),
                  const SizedBox(height: 10),
                  _ReceiptRow(
                    label: l10n.wrapped_netSavings,
                    value: formatAmount(data.netSaved),
                    valueColor: cs.primary,
                  ),
                  const SizedBox(height: 10),
                  _ReceiptRow(
                    label: l10n.wrapped_savingsRateLabel,
                    value: '${data.savingsRate.toStringAsFixed(1)}%',
                  ),
                  const SizedBox(height: 10),
                  _ReceiptRow(
                    label: l10n.wrapped_topCategoryLabel,
                    value: topCatDisplay,
                  ),
                  const SizedBox(height: 10),
                  _ReceiptRow(
                    label: l10n.wrapped_zeroSpendDaysLabel,
                    value: '${data.zeroSpendDays} / ${data.totalDaysInMonth}',
                  ),
                  const SizedBox(height: 14),
                  Divider(color: cs.outlineVariant, thickness: 1),
                  const SizedBox(height: 8),
                  Center(
                    child: Text(
                      l10n.wrapped_footerTag,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: cs.onSurface.withValues(alpha: 0.5),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),

          // ── Controls ─────────────────────────────────────────────────────
          ActionChip(
            avatar: Icon(
              obscureAmounts
                  ? Icons.visibility_rounded
                  : Icons.visibility_off_rounded,
              size: 18,
            ),
            label: Text(
              obscureAmounts
                  ? l10n.wrapped_showToggle
                  : l10n.wrapped_obscureToggle,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            onPressed: onToggleObscure,
          ),
          const SizedBox(height: 12),
          FilledButton.tonalIcon(
            onPressed: savingReceipt ? null : onSaveReceipt,
            icon: savingReceipt
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.share_rounded),
            label: Text(l10n.wrapped_saveReceiptPng),
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(48),
            ),
          ),
          const SizedBox(height: 10),
          FilledButton.icon(
            onPressed: onReplay,
            icon: const Icon(Icons.replay_rounded),
            label: Text(l10n.wrapped_replay),
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(48),
            ),
          ),
        ],
      ),
    );
  }
}

// ── class _ReceiptRow ──────────────────────────────────────────────────────────
// Encapsulates UI state and rendering logic for _ReceiptRow.
class _ReceiptRow extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;

  const _ReceiptRow({
    required this.label,
    required this.value,
    this.valueColor,
  });

  @override
  // Builds the widget subtree using theme-adaptive colors and localization.
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 13,
            color: cs.onSurface.withValues(alpha: 0.7),
            fontWeight: FontWeight.w500,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w800,
            color: valueColor ?? cs.onSurface,
          ),
        ),
      ],
    );
  }
}
