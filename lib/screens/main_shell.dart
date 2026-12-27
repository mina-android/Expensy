// note: Root scaffold shell managing bottom navigation tabs, global quick-add FAB, and Android predictive back handling.
// All state mutations and queries route through AppProvider to preserve UI-DB decoupling.
// lib/screens/main_shell.dart
import 'package:material_ui/material_ui.dart';
import '../theme/app_theme.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../l10n/app_localizations.dart';
import 'home_screen.dart';
import 'transactions_screen.dart';
import 'recurring_screen.dart';
import 'accounts_screen.dart';
import 'budget_screen.dart';
import 'more_screen.dart';
import '../utils/haptics.dart';
import '../widgets/rounded_square_border.dart';
import '../utils/nav_metrics.dart';
import '../widgets/installment_completed_dialog.dart';
import '../widgets/credit_card_settlement_sheet.dart';
import '../services/notification_bootstrap.dart';
import 'app_lock_screen.dart';
import 'recurring_detail_screen.dart';
import 'loan_detail_screen.dart';
import 'certificate_detail_screen.dart';
import 'lended_person_screen.dart';
import 'invoice_detail_screen.dart';

// ── class MainShell ──────────────────────────────────────────────────────────
// Encapsulates UI state and rendering logic for MainShell.
class MainShell extends StatefulWidget {
  const MainShell({super.key});
  @override
  State<MainShell> createState() => _MainShellState();
}

// ── class _MainShellState ──────────────────────────────────────────────────────────
// Encapsulates UI state and rendering logic for _MainShellState.
class _MainShellState extends State<MainShell> with WidgetsBindingObserver {
  int _index = 0;

  static const _screens = [
    HomeScreen(),
    TransactionsScreen(),
    RecurringScreen(),
    AccountsScreen(),
    BudgetScreen(),
    MoreScreen(),
  ];

  @override
  void initState() {
    super.initState();
    final app = context.read<AppProvider>();
    _index = app.settings.defaultStartTab.clamp(0, 4);
    app.tabIndexNotifier.value = _index;
    WidgetsBinding.instance.addObserver(this);
    NotificationBootstrap.onNotificationTap = _handleNotificationPayload;
    final pending = NotificationBootstrap.pendingLaunchPayload;
    if (pending != null && pending.isNotEmpty) {
      NotificationBootstrap.pendingLaunchPayload = null;
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => _handleNotificationPayload(pending),
      );
    }
  }

  void _handleNotificationPayload(String payload) {
    AppLockGate.runWhenUnlocked(() {
      if (!mounted) return;
      final app = context.read<AppProvider>();
      final sep = payload.indexOf(':');
      if (sep == -1) return;
      final kind = payload.substring(0, sep);
      final id = payload.substring(sep + 1);
      String fmt(double v) => formatAmount(v, app.settings.currency);

      switch (kind) {
        case 'recurring':
          final r = app.recurring.where((x) => x.id == id).firstOrNull;
          if (r != null) {
            Navigator.push(
              context,
              ExpensyRoute(
                builder: (_) => RecurringDetailScreen(recurring: r, fmt: fmt),
              ),
            );
          }
          break;
        case 'credit':
          final acc = app.accountById(id);
          if (acc != null) {
            app.accountsTabNotifier.value = 1;
            app.tabIndexNotifier.value = 3;
            setState(() => _index = 3);
            showModalBottomSheet(
              context: context,
              isScrollControlled: true,
              builder: (_) => CreditCardSettlementSheet(cardAccount: acc),
            );
          }
          break;
        case 'loan':
          final l = app.loans.where((x) => x.id == id).firstOrNull;
          if (l != null) {
            Navigator.push(
              context,
              ExpensyRoute(builder: (_) => LoanDetailScreen(loan: l)),
            );
          }
          break;
        case 'cert':
          final c = app.certificates.where((x) => x.id == id).firstOrNull;
          if (c != null) {
            Navigator.push(
              context,
              ExpensyRoute(
                builder: (_) => CertificateDetailScreen(certificate: c),
              ),
            );
          }
          break;
        case 'lended':
          final entry = app.lended.where((x) => x.id == id).firstOrNull;
          final person =
              entry != null ? app.personById(entry.personId) : null;
          if (person != null) {
            Navigator.push(
              context,
              ExpensyRoute(builder: (_) => LendedPersonScreen(person: person)),
            );
          }
          break;
        case 'invoice':
          final inv = app.invoices.where((x) => x.id == id).firstOrNull;
          if (inv != null) {
            Navigator.push(
              context,
              ExpensyRoute(builder: (_) => InvoiceDetailScreen(invoice: inv)),
            );
          }
          break;
      }
    });
  }

  bool _showingCelebration = false;
  DateTime? _lastResumedCatchUp;

  @override
  // Helper method `didChangeAppLifecycleState`: handles user action or computes derived UI state.
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final app = context.read<AppProvider>();
    if (state == AppLifecycleState.resumed) {
      app.startAutoPayTimer();
      app.checkAndProcessAutoPay();
      app.checkAndProcessCertificates();
      final now = DateTime.now();
      if (_lastResumedCatchUp == null ||
          now.difference(_lastResumedCatchUp!) >= const Duration(seconds: 30)) {
        _lastResumedCatchUp = now;
        app.recordNetWorthSnapshot();
        app.runAutoBackupCatchUp();
      }
    } else if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.detached) {
      app.pauseAutoPayTimer();
    }
  }

  @override
  // Helper method `didChangeDependencies`: handles user action or computes derived UI state.
  void didChangeDependencies() {
    super.didChangeDependencies();
    final app = context.read<AppProvider>();
    app.tabIndexNotifier.removeListener(_onTabChange);
    app.tabIndexNotifier.addListener(_onTabChange);
    app.pendingInstallmentCelebrations.removeListener(_onCelebrationsChanged);
    app.pendingInstallmentCelebrations.addListener(_onCelebrationsChanged);
    if (_index != app.tabIndexNotifier.value) {
      _index = app.tabIndexNotifier.value;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) => _onCelebrationsChanged());
  }

  @override
  // Disposes controllers and listeners to prevent memory leaks.
  void dispose() {
    NotificationBootstrap.onNotificationTap = null;
    WidgetsBinding.instance.removeObserver(this);
    try {
      final app = context.read<AppProvider>();
      app.tabIndexNotifier.removeListener(_onTabChange);
      app.pendingInstallmentCelebrations.removeListener(_onCelebrationsChanged);
    } catch (_) {}
    super.dispose();
  }

  Future<void> _onCelebrationsChanged() async {
    if (!mounted || _showingCelebration) return;
    final app = context.read<AppProvider>();
    if (app.pendingInstallmentCelebrations.value.isEmpty) return;
    _showingCelebration = true;
    try {
      while (mounted && app.pendingInstallmentCelebrations.value.isNotEmpty) {
        final next = app.pendingInstallmentCelebrations.value.first;
        app.consumeInstallmentCelebration(next.recurringId);
        await InstallmentCompletedDialog.show(context, next);
      }
    } finally {
      _showingCelebration = false;
    }
  }

  // Helper method `_onTabChange`: handles user action or computes derived UI state.
  void _onTabChange() {
    final app = context.read<AppProvider>();
    if (_index != app.tabIndexNotifier.value && mounted) {
      setState(() {
        _index = app.tabIndexNotifier.value;
      });
    }
  }

  @override
  // Builds the widget subtree using theme-adaptive colors and localization.
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final brightness = Theme.of(context).brightness;
    final isDark = brightness == Brightness.dark;
    final cs = Theme.of(context).colorScheme;
    final amoled = isAmoledSurface(cs);

    final overlayStyle = SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
      statusBarBrightness: isDark ? Brightness.dark : Brightness.light,
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
    );

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: overlayStyle,
      child: PopScope(
        canPop: _index == 0,
        onPopInvokedWithResult: (didPop, result) {
          if (didPop) return;
          final app = context.read<AppProvider>();
          if (app.isTransactionSelectionMode) return;
          setState(() {
            _index = 0;
            app.tabIndexNotifier.value = 0;
          });
        },
        child: Scaffold(
          extendBody: true,
          body: FadeIndexedStack(index: _index, children: _screens),
          bottomNavigationBar: NavBarFrame(
            child: Container(
              decoration: BoxDecoration(
                color: amoled ? Colors.black : null,
                borderRadius: BorderRadius.circular(22),
                border: Border.fromBorderSide(
                  amoled
                      ? popupBorderSide(cs)
                      : BorderSide(
                          color: hairlineBorderColor(cs),
                          width: 1.2,
                        ),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: isDark ? 0.35 : 0.08),
                    blurRadius: 20,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Material(
                elevation: 0,
                borderRadius: BorderRadius.circular(22),
                clipBehavior: Clip.antiAlias,
                color: Colors.transparent,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(22),
                  child: Theme(
                    data: Theme.of(context).copyWith(
                      splashFactory: NoSplash.splashFactory,
                      highlightColor: Colors.transparent,
                      splashColor: Colors.transparent,
                    ),
                    child: NavigationBarTheme(
                      data: NavigationBarThemeData(
                        height: 64,
                        backgroundColor: amoled ? Colors.transparent : null,
                        surfaceTintColor: Colors.transparent,
                        indicatorColor: tabAccentColor(_index, brightness)
                            .withValues(alpha: isDark ? 0.22 : 0.16),
                        indicatorShape: const RoundedSquareBorder(
                          borderRadius: 14,
                          size: 40,
                        ),
                        overlayColor: WidgetStateProperty.all(Colors.transparent),
                        iconTheme: WidgetStateProperty.resolveWith((states) {
                          return const IconThemeData(size: 24);
                        }),
                      ),
                      child: NavigationBar(
                        backgroundColor: amoled ? Colors.transparent : null,
                        surfaceTintColor: Colors.transparent,
                        elevation: 0,
                        labelBehavior: NavigationDestinationLabelBehavior.alwaysHide,
                        selectedIndex: _index,
                        animationDuration: const Duration(milliseconds: 120),
                        onDestinationSelected: (i) {
                          AppHaptics.tap(context, HapticStrength.selection);
                          final app = context.read<AppProvider>();
                          setState(() {
                            _index = i;
                            app.tabIndexNotifier.value = i;
                          });
                        },
                        destinations: [
                          NavigationDestination(
                            icon: Icon(
                              Icons.home_outlined,
                              color: tabAccentColor(0, brightness)
                                  .withValues(alpha: 0.6),
                            ),
                            selectedIcon: Icon(
                              Icons.home,
                              color: tabAccentColor(0, brightness),
                            ),
                            label: l10n.main_home,
                          ),
                          NavigationDestination(
                            icon: Icon(
                              Icons.receipt_long_outlined,
                              color: tabAccentColor(1, brightness)
                                  .withValues(alpha: 0.6),
                            ),
                            selectedIcon: Icon(
                              Icons.receipt_long,
                              color: tabAccentColor(1, brightness),
                            ),
                            label: l10n.main_transactions,
                          ),
                          NavigationDestination(
                            icon: Icon(
                              Icons.repeat_rounded,
                              color: tabAccentColor(2, brightness)
                                  .withValues(alpha: 0.6),
                            ),
                            selectedIcon: Icon(
                              Icons.repeat_rounded,
                              color: tabAccentColor(2, brightness),
                            ),
                            label: l10n.main_recurring,
                          ),
                          NavigationDestination(
                            icon: Icon(
                              Icons.account_balance_wallet_outlined,
                              color: tabAccentColor(3, brightness)
                                  .withValues(alpha: 0.6),
                            ),
                            selectedIcon: Icon(
                              Icons.account_balance_wallet,
                              color: tabAccentColor(3, brightness),
                            ),
                            label: l10n.main_accounts,
                          ),
                          NavigationDestination(
                            icon: Icon(
                              Icons.pie_chart_outline_rounded,
                              color: tabAccentColor(4, brightness)
                                  .withValues(alpha: 0.6),
                            ),
                            selectedIcon: Icon(
                              Icons.pie_chart_rounded,
                              color: tabAccentColor(4, brightness),
                            ),
                            label: l10n.main_budgets,
                          ),
                          NavigationDestination(
                            icon: Icon(
                              Icons.more_horiz_outlined,
                              color: tabAccentColor(5, brightness)
                                  .withValues(alpha: 0.6),
                            ),
                            selectedIcon: Icon(
                              Icons.more_horiz,
                              color: tabAccentColor(5, brightness),
                            ),
                            label: l10n.main_more,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ── class FadeIndexedStack ──────────────────────────────────────────────────────────
// Encapsulates UI state and rendering logic for FadeIndexedStack.
class FadeIndexedStack extends StatefulWidget {
  final int index;
  final List<Widget> children;
  final Duration duration;

  const FadeIndexedStack({
    super.key,
    required this.index,
    required this.children,
    this.duration = const Duration(milliseconds: 250),
  });

  @override
  State<FadeIndexedStack> createState() => _FadeIndexedStackState();
}

// ── class _FadeIndexedStackState ──────────────────────────────────────────────────────────
// Encapsulates UI state and rendering logic for _FadeIndexedStackState.
class _FadeIndexedStackState extends State<FadeIndexedStack>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  // Initializes controllers and local state from widget parameters.
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration);
    _controller.forward();
  }

  @override
  // Helper method `didUpdateWidget`: handles user action or computes derived UI state.
  void didUpdateWidget(FadeIndexedStack oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.index != oldWidget.index) {
      _controller.forward(from: 0.0);
    }
  }

  @override
  // Disposes controllers and listeners to prevent memory leaks.
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  // Builds the widget subtree using theme-adaptive colors and localization.
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _controller,
      child: IndexedStack(
        index: widget.index,
        children: widget.children,
      ),
    );
  }
}
