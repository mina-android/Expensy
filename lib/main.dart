// lib/main.dart
import 'dart:async';
import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:dynamic_color/dynamic_color.dart';
import 'providers/app_provider.dart';
import 'l10n/app_localizations.dart';
import 'theme/app_theme.dart';
import 'screens/app_lock_screen.dart';
import 'screens/main_shell.dart';
import 'screens/onboarding_screen.dart';
import 'screens/add_transaction_screen.dart';
import 'widgets/preset_sheet.dart';
import 'services/notification_bootstrap.dart';
import 'services/quick_add_service.dart';
import 'services/workmanager_service.dart';
import 'services/auto_backup_service.dart';
import 'utils/service_localizations.dart';

/// Root navigator key so the "Quick Add Transaction" home screen widget can
/// push [AddTransactionScreen] on top of whatever's currently showing,
/// without MaterialApp itself needing to know about the widget at all.
/// See HOMESCREEN_WIDGET.md §4.2 — this is the "push on top of MainShell"
/// approach, preferred over swapping `home:` directly because it keeps
/// MainShell as the true root for every cold-start path (consistent with
/// CLAUDE.md §8) and back navigation "just works" via the normal
/// ExpensyRoute pop transition.
final GlobalKey<NavigatorState> rootNavigatorKey = GlobalKey<NavigatorState>();

/// Awaiting [provider.load()] before [runApp] keeps the native LaunchTheme
/// window background (launch_background.xml) visible for the entire startup
/// duration.  Flutter only replaces it with the first Flutter frame, which is
/// already the real app — no intermediate loading screen, no double icon flash.
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;
  try {
    await NotificationBootstrap.init();
    await WorkmanagerService.initialize();
    await AutoBackupService.scheduleNext();
  } catch (e, stack) {
    debugPrint('Startup service initialization warning: $e\n$stack');
  }

  final provider = AppProvider();
  try {
    await provider.load(); // DB reads finish before Flutter draws anything
  } catch (e, stack) {
    debugPrint('Startup provider load warning: $e\n$stack');
  }

  runApp(
    ChangeNotifierProvider.value(
      value: provider,
      child: const ExpensyApp(),
    ),
  );
}

class ExpensyApp extends StatefulWidget {
  const ExpensyApp({super.key});

  @override
  State<ExpensyApp> createState() => _ExpensyAppState();
}

class _ExpensyAppState extends State<ExpensyApp> {
  StreamSubscription<String?>? _quickAddSub;

  @override
  void initState() {
    super.initState();

    // Cold start: were we launched directly from a widget, shortcut, or quick tile?
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final initialRoute = await QuickAddService.instance.getInitialRoute();
      if (!mounted) return;
      if (initialRoute != null) {
        _handleRoute(initialRoute);
      }
    });

    // Warm start: app already alive in the background, shortcut/widget tapped again.
    _quickAddSub = QuickAddService.instance.routeStream.listen((route) {
      if (!mounted) return;
      if (route != null) {
        _handleRoute(route);
      }
    });
  }

  void _handleRoute(String route) {
    AppLockGate.runWhenUnlocked(() {
      if (!mounted) return;
      final app = context.read<AppProvider>();
      if (!app.settings.onboarded) return;

      final nav = rootNavigatorKey.currentState;
      if (nav == null) return;

      switch (route) {
        case QuickAddService.routeQuickAdd:
        case QuickAddService.routeExpense:
          nav.push(
            ExpensySlideUpRoute(
              builder: (_) => const AddTransactionScreen(initialType: 'expense'),
            ),
          );
          break;
        case QuickAddService.routeIncome:
          nav.push(
            ExpensySlideUpRoute(
              builder: (_) => const AddTransactionScreen(initialType: 'income'),
            ),
          );
          break;
        case QuickAddService.routeTransfer:
          nav.push(
            ExpensySlideUpRoute(
              builder: (_) =>
                  const AddTransactionScreen(initialType: 'transfer'),
            ),
          );
          break;
        case QuickAddService.routePresets:
          final navContext = rootNavigatorKey.currentContext;
          if (navContext != null) {
            PresetSheet.show(navContext);
          }
          break;
      }
    });
  }

  @override
  void dispose() {
    _quickAddSub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Watch only the specific settings properties needed by MaterialApp.
    // This prevents the entire app from rebuilding when transactions, accounts, etc. change.
    final settingsRecord = context.select<AppProvider,
        (bool, String, String, String, String, bool, bool)>((app) {
      final s = app.settings;
      return (
        s.dynamicColorEnabled,
        s.languageCode,
        s.themeMode,
        s.themeSeed,
        s.appFont,
        s.amoledSurfaces,
        s.onboarded
      );
    });

    final usesDynamic = settingsRecord.$1;
    final languageCode = settingsRecord.$2;
    ServiceLocalizations.setLanguageCode(languageCode);
    final themeMode = settingsRecord.$3;
    final themeSeed = settingsRecord.$4;
    final appFont = settingsRecord.$5;
    final amoledSurfaces = settingsRecord.$6;
    final onboarded = settingsRecord.$7;

    return DynamicColorBuilder(
      builder: (ColorScheme? lightDynamic, ColorScheme? darkDynamic) {
        return MaterialApp(
          title: 'Expensy',
          navigatorKey: rootNavigatorKey,
          debugShowCheckedModeBanner: false,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: languageCode == 'system' ? null : Locale(languageCode),
          themeMode: resolveThemeMode(themeMode),
          theme: buildTheme(
            seed: themeSeed,
            dark: false,
            appFont: appFont,
            dynamicScheme: usesDynamic ? lightDynamic : null,
          ),
          darkTheme: buildTheme(
            seed: themeSeed,
            dark: true,
            amoled: amoledSurfaces,
            appFont: appFont,
            dynamicScheme: usesDynamic ? darkDynamic : null,
          ),
          home: onboarded ? const MainShell() : const OnboardingScreen(),
          builder: (context, child) {
            if (child == null) return const SizedBox.shrink();
            return AppLockGate(child: child);
          },
        );
      },
    );
  }
}
