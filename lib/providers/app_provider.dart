// lib/providers/app_provider.dart
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'package:collection/collection.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import 'package:file_picker/file_picker.dart';
import 'package:excel/excel.dart' hide Border;
import '../models/models.dart';
import 'aggregations.dart';
import '../database/app_database.dart';
import '../database/db_helper.dart';
import '../services/exchange_rate_service.dart';
import '../services/notification_service.dart';
import '../services/lended_notification_service.dart';
import '../services/budget_notification_service.dart';
import '../services/daily_reminder_service.dart';
import 'package:intl/intl.dart';
import '../l10n/app_localizations.dart';
import 'package:home_widget/home_widget.dart';
import '../services/credit_reminder_service.dart';
import '../services/loan_reminder_service.dart';
import '../services/certificate_reminder_service.dart';
import '../services/backup_builder.dart';
import '../services/backup_encryption_service.dart';
import '../services/auto_backup_service.dart';
import '../services/recurring_payment_processor.dart';
import '../services/backup_validator.dart';
import '../services/app_lock_service.dart';
import '../services/invoice_storage_service.dart';
import '../services/invoice_warranty_reminder_service.dart';
import '../services/notification_bootstrap.dart';
import '../services/notification_core.dart';
import 'package:sqflite/sqflite.dart' as sqflite show getDatabasesPath;
import 'package:path/path.dart' as p;
import 'package:expensy_saf/expensy_saf.dart';
import '../theme/app_theme.dart';
import '../utils/service_localizations.dart';

// Thrown when a cross-currency transaction or transfer is attempted before
// live or cached exchange rates have loaded.
class RatesUnavailableException implements Exception {
  final String? _message;
  const RatesUnavailableException([String? message]) : _message = message;
  String get message =>
      _message ?? ServiceLocalizations.current.transfer_exchangeRatesNotLoaded;
  @override
  String toString() => 'RatesUnavailableException: $message';
}

class ImportResult {
  final String source;
  final int imported;
  final int skipped;
  final int duplicates;
  final int contributions;
  final List<String> warnings;

  const ImportResult({
    required this.source,
    required this.imported,
    this.skipped = 0,
    this.duplicates = 0,
    this.contributions = 0,
    this.warnings = const [],
  });
}

class SkipRecurringResult {
  final CompletedInstallmentCelebration? celebration;
  final Future<void> Function()? undo;
  const SkipRecurringResult({this.celebration, this.undo});
}

class MarkPaidResult {
  final CompletedInstallmentCelebration? celebration;
  final Future<void> Function()? undo;
  const MarkPaidResult({this.celebration, this.undo});
}

class AppSettings {
  String currency;
  String themeSeed;
  String themeMode;   // system|light|dark  ('amoled' is migrated on load)
  String weekStart;   // monday|sunday
  bool   hideBalance;
  String userName;
  bool   onboarded;
  String appFont;     // key into kFonts; 'default' = system/Roboto
  bool   amoledSurfaces;
  bool   dynamicColorEnabled; // pure-black surfaces when dark — decoupled from themeMode
  String languageCode; // 'system'|'en'|'ar'|'fr'|'de'|'hi'
  bool   budgetAlertsEnabled;
  bool   dailyReminderEnabled;
  String dailyReminderTime;
  bool   hapticsEnabled;
  List<String> pinnedWidgetAccountIds;
  bool   appLockEnabled;
  bool   biometricUnlockEnabled;
  int    appLockTimeoutSeconds; // 0 = immediately, 60 = 1m, 300 = 5m, 900 = 15m
  bool   privacyScreenEnabled;
  // v1.3.0 Must-have settings & preferences
  int    monthStartDay;         // 1..30
  String numberFormat;          // 'standard' | 'whole' | 'compact'
  String dateFormat;            // 'system' | 'dd/MM/yyyy' | 'MM/dd/yyyy' | 'yyyy-MM-dd'
  int    budgetAlertThreshold;  // 75 | 80 | 90 | 100
  int    defaultStartTab;       // 0..4 (Home, Transactions, Recurring, Accounts, Budget)
  String rateSyncPolicy;        // 'app_open' | 'daily' | 'wifi_only' | 'manual'
  bool   smartCategorySuggestions;
  bool   compactLists;
  String recurringSortBy;       // due_asc | due_desc | amount_desc | amount_asc | frequency | name_asc
  bool   recurringRemindersEnabled;
  bool   creditRemindersEnabled;
  bool   loanRemindersEnabled;
  bool   certificateRemindersEnabled;
  bool   lendedRemindersEnabled;
  bool   invoiceRemindersEnabled;
  int    reminderLeadDays;      // 0 | 1 | 2 | 3 | 7
  String defaultReminderTime;
  // v1.4.0 backup nudge & sort preferences
  int    lastManualBackupMs;
  int    backupNudgeDismissedUntilMs;
  String transactionsSortBy;
  String invoicesSortBy;

  AppSettings({
    this.currency      = 'EGP',
    this.themeSeed     = 'violet',
    this.themeMode     = 'system',
    this.weekStart     = 'monday',
    this.hideBalance   = false,
    this.userName      = '',
    this.onboarded     = false,
    this.appFont       = 'default',
    this.amoledSurfaces = false,
    this.dynamicColorEnabled = false,
    this.languageCode  = 'system',
    this.budgetAlertsEnabled = true,
    this.dailyReminderEnabled = false,
    this.dailyReminderTime = '22:00',
    this.hapticsEnabled = true,
    this.pinnedWidgetAccountIds = const [],
    this.appLockEnabled = false,
    this.biometricUnlockEnabled = true,
    this.appLockTimeoutSeconds = 0,
    this.privacyScreenEnabled = true,
    this.monthStartDay = 1,
    this.numberFormat = 'standard',
    this.dateFormat = 'system',
    this.budgetAlertThreshold = 100,
    this.defaultStartTab = 0,
    this.rateSyncPolicy = 'daily',
    this.smartCategorySuggestions = true,
    this.compactLists = false,
    this.recurringSortBy = 'due_asc',
    this.recurringRemindersEnabled = true,
    this.creditRemindersEnabled = true,
    this.loanRemindersEnabled = true,
    this.certificateRemindersEnabled = true,
    this.lendedRemindersEnabled = true,
    this.invoiceRemindersEnabled = true,
    this.reminderLeadDays = 2,
    this.defaultReminderTime = '09:00',
    this.lastManualBackupMs = 0,
    this.backupNudgeDismissedUntilMs = 0,
    this.transactionsSortBy = 'date_desc',
    this.invoicesSortBy = 'newest',
  });

  Map<String, dynamic> toJson() => {
    'currency': currency, 'themeSeed': themeSeed, 'themeMode': themeMode,
    'weekStart': weekStart, 'hideBalance': hideBalance,
    'userName': userName, 'onboarded': onboarded,
    'appFont': appFont, 'amoledSurfaces': amoledSurfaces, 'dynamicColorEnabled': dynamicColorEnabled,
    'languageCode': languageCode,
    'budgetAlertsEnabled': budgetAlertsEnabled,
    'dailyReminderEnabled': dailyReminderEnabled,
    'dailyReminderTime': dailyReminderTime,
    'hapticsEnabled': hapticsEnabled,
    'pinnedWidgetAccountIds': pinnedWidgetAccountIds,
    'appLockEnabled': appLockEnabled,
    'biometricUnlockEnabled': biometricUnlockEnabled,
    'appLockTimeoutSeconds': appLockTimeoutSeconds,
    'privacyScreenEnabled': privacyScreenEnabled,
    'monthStartDay': monthStartDay,
    'numberFormat': numberFormat,
    'dateFormat': dateFormat,
    'budgetAlertThreshold': budgetAlertThreshold,
    'defaultStartTab': defaultStartTab,
    'rateSyncPolicy': rateSyncPolicy,
    'smartCategorySuggestions': smartCategorySuggestions,
    'compactLists': compactLists,
    'recurringSortBy': recurringSortBy,
    'recurringRemindersEnabled': recurringRemindersEnabled,
    'creditRemindersEnabled': creditRemindersEnabled,
    'loanRemindersEnabled': loanRemindersEnabled,
    'certificateRemindersEnabled': certificateRemindersEnabled,
    'lendedRemindersEnabled': lendedRemindersEnabled,
    'invoiceRemindersEnabled': invoiceRemindersEnabled,
    'reminderLeadDays': reminderLeadDays,
    'defaultReminderTime': defaultReminderTime,
    'lastManualBackupMs': lastManualBackupMs,
    'backupNudgeDismissedUntilMs': backupNudgeDismissedUntilMs,
    'transactionsSortBy': transactionsSortBy,
    'invoicesSortBy': invoicesSortBy,
  };

  static const _validThemeModes = {'system', 'light', 'dark'};
  // 'amoled' is legacy — migrated to themeMode:'dark' + amoledSurfaces:true
  static const _validSeeds = {
    'violet','blue','green','rose','amber','teal','orange','indigo','cyan',
    'pink','lime','deep_purple','crimson','midnight','forest','mint','olive',
    'sage','sky','navy','cobalt','ocean','coral','gold','slate','magenta',
    'turquoise','brown','lavender',
  };
  static const _validFonts = {
    'default','plus_jakarta_sans','dm_sans','inter','nunito_sans',
    'space_grotesk','outfit','sora','poppins','nunito',
  };
  static final _validLanguages = {
    'system',
    ...AppLocalizations.supportedLocales.map((l) => l.languageCode),
  };

  static AppSettings fromJson(Map<String, dynamic> j) {
    String seed = (j['themeSeed'] as String?) ?? 'violet';
    bool   wasAmoled = seed == 'pitch_black';
    if (wasAmoled) seed = 'midnight';
    if (!_validSeeds.contains(seed)) seed = 'violet';

    String mode;
    bool   legacyAmoled = false;
    if (j.containsKey('themeMode') && j['themeMode'] != null) {
      mode = j['themeMode'] as String;
      // Migrate legacy 'amoled' themeMode → 'dark' + amoledSurfaces:true
      if (mode == 'amoled') {
        mode = 'dark';
        legacyAmoled = true;
      } else if (!_validThemeModes.contains(mode)) {
        mode = 'dark';
      }
    } else {
      mode = (j['darkMode'] as bool? ?? false) ? 'dark' : 'system';
    }
    if (wasAmoled) mode = 'dark';

    // amoledSurfaces: prefer stored value; fall back to any legacy amoled flag.
    final amoled = (j['amoledSurfaces'] as bool?) ?? (wasAmoled || legacyAmoled);

    String font = (j['appFont'] as String?) ?? 'default';
    if (!_validFonts.contains(font)) font = 'default';

    String lang = (j['languageCode'] as String?) ?? 'system';
    if (!_validLanguages.contains(lang)) lang = 'system';

    return AppSettings(
      currency:       (j['currency']    as String?) ?? 'EGP',
      themeSeed:      seed,
      themeMode:      mode,
      weekStart:      (j['weekStart']   as String?) ?? 'monday',
      hideBalance:    (j['hideBalance'] as bool?)   ?? false,
      userName:       (j['userName']    as String?) ?? '',
      onboarded:      (j['onboarded']   as bool?)   ?? false,
      appFont:        font,
      amoledSurfaces: amoled,
      dynamicColorEnabled: (j['dynamicColorEnabled'] as bool?) ?? false,
      languageCode:   lang,
      budgetAlertsEnabled: (j['budgetAlertsEnabled'] as bool?) ?? true,
      dailyReminderEnabled: (j['dailyReminderEnabled'] as bool?) ?? false,
      dailyReminderTime: (j['dailyReminderTime'] as String?) ?? '22:00',
      hapticsEnabled: (j['hapticsEnabled'] as bool?) ?? true,
      pinnedWidgetAccountIds: (j['pinnedWidgetAccountIds'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
      appLockEnabled: (j['appLockEnabled'] as bool?) ?? false,
      biometricUnlockEnabled: (j['biometricUnlockEnabled'] as bool?) ?? true,
      appLockTimeoutSeconds: (j['appLockTimeoutSeconds'] as int?) ?? 0,
      privacyScreenEnabled: (j['privacyScreenEnabled'] as bool?) ?? true,
      monthStartDay: ((j['monthStartDay'] as num?)?.toInt() ?? 1).clamp(1, 30),
      numberFormat: const {'standard', 'whole', 'compact'}
              .contains(j['numberFormat'])
          ? j['numberFormat'] as String
          : 'standard',
      dateFormat: const {'system', 'dd/MM/yyyy', 'MM/dd/yyyy', 'yyyy-MM-dd'}
              .contains(j['dateFormat'])
          ? j['dateFormat'] as String
          : 'system',
      budgetAlertThreshold: const {75, 80, 90, 100}
              .contains((j['budgetAlertThreshold'] as num?)?.toInt())
          ? (j['budgetAlertThreshold'] as num).toInt()
          : 100,
      defaultStartTab:
          ((j['defaultStartTab'] as num?)?.toInt() ?? 0).clamp(0, 4),
      rateSyncPolicy: const {'app_open', 'daily', 'wifi_only', 'manual'}
              .contains(j['rateSyncPolicy'])
          ? j['rateSyncPolicy'] as String
          : 'daily',
      smartCategorySuggestions:
          (j['smartCategorySuggestions'] as bool?) ?? true,
      compactLists: (j['compactLists'] as bool?) ?? false,
      recurringSortBy: const {
        'due_asc',
        'due_desc',
        'amount_desc',
        'amount_asc',
        'frequency',
        'name_asc',
      }.contains(j['recurringSortBy'])
          ? j['recurringSortBy'] as String
          : 'due_asc',
      recurringRemindersEnabled:
          (j['recurringRemindersEnabled'] as bool?) ?? true,
      creditRemindersEnabled: (j['creditRemindersEnabled'] as bool?) ?? true,
      loanRemindersEnabled: (j['loanRemindersEnabled'] as bool?) ?? true,
      certificateRemindersEnabled:
          (j['certificateRemindersEnabled'] as bool?) ?? true,
      lendedRemindersEnabled: (j['lendedRemindersEnabled'] as bool?) ?? true,
      invoiceRemindersEnabled: (j['invoiceRemindersEnabled'] as bool?) ?? true,
      reminderLeadDays: const {0, 1, 2, 3, 7}
              .contains((j['reminderLeadDays'] as num?)?.toInt())
          ? (j['reminderLeadDays'] as num).toInt()
          : 2,
      defaultReminderTime: (j['defaultReminderTime'] as String?) ?? '09:00',
      lastManualBackupMs: (j['lastManualBackupMs'] as num?)?.toInt() ?? 0,
      backupNudgeDismissedUntilMs:
          (j['backupNudgeDismissedUntilMs'] as num?)?.toInt() ?? 0,
      transactionsSortBy: const {
        'date_desc',
        'date_asc',
        'amount_desc',
        'amount_asc',
      }.contains(j['transactionsSortBy'])
          ? j['transactionsSortBy'] as String
          : 'date_desc',
      invoicesSortBy: const {
        'newest',
        'oldest',
        'amount_desc',
        'amount_asc',
        'warranty_soon',
      }.contains(j['invoicesSortBy'])
          ? j['invoicesSortBy'] as String
          : 'newest',
    );
  }
}

class AppProvider extends ChangeNotifier {
  AppSettings settings = AppSettings();
  List<Account> _accounts = [];
  Map<String, Account> _accountsById = {};
  List<Account> get accounts => _accounts;
  set accounts(List<Account> value) {
    _accounts = value;
    _accountsById = {for (final a in value) a.id: a};
  }

  List<AppCategory> _categories = [];
  Map<String, AppCategory> _categoriesById = {};
  List<AppCategory> get categories => _categories;
  set categories(List<AppCategory> value) {
    _categories = value;
    _categoriesById = {for (final c in value) c.id: c};
  }

  List<AppTransaction>        transactions = [];
  List<RecurringPayment>      recurring    = [];
  List<WishlistItem>          wishlist     = [];
  List<LendedPerson>          lendedPeople = [];
  List<LendedMoney>           lended       = [];
  List<AssetItem>             assets       = [];
  List<Budget>                budgets      = [];
  List<SavingsGoal>           savingsGoals = [];
  List<SavingsContribution>   savingsContributions = [];
  List<NetWorthSnapshot>      netWorthSnapshots = [];
  List<TransactionPreset>     presets      = [];
  List<TransactionSplit>      splits       = [];
  Map<String, List<TransactionSplit>> _splitsByTxId = {};

  void rebuildSplitsCache() {
    final map = <String, List<TransactionSplit>>{};
    for (final s in splits) {
      map.putIfAbsent(s.transactionId, () => []).add(s);
    }
    _splitsByTxId = map;
    _bumpDataRevision();
  }

  /// Total row count in `recurring_history` — kept for display purposes
  /// (e.g. the Backup screen's "what's included" list) without needing to
  /// load every history row for every recurring payment into memory.
  int recurringHistoryCount = 0;
  int get schemaVersion => AppDatabase.currentSchemaVersion;

  // ── Exchange rates ────────────────────────────────────────────────────
  Map<String, double> exchangeRates = {};
  bool ratesLoaded    = false;
  bool ratesFetching  = false;
  DateTime? ratesLastFetched;

  // ── Recurring history (lazy cache) ────────────────────────────────────
  final Map<String, List<RecurringHistoryEntry>> _historyCache = {};

  // ── O(1) indexed payment maps & memoization caches ────────────────────
  List<Loan> loans = [];
  List<LoanPayment> _loanPayments = [];
  Map<String, List<LoanPayment>> _loanPaymentsByLoanId = {};
  List<LoanPayment> get loanPayments => _loanPayments;
  set loanPayments(List<LoanPayment> value) {
    _loanPayments = value;
    final map = <String, List<LoanPayment>>{};
    for (final p in value) {
      map.putIfAbsent(p.loanId, () => []).add(p);
    }
    for (final list in map.values) {
      list.sort((a, b) => b.date.compareTo(a.date));
    }
    _loanPaymentsByLoanId = map;
    _bumpDataRevision();
  }

  List<Certificate> certificates = [];
  List<LendedPayment> _lendedPayments = [];
  Map<String, List<LendedPayment>> _lendedPaymentsByEntryId = {};
  List<LendedPayment> get lendedPayments => _lendedPayments;
  set lendedPayments(List<LendedPayment> value) {
    _lendedPayments = value;
    final map = <String, List<LendedPayment>>{};
    for (final p in value) {
      map.putIfAbsent(p.lendedId, () => []).add(p);
    }
    for (final list in map.values) {
      list.sort((a, b) => b.date.compareTo(a.date));
    }
    _lendedPaymentsByEntryId = map;
    _bumpDataRevision();
  }

  List<Invoice> invoices = [];

  int _dataRevision = 0;
  String _cacheSignature = '';
  Object? _cachedTxRef;
  Object? _cachedAccRef;
  Object? _cachedCatRef;
  Object? _cachedBudgetsRef;
  Object? _cachedSplitsRef;
  Object? _cachedRatesRef;
  final Map<String, AccountStats> _accountStatsCache = {};
  final Map<String, BudgetStats> _budgetStatsCache = {};
  final Map<String, CalendarMonthData> _calendarMonthCache = {};
  final Map<String, ExpensyWrappedData> _wrappedCache = {};
  final Set<String> _pendingDeleteInvoiceIds = {};
  final Map<String, Timer> _invoiceDeleteTimers = {};

  static final _tokenSplitRe = RegExp(r'[^\p{L}\p{N}]+', unicode: true);

  void _bumpDataRevision() {
    _dataRevision++;
    _accountStatsCache.clear();
    _budgetStatsCache.clear();
    _calendarMonthCache.clear();
    _wrappedCache.clear();
  }

  void _ensureCachesFresh() {
    final sig = '$_dataRevision|${settings.currency}|${settings.monthStartDay}|${settings.weekStart}';
    if (sig != _cacheSignature ||
        !identical(_cachedTxRef, transactions) ||
        !identical(_cachedAccRef, _accounts) ||
        !identical(_cachedCatRef, _categories) ||
        !identical(_cachedBudgetsRef, budgets) ||
        !identical(_cachedSplitsRef, splits) ||
        !identical(_cachedRatesRef, exchangeRates)) {
      _cacheSignature = sig;
      _cachedTxRef = transactions;
      _cachedAccRef = _accounts;
      _cachedCatRef = _categories;
      _cachedBudgetsRef = budgets;
      _cachedSplitsRef = splits;
      _cachedRatesRef = exchangeRates;
      _accountStatsCache.clear();
      _budgetStatsCache.clear();
      _calendarMonthCache.clear();
      _wrappedCache.clear();
    }
  }

  int get _leadDays => settings.reminderLeadDays.clamp(0, 30);

  /// True when the user has >= 20 transactions, auto-backup is off, no manual
  /// or auto backup completed within 30 days, and the nudge isn't snoozed.
  bool get shouldShowBackupNudge {
    if (transactions.length < 20) return false;
    if (autoBackup.enabled) return false;
    final nowMs = DateTime.now().millisecondsSinceEpoch;
    if (nowMs < settings.backupNudgeDismissedUntilMs) return false;
    final lastMs = math.max(settings.lastManualBackupMs, autoBackup.lastSuccessMs);
    if (lastMs == 0) return true;
    const thirtyDaysMs = 30 * 24 * 60 * 60 * 1000;
    return (nowMs - lastMs) >= thirtyDaysMs;
  }

  final _erService = ExchangeRateService();
  final _notif       = NotificationService();
  final _lendedNotif = LendedNotificationService();
  final _budgetNotif = BudgetNotificationService();
  final _dailyNotif  = DailyReminderService();
  final _loanNotif   = LoanReminderService();

  bool _loaded = false;
  bool get loaded => _loaded;

  Timer? _autoPayTimer;
  final Map<String, DateTime> _blockedAutoPayIds = {};
  final ValueNotifier<List<CompletedInstallmentCelebration>>
      pendingInstallmentCelebrations = ValueNotifier(const []);

  void _enqueueInstallmentCelebrations(
      List<CompletedInstallmentCelebration> items) {
    if (items.isEmpty) return;
    final current =
        List<CompletedInstallmentCelebration>.from(pendingInstallmentCelebrations.value);
    for (final c in items) {
      if (!current.any((existing) => existing.recurringId == c.recurringId)) {
        current.add(c);
      }
    }
    pendingInstallmentCelebrations.value = current;
  }

  void consumeInstallmentCelebration(String recurringId) {
    final next = pendingInstallmentCelebrations.value
        .where((c) => c.recurringId != recurringId)
        .toList();
    pendingInstallmentCelebrations.value = next;
  }

  Future<void> _loadQueuedInstallmentCelebrations() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString('pending_installment_celebrations');
      if (raw == null || raw.isEmpty) return;
      final list = jsonDecode(raw) as List<dynamic>;
      final parsed = list
          .whereType<Map>()
          .map((m) => CompletedInstallmentCelebration.fromJson(
              Map<String, dynamic>.from(m)))
          .toList();
      if (parsed.isNotEmpty) {
        _enqueueInstallmentCelebrations(parsed);
      }
      await prefs.remove('pending_installment_celebrations');
    } catch (_) {}
  }

  final _uuid = const Uuid();
  String newId() => _uuid.v4();

  Future<void> _mutationQueue = Future.value();
  static const _mutexZoneKey = #expMutex;

  Future<T> _serializeMutation<T>(Future<T> Function() action) async {
    if (Zone.current[_mutexZoneKey] == true) {
      return await action();
    }
    final completer = Completer<T>();
    _mutationQueue = _mutationQueue.then((_) async {
      try {
        final result = await runZoned(
          () => action(),
          zoneValues: {_mutexZoneKey: true},
        );
        completer.complete(result);
      } catch (e, stack) {
        completer.completeError(e, stack);
      }
    });
    return completer.future;
  }

  Future<List<dynamic>> _fetchBootTables() => Future.wait<dynamic>([
        DBHelper.getAccounts(),
        DBHelper.getCategories(),
        DBHelper.getTransactions(),
        DBHelper.getRecurring(),
        DBHelper.getWishlist(),
        DBHelper.getLendedPeople(),
        DBHelper.getLended(),
        DBHelper.getAssets(),
        DBHelper.getBudgets(),
        DBHelper.getSavingsGoals(),
        DBHelper.getAllSavingsContributions(),
        DBHelper.getLoans(),
        DBHelper.getAllLoanPayments(),
        DBHelper.getNetWorthSnapshots(),
        DBHelper.getRecurringHistoryCount(),
        DBHelper.getPresets(),
        DBHelper.getAllSplits(),
        DBHelper.getCertificates(),
        DBHelper.getAllLendedPayments(),
        DBHelper.getInvoices(),
      ]);

  static bool _isDbLockError(Object e) {
    final msg = e.toString().toLowerCase();
    return msg.contains('database is locked') ||
        msg.contains('database table is locked') ||
        msg.contains('sqliteexception(5)') ||
        msg.contains('sqliteexception(6)');
  }

  /// Runs [op] and retries once on a fresh database connection if SQLite throws
  /// `SQLITE_BUSY` / `SQLITE_LOCKED` (which Drift caches permanently on a
  /// connection instance when it occurs during `onCreate`/`onUpgrade`).
  Future<T> _retryOnDbLock<T>(Future<T> Function() op) async {
    try {
      return await op();
    } catch (e) {
      if (!_isDbLockError(e)) rethrow;
      await DBHelper.resetInstance();
      await Future<void>.delayed(const Duration(milliseconds: 250));
      return op();
    }
  }

  // ── Boot ─────────────────────────────────────────────────────────────
  Future<void> load({bool skipSideEffects = false}) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('settings');
    if (raw != null) {
      settings = AppSettings.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    }
    ServiceLocalizations.setLanguageCode(settings.languageCode);
    setNumberFormatConfig(settings.numberFormat);
    setDateFormatConfig(settings.dateFormat);
    final results = await _retryOnDbLock(_fetchBootTables);
    accounts             = results[0] as List<Account>;
    categories           = results[1] as List<AppCategory>;
    transactions         = results[2] as List<AppTransaction>;
    recurring            = results[3] as List<RecurringPayment>;
    wishlist             = results[4] as List<WishlistItem>;
    lendedPeople         = results[5] as List<LendedPerson>;
    lended               = results[6] as List<LendedMoney>;
    assets               = results[7] as List<AssetItem>;
    budgets              = results[8] as List<Budget>;
    savingsGoals         = results[9] as List<SavingsGoal>;
    savingsContributions = results[10] as List<SavingsContribution>;
    loans                = results[11] as List<Loan>;
    loanPayments         = results[12] as List<LoanPayment>;
    netWorthSnapshots    = results[13] as List<NetWorthSnapshot>;
    recurringHistoryCount = results[14] as int;
    presets              = results[15] as List<TransactionPreset>;
    splits               = results[16] as List<TransactionSplit>;
    certificates         = results[17] as List<Certificate>;
    lendedPayments       = results[18] as List<LendedPayment>;
    invoices             = results[19] as List<Invoice>;
    _rebuildSplitsCache();
    await _restorePersistedSafetySnapshotPath(prefs);
    _loaded = true;
    notifyListeners();

    if (skipSideEffects) {
      await refreshAutoBackupState();
      return;
    }

    try {
      if (settings.dailyReminderEnabled) {
        await _dailyNotif.scheduleDailyReminder(settings.dailyReminderTime);
      } else {
        await _dailyNotif.cancelDailyReminder();
      }
    } catch (_) {}

    _loadRates();
    await _recordNetWorthSnapshot();
    await checkAndProcessAutoPay();
    await _loadQueuedInstallmentCelebrations();
    await checkAndProcessCertificates();
    await rescheduleAllConfiguredReminders();
    AppLockService().setSecureFlag(
      settings.appLockEnabled && settings.privacyScreenEnabled,
    );
    updateHomeWidgets();
    await refreshAutoBackupState();
    runAutoBackupCatchUp();

    startAutoPayTimer();
  }

  /// Schedules a one-shot evaluation timer for the next upcoming auto-pay payment
  /// rather than running a battery-draining continuous 1-minute periodic timer.
  /// Strictly excludes ended schedules and applies a 15-minute backoff to blocked
  /// items so Duration.zero spin-loops cannot occur.
  void scheduleNextAutoPayTimer() {
    _autoPayTimer?.cancel();
    _autoPayTimer = null;

    final now = DateTime.now();
    // Prune expired blocked entries
    _blockedAutoPayIds.removeWhere((_, until) => !now.isBefore(until));

    final autoPayItems = recurring
        .where((r) =>
            r.autoPayEnabled &&
            !r.isPaused &&
            !r.isEnded &&
            !r.isInstallmentEnded &&
            !_blockedAutoPayIds.containsKey(r.id))
        .toList();
    if (autoPayItems.isEmpty) {
      // If any blocked items exist, re-check after the earliest backoff expires
      if (_blockedAutoPayIds.isNotEmpty) {
        final nextRetry = _blockedAutoPayIds.values
            .reduce((a, b) => a.isBefore(b) ? a : b);
        final delay = nextRetry.isBefore(now)
            ? const Duration(minutes: 15)
            : nextRetry.difference(now);
        _autoPayTimer = Timer(delay, () async {
          await checkAndProcessAutoPay();
          scheduleNextAutoPayTimer();
        });
      }
      return;
    }

    DateTime? earliestDue;

    for (final item in autoPayItems) {
      final parts = item.autoPayTime.split(':');
      final hour = parts.isNotEmpty ? (int.tryParse(parts[0]) ?? 9) : 9;
      final minute = parts.length > 1 ? (int.tryParse(parts[1]) ?? 0) : 0;

      final nextD = item.nextDate;
      var candidate = DateTime(nextD.year, nextD.month, nextD.day, hour, minute);
      if (candidate.isBefore(now)) {
        earliestDue = now;
        break;
      }
      if (earliestDue == null || candidate.isBefore(earliestDue)) {
        earliestDue = candidate;
      }
    }

    if (earliestDue != null) {
      final rawDelay = earliestDue.isBefore(now)
          ? const Duration(milliseconds: 500)
          : earliestDue.difference(now);
      final delay = rawDelay < const Duration(milliseconds: 250)
          ? const Duration(milliseconds: 250)
          : rawDelay;
      _autoPayTimer = Timer(delay, () async {
        await checkAndProcessAutoPay();
        scheduleNextAutoPayTimer();
      });
    }
  }

  /// Starts evaluation for auto-pay via next-due timer.
  void startAutoPayTimer() => scheduleNextAutoPayTimer();

  /// Pauses the auto-pay timer while the application is in the background or paused to save battery.
  void pauseAutoPayTimer() {
    _autoPayTimer?.cancel();
    _autoPayTimer = null;
  }

  @override
  void dispose() {
    pauseAutoPayTimer();
    _homeWidgetDebounceTimer?.cancel();
    _netWorthDebounceTimer?.cancel();
    for (final timer in _invoiceDeleteTimers.values) {
      timer.cancel();
    }
    _invoiceDeleteTimers.clear();
    _pendingDeleteInvoiceIds.clear();
    pendingInstallmentCelebrations.dispose();
    tabIndexNotifier.dispose();
    accountsTabNotifier.dispose();
    super.dispose();
  }

  Timer? _homeWidgetDebounceTimer;

  void updateHomeWidgets() {
    _homeWidgetDebounceTimer?.cancel();
    _homeWidgetDebounceTimer = Timer(const Duration(milliseconds: 750), () {
      _executeWidgetUpdate();
    });
  }

  Future<void> _executeWidgetUpdate() async {
    try {
      final pinnedIds = settings.pinnedWidgetAccountIds;
      final pinnedAccounts = accounts.where((a) => pinnedIds.contains(a.id)).take(3).toList();
      if (pinnedAccounts.isEmpty) {
        pinnedAccounts.addAll(accounts.take(3));
      }
      final accountsJson = jsonEncode(pinnedAccounts.map((a) => {
        'name': a.name,
        'balance': settings.hideBalance
            ? '••••••'
            : formatAmount(getEffectiveBalance(a), a.currency.isNotEmpty ? a.currency : settings.currency),
      }).toList());
      await HomeWidget.saveWidgetData('accounts_widget_data', accountsJson);
      await HomeWidget.updateWidget(name: 'AccountsWidgetProvider');

      final budgetData = nonOverlappingBudgets.map((b) {
        final spent = budgetSpent(b);
        final allowance = budgetEffectiveAllowance(b);
        return {
          'category': categoryDisplayName(b.categoryId, fallback: 'Budget'),
          'spent': spent,
          'amount': allowance,
          'progress': budgetProgress(b),
          'exceeded': budgetExceeded(b),
          'currency': settings.currency,
        };
      }).toList();
      await HomeWidget.saveWidgetData('budget_widget_data', jsonEncode(budgetData));
      await HomeWidget.updateWidget(name: 'BudgetWidgetProvider');
    } catch (e) {
      debugPrint('Error updating home widgets: $e');
    }
  }

  Timer? _netWorthDebounceTimer;

  Future<void> _executeRecordNetWorthSnapshot() async {
    await _serializeMutation(() async {
      try {
        final today = DateFormat('yyyy-MM-dd', 'en_US').format(DateTime.now());
        final existing = await DBHelper.getNetWorthSnapshotForDate(today);
        final snap = NetWorthSnapshot(
          id: existing?.id ?? const Uuid().v4(),
          date: today,
          totalAccounts: totalLiquidAccountsValue + totalGoldValue,
          totalAssets:
              totalAssetsValue + totalLentMoneyValue + totalCertificatesValue,
          netWorth: liveNetWorth,
          currency: settings.currency,
        );
        await DBHelper.insertNetWorthSnapshot(snap);
        final idx = netWorthSnapshots.indexWhere((s) => s.date == today);
        final nextSnaps = List<NetWorthSnapshot>.from(netWorthSnapshots);
        if (idx != -1) {
          nextSnaps[idx] = snap;
        } else {
          nextSnaps.add(snap);
          nextSnaps.sort((a, b) => a.date.compareTo(b.date));
        }
        netWorthSnapshots = nextSnaps;
        notifyListeners();
      } catch (e) {
        debugPrint('Error recording net worth snapshot: $e');
      }
    });
  }

  Future<void> recordNetWorthSnapshot() async {
    _netWorthDebounceTimer?.cancel();
    _netWorthDebounceTimer = Timer(const Duration(milliseconds: 300), () async {
      await _executeRecordNetWorthSnapshot();
    });
  }

  Future<void> _recordNetWorthSnapshot() => _executeRecordNetWorthSnapshot();

  Future<void> _loadRates({bool forceNetwork = false}) async {
    final hadRatesBefore = exchangeRates.isNotEmpty;
    ratesFetching = true;
    notifyListeners();

    if (forceNetwork) {
      // Full blocking refresh — fetch main rates + gold, then update UI once.
      final fresh = await _erService.forceRefresh();
      Map<String, double> rates = fresh ?? exchangeRates;
      final hasXau = rates.containsKey('XAU') && (rates['XAU'] ?? 0) > 0;
      if (fresh != null && !hasXau && !_erService.lastRefreshAttemptedGold) {
        final xauRate = await _erService.fetchGoldRate();
        if (xauRate != null) {
          rates = Map.from(rates)..['XAU'] = xauRate;
          await _erService.patchCachedXau(xauRate);
        }
      }
      exchangeRates    = rates;
      ratesLoaded      = true;
      ratesFetching    = false;
      ratesLastFetched = await _erService.lastFetchedAt();
      _bumpDataRevision();
      notifyListeners();
      await _refreshGoldBalances();
      if (!hadRatesBefore && exchangeRates.isNotEmpty) {
        await _recordNetWorthSnapshot();
      }
    } else {
      // 1. Serve cached rates immediately so the UI is not blocked.
      final policy = settings.rateSyncPolicy;
      final allowNetwork = policy == 'app_open' ||
          policy == 'daily' ||
          (policy == 'wifi_only' && await AppLockService().isOnWifi());

      bool refreshedSnapshotOnArrival = false;
      final cached = await _erService.getCached();
      if (cached != null && cached.isNotEmpty) {
        var rates = cached;
        final hasXauCached = rates.containsKey('XAU') && (rates['XAU'] ?? 0) > 0;
        if (!hasXauCached && allowNetwork) {
          final xauRate = await _erService.fetchGoldRate();
          if (xauRate != null) {
            rates = Map.from(rates)..['XAU'] = xauRate;
            await _erService.patchCachedXau(xauRate);
          }
        }
        exchangeRates    = rates;
        ratesLoaded      = true;
        ratesFetching    = false;
        ratesLastFetched = await _erService.lastFetchedAt();
        _bumpDataRevision();
        notifyListeners();
        await _refreshGoldBalances();
        if (!hadRatesBefore && exchangeRates.isNotEmpty) {
          refreshedSnapshotOnArrival = true;
          await _recordNetWorthSnapshot();
        }
      }

      // 2. Respect rateSyncPolicy before fetching fresh rates in the background.
      if (!allowNetwork) {
        ratesFetching = false;
        notifyListeners();
        return;
      }
      final shouldFetch = policy == 'app_open'
          ? true
          : await _erService.shouldAttemptFetch();
      if (shouldFetch) {
        // Re-set fetching flag so UI shows spinner during background fetch.
        ratesFetching = true;
        notifyListeners();
        final fresh = await _erService.forceRefresh();
        if (fresh != null && fresh.isNotEmpty) {
          var rates = fresh;
          final hasXau = rates.containsKey('XAU') && (rates['XAU'] ?? 0) > 0;
          if (!hasXau && !_erService.lastRefreshAttemptedGold) {
            final xauRate = await _erService.fetchGoldRate();
            if (xauRate != null) {
              rates = Map.from(rates)..['XAU'] = xauRate;
              await _erService.patchCachedXau(xauRate);
            }
          }
          exchangeRates    = rates;
          ratesLoaded      = true;
          ratesLastFetched = await _erService.lastFetchedAt();
          _bumpDataRevision();
        }
        ratesFetching = false;
        notifyListeners();
        await _refreshGoldBalances();
        if (!hadRatesBefore &&
            !refreshedSnapshotOnArrival &&
            exchangeRates.isNotEmpty) {
          await _recordNetWorthSnapshot();
        }
      } else {
        ratesFetching = false;
        notifyListeners();
      }
    }
  }

  Future<void> refreshRates() => _loadRates(forceNetwork: true);

  Future<void> _refreshGoldBalances() async {
    if (exchangeRates.isEmpty) return;
    if (!exchangeRates.containsKey('XAU')) return;

    await _serializeMutation(() async {
      bool changed = false;
      final nextAccounts = List<Account>.from(accounts);
      for (int i = 0; i < nextAccounts.length; i++) {
        final acc = nextAccounts[i];
        if (!acc.isGold) continue;
        final grams = acc.goldGrams;
        final karat = acc.goldKarat;
        if (grams == null || grams <= 0 || karat == null) continue;

        final xauAmount = grams * (karat / 24) / 31.1035;
        final newBalance =
            _erService.convert(xauAmount, 'XAU', acc.currency, exchangeRates)
            ?? acc.balance;

        if ((newBalance - acc.balance).abs() < 0.001) continue;

        final updated = acc.copyWith(balance: newBalance);
        await DBHelper.updateAccount(updated);
        nextAccounts[i] = updated;
        changed = true;
      }
      if (changed) {
        accounts = nextAccounts;
        _bumpDataRevision();
        notifyListeners();
        await recordNetWorthSnapshot();
      }
    });
  }

  Future<void> _saveSettings({bool notify = true}) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('settings', jsonEncode(settings.toJson()));
    if (notify) notifyListeners();
  }

  void updateSetting(String key, dynamic value) async {
    final oldDailyEnabled = settings.dailyReminderEnabled;
    final oldDailyTime = settings.dailyReminderTime;
    final oldLang = settings.languageCode;
    bool dataRelevantChanged = false;

    switch (key) {
      case 'currency':
        settings.currency = value as String;
        dataRelevantChanged = true;
        break;
      case 'themeSeed':      settings.themeSeed      = value as String; break;
      case 'themeMode':      settings.themeMode      = value as String; break;
      case 'weekStart':
        settings.weekStart = value as String;
        dataRelevantChanged = true;
        break;
      case 'hideBalance':    settings.hideBalance    = value as bool;   break;
      case 'userName':       settings.userName       = value as String; break;
      case 'appFont':        settings.appFont        = value as String; break;
      case 'amoledSurfaces': settings.amoledSurfaces = value as bool;  break;
      case 'dynamicColorEnabled': settings.dynamicColorEnabled = value as bool;  break;
      case 'languageCode':
        settings.languageCode = value as String;
        ServiceLocalizations.setLanguageCode(settings.languageCode);
        break;
      case 'budgetAlertsEnabled':  settings.budgetAlertsEnabled  = value as bool;   break;
      case 'dailyReminderEnabled': settings.dailyReminderEnabled = value as bool;   break;
      case 'dailyReminderTime':    settings.dailyReminderTime    = value as String; break;
      case 'hapticsEnabled': settings.hapticsEnabled = value as bool;   break;
      case 'pinnedWidgetAccountIds':
        settings.pinnedWidgetAccountIds = List<String>.from(value as List<String>);
        break;
      case 'appLockEnabled': settings.appLockEnabled = value as bool; break;
      case 'biometricUnlockEnabled': settings.biometricUnlockEnabled = value as bool; break;
      case 'appLockTimeoutSeconds': settings.appLockTimeoutSeconds = value as int; break;
      case 'privacyScreenEnabled': settings.privacyScreenEnabled = value as bool; break;
      case 'monthStartDay':
        settings.monthStartDay = (value as int).clamp(1, 30);
        dataRelevantChanged = true;
        break;
      case 'numberFormat':
        settings.numberFormat = value as String;
        setNumberFormatConfig(settings.numberFormat);
        break;
      case 'dateFormat':
        settings.dateFormat = value as String;
        setDateFormatConfig(settings.dateFormat);
        break;
      case 'budgetAlertThreshold':
        settings.budgetAlertThreshold = value as int;
        break;
      case 'defaultStartTab':
        settings.defaultStartTab = (value as int).clamp(0, 4);
        break;
      case 'rateSyncPolicy':
        settings.rateSyncPolicy = value as String;
        break;
      case 'smartCategorySuggestions':
        settings.smartCategorySuggestions = value as bool;
        break;
      case 'compactLists':
        settings.compactLists = value as bool;
        break;
      case 'recurringSortBy':
        settings.recurringSortBy = value as String;
        break;
      case 'recurringRemindersEnabled':
        settings.recurringRemindersEnabled = value as bool;
        break;
      case 'creditRemindersEnabled':
        settings.creditRemindersEnabled = value as bool;
        break;
      case 'loanRemindersEnabled':
        settings.loanRemindersEnabled = value as bool;
        break;
      case 'certificateRemindersEnabled':
        settings.certificateRemindersEnabled = value as bool;
        break;
      case 'lendedRemindersEnabled':
        settings.lendedRemindersEnabled = value as bool;
        break;
      case 'invoiceRemindersEnabled':
        settings.invoiceRemindersEnabled = value as bool;
        break;
      case 'reminderLeadDays':
        settings.reminderLeadDays = value as int;
        break;
      case 'defaultReminderTime':
        settings.defaultReminderTime = value as String;
        break;
      case 'lastManualBackupMs':
        settings.lastManualBackupMs = value as int;
        break;
      case 'backupNudgeDismissedUntilMs':
        settings.backupNudgeDismissedUntilMs = value as int;
        break;
      case 'transactionsSortBy':
        settings.transactionsSortBy = value as String;
        break;
      case 'invoicesSortBy':
        settings.invoicesSortBy = value as String;
        break;
    }

    if (dataRelevantChanged) {
      _bumpDataRevision();
    }

    if (key == 'appLockEnabled' || key == 'privacyScreenEnabled') {
      AppLockService().setSecureFlag(
        settings.appLockEnabled && settings.privacyScreenEnabled,
      );
    }

    if (oldLang != settings.languageCode) {
      unawaited(NotificationBootstrap.refreshChannelsForLocale());
    }

    unawaited(_saveSettings(notify: false));
    notifyListeners();

    const widgetKeys = {
      'currency',
      'hideBalance',
      'pinnedWidgetAccountIds',
      'numberFormat',
      'monthStartDay',
      'weekStart',
      'languageCode',
    };
    if (widgetKeys.contains(key)) {
      updateHomeWidgets();
    }

    // Reschedule only the toggled reminder domain (or all when shared timing changes).
    try {
      final lead = _leadDays;
      switch (key) {
        case 'recurringRemindersEnabled':
          if (settings.recurringRemindersEnabled) {
            await _notif.rescheduleAll(
              recurring,
              settings.currency,
              currencyOf: _recurringCurrency,
              leadDays: lead,
            );
          } else {
            await _notif.cancelAll();
          }
          break;
        case 'creditRemindersEnabled':
          await CreditReminderService().rescheduleAll(
            settings.creditRemindersEnabled ? accounts : const [],
            leadDays: lead,
          );
          break;
        case 'loanRemindersEnabled':
          await _loanNotif.rescheduleAllLoans(
            settings.loanRemindersEnabled ? loans : const [],
          );
          break;
        case 'certificateRemindersEnabled':
          await CertificateReminderService().rescheduleAllCertificates(
            settings.certificateRemindersEnabled ? certificates : const [],
            leadDays: lead,
          );
          break;
        case 'lendedRemindersEnabled':
          await _lendedNotif.rescheduleAllLended(
            settings.lendedRemindersEnabled ? lended : const [],
            settings.currency,
            personNameOf: (id) => personById(id)?.name ?? '',
            currencyOf: lendedCurrency,
          );
          break;
        case 'invoiceRemindersEnabled':
          await InvoiceWarrantyReminderService().rescheduleAll(
            settings.invoiceRemindersEnabled ? invoices : const [],
            leadDays: lead,
          );
          break;
        case 'reminderLeadDays':
        case 'defaultReminderTime':
          await rescheduleAllConfiguredReminders();
          break;
      }
    } catch (_) {}

    if (oldDailyEnabled != settings.dailyReminderEnabled ||
        oldDailyTime != settings.dailyReminderTime) {
      if (settings.dailyReminderEnabled) {
        await _dailyNotif.scheduleDailyReminder(settings.dailyReminderTime);
      } else {
        await _dailyNotif.cancelDailyReminder();
      }
    }
  }

  Future<void> completeOnboarding({
    required String name,
    required String currency,
  }) async {
    settings.userName  = name;
    settings.currency  = currency;
    settings.onboarded = true;
    await _saveSettings();
  }

  Future<void> rescheduleAllConfiguredReminders() async {
    try {
      final lead = settings.reminderLeadDays.clamp(0, 30);
      if (settings.recurringRemindersEnabled) {
        await _notif.rescheduleAll(
          recurring,
          settings.currency,
          currencyOf: _recurringCurrency,
          leadDays: lead,
        );
      } else {
        for (final r in recurring) {
          await _notif.cancelReminder(r.id);
        }
      }
      if (settings.lendedRemindersEnabled) {
        await _lendedNotif.rescheduleAllLended(
          lended,
          settings.currency,
          personNameOf: (id) => personById(id)?.name ?? '',
          currencyOf: lendedCurrency,
        );
      } else {
        await _lendedNotif.rescheduleAllLended(
          const [],
          settings.currency,
          personNameOf: (_) => '',
        );
      }
      if (settings.loanRemindersEnabled) {
        await _loanNotif.rescheduleAllLoans(loans);
      } else {
        await _loanNotif.rescheduleAllLoans(const []);
      }
      if (settings.creditRemindersEnabled) {
        await CreditReminderService().rescheduleAll(accounts, leadDays: lead);
      } else {
        await CreditReminderService().rescheduleAll(const [], leadDays: lead);
      }
      if (settings.certificateRemindersEnabled) {
        await CertificateReminderService()
            .rescheduleAllCertificates(certificates, leadDays: lead);
      } else {
        await CertificateReminderService()
            .rescheduleAllCertificates(const [], leadDays: lead);
      }
      if (settings.invoiceRemindersEnabled) {
        await InvoiceWarrantyReminderService()
            .rescheduleAll(invoices, leadDays: lead);
      } else {
        await InvoiceWarrantyReminderService()
            .rescheduleAll(const [], leadDays: lead);
      }
    } catch (_) {}
  }

  /// Suggests the best-matching user category ID for a typed merchant or
  /// description using bidirectional substring, note fallback, and Unicode
  /// word overlap scoring weighted by frequency and recency. When transaction
  /// history yields no match, falls back to matching category names (raw and
  /// localized via [l10n] / active locale).
  String? suggestCategoryForDescription(
    String query,
    String type, {
    AppLocalizations? l10n,
  }) {
    if (!settings.smartCategorySuggestions) return null;
    final q = query.trim().toLowerCase();
    if (q.length < 2) return null;
    final qTokens = q
        .split(_tokenSplitRe)
        .where((w) => w.length >= 2)
        .toSet();
    final scores = <String, int>{};
    for (int i = 0; i < transactions.length; i++) {
      final t = transactions[i];
      if (t.isTransfer || t.isInvestment || t.type != type) continue;
      if (t.categoryId.isEmpty || t.categoryId.startsWith('sys_')) continue;
      final desc = t.description.trim().toLowerCase();
      final note = t.note.trim().toLowerCase();
      int matchScore = 0;
      if (desc == q) {
        matchScore = 10;
      } else if (desc.isNotEmpty &&
          (desc.contains(q) || (desc.length >= 2 && q.contains(desc)))) {
        matchScore = 6;
      } else if (note.isNotEmpty && note.contains(q)) {
        matchScore = 3;
      } else if (qTokens.isNotEmpty && desc.isNotEmpty) {
        final dTokens = desc
            .split(_tokenSplitRe)
            .where((w) => w.length >= 2)
            .toSet();
        final overlap = qTokens.intersection(dTokens).length;
        if (overlap > 0) matchScore = 2 * overlap;
      }
      if (matchScore > 0) {
        // Small recency bonus for the 50 most recent transactions
        final recencyBonus = i < 50 ? 1 : 0;
        scores[t.categoryId] =
            (scores[t.categoryId] ?? 0) + matchScore + recencyBonus;
      }
    }
    if (scores.isNotEmpty) {
      final best = scores.entries.reduce((a, b) => a.value >= b.value ? a : b);
      return best.key;
    }

    // Fallback: match query against raw and localized user category names.
    final loc = l10n ?? ServiceLocalizations.current;
    String? fallbackId;
    int fallbackScore = 0;
    for (final c in userCategories) {
      if (c.type != type) continue;
      final names = <String>{
        c.name.trim().toLowerCase(),
        localizeCategoryName(c, loc).trim().toLowerCase(),
      }..removeWhere((n) => n.isEmpty);
      int bestCatScore = 0;
      for (final name in names) {
        if (name == q) {
          if (10 > bestCatScore) bestCatScore = 10;
        } else if (name.contains(q) || (name.length >= 2 && q.contains(name))) {
          if (6 > bestCatScore) bestCatScore = 6;
        } else if (qTokens.isNotEmpty) {
          final nTokens = name
              .split(_tokenSplitRe)
              .where((w) => w.length >= 2)
              .toSet();
          final overlap = qTokens.intersection(nTokens).length;
          final tokScore = 2 * overlap;
          if (tokScore > bestCatScore) bestCatScore = tokScore;
        }
      }
      if (bestCatScore > fallbackScore) {
        fallbackScore = bestCatScore;
        fallbackId = c.id;
      }
    }
    return fallbackId;
  }

  // ── Helpers ───────────────────────────────────────────────────────────

  /// Effective balance for display: debit cards mirror their parent bank account balance,
  /// other accounts return their stored balance.
  double getEffectiveBalance(Account acc) {
    if (acc.isDebit && acc.linkedAccountId != null) {
      final parent = accountById(acc.linkedAccountId!);
      if (parent != null) {
        return parent.balance;
      }
    }
    return acc.balance;
  }

  /// Display balance for account/card pickers in forms:
  /// - Credit cards with a positive [creditLimit] return [Account.availableCredit].
  /// - Debit cards mirror their parent linked bank account balance.
  /// - All other accounts return their stored [Account.balance].
  double getPickerDisplayBalance(Account acc) {
    if (acc.isCredit && (acc.creditLimit ?? 0) > 0) {
      return acc.availableCredit;
    }
    return getEffectiveBalance(acc);
  }

  /// Signed net total balance across all active accounts (liquid assets minus credit debt).
  /// Debit cards are excluded to prevent double-counting their linked bank account funds.
  double get totalBalance {
    double sum = 0.0;
    for (final a in accounts) {
      if (a.isDebit) continue;
      if (a.excludeFromTotal || a.excludeFromBankTotal) continue;
      sum += convertToMain(a.balance, a.currency);
    }
    return sum;
  }

  double get totalBalanceAll {
    double sum = 0.0;
    for (final a in accounts) {
      if (a.isDebit) continue;
      sum += convertToMain(a.balance, a.currency);
    }
    return sum;
  }

  // ── Wealth Management & Net Worth Helpers ──────────────────────────────

  /// Computes all wealth assets, liabilities, and net worth in a single pass.
  WealthSummary get wealthSummary {
    double liquid = 0.0;
    double gold = 0.0;
    double creditDebt = 0.0;

    for (final a in accounts) {
      if (a.isDebit || a.excludeFromTotal || a.excludeFromBankTotal) continue;
      if (a.balance > 0) {
        final val = convertToMain(a.balance, a.currency);
        if (a.isGold) {
          gold += val;
        } else {
          // Includes positive credit-card overpayments in liquid assets.
          liquid += val;
        }
      } else if (a.balance < 0) {
        creditDebt += convertToMain(-a.balance, a.currency);
      }
    }

    final fixed = totalAssetsValue;
    final certs = totalCertificatesValue;
    final saved = totalSaved;

    double lent = 0.0;
    double borrowed = 0.0;
    for (final l in lended) {
      if (l.isSettled) continue;
      final val = convertToMain(lendedRemainingAmount(l), lendedCurrency(l));
      if (l.type == 'lent') {
        lent += val;
      } else if (l.type == 'borrowed') {
        borrowed += val;
      }
    }

    final loanDebt = totalOutstandingLoanDebt;
    final totalAssets = liquid + gold + fixed + certs + saved + lent;
    final totalLiabilities = creditDebt + loanDebt + borrowed;

    return WealthSummary(
      totalAssets: totalAssets,
      totalLiabilities: totalLiabilities,
      netWorth: totalAssets - totalLiabilities,
      liquidAssets: liquid,
      goldAssets: gold,
      fixedAssets: fixed,
      certificates: certs,
      savingsGoals: saved,
      lentReceivables: lent,
      creditDebt: creditDebt,
      loanDebt: loanDebt,
      borrowedPayables: borrowed,
    );
  }

  /// Liquid accounts (including positive credit-card overpayments) converted to main currency,
  /// honoring excludeFromTotal / excludeFromBankTotal and excluding debit cards & gold.
  double get totalLiquidAccountsValue => wealthSummary.liquidAssets;

  /// Physical Gold holding value converted to main currency.
  double get totalGoldValue => wealthSummary.goldAssets;

  /// Active Time Deposits & Certificates value converted to main currency.
  double get totalCertificatesValue => certificates
      .where((c) => !c.isSettled)
      .fold(0.0, (sum, c) => sum + convertToMain(c.amount, c.currency));

  /// Resolves the effective currency of a [LendedMoney] entry.
  String lendedCurrency(LendedMoney l) {
    if (l.currency.isNotEmpty) return l.currency;
    if (l.accountId != null) {
      return accountById(l.accountId!)?.currency ?? settings.currency;
    }
    return settings.currency;
  }

  /// Unsettled money lent to others (remaining receivables) converted to main currency.
  double get totalLentMoneyValue => wealthSummary.lentReceivables;

  /// Total combined assets: liquid accounts + gold + fixed/investment assets + certificates + savings goals + lent money.
  double get totalWealthAssets => wealthSummary.totalAssets;

  /// Credit card debt and overdraft accounts (accounts with negative balances) converted to main currency.
  double get totalDebtAccounts => wealthSummary.creditDebt;

  /// Unsettled money borrowed from others (remaining payables) converted to main currency.
  double get totalBorrowedMoneyValue => wealthSummary.borrowedPayables;

  /// Total combined liabilities: credit/overdraft debt + outstanding loan debt + borrowed money.
  double get totalWealthLiabilities => wealthSummary.totalLiabilities;

  /// Real net worth = Total Assets - Total Liabilities.
  double get liveNetWorth => wealthSummary.netWorth;

  double convertToMain(double amount, String fromCurrency) {
    if (fromCurrency == settings.currency || exchangeRates.isEmpty) {
      return amount;
    }
    return _erService.convert(
            amount, fromCurrency, settings.currency, exchangeRates) ??
        amount;
  }

  double? convertBetween(double amount, String from, String to) {
    if (from == to) return amount;
    if (exchangeRates.isEmpty) return null;
    return _erService.convert(amount, from, to, exchangeRates);
  }

  bool canShowConverted(Account account) =>
      ratesLoaded &&
      exchangeRates.isNotEmpty &&
      account.currency != settings.currency &&
      exchangeRates.containsKey(account.currency) &&
      exchangeRates.containsKey(settings.currency);

  bool get goldRatesAvailable =>
      ratesLoaded &&
      exchangeRates.containsKey('XAU') &&
      (exchangeRates['XAU'] ?? 0) > 0;

  double? goldPricePerGram(String currency) {
    if (exchangeRates.isEmpty || !exchangeRates.containsKey('XAU')) return null;
    return _erService.convert(1 / 31.1035, 'XAU', currency, exchangeRates);
  }

  double? computeGoldValue({
    required double grams,
    required int karat,
    required String currency,
  }) {
    if (exchangeRates.isEmpty || !exchangeRates.containsKey('XAU')) return null;
    final xauAmount = grams * (karat / 24) / 31.1035;
    return _erService.convert(xauAmount, 'XAU', currency, exchangeRates);
  }

  Account? accountById(String id) => _accountsById[id];

  AppCategory get transferCategory =>
      _categoriesById['sys_transfer'] ??
      AppCategory(
        id: 'sys_transfer',
        name: 'Transfer',
        type: 'transfer',
        colorValue: 0xFF4CAF50,
      );

  AppCategory? categoryById(String id) {
    if (id == 'sys_transfer') return transferCategory;
    return _categoriesById[id];
  }

  /// User-editable categories (excludes hidden system categories like sys_transfer).
  List<AppCategory> get userCategories =>
      categories.where((c) => !c.isSystem).toList();

  /// Top-level categories for [type] ('expense' | 'income').
  List<AppCategory> rootCategoriesForType(String type) =>
      categories.where((c) => !c.isSystem && c.type == type && !c.isSubcategory).toList();

  /// Child subcategories belonging to [parentId].
  List<AppCategory> subcategoriesOf(String parentId) =>
      categories.where((c) => !c.isSystem && c.parentId == parentId).toList();

  /// Resolves [categoryId] to its root parent category ID (or itself if root).
  String rootCategoryIdOf(String categoryId) {
    final cat = categoryById(categoryId);
    if (cat == null) return categoryId;
    return (cat.parentId != null && cat.parentId!.isNotEmpty)
        ? cat.parentId!
        : cat.id;
  }

  /// Resolves [categoryId] to its root parent [AppCategory].
  AppCategory? rootCategoryOf(String categoryId) =>
      categoryById(rootCategoryIdOf(categoryId));

  /// Returns [categoryId] plus all of its child subcategory IDs.
  Set<String> categoryFamilyIds(String categoryId) {
    final ids = <String>{categoryId};
    for (final c in categories) {
      if (c.parentId == categoryId) ids.add(c.id);
    }
    return ids;
  }

  /// IDs of categories marked `excludeFromTotals`, plus any child subcategories
  /// whose parent category is excluded. Used strictly for Budgets and Daily
  /// Spendings.
  Set<String> get excludedCategoryIds {
    final excludedRoots = <String>{};
    final excluded = <String>{};
    for (final c in categories) {
      if (c.excludeFromTotals) {
        excluded.add(c.id);
        if (!c.isSubcategory) excludedRoots.add(c.id);
      }
    }
    if (excludedRoots.isNotEmpty) {
      for (final c in categories) {
        if (c.parentId != null && excludedRoots.contains(c.parentId)) {
          excluded.add(c.id);
        }
      }
    }
    return excluded;
  }

  /// Returns true if [catId] (or its parent category) is excluded from Budgets
  /// and Daily Spendings.
  bool isCategoryExcluded(String catId) =>
      excludedCategoryIds.contains(catId);

  /// Localizes a seeded default category or subcategory when its name still
  /// matches the original English default; preserves custom user-renamed names.
  static String localizeCategoryName(AppCategory cat, AppLocalizations loc) {
    final lower = cat.name.trim();
    switch (cat.id) {
      case 'food_exp':
        if (lower == 'Food & Dining') return loc.cat_food_exp;
      case 'transport':
        if (lower == 'Transport') return loc.cat_transport;
      case 'shopping':
        if (lower == 'Shopping') return loc.cat_shopping;
      case 'bills':
        if (lower == 'Bills & Utilities') return loc.cat_bills;
      case 'health':
        if (lower == 'Health') return loc.cat_health;
      case 'entertainment':
        if (lower == 'Entertainment') return loc.cat_entertainment;
      case 'education':
        if (lower == 'Education') return loc.cat_education;
      case 'personal':
        if (lower == 'Personal Care') return loc.cat_personal;
      case 'salary':
        if (lower == 'Salary') return loc.cat_salary;
      case 'freelance':
        if (lower == 'Freelance') return loc.cat_freelance;
      case 'investments':
        if (lower == 'Investments') return loc.cat_investments;
      case 'gifts':
        if (lower == 'Gifts') return loc.cat_gifts;
      case 'other_inc':
        if (lower == 'Other Income') return loc.cat_other_inc;
      case 'other_exp':
        if (lower == 'Other Expense') return loc.cat_other_exp;
      case 'sys_transfer':
        if (lower == 'Transfer') return loc.cat_sys_transfer;
      case 'sys_investment':
        if (lower == 'Investment') return loc.cat_sys_investment;
      case 'sub_food_exp_groceries':
        if (lower == 'Groceries') return loc.sub_groceries;
      case 'sub_food_exp_restaurants':
        if (lower == 'Restaurants') return loc.sub_restaurants;
      case 'sub_food_exp_delivery':
        if (lower == 'Delivery') return loc.sub_delivery;
      case 'sub_food_exp_coffee_tea':
        if (lower == 'Coffee & Tea') return loc.sub_coffee_tea;
      case 'sub_transport_fuel':
        if (lower == 'Fuel') return loc.sub_fuel;
      case 'sub_transport_public_transit':
        if (lower == 'Public Transit') return loc.sub_public_transit;
      case 'sub_transport_taxi_ride':
        if (lower == 'Taxi & Ride') return loc.sub_taxi_ride;
      case 'sub_transport_maintenance':
        if (lower == 'Maintenance') return loc.sub_maintenance;
      case 'sub_transport_parking_tolls':
        if (lower == 'Parking & Tolls') return loc.sub_parking_tolls;
      case 'sub_shopping_clothing':
        if (lower == 'Clothing') return loc.sub_clothing;
      case 'sub_shopping_electronics':
        if (lower == 'Electronics') return loc.sub_electronics;
      case 'sub_shopping_home_furniture':
        if (lower == 'Home & Furniture') return loc.sub_home_furniture;
      case 'sub_shopping_gifts':
        if (lower == 'Gifts') return loc.sub_gifts;
      case 'sub_bills_electricity':
        if (lower == 'Electricity') return loc.sub_electricity;
      case 'sub_bills_internet':
        if (lower == 'Internet') return loc.sub_internet;
      case 'sub_bills_water':
        if (lower == 'Water') return loc.sub_water;
      case 'sub_bills_phone':
        if (lower == 'Phone') return loc.sub_phone;
      case 'sub_health_medicine':
        if (lower == 'Medicine') return loc.sub_medicine;
      case 'sub_health_doctor':
        if (lower == 'Doctor') return loc.sub_doctor;
      case 'sub_entertainment_movies':
        if (lower == 'Movies') return loc.sub_movies;
      case 'sub_entertainment_games':
        if (lower == 'Games') return loc.sub_games;
      case 'sub_entertainment_subscriptions':
        if (lower == 'Subscriptions') return loc.sub_subscriptions;
    }
    return cat.name;
  }

  /// Instance convenience wrapper using active [AppLocalizations].
  String localizedCategoryName(AppCategory cat, [AppLocalizations? l10n]) =>
      localizeCategoryName(cat, l10n ?? ServiceLocalizations.current);

  /// Returns "Parent › Subcategory" for subcategories, or "Category" for roots.
  String categoryDisplayName(String categoryId,
      {String fallback = '', AppLocalizations? l10n}) {
    final loc = l10n ?? ServiceLocalizations.current;
    final cat = categoryById(categoryId);
    if (cat == null) return fallback;
    final catLabel = localizeCategoryName(cat, loc);
    if (cat.isSubcategory) {
      final parent = categoryById(cat.parentId!);
      if (parent != null) {
        return '${localizeCategoryName(parent, loc)} › $catLabel';
      }
    }
    return catLabel;
  }

  /// Seeds curated default subcategories under matching default parent categories.
  /// Returns the number of newly created subcategories.
  Future<int> seedDefaultSubcategories() async {
    return await _serializeMutation(() async {
      const defaults = <String, List<String>>{
        'food_exp': ['Groceries', 'Restaurants', 'Delivery', 'Coffee & Tea'],
        'transport': ['Fuel', 'Public Transit', 'Taxi & Ride', 'Maintenance', 'Parking & Tolls'],
        'shopping': ['Clothing', 'Electronics', 'Home & Furniture', 'Gifts'],
        'bills': ['Electricity', 'Internet', 'Water', 'Phone'],
        'health': ['Medicine', 'Doctor'],
        'entertainment': ['Movies', 'Games', 'Subscriptions'],
      };

      int added = 0;
      int nextOrder = categories.length;
      for (final entry in defaults.entries) {
        final parent = categories.where((c) => c.id == entry.key).firstOrNull;
        if (parent == null) continue;
        final existingNames = categories
            .where((c) => c.parentId == parent.id)
            .map((c) => c.name.toLowerCase())
            .toSet();
        for (final subName in entry.value) {
          if (existingNames.contains(subName.toLowerCase())) continue;
          final slug = subName.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '_');
          final sub = AppCategory(
            id: 'sub_${parent.id}_$slug',
            name: subName,
            type: parent.type,
            colorValue: parent.colorValue,
            iconCodePoint: 0,
            orderIndex: nextOrder++,
            parentId: parent.id,
          );
          await DBHelper.insertCategory(sub);
          added++;
        }
      }
      if (added > 0) {
        categories = await DBHelper.getCategories();
        notifyListeners();
      }
      return added;
    });
  }

  LendedPerson? personById(String id) =>
      lendedPeople.where((p) => p.id == id).firstOrNull;

  // ── Accounts ─────────────────────────────────────────────────────────
  bool toggleWidgetPin(String id) {
    final pins = List<String>.from(settings.pinnedWidgetAccountIds);
    if (pins.contains(id)) {
      pins.remove(id);
    } else {
      if (pins.length >= 3) return false;
      pins.add(id);
    }
    updateSetting('pinnedWidgetAccountIds', pins);
    return true;
  }

  Future<void> addAccount(Account a) async {
    await _serializeMutation(() async {
      await DBHelper.insertAccount(a);
      accounts = await DBHelper.getAccounts();
      if (a.type == 'credit' &&
          a.creditReminderEnabled &&
          settings.creditRemindersEnabled) {
        await CreditReminderService().scheduleReminder(a, leadDays: _leadDays);
      }
      notifyListeners();
      updateHomeWidgets();
      recordNetWorthSnapshot();
    });
  }

  Future<void> updateAccount(Account a) async {
    await _serializeMutation(() async {
      final old = accountById(a.id);
      final balanceDelta = old != null ? (a.balance - old.balance) : null;
      await DBHelper.updateAccount(a, balanceDelta: balanceDelta);
      accounts = await DBHelper.getAccounts();
      if (a.dontLinkToCard) {
        final linkedCards =
            accounts.where((acc) => acc.linkedAccountId == a.id).toList();
        for (final card in linkedCards) {
          await DBHelper.updateAccount(
            card.copyWith(clearLinkedAccount: true),
            balanceDelta: 0.0,
          );
        }
        if (linkedCards.isNotEmpty) {
          accounts = await DBHelper.getAccounts();
        }
      }
      if (a.type == 'credit') {
        await CreditReminderService().cancelReminder(a.id);
        if (a.creditReminderEnabled && settings.creditRemindersEnabled) {
          await CreditReminderService().scheduleReminder(a, leadDays: _leadDays);
        }
      }
      notifyListeners();
      updateHomeWidgets();
      recordNetWorthSnapshot();
    });
  }

  /// Resolves the balance-holding account id for mutations.
  /// Debit cards redirect balance mutations to their parent linked bank account.
  String balanceAccountIdFor(String accountId) {
    final acc = accountById(accountId);
    if (acc != null && acc.isDebit && acc.linkedAccountId != null && acc.linkedAccountId!.isNotEmpty) {
      return acc.linkedAccountId!;
    }
    return accountId;
  }

  String? getAccountDeletionBlockReason(String id, [AppLocalizations? l10n]) {
    final activeRecurring = recurring
        .where((r) => r.accountId == id || r.toAccountId == id)
        .length;
    if (activeRecurring > 0) {
      return l10n?.accounts_blockDeleteRecurring(activeRecurring) ??
          'Account has $activeRecurring active recurring payments. Please reassign or delete them first.';
    }
    final activeLoans = loans
        .where((l) => l.accountId == id || l.transferAccountId == id)
        .length;
    if (activeLoans > 0) {
      return l10n?.accounts_blockDeleteLoans(activeLoans) ??
          'Account has $activeLoans active loans. Please reassign or delete them first.';
    }
    final activeCerts =
        certificates.where((c) => c.accountId == id && !c.isSettled).length;
    if (activeCerts > 0) {
      return l10n?.accounts_blockDeleteCertificates(activeCerts) ??
          'Account has $activeCerts active certificates. Please redeem or delete them first.';
    }
    final activeLended =
        lended.where((l) => l.accountId == id && !l.isSettled).length;
    if (activeLended > 0) {
      return l10n?.accounts_blockDeleteLended(activeLended) ??
          'Account has $activeLended unsettled lend/borrow records. Please settle them first.';
    }
    final usedContribs =
        savingsContributions.where((s) => s.accountId == id).length;
    if (usedContribs > 0) {
      return l10n?.accounts_blockDeleteSavings(usedContribs) ??
          'Account is referenced by $usedContribs savings contributions. Please reassign or delete them first.';
    }
    final usedPresets = presets
        .where((p) => p.accountId == id || p.toAccountId == id)
        .length;
    if (usedPresets > 0) {
      return l10n?.accounts_blockDeletePresets(usedPresets) ??
          'Account is used by $usedPresets transaction presets. Please reassign or delete them first.';
    }
    final linkedCards = accounts.where((a) => a.linkedAccountId == id).length;
    if (linkedCards > 0) {
      return l10n?.accounts_blockDeleteCards(linkedCards) ??
          'Account is linked to $linkedCards cards. Please unlink or delete them first.';
    }
    return null;
  }

  Future<VoidCallback> deleteAccountWithUndo(String id) async {
    final a = accounts.firstWhere((acc) => acc.id == id);
    final txs = transactions.where((t) => t.accountId == id).toList();
    final txIds = txs.map((t) => t.id).toSet();
    final attachedSplits =
        splits.where((s) => txIds.contains(s.transactionId)).toList();
    final orphanedGroupIds = txs
        .map((t) => t.transferGroupId)
        .whereType<String>()
        .where((g) => g.isNotEmpty)
        .toSet();
    final counterpartTransferGroupIds = <String, String>{};
    final paidViaParentAccountIds = <String, String>{};
    for (final t in transactions) {
      if (t.accountId == id) continue;
      if (t.transferGroupId != null &&
          orphanedGroupIds.contains(t.transferGroupId)) {
        counterpartTransferGroupIds[t.id] = t.transferGroupId!;
      }
      if (t.paidViaAccountId == id) {
        paidViaParentAccountIds[t.id] = id;
      }
    }
    final wasPinnedInWidget = settings.pinnedWidgetAccountIds.contains(id);
    final shouldRescheduleCreditReminder = a.isCredit &&
        a.creditReminderEnabled &&
        a.dueDay != null &&
        a.balance < 0;

    await deleteAccount(id);

    return () async {
      await _serializeMutation(() async {
        await DBHelper.restoreAccountSnapshot(
          a,
          txs,
          attachedSplits,
          counterpartTransferGroupIds: counterpartTransferGroupIds,
          paidViaParentAccountIds: paidViaParentAccountIds,
        );
        accounts = [...accounts, a];
        final restoredExistingTxs = transactions.map((t) {
          final restoredGroup = counterpartTransferGroupIds[t.id];
          final restoredPaidVia = paidViaParentAccountIds[t.id];
          if (restoredGroup == null && restoredPaidVia == null) return t;
          return t.copyWith(
            transferGroupId: restoredGroup ?? t.transferGroupId,
            paidViaAccountId: restoredPaidVia ?? t.paidViaAccountId,
          );
        });
        final nextTxs = [...restoredExistingTxs, ...txs]
          ..sort((x, y) => y.date.compareTo(x.date));
        transactions = nextTxs;
        splits = [...splits, ...attachedSplits];
        _rebuildSplitsCache();
        if (wasPinnedInWidget && !settings.pinnedWidgetAccountIds.contains(id)) {
          settings.pinnedWidgetAccountIds = [
            ...settings.pinnedWidgetAccountIds,
            id,
          ];
          await _saveSettings(notify: false);
        }
        if (shouldRescheduleCreditReminder &&
            settings.creditRemindersEnabled) {
          try {
            await CreditReminderService()
                .scheduleReminder(a, leadDays: settings.reminderLeadDays);
          } catch (_) {}
        }
        notifyListeners();
        updateHomeWidgets();
        recordNetWorthSnapshot();
      });
    };
  }

  Future<void> deleteAccount(String id) async {
    await _serializeMutation(() async {
      await CreditReminderService().cancelReminder(id);
      await DBHelper.deleteAccountCascade(id);
      accounts = accounts.where((a) => a.id != id).toList();
      final removedTxs = transactions.where((t) => t.accountId == id).toList();
      final txIds = removedTxs.map((t) => t.id).toSet();
      final orphanedGroupIds = removedTxs
          .map((t) => t.transferGroupId)
          .whereType<String>()
          .where((g) => g.isNotEmpty)
          .toSet();
      transactions = transactions
          .where((t) => t.accountId != id)
          .map((t) {
            final clearTransfer = t.transferGroupId != null &&
                orphanedGroupIds.contains(t.transferGroupId);
            final clearPaidVia = t.paidViaAccountId == id;
            if (!clearTransfer && !clearPaidVia) return t;
            return AppTransaction(
              id: t.id,
              type: t.type,
              amount: t.amount,
              description: t.description,
              accountId: t.accountId,
              categoryId: t.categoryId,
              date: t.date,
              note: t.note,
              currency: t.currency,
              transferGroupId: clearTransfer ? null : t.transferGroupId,
              paidViaAccountId: clearPaidVia ? null : t.paidViaAccountId,
              certificateId: t.certificateId,
            );
          })
          .toList();
      splits = splits.where((s) => !txIds.contains(s.transactionId)).toList();
      _rebuildSplitsCache();

      if (settings.pinnedWidgetAccountIds.contains(id)) {
        settings.pinnedWidgetAccountIds =
            List<String>.from(settings.pinnedWidgetAccountIds)..remove(id);
        await _saveSettings(notify: false);
      }

      notifyListeners();
      updateHomeWidgets();
      recordNetWorthSnapshot();
    });
  }

  Future<void> _updateAccountBalance(String id, double delta) async {
    final targetId = balanceAccountIdFor(id);
    final acc = accountById(targetId);
    if (acc == null || acc.isGold || delta == 0) return;
    await DBHelper.applyBalanceDelta(targetId, delta);
    _patchAccountBalance(targetId, delta);
  }

  /// Calculates the billing cycle, statement balance, unbilled charges, and utilization for a credit card.
  CreditCardStatement getCreditCardStatement(Account acc) {
    assert(acc.type == 'credit', 'Account must be of type credit');

    final debt = acc.balance < 0 ? -acc.balance : 0.0;
    final isFullyPaid = debt <= 0.0;
    final limit = acc.creditLimit ?? 0.0;
    final availableCredit =
        limit > 0 ? (limit - debt).clamp(0.0, double.infinity) : 0.0;
    final utilization = limit > 0 ? (debt / limit) * 100.0 : 0.0;

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    DateTime? statementDate;
    DateTime? prevStatementDate;
    DateTime? dueDate;
    int? daysUntilDue;
    bool isDueSoon = false;
    bool isOverdue = false;

    if (acc.statementDay != null) {
      final sDay = acc.statementDay!;
      final daysInThisMonth = DateTime(now.year, now.month + 1, 0).day;
      final thisMonthStatement =
          DateTime(now.year, now.month, sDay.clamp(1, daysInThisMonth));

      if (today.isBefore(thisMonthStatement)) {
        // Latest closed statement was previous month
        final prevYear = now.month == 1 ? now.year - 1 : now.year;
        final prevMonth = now.month == 1 ? 12 : now.month - 1;
        final prevDays = DateTime(prevYear, prevMonth + 1, 0).day;
        statementDate = DateTime(prevYear, prevMonth, sDay.clamp(1, prevDays));

        final p2Year = prevMonth == 1 ? prevYear - 1 : prevYear;
        final p2Month = prevMonth == 1 ? 12 : prevMonth - 1;
        final p2Days = DateTime(p2Year, p2Month + 1, 0).day;
        prevStatementDate = DateTime(p2Year, p2Month, sDay.clamp(1, p2Days));
      } else {
        // Latest closed statement is this month
        statementDate = thisMonthStatement;

        final prevYear = now.month == 1 ? now.year - 1 : now.year;
        final prevMonth = now.month == 1 ? 12 : now.month - 1;
        final prevDays = DateTime(prevYear, prevMonth + 1, 0).day;
        prevStatementDate = DateTime(prevYear, prevMonth, sDay.clamp(1, prevDays));
      }
    } else {
      // Default statement period to start of calendar month
      statementDate = DateTime(now.year, now.month, 1);
      final prevYear = now.month == 1 ? now.year - 1 : now.year;
      final prevMonth = now.month == 1 ? 12 : now.month - 1;
      prevStatementDate = DateTime(prevYear, prevMonth, 1);
    }

    if (acc.dueDay != null) {
      final dDay = acc.dueDay!;
      final sDate = statementDate;
      final sYear = sDate.year;
      final sMonth = sDate.month;
      final sDays = DateTime(sYear, sMonth + 1, 0).day;
      final sameMonthDue = DateTime(sYear, sMonth, dDay.clamp(1, sDays));

      if (sameMonthDue.isAfter(sDate)) {
        dueDate = sameMonthDue;
      } else {
        final nYear = sMonth == 12 ? sYear + 1 : sYear;
        final nMonth = sMonth == 12 ? 1 : sMonth + 1;
        final nDays = DateTime(nYear, nMonth + 1, 0).day;
        dueDate = DateTime(nYear, nMonth, dDay.clamp(1, nDays));
      }

      daysUntilDue = dueDate.difference(today).inDays;
      isOverdue = daysUntilDue < 0 && debt > 0.0;
      isDueSoon = daysUntilDue >= 0 && daysUntilDue <= 5 && debt > 0.0;
    }

    // Isolate statement window vs unbilled post-statement charges (B11)
    double unbilledNetExpenses = 0.0;

    final cardTxs = transactions.where((t) => t.accountId == acc.id);
    final stmtEnd = DateTime(statementDate.year, statementDate.month,
        statementDate.day, 23, 59, 59, 999);

    for (final t in cardTxs) {
      if (t.isTransfer || t.isInvestment) continue;
      final sign = t.type == 'expense' ? 1.0 : -1.0;
      final amt = convertBetween(t.amount,
              t.currency.isEmpty ? acc.currency : t.currency, acc.currency) ??
          t.amount;
      final delta = amt * sign;

      if (t.date.isAfter(stmtEnd)) {
        unbilledNetExpenses += delta;
      }
    }

    double statementBalance = 0.0;
    double unbilledBalance = 0.0;

    if (isFullyPaid) {
      statementBalance = 0.0;
      unbilledBalance = 0.0;
    } else {
      unbilledBalance = unbilledNetExpenses.clamp(0.0, debt);
      // Statement balance includes both current-cycle net flow and any unpaid
      // remainder carried over from previous statements.
      statementBalance = (debt - unbilledBalance).clamp(0.0, debt);
    }

    double minPayment = 0.0;
    if (!isFullyPaid) {
      if (acc.minPaymentAmount != null && acc.minPaymentAmount! > 0) {
        minPayment = math.min(acc.minPaymentAmount!, debt);
      } else if (acc.minPaymentPercent != null &&
          acc.minPaymentPercent! > 0) {
        minPayment = math.min(
          math.max(debt * (acc.minPaymentPercent! / 100.0), 25.0),
          debt,
        );
      } else {
        minPayment = math.min(math.max(debt * 0.05, 25.0), debt);
      }
    }

    return CreditCardStatement(
      account: acc,
      statementDate: statementDate,
      previousStatementDate: prevStatementDate,
      dueDate: dueDate,
      statementBalance: statementBalance,
      unbilledBalance: unbilledBalance,
      totalOutstandingDebt: debt,
      creditLimit: limit,
      availableCredit: availableCredit,
      utilizationPercent: utilization,
      minPaymentAmount: minPayment,
      daysUntilDue: daysUntilDue,
      isDueSoon: isDueSoon,
      isOverdue: isOverdue,
      isFullyPaid: isFullyPaid,
    );
  }

  /// Settles a credit card bill from a funding account.
  /// [amount] is denominated in [cardAccount.currency]. When [fromAccount] has
  /// a different currency, converts [amount] into [fromAccount.currency] so the
  /// exact card debt amount is settled.
  Future<void> settleCreditCard({
    required Account cardAccount,
    required Account fromAccount,
    required double amount,
    String? note,
  }) async {
    assert(amount > 0, 'Payment amount must be greater than zero');
    final double fromAmount;
    final double? toAmount;
    if (fromAccount.currency == cardAccount.currency) {
      fromAmount = amount;
      toAmount = null;
    } else {
      if (exchangeRates.isEmpty) {
        throw const RatesUnavailableException();
      }
      final converted = convertBetween(
        amount,
        cardAccount.currency,
        fromAccount.currency,
      );
      if (converted == null) {
        throw const RatesUnavailableException();
      }
      fromAmount = converted;
      toAmount = amount;
    }

    await addTransfer(
      fromId: fromAccount.id,
      toId: cardAccount.id,
      fromAmount: fromAmount,
      toAmount: toAmount,
      note: note ?? 'Credit card bill payment — ${cardAccount.name}',
    );

    final refreshedCard = accountById(cardAccount.id);
    if (refreshedCard != null && refreshedCard.creditReminderEnabled) {
      await CreditReminderService().cancelReminder(refreshedCard.id);
      if (refreshedCard.balance < 0 && settings.creditRemindersEnabled) {
        await CreditReminderService().scheduleReminder(
          refreshedCard,
          leadDays: _leadDays,
        );
      }
    }
  }

  // ── Categories ────────────────────────────────────────────────────────
  Future<void> addCategory(AppCategory c) async {
    await _serializeMutation(() async {
      await DBHelper.insertCategory(c);
      categories = await DBHelper.getCategories();
      notifyListeners();
    });
  }

  Future<void> updateCategory(AppCategory c) async {
    await _serializeMutation(() async {
      await DBHelper.updateCategory(c);
      categories = await DBHelper.getCategories();
      notifyListeners();
    });
  }

  Future<void> deleteCategory(String id) async {
    await _serializeMutation(() async {
      await DBHelper.deleteCategory(id);
      categories = await DBHelper.getCategories();
      notifyListeners();
    });
  }

  // ── Transactions ──────────────────────────────────────────────────────

  // Resolves the effective currency of transaction [t]: explicit [t.currency],
  // else the source/balance account's currency, else the global app currency.
  String txCurrency(AppTransaction t) {
    if (t.currency.isNotEmpty) return t.currency;
    final srcAcc = accountById(t.paidViaAccountId ?? t.accountId) ??
        accountById(balanceAccountIdFor(t.accountId));
    return srcAcc?.currency ?? settings.currency;
  }

  // Computes the signed balance delta in the balance-holding account's currency.
  // When [requireRates] is true, throws [RatesUnavailableException] if a
  // cross-currency conversion is required while [exchangeRates] is unavailable.
  double _txDelta(
    AppTransaction t, {
    bool reverse = false,
    bool requireRates = false,
  }) {
    final balAccId = balanceAccountIdFor(t.accountId);
    final balAcc = accountById(balAccId);
    final accCurrency = balAcc?.currency ?? settings.currency;
    final effTxCurrency = txCurrency(t);

    double amount = t.amount;
    if (effTxCurrency != accCurrency) {
      if (exchangeRates.isEmpty) {
        if (requireRates) throw const RatesUnavailableException();
      } else {
        final converted =
            _erService.convert(amount, effTxCurrency, accCurrency, exchangeRates);
        if (converted == null) {
          if (requireRates) throw const RatesUnavailableException();
        } else {
          amount = converted;
        }
      }
    }
    final sign = t.type == 'income' ? 1.0 : -1.0;
    return (reverse ? -sign : sign) * amount;
  }

  void _patchAccountBalance(String accountId, double delta) {
    final idx = accounts.indexWhere((a) => a.id == accountId);
    if (idx != -1) {
      final a = accounts[idx];
      if (a.isGold) return;
      final next = List<Account>.from(accounts);
      next[idx] = a.copyWith(balance: a.balance + delta);
      accounts = next;
    }
  }

  void _insertTransactionInMemory(AppTransaction t) {
    final next = List<AppTransaction>.from(transactions);
    next.add(t);
    next.sort((a, b) => b.date.compareTo(a.date));
    transactions = next;
  }

  void _updateTransactionInMemory(AppTransaction t) {
    final next = List<AppTransaction>.from(transactions);
    final idx = next.indexWhere((existing) => existing.id == t.id);
    if (idx != -1) {
      next[idx] = t;
      next.sort((a, b) => b.date.compareTo(a.date));
      transactions = next;
    } else {
      _insertTransactionInMemory(t);
    }
  }

  Future<void> addTransaction(
    AppTransaction t, {
    List<TransactionSplit>? splits,
  }) async {
    await _serializeMutation(() async {
      final delta = _txDelta(t, requireRates: true);
      final balanceAccountId = balanceAccountIdFor(t.accountId);
      final normalizedCurrency = txCurrency(t);
      final txToSave = balanceAccountId != t.accountId
          ? t.copyWith(
              accountId: balanceAccountId,
              paidViaAccountId: t.paidViaAccountId ?? t.accountId,
              currency: normalizedCurrency,
            )
          : (t.currency.isEmpty ? t.copyWith(currency: normalizedCurrency) : t);

      await DBHelper.applyTransactionWithBalance(txToSave, delta);
      if (splits != null) {
        await DBHelper.saveTransactionSplits(txToSave.id, splits);
        this.splits = await DBHelper.getAllSplits();
        _rebuildSplitsCache();
      }

      _patchAccountBalance(balanceAccountId, delta);
      _insertTransactionInMemory(txToSave);

      notifyListeners();
      await _checkBudgetAlert(txToSave);
      updateHomeWidgets();
      recordNetWorthSnapshot();
    });
  }

  Future<void> updateTransaction(
    AppTransaction updated,
    AppTransaction original, {
    List<TransactionSplit>? splits,
  }) async {
    await _serializeMutation(() async {
      final oldBalanceAccId = balanceAccountIdFor(original.accountId);
      final newBalanceAccId = balanceAccountIdFor(updated.accountId);
      final normalizedCurrency = txCurrency(updated);
      final origNormalizedCurrency = txCurrency(original);

      final balanceInputsUnchanged = original.amount == updated.amount &&
          original.type == updated.type &&
          oldBalanceAccId == newBalanceAccId &&
          origNormalizedCurrency == normalizedCurrency;

      final double oldDelta =
          balanceInputsUnchanged ? 0.0 : _txDelta(original, reverse: true);
      final double newDelta =
          balanceInputsUnchanged ? 0.0 : _txDelta(updated, requireRates: true);

      // Enforce 'sys_transfer' and preserve transferGroupId on transfer legs.
      final isTransferTx = original.isTransfer || updated.isTransfer;
      final enforcedUpdated = isTransferTx
          ? updated.copyWith(
              categoryId: 'sys_transfer',
              transferGroupId: original.transferGroupId ?? updated.transferGroupId,
            )
          : updated;

      final txToSave = newBalanceAccId != enforcedUpdated.accountId
          ? enforcedUpdated.copyWith(
              accountId: newBalanceAccId,
              paidViaAccountId:
                  enforcedUpdated.paidViaAccountId ?? enforcedUpdated.accountId,
              currency: normalizedCurrency,
            )
          : (enforcedUpdated.currency.isEmpty
              ? enforcedUpdated.copyWith(currency: normalizedCurrency)
              : enforcedUpdated);

      await DBHelper.applyTransactionEdit(
        updated: txToSave,
        oldAccountId: oldBalanceAccId,
        oldDelta: oldDelta,
        newAccountId: newBalanceAccId,
        newDelta: newDelta,
      );
      if (splits != null) {
        await DBHelper.saveTransactionSplits(txToSave.id, splits);
        this.splits = await DBHelper.getAllSplits();
        _rebuildSplitsCache();
      }

      if (oldBalanceAccId == newBalanceAccId) {
        _patchAccountBalance(oldBalanceAccId, oldDelta + newDelta);
      } else {
        _patchAccountBalance(oldBalanceAccId, oldDelta);
        _patchAccountBalance(newBalanceAccId, newDelta);
      }

      _updateTransactionInMemory(txToSave);
      notifyListeners();
      await _checkBudgetAlert(txToSave);
      updateHomeWidgets();
      recordNetWorthSnapshot();
    });
  }

  final Set<String> _alertedBudgetPeriods = {};

  // Keys budget alert deduplication off the exact period start date (C7).
  String _budgetPeriodKey(Budget b, [DateTime? referenceDate]) {
    final start = getCurrentPeriodStart(b, referenceDate);
    return '${b.id}_${start.year}_${start.month}_${start.day}';
  }

  Future<void> _checkBudgetAlert(AppTransaction t) async {
    if (!settings.budgetAlertsEnabled) return;
    if (t.type != 'expense' || t.isTransfer || t.isInvestment) return;

    final excludedIds = excludedCategoryIds;
    final candidateCatIds = <String>{};
    if (isTransactionSplit(t.id)) {
      for (final s in getSplits(t.id)) {
        if (excludedIds.contains(s.categoryId)) continue;
        candidateCatIds.add(s.categoryId);
        final parentId = categoryById(s.categoryId)?.parentId;
        if (parentId != null &&
            parentId.isNotEmpty &&
            !excludedIds.contains(parentId)) {
          candidateCatIds.add(parentId);
        }
      }
    } else {
      if (excludedIds.contains(t.categoryId)) return;
      candidateCatIds.add(t.categoryId);
      final parentId = categoryById(t.categoryId)?.parentId;
      if (parentId != null &&
          parentId.isNotEmpty &&
          !excludedIds.contains(parentId)) {
        candidateCatIds.add(parentId);
      }
    }

    for (final catId in candidateCatIds) {
      final b = budgetForCategory(catId);
      if (b == null) continue;
      final allowance = budgetEffectiveAllowance(b);
      final spent = budgetSpent(b);
      final threshold = settings.budgetAlertThreshold.clamp(1, 100);
      final crossed = allowance > 0 && (spent / allowance * 100.0) >= threshold;
      if (!crossed) continue;
      final tier = spent > allowance ? 100 : threshold;
      final pKey = '${_budgetPeriodKey(b)}_$tier';
      if (_alertedBudgetPeriods.contains(pKey)) continue;
      final cat = categoryById(catId);
      if (cat == null) continue;
      _alertedBudgetPeriods.add(pKey);
      await _budgetNotif.showBudgetExceeded(
        b,
        cat.copyWith(name: categoryDisplayName(cat.id)),
        spent,
        allowance,
        threshold,
      );
    }
  }

  Future<void> deleteTransaction(String id) async {
    await _serializeMutation(() async {
      final t = transactions.where((x) => x.id == id).firstOrNull;
      if (t != null) {
        if (t.transferGroupId != null && t.transferGroupId!.isNotEmpty) {
          final pair = transactions
              .where((tx) => tx.transferGroupId == t.transferGroupId)
              .toList();
          for (final member in pair) {
            final delta = _txDelta(member, reverse: true);
            final balAccId = balanceAccountIdFor(member.accountId);
            await DBHelper.applyDeleteTransactionWithBalance(
                member.id, balAccId, delta);
            _patchAccountBalance(balAccId, delta);
            _splitsByTxId.remove(member.id);
          }
          final pairIds = pair.map((m) => m.id).toSet();
          splits = splits.where((s) => !pairIds.contains(s.transactionId)).toList();
          transactions = transactions
              .where((tx) => tx.transferGroupId != t.transferGroupId)
              .toList();
          notifyListeners();
          updateHomeWidgets();
          recordNetWorthSnapshot();
          return;
        }

        final delta = _txDelta(t, reverse: true);
        final balAccId = balanceAccountIdFor(t.accountId);
        await DBHelper.applyDeleteTransactionWithBalance(
            t.id, balAccId, delta);
        _patchAccountBalance(balAccId, delta);
      } else {
        await DBHelper.deleteTransaction(id);
      }

      splits = splits.where((s) => s.transactionId != id).toList();
      _splitsByTxId.remove(id);
      transactions = transactions.where((tx) => tx.id != id).toList();
      notifyListeners();
      updateHomeWidgets();
      recordNetWorthSnapshot();
    });
  }

  Future<AppTransaction?> addTransfer({
    required String fromId,
    required String toId,
    required double fromAmount,
    double? toAmount,
    String note = '',
    String? title,
    DateTime? date,
  }) async {
    if (fromId == toId || fromAmount <= 0) return null;
    return await _serializeMutation<AppTransaction?>(() async {
      final effFromId = balanceAccountIdFor(fromId);
      final effToId = balanceAccountIdFor(toId);
      if (effFromId == effToId) return null;

      final fromAcc = accountById(effFromId);
      final toAcc   = accountById(effToId);
      final fromCurrency = fromAcc?.currency ?? settings.currency;
      final toCurrency   = toAcc?.currency   ?? settings.currency;

      final double creditAmount;
      if (toAmount != null && toAmount > 0) {
        creditAmount = toAmount;
      } else if (fromCurrency == toCurrency) {
        creditAmount = fromAmount;
      } else {
        if (exchangeRates.isEmpty) {
          throw const RatesUnavailableException();
        }
        final converted = convertBetween(fromAmount, fromCurrency, toCurrency);
        if (converted == null) {
          throw const RatesUnavailableException();
        }
        creditAmount = converted;
      }

      final txDate = date ?? DateTime.now();
      const catId = 'sys_transfer';
      final transferGroupId = newId();
      final cleanTitle = title?.trim() ?? '';
      final outDesc = cleanTitle.isNotEmpty
          ? '$cleanTitle (Transfer out)'
          : 'Transfer out';
      final inDesc = cleanTitle.isNotEmpty
          ? '$cleanTitle (Transfer in)'
          : 'Transfer in';

      final debit = AppTransaction(
        id: newId(),
        type: 'expense',
        amount: fromAmount,
        description: outDesc,
        accountId: effFromId,
        paidViaAccountId: effFromId != fromId ? fromId : null,
        categoryId: catId,
        date: txDate,
        note: note,
        currency: fromCurrency,
        transferGroupId: transferGroupId,
      );
      final credit = AppTransaction(
        id: newId(),
        type: 'income',
        amount: creditAmount,
        description: inDesc,
        accountId: effToId,
        paidViaAccountId: effToId != toId ? toId : null,
        categoryId: catId,
        date: txDate,
        note: note,
        currency: toCurrency,
        transferGroupId: transferGroupId,
      );

      await DBHelper.applyTransferWithBalances(
        debit,
        credit,
        -fromAmount,
        creditAmount,
      );

      _patchAccountBalance(effFromId, -fromAmount);
      _patchAccountBalance(effToId, creditAmount);
      _insertTransactionInMemory(debit);
      _insertTransactionInMemory(credit);

      notifyListeners();
      updateHomeWidgets();
      recordNetWorthSnapshot();
      return debit;
    });
  }

  /// Atomically edits both legs of an existing transfer group.
  Future<void> updateTransfer({
    required String transferGroupId,
    required String fromId,
    required String toId,
    required double fromAmount,
    double? toAmount,
    String note = '',
    String? title,
    DateTime? date,
  }) async {
    if (fromId == toId || fromAmount <= 0) return;
    await _serializeMutation(() async {
      // Validate distinct balance-holding accounts and exchange rates BEFORE
      // deleting old transfer legs or mutating balances.
      final effFromId = balanceAccountIdFor(fromId);
      final effToId = balanceAccountIdFor(toId);
      if (effFromId == effToId) return;

      final fromAcc = accountById(effFromId);
      final toAcc = accountById(effToId);
      final fromCurrency = fromAcc?.currency ?? settings.currency;
      final toCurrency = toAcc?.currency ?? settings.currency;

      final double creditAmount;
      if (toAmount != null && toAmount > 0) {
        creditAmount = toAmount;
      } else if (fromCurrency == toCurrency) {
        creditAmount = fromAmount;
      } else {
        if (exchangeRates.isEmpty) throw const RatesUnavailableException();
        final converted = convertBetween(fromAmount, fromCurrency, toCurrency);
        if (converted == null) throw const RatesUnavailableException();
        creditAmount = converted;
      }

      final oldLegs = transactions
          .where((t) => t.transferGroupId == transferGroupId)
          .toList();
      for (final leg in oldLegs) {
        final revDelta = _txDelta(leg, reverse: true);
        final balAccId = balanceAccountIdFor(leg.accountId);
        await DBHelper.applyDeleteTransactionWithBalance(
            leg.id, balAccId, revDelta);
        _patchAccountBalance(balAccId, revDelta);
      }
      transactions = transactions
          .where((t) => t.transferGroupId != transferGroupId)
          .toList();

      final txDate = date ?? DateTime.now();
      final cleanTitle = title?.trim() ?? '';
      final debit = AppTransaction(
        id: newId(),
        type: 'expense',
        amount: fromAmount,
        description: cleanTitle.isNotEmpty
            ? '$cleanTitle (Transfer out)'
            : 'Transfer out',
        accountId: effFromId,
        paidViaAccountId: effFromId != fromId ? fromId : null,
        categoryId: 'sys_transfer',
        date: txDate,
        note: note,
        currency: fromCurrency,
        transferGroupId: transferGroupId,
      );
      final credit = AppTransaction(
        id: newId(),
        type: 'income',
        amount: creditAmount,
        description: cleanTitle.isNotEmpty
            ? '$cleanTitle (Transfer in)'
            : 'Transfer in',
        accountId: effToId,
        paidViaAccountId: effToId != toId ? toId : null,
        categoryId: 'sys_transfer',
        date: txDate,
        note: note,
        currency: toCurrency,
        transferGroupId: transferGroupId,
      );

      await DBHelper.applyTransferWithBalances(
        debit,
        credit,
        -fromAmount,
        creditAmount,
      );
      _patchAccountBalance(effFromId, -fromAmount);
      _patchAccountBalance(effToId, creditAmount);
      _insertTransactionInMemory(debit);
      _insertTransactionInMemory(credit);
      notifyListeners();
      updateHomeWidgets();
      recordNetWorthSnapshot();
    });
  }

  // ── Presets ───────────────────────────────────────────────────────────
  Future<void> addPreset(TransactionPreset p) async {
    await _serializeMutation(() async {
      await DBHelper.insertPreset(p);
      presets = await DBHelper.getPresets();
      notifyListeners();
    });
  }

  Future<void> updatePreset(TransactionPreset p) async {
    await _serializeMutation(() async {
      await DBHelper.updatePreset(p);
      presets = await DBHelper.getPresets();
      notifyListeners();
    });
  }

  Future<void> deletePreset(String id) async {
    await _serializeMutation(() async {
      await DBHelper.deletePreset(id);
      presets = presets.where((p) => p.id != id).toList();
      notifyListeners();
    });
  }

  /// 1-Tap Log a Transaction or Transfer from a Preset for the current time.
  Future<AppTransaction> logPreset(TransactionPreset preset) async {
    if (preset.isTransfer) {
      if (preset.toAccountId == null || preset.toAccountId!.isEmpty) {
        throw const FormatException('Transfer preset has no destination account.');
      }
      final debit = await addTransfer(
        fromId: preset.accountId,
        toId: preset.toAccountId!,
        fromAmount: preset.amount,
        toAmount: preset.toAmount,
        note: preset.note,
        title: preset.title,
      );
      if (debit == null) {
        throw const FormatException('Invalid transfer preset accounts or amount.');
      }
      return debit;
    }

    final acc = accountById(preset.accountId);
    final accCurrency = acc?.currency ?? settings.currency;
    final storeCurrency = preset.currency == accCurrency ? '' : preset.currency;

    final tx = AppTransaction(
      id: newId(),
      type: preset.type,
      amount: preset.amount,
      description: preset.title,
      accountId: preset.accountId,
      categoryId: preset.categoryId,
      date: DateTime.now(),
      note: preset.note,
      currency: storeCurrency,
    );

    await addTransaction(tx);
    return tx;
  }

  // ── Splits ────────────────────────────────────────────────────────────
  void _rebuildSplitsCache() {
    _splitsByTxId = {};
    for (final s in splits) {
      _splitsByTxId.putIfAbsent(s.transactionId, () => []).add(s);
    }
  }

  bool isTransactionSplit(String txId) =>
      _splitsByTxId.containsKey(txId) && _splitsByTxId[txId]!.isNotEmpty;

  List<TransactionSplit> getSplits(String txId) =>
      _splitsByTxId[txId] ?? const [];

  Future<List<TransactionSplit>> getSplitsForTransaction(String transactionId) =>
      DBHelper.getSplitsForTransaction(transactionId);

  Future<void> saveTransactionSplits(
      String transactionId, List<TransactionSplit> newSplits) async {
    await _serializeMutation(() async {
      await DBHelper.saveTransactionSplits(transactionId, newSplits);
      splits = await DBHelper.getAllSplits();
      _rebuildSplitsCache();
      notifyListeners();
    });
  }

  // ── Recurring ─────────────────────────────────────────────────────────
  String _recurringCurrency(RecurringPayment r) =>
      accountById(r.accountId)?.currency ?? settings.currency;

  Future<void> addRecurring(RecurringPayment r) async {
    await _serializeMutation(() async {
      _blockedAutoPayIds.remove(r.id);
      await DBHelper.insertRecurring(r);
      recurring = await DBHelper.getRecurring();
      notifyListeners();
      if (r.reminderEnabled &&
          !r.isPaused &&
          !r.isEnded &&
          !r.isInstallmentEnded &&
          settings.recurringRemindersEnabled) {
        await _notif.scheduleReminder(
          r,
          _recurringCurrency(r),
          leadDays: _leadDays,
        );
      }
      if (r.autoPayEnabled && !r.isPaused) {
        await checkAndProcessAutoPay();
      }
      scheduleNextAutoPayTimer();
    });
  }

  Future<void> updateRecurring(RecurringPayment r) async {
    await _serializeMutation(() async {
      _blockedAutoPayIds.remove(r.id);
      await _notif.cancelReminder(r.id);
      await DBHelper.updateRecurring(r);
      recurring = await DBHelper.getRecurring();
      notifyListeners();
      if (r.reminderEnabled &&
          !r.isPaused &&
          !r.isEnded &&
          !r.isInstallmentEnded &&
          settings.recurringRemindersEnabled) {
        await _notif.scheduleReminder(
          r,
          _recurringCurrency(r),
          leadDays: _leadDays,
        );
      }
      if (r.autoPayEnabled && !r.isPaused) {
        await checkAndProcessAutoPay();
      }
      scheduleNextAutoPayTimer();
    });
  }

  /// Pauses or resumes a recurring payment/installment, cancelling reminders
  /// while paused and rescheduling them on resume.
  Future<void> toggleRecurringPaused(String id) async {
    await _serializeMutation(() async {
      final idx = recurring.indexWhere((item) => item.id == id);
      if (idx == -1) return;
      final current = recurring[idx];
      final updated = current.copyWith(isPaused: !current.isPaused);
      _blockedAutoPayIds.remove(id);
      await DBHelper.updateRecurring(updated);
      final nextRec = List<RecurringPayment>.from(recurring);
      nextRec[idx] = updated;
      recurring = nextRec;
      await _notif.cancelReminder(id);
      if (!updated.isPaused &&
          updated.reminderEnabled &&
          !updated.isEnded &&
          !updated.isInstallmentEnded &&
          settings.recurringRemindersEnabled) {
        await _notif.scheduleReminder(
          updated,
          _recurringCurrency(updated),
          leadDays: _leadDays,
        );
      }
      notifyListeners();
      scheduleNextAutoPayTimer();
    });
  }

  Future<void> deleteRecurring(String id) async {
    await _serializeMutation(() async {
      _blockedAutoPayIds.remove(id);
      await _notif.cancelReminder(id);
      await DBHelper.deleteRecurring(id);
      await DBHelper.deleteRecurringHistoryFor(id);
      _historyCache.remove(id);
      recurring = await DBHelper.getRecurring();
      recurringHistoryCount = await DBHelper.getRecurringHistoryCount();
      notifyListeners();
      scheduleNextAutoPayTimer();
    });
  }

  Future<MarkPaidResult> markRecurringPaid(
    RecurringPayment r, {
    DateTime? occurrenceDate,
    double? overrideAmount,
  }) async {
    return await _serializeMutation<MarkPaidResult>(() async {
      if (r.isEnded || r.isInstallmentEnded) return const MarkPaidResult();
      final effectiveDate = occurrenceDate ?? r.nextDate;
      final effectiveAmount =
          (overrideAmount != null && overrideAmount > 0)
              ? overrideAmount
              : r.amount;
      // Idempotency guard (B10): skip if this cycle date was already paid (e.g. by auto-pay)
      final processor = RecurringPaymentProcessor(AppDatabase.instance);
      if (await processor.hasHistoryForDate(r.id, effectiveDate, action: 'paid')) {
        return const MarkPaidResult();
      }

      final txDate = occurrenceDate ?? DateTime.now();
      final String linkedTxId;
      if (r.isTransfer) {
        if (r.toAccountId == null || r.toAccountId!.isEmpty) {
          return const MarkPaidResult();
        }
        final scaledToAmount = (r.toAmount != null &&
                r.toAmount! > 0 &&
                r.amount > 0 &&
                effectiveAmount != r.amount)
            ? r.toAmount! * (effectiveAmount / r.amount)
            : r.toAmount;
        final debit = await addTransfer(
          fromId: r.accountId,
          toId: r.toAccountId!,
          fromAmount: effectiveAmount,
          toAmount: scaledToAmount,
          note: r.notes,
          title: r.name,
          date: txDate,
        );
        if (debit == null) return const MarkPaidResult();
        linkedTxId = debit.id;
      } else {
        final t = AppTransaction(
          id: newId(),
          type: r.paymentType,
          amount: effectiveAmount,
          description: '${r.name} (recurring)',
          accountId: r.accountId,
          categoryId: r.categoryId,
          date: txDate,
        );
        await addTransaction(t);
        linkedTxId = t.id;
      }

      final updated = r.copyWith(
        nextDate: r.calcNextDate(),
        paidPayments: r.paidPayments + 1,
      );
      final completedInstallment =
          updated.isInstallment && updated.isInstallmentEnded;

      if (completedInstallment) {
        final prevHistory = await getHistoryFor(r.id);
        final priorPaid = prevHistory
            .where((h) => h.action == 'paid')
            .fold<double>(0.0, (s, h) => s + h.amount);
        await _notif.cancelReminder(r.id);
        await DBHelper.deleteRecurring(r.id);
        await DBHelper.deleteRecurringHistoryFor(r.id);
        _historyCache.remove(r.id);
        _blockedAutoPayIds.remove(r.id);
        recurring = recurring.where((item) => item.id != r.id).toList();
        recurringHistoryCount = await DBHelper.getRecurringHistoryCount();
        notifyListeners();
        scheduleNextAutoPayTimer();
        final catColor = categoryById(r.categoryId)?.colorValue ?? kSuccessColorValue;
        final totalCount = r.totalPayments ?? updated.paidPayments;
        final celebration = CompletedInstallmentCelebration(
          recurringId: r.id,
          name: r.name,
          totalPaid: priorPaid + effectiveAmount,
          totalPayments: totalCount,
          currency: _recurringCurrency(r),
          categoryColorValue: catColor,
          completedAt: DateTime.now(),
        );
        Future<void> undoFinal() async {
          await _serializeMutation(() async {
            if (linkedTxId.isNotEmpty &&
                transactions.any((tx) => tx.id == linkedTxId)) {
              await deleteTransaction(linkedTxId);
            }
            await DBHelper.insertRecurring(r);
            for (final h in prevHistory) {
              await DBHelper.insertRecurringHistory(h);
            }
            _historyCache.remove(r.id);
            recurring = await DBHelper.getRecurring();
            recurringHistoryCount = await DBHelper.getRecurringHistoryCount();
            _bumpDataRevision();
            if (r.reminderEnabled &&
                !r.isPaused &&
                settings.recurringRemindersEnabled) {
              await _notif.scheduleReminder(
                r,
                _recurringCurrency(r),
                leadDays: _leadDays,
              );
            }
            notifyListeners();
            scheduleNextAutoPayTimer();
          });
        }
        return MarkPaidResult(celebration: celebration, undo: undoFinal);
      }

      final entry = await _recordHistory(
        r,
        'paid',
        date: effectiveDate,
        amount: effectiveAmount,
        transactionId: linkedTxId,
      );
      await DBHelper.updateRecurring(updated);
      final idx = recurring.indexWhere((item) => item.id == r.id);
      if (idx != -1) {
        final nextRec = List<RecurringPayment>.from(recurring);
        nextRec[idx] = updated;
        recurring = nextRec;
      }
      notifyListeners();
      await _notif.cancelReminder(r.id);
      if (updated.reminderEnabled &&
          !updated.isPaused &&
          !updated.isEnded &&
          settings.recurringRemindersEnabled) {
        await _notif.scheduleReminder(
          updated,
          _recurringCurrency(updated),
          leadDays: _leadDays,
        );
      }
      scheduleNextAutoPayTimer();
      return MarkPaidResult(
        undo: () => undoPaidRecurring(updated, entry),
      );
    });
  }

  /// Reverts a paid recurring occurrence: deletes the linked transaction (or
  /// both legs of a transfer) if still present, removes [paidEntry] from
  /// history, restores [nextDate], decrements [paidPayments], and reschedules
  /// reminders.
  Future<bool> undoPaidRecurring(
    RecurringPayment r,
    RecurringHistoryEntry paidEntry,
  ) async {
    return await _serializeMutation<bool>(() async {
      if (paidEntry.action != 'paid') return false;
      final txId = paidEntry.transactionId;
      if (txId != null &&
          txId.isNotEmpty &&
          transactions.any((tx) => tx.id == txId)) {
        await deleteTransaction(txId);
      }
      await DBHelper.deleteRecurringHistoryEntry(paidEntry.id);
      _historyCache.remove(r.id);

      final entryDateOnly = DateTime(
        paidEntry.date.year,
        paidEntry.date.month,
        paidEntry.date.day,
      );
      final currentNextOnly = DateTime(
        r.nextDate.year,
        r.nextDate.month,
        r.nextDate.day,
      );
      final restoredNext = currentNextOnly.isBefore(entryDateOnly)
          ? currentNextOnly
          : entryDateOnly;

      final reverted = r.copyWith(
        nextDate: restoredNext,
        paidPayments: (r.paidPayments - 1).clamp(0, r.totalPayments ?? 1 << 30),
      );
      await DBHelper.updateRecurring(reverted);

      transactions = await DBHelper.getTransactions();
      accounts = await DBHelper.getAccounts();
      recurring = await DBHelper.getRecurring();
      _historyCache.remove(r.id);
      recurringHistoryCount = await DBHelper.getRecurringHistoryCount();
      _bumpDataRevision();

      await _notif.cancelReminder(reverted.id);
      if (reverted.reminderEnabled &&
          !reverted.isPaused &&
          !reverted.isEnded &&
          settings.recurringRemindersEnabled) {
        await _notif.scheduleReminder(
          reverted,
          _recurringCurrency(reverted),
          leadDays: _leadDays,
        );
      }
      notifyListeners();
      scheduleNextAutoPayTimer();
      updateHomeWidgets();
      return true;
    });
  }

  Future<SkipRecurringResult> skipNextRecurring(
    RecurringPayment r,
  ) async {
    return await _serializeMutation<SkipRecurringResult>(() async {
      if (r.isEnded || r.isInstallmentEnded) {
        return const SkipRecurringResult();
      }
      final processor = RecurringPaymentProcessor(AppDatabase.instance);
      if (await processor.hasHistoryForDate(r.id, r.nextDate)) {
        return const SkipRecurringResult();
      }

      final updated = r.copyWith(
        nextDate: r.calcNextDate(),
        paidPayments: r.paidPayments + 1,
      );
      final completedInstallment =
          updated.isInstallment && updated.isInstallmentEnded;

      if (completedInstallment) {
        final prevHistory = await getHistoryFor(r.id);
        final actualPaidTotal = prevHistory
            .where((h) => h.action == 'paid')
            .fold<double>(0.0, (s, h) => s + h.amount);
        await _notif.cancelReminder(r.id);
        await DBHelper.deleteRecurring(r.id);
        await DBHelper.deleteRecurringHistoryFor(r.id);
        _historyCache.remove(r.id);
        _blockedAutoPayIds.remove(r.id);
        recurring = recurring.where((item) => item.id != r.id).toList();
        recurringHistoryCount = await DBHelper.getRecurringHistoryCount();
        notifyListeners();
        scheduleNextAutoPayTimer();
        final catColor = categoryById(r.categoryId)?.colorValue ?? kSuccessColorValue;
        final totalCount = r.totalPayments ?? updated.paidPayments;
        final celebration = CompletedInstallmentCelebration(
          recurringId: r.id,
          name: r.name,
          totalPaid: actualPaidTotal,
          totalPayments: totalCount,
          currency: _recurringCurrency(r),
          categoryColorValue: catColor,
          completedAt: DateTime.now(),
        );
        Future<void> undoFinal() async {
          await _serializeMutation(() async {
            await DBHelper.insertRecurring(r);
            for (final h in prevHistory) {
              await DBHelper.insertRecurringHistory(h);
            }
            _historyCache.remove(r.id);
            recurring = await DBHelper.getRecurring();
            recurringHistoryCount = await DBHelper.getRecurringHistoryCount();
            if (r.reminderEnabled &&
                !r.isPaused &&
                settings.recurringRemindersEnabled) {
              await _notif.scheduleReminder(
                r,
                _recurringCurrency(r),
                leadDays: _leadDays,
              );
            }
            notifyListeners();
            scheduleNextAutoPayTimer();
          });
        }
        return SkipRecurringResult(celebration: celebration, undo: undoFinal);
      }

      final entry = RecurringHistoryEntry(
        id: newId(),
        recurringId: r.id,
        amount: r.amount,
        currency: _recurringCurrency(r),
        action: 'skipped',
        date: r.nextDate,
      );
      await DBHelper.insertRecurringHistory(entry);
      _historyCache.remove(r.id);
      recurringHistoryCount++;
      await DBHelper.updateRecurring(updated);
      final idx = recurring.indexWhere((item) => item.id == r.id);
      if (idx != -1) {
        final nextRec = List<RecurringPayment>.from(recurring);
        nextRec[idx] = updated;
        recurring = nextRec;
      }
      notifyListeners();
      await _notif.cancelReminder(r.id);
      if (updated.reminderEnabled &&
          !updated.isPaused &&
          !updated.isEnded &&
          settings.recurringRemindersEnabled) {
        await _notif.scheduleReminder(
          updated,
          _recurringCurrency(updated),
          leadDays: _leadDays,
        );
      }
      scheduleNextAutoPayTimer();
      return SkipRecurringResult(
        undo: () => undoSkippedRecurring(updated, entry),
      );
    });
  }

  /// Reverts a skipped recurring occurrence: removes [skippedEntry] from history,
  /// restores [nextDate] to the skipped date, decrements [paidPayments], and
  /// reschedules reminders.
  Future<void> undoSkippedRecurring(
    RecurringPayment r,
    RecurringHistoryEntry skippedEntry,
  ) async {
    await _serializeMutation(() async {
      await DBHelper.deleteRecurringHistoryEntry(skippedEntry.id);
      _historyCache.remove(r.id);
      final reverted = r.copyWith(
        nextDate: DateTime(
          skippedEntry.date.year,
          skippedEntry.date.month,
          skippedEntry.date.day,
        ),
        paidPayments: (r.paidPayments - 1).clamp(0, r.totalPayments ?? 1 << 30),
      );
      await DBHelper.updateRecurring(reverted);
      recurring = await DBHelper.getRecurring();
      recurringHistoryCount = await DBHelper.getRecurringHistoryCount();
      await _notif.cancelReminder(reverted.id);
      if (reverted.reminderEnabled &&
          !reverted.isPaused &&
          !reverted.isEnded &&
          settings.recurringRemindersEnabled) {
        await _notif.scheduleReminder(
          reverted,
          _recurringCurrency(reverted),
          leadDays: _leadDays,
        );
      }
      notifyListeners();
      scheduleNextAutoPayTimer();
    });
  }

  /// Automatically marks any recurring items paid if they are due today or overdue
  /// and have auto-pay enabled using the shared RecurringPaymentProcessor.
  Future<void> checkAndProcessAutoPay() async {
    await _serializeMutation(() async {
      final processor = RecurringPaymentProcessor(AppDatabase.instance);
      final result = await processor.processDuePaymentsBatch(
        defaultCurrency: settings.currency,
      );
      if (result.blockedIds.isNotEmpty) {
        final retryAt = DateTime.now().add(const Duration(minutes: 15));
        for (final id in result.blockedIds) {
          _blockedAutoPayIds[id] = retryAt;
        }
      }
      if (result.processedIds.isNotEmpty) {
        for (final id in result.processedIds) {
          _blockedAutoPayIds.remove(id);
        }
        transactions = await DBHelper.getTransactions();
        accounts = await DBHelper.getAccounts();
        recurring = await DBHelper.getRecurring();
        _historyCache.clear();
        recurringHistoryCount = await DBHelper.getRecurringHistoryCount();
        for (final id in result.processedIds) {
          try {
            await _notif.cancelReminder(id);
            final updatedRec = recurring.where((r) => r.id == id).firstOrNull;
            if (updatedRec != null &&
                updatedRec.reminderEnabled &&
                !updatedRec.isPaused &&
                !updatedRec.isEnded &&
                !updatedRec.isInstallmentEnded &&
                settings.recurringRemindersEnabled) {
              await _notif.scheduleReminder(
                updatedRec,
                _recurringCurrency(updatedRec),
                leadDays: _leadDays,
              );
            }
          } catch (_) {}
        }
        if (result.completedInstallments.isNotEmpty) {
          _enqueueInstallmentCelebrations(result.completedInstallments);
        }
        notifyListeners();
        recordNetWorthSnapshot();
      }
    });
  }

  // ── Recurring History ─────────────────────────────────────────────────

  Future<RecurringHistoryEntry> _recordHistory(
    RecurringPayment r,
    String action, {
    DateTime? date,
    double? amount,
    String? transactionId,
  }) async {
    final acct = accountById(r.accountId);
    final entry = RecurringHistoryEntry(
      id: newId(),
      recurringId: r.id,
      action: action,
      date: date ?? DateTime.now(),
      amount: amount ?? r.amount,
      currency: acct?.currency ?? settings.currency,
      transactionId: transactionId,
    );
    await DBHelper.insertRecurringHistory(entry);
    _historyCache.remove(r.id); // invalidate cache for this payment
    recurringHistoryCount = await DBHelper.getRecurringHistoryCount();
    return entry;
  }

  /// Loads history for [recurringId] from DB, caching in memory.
  /// Returns immediately if already cached.
  Future<List<RecurringHistoryEntry>> getHistoryFor(String recurringId) async {
    if (_historyCache.containsKey(recurringId)) {
      return _historyCache[recurringId]!;
    }
    final entries = await DBHelper.getRecurringHistory(recurringId);
    _historyCache[recurringId] = entries;
    return entries;
  }

  // ── Wishlist ──────────────────────────────────────────────────────────
  Future<void> addWishlist(WishlistItem w) async {
    await _serializeMutation(() async {
      await DBHelper.insertWishlist(w);
      wishlist = await DBHelper.getWishlist();
      notifyListeners();
    });
  }

  Future<void> updateWishlist(WishlistItem w) async {
    await _serializeMutation(() async {
      await DBHelper.updateWishlist(w);
      wishlist = await DBHelper.getWishlist();
      notifyListeners();
    });
  }

  Future<void> deleteWishlist(String id) async {
    await _serializeMutation(() async {
      for (final g in savingsGoals.where((g) => g.wishlistItemId == id)) {
        await DBHelper.updateSavingsGoal(g.copyWith(clearWishlistItemId: true));
      }
      savingsGoals = await DBHelper.getSavingsGoals();
      await DBHelper.deleteWishlist(id);
      wishlist = await DBHelper.getWishlist();
      notifyListeners();
    });
  }

  SavingsGoal? goalForWishlist(WishlistItem item) {
    if (item.goalId == null) return null;
    return savingsGoals.where((g) => g.id == item.goalId).firstOrNull;
  }

  WishlistItem? wishlistForGoal(SavingsGoal goal) {
    if (goal.wishlistItemId == null) return null;
    return wishlist.where((w) => w.id == goal.wishlistItemId).firstOrNull;
  }

  Future<void> createGoalForWishlist(WishlistItem item, SavingsGoal goal) async {
    await _serializeMutation(() async {
      final updatedGoal = goal.copyWith(wishlistItemId: item.id);
      final updatedItem = item.copyWith(goalId: goal.id);
      await DBHelper.insertSavingsGoal(updatedGoal);
      await DBHelper.updateWishlist(updatedItem);
      savingsGoals = await DBHelper.getSavingsGoals();
      wishlist = await DBHelper.getWishlist();
      notifyListeners();
    });
  }

  Future<void> unlinkWishlistAndGoal({
    required String wishlistItemId,
    required String goalId,
  }) async {
    await _serializeMutation(() async {
      final item = wishlist.where((w) => w.id == wishlistItemId).firstOrNull;
      if (item != null) {
        await DBHelper.updateWishlist(item.copyWith(clearGoalId: true));
      }
      final goal = savingsGoals.where((g) => g.id == goalId).firstOrNull;
      if (goal != null) {
        await DBHelper.updateSavingsGoal(
            goal.copyWith(clearWishlistItemId: true));
      }
      savingsGoals = await DBHelper.getSavingsGoals();
      wishlist = await DBHelper.getWishlist();
      notifyListeners();
    });
  }

  Future<void> purchaseWishlistItem({
    required WishlistItem item,
    String? accountId,
    String? categoryId,
    double? amount,
    String? currency,
    bool useLinkedGoal = false,
    String? note,
  }) async {
    await _serializeMutation(() async {
      final txAmount = amount ?? item.targetPrice;
      final accountCur = accountId != null
          ? accountById(balanceAccountIdFor(accountId))?.currency
          : null;
      final txCurrencyCode = (currency != null && currency.isNotEmpty)
          ? currency
          : (accountCur != null && accountCur.isNotEmpty
              ? accountCur
              : settings.currency);
      final goal = item.goalId != null
          ? savingsGoals.where((g) => g.id == item.goalId).firstOrNull
          : null;

      if (useLinkedGoal && goal != null && goal.currentAmount > 0) {
        // Goal funds were already deducted from bank accounts when contributed.
        // Deduct from the goal without double-charging the bank account:
        // - if the item costs more than the goal balance, charge the shortfall
        // - if the goal holds excess funds above the purchase price, refund
        //   the surplus back to the selected account (or keep it on the goal
        //   only when no account is specified).
        final goalAmtInTxCur =
            convertBetween(goal.currentAmount, goal.currency, txCurrencyCode) ??
                goal.currentAmount;
        final diff = txAmount - goalAmtInTxCur;

        if (diff < -0.01 && accountId != null) {
          final excessInTxCur = -diff;
          final targetAccCur = accountCur ?? txCurrencyCode;
          final double refundAmt;
          if (txCurrencyCode == targetAccCur) {
            refundAmt = excessInTxCur;
          } else {
            if (exchangeRates.isEmpty) throw const RatesUnavailableException();
            refundAmt =
                convertBetween(excessInTxCur, txCurrencyCode, targetAccCur) ??
                    (throw const RatesUnavailableException());
          }
          await _updateAccountBalance(accountId, refundAmt);
        }

        final remainingOnGoal = (diff < -0.01 && accountId == null)
            ? (convertBetween(-diff, txCurrencyCode, goal.currency) ?? (-diff))
            : 0.0;

        final updatedGoal = goal.copyWith(
          currentAmount: remainingOnGoal,
          isCompleted: true,
          completedAt: DateTime.now(),
        );
        await DBHelper.updateSavingsGoal(updatedGoal);
        savingsGoals = await DBHelper.getSavingsGoals();

        if (diff > 0.01 && accountId != null) {
          final defaultCat =
              categories.where((c) => c.type == 'expense').firstOrNull?.id ?? '';
          final tx = AppTransaction(
            id: newId(),
            type: 'expense',
            amount: diff,
            description: '${item.name} (goal remainder)',
            accountId: accountId,
            categoryId: (categoryId != null && categoryId.isNotEmpty)
                ? categoryId
                : defaultCat,
            date: DateTime.now(),
            note: note ?? (item.notes.isNotEmpty ? item.notes : ''),
            currency: txCurrencyCode,
          );
          await addTransaction(tx);
        }
      } else if (accountId != null) {
        final defaultCat =
            categories.where((c) => c.type == 'expense').firstOrNull?.id ?? '';
        final tx = AppTransaction(
          id: newId(),
          type: 'expense',
          amount: txAmount,
          description: item.name,
          accountId: accountId,
          categoryId: (categoryId != null && categoryId.isNotEmpty)
              ? categoryId
              : defaultCat,
          date: DateTime.now(),
          note: note ?? (item.notes.isNotEmpty ? item.notes : ''),
          currency: txCurrencyCode,
        );
        await addTransaction(tx);
      }

      final updatedItem = item.copyWith(isPurchased: true);
      await updateWishlist(updatedItem);

      if (goal != null && !useLinkedGoal && !goal.isCompleted) {
        final completedGoal = goal.copyWith(
          isCompleted: true,
          completedAt: DateTime.now(),
        );
        await updateSavingsGoal(completedGoal);
      }
      notifyListeners();
      recordNetWorthSnapshot();
    });
  }

  // ── Lended People (per-person ledger "accounts") ────────────────────────
  Future<void> addLendedPerson(LendedPerson p) async {
    await _serializeMutation(() async {
      await DBHelper.insertLendedPerson(p);
      lendedPeople = await DBHelper.getLendedPeople();
      notifyListeners();
    });
  }

  Future<void> updateLendedPerson(LendedPerson p) async {
    await _serializeMutation(() async {
      await DBHelper.updateLendedPerson(p);
      lendedPeople = await DBHelper.getLendedPeople();
      notifyListeners();
    });
  }

  /// Deletes a person along with every lended-money entry that belongs to
  /// them, cancelling any pending reminders first, and reversing unsettled balances.
  Future<void> deleteLendedPerson(String id) async {
    await _serializeMutation(() async {
      for (final l in lended.where((l) => l.personId == id)) {
        await _lendedNotif.cancelLendedReminder(l.id);
        if (l.accountId != null && !l.isSettled) {
          final delta = -_lendedBalanceEffect(l);
          if (delta != 0) {
            final target = balanceAccountIdFor(l.accountId!);
            await DBHelper.applyBalanceDelta(target, delta);
          }
        }
      }
      await DBHelper.deleteLendedForPerson(id);
      await DBHelper.deleteLendedPerson(id);
      lended         = await DBHelper.getLended();
      lendedPayments = await DBHelper.getAllLendedPayments();
      lendedPeople   = await DBHelper.getLendedPeople();
      accounts       = await DBHelper.getAccounts();
      notifyListeners();
      recordNetWorthSnapshot();
    });
  }

  /// All ledger entries belonging to [personId], most recent first.
  List<LendedMoney> lendedFor(String personId) =>
      lended.where((l) => l.personId == personId).toList()
        ..sort((a, b) => b.date.compareTo(a.date));

  // ── Lended Partial Repayments (Schema v32) ─────────────────────────────
  List<LendedPayment> lendedPaymentsFor(String lendedId) =>
      _lendedPaymentsByEntryId[lendedId] ?? const [];

  double lendedPaidAmount(LendedMoney l) {
    final targetCur = lendedCurrency(l);
    return lendedPaymentsFor(l.id).fold(0.0, (sum, p) {
      final pCur = p.currency.isNotEmpty ? p.currency : targetCur;
      if (pCur == targetCur) return sum + p.amount;
      return sum + (convertBetween(p.amount, pCur, targetCur) ?? p.amount);
    });
  }

  double lendedRemainingAmount(LendedMoney l) {
    if (l.isSettled) return 0.0;
    final rem = l.amount - lendedPaidAmount(l);
    return rem < 0 ? 0.0 : rem;
  }

  Future<void> addLendedPayment({
    required LendedMoney entry,
    required double amount,
    String? accountId,
    DateTime? date,
    String note = '',
  }) async {
    if (amount <= 0) return;
    await _serializeMutation(() async {
      final entryCur = lendedCurrency(entry);
      String? targetId;
      double? delta;
      if (accountId != null && accountId.isNotEmpty) {
        // Validate conversion rates BEFORE inserting payment row or mutating balances.
        targetId = balanceAccountIdFor(accountId);
        final acc = accountById(targetId);
        final accCur = acc?.currency ?? entryCur;
        final double accAmt;
        if (entryCur == accCur) {
          accAmt = amount;
        } else {
          if (exchangeRates.isEmpty) throw const RatesUnavailableException();
          accAmt = convertBetween(amount, entryCur, accCur) ??
              (throw const RatesUnavailableException());
        }
        // Lent repayment increases account balance; borrowed repayment decreases it.
        delta = entry.type == 'lent' ? accAmt : -accAmt;
      }

      final payment = LendedPayment(
        id: newId(),
        lendedId: entry.id,
        amount: amount,
        currency: entryCur,
        accountId: accountId,
        date: date ?? DateTime.now(),
        note: note,
      );
      await DBHelper.insertLendedPayment(payment);
      if (targetId != null && delta != null) {
        await DBHelper.applyBalanceDelta(targetId, delta);
      }

      lendedPayments = await DBHelper.getAllLendedPayments();
      if (lendedRemainingAmount(entry) <= 0.009 && !entry.isSettled) {
        final settled = entry.copyWith(isSettled: true);
        await DBHelper.updateLended(settled);
        lended = await DBHelper.getLended();
        await _lendedNotif.cancelLendedReminder(entry.id);
      }
      accounts = await DBHelper.getAccounts();
      notifyListeners();
      recordNetWorthSnapshot();
    });
  }

  Future<VoidCallback> deleteLendedPaymentWithUndo(String paymentId) async {
    final p = lendedPayments.firstWhere((x) => x.id == paymentId);
    final entry = lended.where((l) => l.id == p.lendedId).firstOrNull;
    await _serializeMutation(() async {
      if (p.accountId != null && p.accountId!.isNotEmpty && entry != null) {
        final targetId = balanceAccountIdFor(p.accountId!);
        final acc = accountById(targetId);
        final pCur = p.currency.isNotEmpty ? p.currency : lendedCurrency(entry);
        final accCur = acc?.currency ?? pCur;
        final accAmt = pCur == accCur
            ? p.amount
            : (convertBetween(p.amount, pCur, accCur) ?? p.amount);
        final revDelta = entry.type == 'lent' ? -accAmt : accAmt;
        await DBHelper.applyBalanceDelta(targetId, revDelta);
      }
      await DBHelper.deleteLendedPayment(paymentId);
      lendedPayments = await DBHelper.getAllLendedPayments();
      if (entry != null && entry.isSettled && lendedRemainingAmount(entry) > 0.009) {
        final reopened = entry.copyWith(isSettled: false);
        await DBHelper.updateLended(reopened);
        lended = await DBHelper.getLended();
        if (reopened.reminderEnabled &&
            reopened.dueDate != null &&
            settings.lendedRemindersEnabled) {
          await _lendedNotif.scheduleLendedReminder(
            reopened,
            lendedCurrency(reopened),
            personName: personById(reopened.personId)?.name ?? '',
          );
        }
      }
      accounts = await DBHelper.getAccounts();
      notifyListeners();
      recordNetWorthSnapshot();
    });
    return () async {
      if (entry != null) {
        await addLendedPayment(
          entry: entry,
          amount: p.amount,
          accountId: p.accountId,
          date: p.date,
          note: p.note,
        );
      }
    };
  }

  /// Net balance for a person in [settings.currency]: positive = they owe the user money,
  /// negative = the user owes them. Accounts for partial repayments.
  double personBalance(String personId) => lended
      .where((l) => l.personId == personId && !l.isSettled)
      .fold(0.0, (sum, l) {
        final rem = lendedRemainingAmount(l);
        final converted = convertToMain(rem, lendedCurrency(l));
        return sum + (l.type == 'lent' ? converted : -converted);
      });

  bool personHasOverdue(String personId) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return lended.any((l) =>
        l.personId == personId &&
        !l.isSettled &&
        l.dueDate != null &&
        l.dueDate!.isBefore(today));
  }

  double _lendedBalanceEffect(LendedMoney entry) {
    if (entry.isSettled || entry.accountId == null) return 0.0;
    final targetId = balanceAccountIdFor(entry.accountId!);
    final targetAcc = accountById(targetId);
    final entryCur = lendedCurrency(entry);
    final accCur = targetAcc?.currency ?? settings.currency;
    final rem = lendedRemainingAmount(entry);
    final amt = (entryCur == accCur)
        ? rem
        : (convertBetween(rem, entryCur, accCur) ?? rem);
    return entry.type == 'lent' ? -amt : amt;
  }

  // ── Lended Money (ledger entries) ───────────────────────────────────────
  Future<void> addLended(LendedMoney l) async {
    await _serializeMutation(() async {
      await DBHelper.insertLended(l);
      if (l.accountId != null) {
        final delta = _lendedBalanceEffect(l);
        if (delta != 0) {
          final target = balanceAccountIdFor(l.accountId!);
          await DBHelper.applyBalanceDelta(target, delta);
        }
      }
      lended   = await DBHelper.getLended();
      accounts = await DBHelper.getAccounts();
      notifyListeners();
      recordNetWorthSnapshot();
      if (l.reminderEnabled &&
          l.dueDate != null &&
          settings.lendedRemindersEnabled) {
        await _lendedNotif.scheduleLendedReminder(l, lendedCurrency(l),
            personName: personById(l.personId)?.name ?? '');
      }
    });
  }

  Future<void> updateLended(LendedMoney updated, LendedMoney original) async {
    await _serializeMutation(() async {
      final oldEffect = _lendedBalanceEffect(original);
      final newEffect = _lendedBalanceEffect(updated);
      final oldAcc = original.accountId != null ? balanceAccountIdFor(original.accountId!) : null;
      final newAcc = updated.accountId != null ? balanceAccountIdFor(updated.accountId!) : null;

      if (oldAcc != null && oldAcc == newAcc) {
        final netDelta = newEffect - oldEffect;
        if (netDelta != 0) {
          await DBHelper.applyBalanceDelta(oldAcc, netDelta);
        }
      } else {
        if (oldAcc != null && oldEffect != 0) {
          await DBHelper.applyBalanceDelta(oldAcc, -oldEffect);
        }
        if (newAcc != null && newEffect != 0) {
          await DBHelper.applyBalanceDelta(newAcc, newEffect);
        }
      }

      await DBHelper.updateLended(updated);
      lended   = await DBHelper.getLended();
      accounts = await DBHelper.getAccounts();
      notifyListeners();
      recordNetWorthSnapshot();
      // Always cancel old reminder, then reschedule if still enabled
      await _lendedNotif.cancelLendedReminder(original.id);
      if (updated.reminderEnabled &&
          updated.dueDate != null &&
          !updated.isSettled &&
          settings.lendedRemindersEnabled) {
        await _lendedNotif.scheduleLendedReminder(updated, lendedCurrency(updated),
            personName: personById(updated.personId)?.name ?? '');
      }
    });
  }

  Future<void> settleLended(LendedMoney l) async {
    await _serializeMutation(() async {
      if (l.accountId != null && !l.isSettled) {
        final delta = -_lendedBalanceEffect(l);
        if (delta != 0) {
          final target = balanceAccountIdFor(l.accountId!);
          await DBHelper.applyBalanceDelta(target, delta);
        }
      }
      final settled = l.copyWith(isSettled: true);
      await DBHelper.updateLended(settled);
      lended   = await DBHelper.getLended();
      accounts = await DBHelper.getAccounts();
      notifyListeners();
      recordNetWorthSnapshot();
      await _lendedNotif.cancelLendedReminder(l.id); // no reminder needed after settlement
    });
  }

  Future<void> deleteLended(String id) async {
    await _serializeMutation(() async {
      final idx = lended.indexWhere((l) => l.id == id);
      if (idx != -1) {
        final record = lended[idx];
        if (record.accountId != null && !record.isSettled) {
          final delta = -_lendedBalanceEffect(record);
          if (delta != 0) {
            final target = balanceAccountIdFor(record.accountId!);
            await DBHelper.applyBalanceDelta(target, delta);
          }
        }
      }
      await _lendedNotif.cancelLendedReminder(id);
      await DBHelper.deleteLended(id);
      lended         = await DBHelper.getLended();
      lendedPayments = await DBHelper.getAllLendedPayments();
      accounts       = await DBHelper.getAccounts();
      notifyListeners();
      recordNetWorthSnapshot();
    });
  }

  Future<VoidCallback> deleteLendedWithUndo(String id) async {
    final record = lended.firstWhere((l) => l.id == id);
    await deleteLended(id);
    return () async {
      await _serializeMutation(() async {
        await DBHelper.insertLended(record);
        if (record.accountId != null && !record.isSettled) {
          final delta = _lendedBalanceEffect(record);
          if (delta != 0) {
            final target = balanceAccountIdFor(record.accountId!);
            await DBHelper.applyBalanceDelta(target, delta);
          }
        }
        lended   = await DBHelper.getLended();
        accounts = await DBHelper.getAccounts();
        if (!record.isSettled &&
            record.reminderEnabled &&
            settings.lendedRemindersEnabled) {
          final p = lendedPeople.firstWhereOrNull((p) => p.id == record.personId);
          if (p != null) {
            _lendedNotif.scheduleLendedReminder(record, lendedCurrency(record), personName: p.name);
          }
        }
        notifyListeners();
        recordNetWorthSnapshot();
      });
    };
  }

  // ── Assets ────────────────────────────────────────────────────────────
  Future<void> addAsset(AssetItem a) async {
    await _serializeMutation(() async {
      await DBHelper.insertAsset(a);
      assets = await DBHelper.getAssets();
      notifyListeners();
      recordNetWorthSnapshot();
    });
  }

  Future<void> updateAsset(AssetItem a) async {
    await _serializeMutation(() async {
      await DBHelper.updateAsset(a);
      assets = await DBHelper.getAssets();
      notifyListeners();
      recordNetWorthSnapshot();
    });
  }

  Future<void> deleteAsset(String id) async {
    await _serializeMutation(() async {
      await DBHelper.deleteAsset(id);
      assets = await DBHelper.getAssets();
      notifyListeners();
      recordNetWorthSnapshot();
    });
  }

  Future<VoidCallback> deleteAssetWithUndo(String id) async {
    final asset = assets.firstWhere((a) => a.id == id);
    await deleteAsset(id);
    return () async {
      await _serializeMutation(() async {
        await DBHelper.insertAsset(asset);
        assets = await DBHelper.getAssets();
        notifyListeners();
        recordNetWorthSnapshot();
      });
    };
  }

  double get totalAssetsValue => assets.fold(0.0, (sum, a) {
    if (exchangeRates.isEmpty || a.currency == settings.currency) {
      return sum + a.value;
    }
    return sum +
        (_erService.convert(a.value, a.currency, settings.currency, exchangeRates)
            ?? a.value);
  });

  // ── Budgets ───────────────────────────────────────────────────────────
  Future<void> addBudget(Budget b) async {
    await _serializeMutation(() async {
      await DBHelper.insertBudget(b);
      budgets = await DBHelper.getBudgets();
      notifyListeners();
      updateHomeWidgets();
    });
  }

  Future<void> updateBudget(Budget b) async {
    await _serializeMutation(() async {
      await DBHelper.updateBudget(b);
      budgets = await DBHelper.getBudgets();
      notifyListeners();
      updateHomeWidgets();
    });
  }

  Future<void> deleteBudget(String id) async {
    await _serializeMutation(() async {
      await DBHelper.deleteBudget(id);
      budgets = await DBHelper.getBudgets();
      notifyListeners();
      updateHomeWidgets();
    });
  }

  Future<VoidCallback> deleteBudgetWithUndo(String id) async {
    final b = budgets.firstWhere((b) => b.id == id);
    await deleteBudget(id);
    return () async {
      await addBudget(b);
    };
  }

  Budget? budgetForCategory(String categoryId) =>
      budgets.where((b) => b.categoryId == categoryId).firstOrNull;

  /// Returns budgets excluding child subcategory budgets whose parent category
  /// also has an active budget of the same period, preventing double-counting
  /// in aggregate budget totals and pacing.
  List<Budget> get nonOverlappingBudgets {
    final activeKeys = {
      for (final b in budgets) '${b.categoryId}:${b.period}',
    };
    return budgets.where((b) {
      final cat = categoryById(b.categoryId);
      if (cat == null || !cat.isSubcategory) return true;
      return !activeKeys.contains('${cat.parentId}:${b.period}');
    }).toList();
  }

  /// Returns the cycle boundary date for ([year], [month]) anchored to
  /// [startDay], clamping to the last calendar day of that month (e.g. Feb 28/29).
  static DateTime _cycleDate(int year, int month, int startDay) {
    final normalized = DateTime(year, month, 1);
    final lastDay = DateTime(normalized.year, normalized.month + 1, 0).day;
    return DateTime(
      normalized.year,
      normalized.month,
      startDay > lastDay ? lastDay : startDay,
    );
  }

  /// Returns the half-open `[start, end)` range for the billing cycle containing
  /// [anchor], anchored at `settings.monthStartDay` (1..30).
  (DateTime start, DateTime end) billingMonthRange(DateTime anchor) {
    final startDay = settings.monthStartDay.clamp(1, 30);
    if (startDay == 1) {
      return (
        DateTime(anchor.year, anchor.month, 1),
        DateTime(anchor.year, anchor.month + 1, 1),
      );
    }
    final thisMonthBoundary = _cycleDate(anchor.year, anchor.month, startDay);
    if (!anchor.isBefore(thisMonthBoundary)) {
      return (
        thisMonthBoundary,
        _cycleDate(anchor.year, anchor.month + 1, startDay),
      );
    }
    return (
      _cycleDate(anchor.year, anchor.month - 1, startDay),
      thisMonthBoundary,
    );
  }

  DateTime getCurrentPeriodStart(Budget budget, [DateTime? referenceDate]) {
    final now = referenceDate ?? DateTime.now();
    if (budget.period == 'weekly') {
      final dow = now.weekday; // 1=Mon, 7=Sun
      final offset = settings.weekStart == 'monday' ? (dow - 1) : (dow % 7);
      return DateTime(now.year, now.month, now.day - offset);
    } else {
      return billingMonthRange(now).$1;
    }
  }

  DateTime getPreviousPeriodStart(Budget budget, [DateTime? referenceDate]) {
    final now = referenceDate ?? DateTime.now();
    if (budget.period == 'weekly') {
      final currentStart = getCurrentPeriodStart(budget, now);
      return currentStart.subtract(const Duration(days: 7));
    } else {
      final startDay = settings.monthStartDay.clamp(1, 30);
      final curStart = billingMonthRange(now).$1;
      return _cycleDate(curStart.year, curStart.month - 1, startDay);
    }
  }

  /// Calculates spending for a budget's category (including any child
  /// subcategories) within the half-open date interval [start, end), excluding
  /// categories marked `excludeFromTotals`.
  double budgetSpentInPeriod(Budget budget, DateTime start, DateTime end) {
    final excludedIds = excludedCategoryIds;
    if (excludedIds.contains(budget.categoryId)) return 0.0;
    final familyIds = categoryFamilyIds(budget.categoryId);
    return transactions
        .where((t) =>
            t.type == 'expense' &&
            !FinancialAggregations.isExcludedFromTotals(t) &&
            !t.date.isBefore(start) &&
            t.date.isBefore(end))
        .fold(0.0, (sum, t) {
      final acct = accountById(t.accountId);
      final txCur = t.currency.isNotEmpty
          ? t.currency
          : (acct?.currency ?? settings.currency);
      if (isTransactionSplit(t.id)) {
        final txSplits = getSplits(t.id).where(
          (s) =>
              familyIds.contains(s.categoryId) &&
              !excludedIds.contains(s.categoryId),
        );
        if (txSplits.isEmpty) return sum;
        final splitSum = txSplits.fold(0.0, (s, item) => s + item.amount);
        return sum + convertToMain(splitSum, txCur);
      } else {
        if (!familyIds.contains(t.categoryId) ||
            excludedIds.contains(t.categoryId)) {
          return sum;
        }
        return sum + convertToMain(t.amount, txCur);
      }
    });
  }

  /// Sum of all expenses for [budget]'s category in the current period,
  /// converted to the main currency.
  double budgetSpent(Budget budget, [DateTime? referenceDate]) {
    final now = referenceDate ?? DateTime.now();
    final periodStart = getCurrentPeriodStart(budget, now);
    final periodEnd = budget.period == 'weekly'
        ? periodStart.add(const Duration(days: 7))
        : billingMonthRange(now).$2;
    return budgetSpentInPeriod(budget, periodStart, periodEnd);
  }

  /// Computes the rollover surplus (positive) or overspending deficit (negative)
  /// from the previous period if [budget.allowRollover] is true.
  /// If rollover is disabled, returns 0.0.
  double budgetRollover(Budget budget, [DateTime? referenceDate]) {
    if (!budget.allowRollover) return 0.0;
    final now = referenceDate ?? DateTime.now();
    final prevStart = getPreviousPeriodStart(budget, now);
    final currentStart = getCurrentPeriodStart(budget, now);

    final prevSpent = budgetSpentInPeriod(budget, prevStart, currentStart);

    // Brand-new budgets created in the current period must not inherit a
    // synthetic surplus or deficit from pre-budget transactions (C6).
    if (!budget.createdAt.isBefore(currentStart)) {
      return 0.0;
    }

    return budget.amount - prevSpent;
  }

  /// Effective budget allowance for the current period:
  /// Base Budget + Rollover (if enabled). Clamped to at least 0.
  double budgetEffectiveAllowance(Budget budget, [DateTime? referenceDate]) {
    if (!budget.allowRollover) return budget.amount;
    final rollover = budgetRollover(budget, referenceDate);
    final effective = budget.amount + rollover;
    return effective < 0 ? 0.0 : effective;
  }

  /// Progress against the effective budget allowance (0.0 to 1.0).
  double budgetProgress(Budget b) {
    final allowance = budgetEffectiveAllowance(b);
    if (allowance <= 0) {
      return budgetSpent(b) > 0 ? 1.0 : 0.0;
    }
    return (budgetSpent(b) / allowance).clamp(0.0, 1.0);
  }

  /// True if current spending exceeds the effective budget allowance.
  bool budgetExceeded(Budget b) =>
      budgetSpent(b) > budgetEffectiveAllowance(b);

  /// Label of the previous period (e.g. "Aug", "Last Week") for rollover subheaders.
  String previousPeriodName(Budget budget,
      [String? lastWeekLabel, DateTime? referenceDate]) {
    final now = referenceDate ?? DateTime.now();
    if (budget.period == 'weekly') {
      return lastWeekLabel ?? 'Last Week';
    } else {
      final prevMonthDate = DateTime(now.year, now.month - 1, 1);
      return DateFormat.MMM().format(prevMonthDate);
    }
  }

  /// Returns cached stats for [budget] in the current period (invalidated when
  /// data, rates, currency, or billing cycle settings change).
  BudgetStats budgetStats(Budget budget, [DateTime? referenceDate]) {
    final now = referenceDate ?? DateTime.now();
    _ensureCachesFresh();
    final key = '${budget.id}|${now.year}-${now.month}-${now.day}';
    final cached = _budgetStatsCache[key];
    if (cached != null) return cached;

    final spent = budgetSpent(budget, now);
    final rollover = budgetRollover(budget, now);
    final effective = budget.allowRollover
        ? math.max(0.0, budget.amount + rollover)
        : budget.amount;
    final progress = effective <= 0
        ? (spent > 0 ? 1.0 : 0.0)
        : (spent / effective).clamp(0.0, 1.0);
    final exceeded = spent > effective;
    final pacing = _computeBudgetPacing(
      budget: budget,
      now: now,
      allowance: effective,
      spent: spent,
    );
    final stats = BudgetStats(
      spent: spent,
      rollover: rollover,
      effectiveAllowance: effective,
      progress: progress,
      exceeded: exceeded,
      pacing: pacing,
    );
    _budgetStatsCache[key] = stats;
    return stats;
  }

  /// Computes the daily Safe-to-Spend pacing analysis for [budget].
  BudgetPacingInfo budgetPacing(Budget budget, [DateTime? referenceDate]) =>
      budgetStats(budget, referenceDate).pacing;

  BudgetPacingInfo _computeBudgetPacing({
    required Budget budget,
    required DateTime now,
    required double allowance,
    required double spent,
  }) {
    final int totalDays;
    final int elapsedDays;

    if (budget.period == 'weekly') {
      final periodStart = getCurrentPeriodStart(budget, now);
      totalDays = 7;
      final diff = DateTime.utc(now.year, now.month, now.day)
              .difference(
                  DateTime.utc(periodStart.year, periodStart.month, periodStart.day))
              .inDays +
          1;
      elapsedDays = diff.clamp(1, 7);
    } else {
      final (cycleStart, cycleEnd) = billingMonthRange(now);
      totalDays = DateTime.utc(cycleEnd.year, cycleEnd.month, cycleEnd.day)
          .difference(
              DateTime.utc(cycleStart.year, cycleStart.month, cycleStart.day))
          .inDays;
      final diff = DateTime.utc(now.year, now.month, now.day)
              .difference(
                  DateTime.utc(cycleStart.year, cycleStart.month, cycleStart.day))
              .inDays +
          1;
      elapsedDays = diff.clamp(1, totalDays);
    }

    final daysRemaining = (totalDays - elapsedDays + 1).clamp(1, totalDays);
    final remaining = allowance - spent;
    final safeDaily = (allowance > 0 && remaining > 0)
        ? remaining / daysRemaining
        : 0.0;

    final double pacingRatio;
    if (allowance <= 0) {
      pacingRatio = spent > 0 ? 999.0 : 1.0;
    } else {
      final spentFrac = spent / allowance;
      final timeFrac = elapsedDays / totalDays;
      pacingRatio = timeFrac > 0 ? (spentFrac / timeFrac) : 1.0;
    }

    final BudgetPacingStatus status;
    if (spent > allowance) {
      status = BudgetPacingStatus.exceeded;
    } else if (pacingRatio > 1.25) {
      status = BudgetPacingStatus.overPaced;
    } else if (pacingRatio > 1.0) {
      status = BudgetPacingStatus.caution;
    } else {
      status = BudgetPacingStatus.onTrack;
    }

    return BudgetPacingInfo(
      safeDailyAllowance: safeDaily,
      pacingRatio: pacingRatio,
      daysRemaining: daysRemaining,
      totalDaysInPeriod: totalDays,
      elapsedDays: elapsedDays,
      spent: spent,
      allowance: allowance,
      remainingAmount: remaining < 0 ? 0.0 : remaining,
      status: status,
    );
  }

  /// Aggregated Safe-to-Spend daily pacing analysis across all monthly category budgets.
  /// Returns null if no monthly budgets are configured.
  BudgetPacingInfo? overallMonthlyBudgetPacing([DateTime? referenceDate]) {
    final monthlyBudgets =
        nonOverlappingBudgets.where((b) => b.period == 'monthly').toList();
    if (monthlyBudgets.isEmpty) return null;

    final now = referenceDate ?? DateTime.now();
    final (cycleStart, cycleEnd) = billingMonthRange(now);
    final totalDays = DateTime.utc(cycleEnd.year, cycleEnd.month, cycleEnd.day)
        .difference(
            DateTime.utc(cycleStart.year, cycleStart.month, cycleStart.day))
        .inDays;
    final diff = DateTime.utc(now.year, now.month, now.day)
            .difference(
                DateTime.utc(cycleStart.year, cycleStart.month, cycleStart.day))
            .inDays +
        1;
    final elapsedDays = diff.clamp(1, totalDays);
    final daysRemaining = (totalDays - elapsedDays + 1).clamp(1, totalDays);

    double totalAllowance = 0.0;
    double totalSpent = 0.0;

    final excludedIds = excludedCategoryIds;
    for (final b in monthlyBudgets) {
      if (excludedIds.contains(b.categoryId)) continue;
      final st = budgetStats(b, now);
      totalAllowance += st.effectiveAllowance;
      totalSpent += st.spent;
    }

    final remaining = totalAllowance - totalSpent;
    final safeDaily = (totalAllowance > 0 && remaining > 0)
        ? remaining / daysRemaining
        : 0.0;

    final double pacingRatio;
    if (totalAllowance <= 0) {
      pacingRatio = totalSpent > 0 ? 999.0 : 1.0;
    } else {
      final spentFrac = totalSpent / totalAllowance;
      final timeFrac = elapsedDays / totalDays;
      pacingRatio = timeFrac > 0 ? (spentFrac / timeFrac) : 1.0;
    }

    final BudgetPacingStatus status;
    if (totalSpent > totalAllowance) {
      status = BudgetPacingStatus.exceeded;
    } else if (pacingRatio > 1.25) {
      status = BudgetPacingStatus.overPaced;
    } else if (pacingRatio > 1.0) {
      status = BudgetPacingStatus.caution;
    } else {
      status = BudgetPacingStatus.onTrack;
    }

    return BudgetPacingInfo(
      safeDailyAllowance: safeDaily,
      pacingRatio: pacingRatio,
      daysRemaining: daysRemaining,
      totalDaysInPeriod: totalDays,
      elapsedDays: elapsedDays,
      spent: totalSpent,
      allowance: totalAllowance,
      remainingAmount: remaining < 0 ? 0.0 : remaining,
      status: status,
    );
  }

  // ── Financial Calendar & Spending Heatmap ──────────────────────────────────

  /// Single-pass memoized calendar totals for [month] (year + month).
  CalendarMonthData calendarMonthData(DateTime month) {
    _ensureCachesFresh();
    final key = '${month.year}-${month.month}';
    final cached = _calendarMonthCache[key];
    if (cached != null) return cached;

    final dayExpenses = <int, double>{};
    final dayIncomes = <int, double>{};
    double totalIncome = 0.0;
    double totalExpense = 0.0;

    final excludedIds = excludedCategoryIds;
    for (final t in transactions) {
      if (t.date.year != month.year || t.date.month != month.month) continue;
      if (FinancialAggregations.isExcludedFromTotals(t)) continue;
      final cur = txCurrency(t);
      final amt = convertToMain(t.amount, cur);
      final d = t.date.day;
      if (t.type == 'expense') {
        // Keep full monthly total unfiltered (per explicit user scope);
        // exclude ignored categories from daily spending & zero-spend days only.
        totalExpense += amt;
        if (excludedIds.isEmpty) {
          dayExpenses[d] = (dayExpenses[d] ?? 0.0) + amt;
        } else if (isTransactionSplit(t.id)) {
          final includedAmt = getSplits(t.id)
              .where((s) => !excludedIds.contains(s.categoryId))
              .fold(0.0, (s, item) => s + item.amount);
          if (includedAmt > 0) {
            dayExpenses[d] =
                (dayExpenses[d] ?? 0.0) + convertToMain(includedAmt, cur);
          }
        } else if (!excludedIds.contains(t.categoryId)) {
          dayExpenses[d] = (dayExpenses[d] ?? 0.0) + amt;
        }
      } else if (t.type == 'income') {
        dayIncomes[d] = (dayIncomes[d] ?? 0.0) + amt;
        totalIncome += amt;
      }
    }

    final data = CalendarMonthData(
      year: month.year,
      month: month.month,
      dayExpenses: dayExpenses,
      dayIncomes: dayIncomes,
      totalIncome: totalIncome,
      totalExpense: totalExpense,
    );
    _calendarMonthCache[key] = data;
    return data;
  }

  /// Returns all transactions recorded on [day] (matching year, month, and day).
  List<AppTransaction> transactionsForDay(DateTime day) {
    return transactions.where((t) =>
        t.date.year == day.year &&
        t.date.month == day.month &&
        t.date.day == day.day).toList()
      ..sort((a, b) => b.date.compareTo(a.date));
  }

  /// Total expense for [day] converted to main currency.
  double dayExpense(DateTime day) =>
      calendarMonthData(day).dayExpenses[day.day] ?? 0.0;

  /// Total income for [day] converted to main currency.
  double dayIncome(DateTime day) =>
      calendarMonthData(day).dayIncomes[day.day] ?? 0.0;

  /// Recurring payments due on [day] (excluding ended and paused schedules).
  List<RecurringPayment> recurringDueOnDay(DateTime day) {
    return recurring.where((r) =>
        !r.isPaused &&
        !r.isEnded &&
        !r.isInstallmentEnded &&
        r.nextDate.year == day.year &&
        r.nextDate.month == day.month &&
        r.nextDate.day == day.day).toList();
  }

  /// Active loans with a payment due on [day].
  List<Loan> loansDueOnDay(DateTime day) {
    return loans.where((l) =>
        !l.isSettled &&
        !day.isBefore(DateTime(l.startDate.year, l.startDate.month, l.startDate.day)) &&
        !day.isAfter(DateTime(l.endDate.year, l.endDate.month, l.endDate.day)) &&
        l.reminderDay == day.day).toList();
  }

  /// Unsettled lent money records expected to be repaid on [day].
  List<LendedMoney> lendedDueOnDay(DateTime day) {
    return lended.where((m) =>
        !m.isSettled &&
        m.dueDate != null &&
        m.dueDate!.year == day.year &&
        m.dueDate!.month == day.month &&
        m.dueDate!.day == day.day).toList();
  }

  /// Active certificates with a payout or maturity date falling on [day].
  List<Certificate> certificatesDueOnDay(DateTime day) {
    final target = DateTime(day.year, day.month, day.day);
    return certificates.where((c) {
      if (c.isSettled) return false;
      final endDay = DateTime(c.endDate.year, c.endDate.month, c.endDate.day);
      if (endDay == target) return true;
      final nextPayout = c.nextCollectionDateAt(
        DateTime(target.year, target.month, target.day - 1),
      );
      if (nextPayout == null) return false;
      return nextPayout.year == target.year &&
          nextPayout.month == target.month &&
          nextPayout.day == target.day;
    }).toList();
  }

  /// Credit cards whose monthly payment due date falls on [day] with an unpaid balance.
  List<({Account account, CreditCardStatement statement})> creditCardsDueOnDay(
    DateTime day,
  ) {
    final target = DateTime(day.year, day.month, day.day);
    final result = <({Account account, CreditCardStatement statement})>[];
    for (final a in accounts) {
      if (!a.isCredit || a.dueDay == null) continue;
      final daysInMonth = DateTime(target.year, target.month + 1, 0).day;
      final clampedDueDay = a.dueDay!.clamp(1, daysInMonth);
      if (target.day != clampedDueDay) continue;
      final stmt = getCreditCardStatement(a);
      if (stmt.totalOutstandingDebt <= 0) continue;
      result.add((account: a, statement: stmt));
    }
    return result;
  }

  /// Number of zero-spend days in [month] up to [referenceDate] (or end of month).
  int zeroSpendDaysCount(DateTime month, [DateTime? referenceDate]) =>
      calendarMonthData(month).zeroSpendDays(referenceDate);

  /// Total expense for the whole [month] converted to main currency.
  double monthTotalExpense(DateTime month) =>
      calendarMonthData(month).totalExpense;

  /// Total income for the whole [month] converted to main currency.
  double monthTotalIncome(DateTime month) =>
      calendarMonthData(month).totalIncome;

  /// Computes monthly story digest metrics for Expensy Wrapped (single-pass & memoized).
  ExpensyWrappedData getWrappedData(DateTime month) {
    _ensureCachesFresh();
    final now = DateTime.now();
    final key =
        '${month.year}-${month.month}|${now.year}-${now.month}-${now.day}';
    final cached = _wrappedCache[key];
    if (cached != null) return cached;

    final cal = calendarMonthData(month);
    final totalDays = DateTime(month.year, month.month + 1, 0).day;
    final inflow = cal.totalIncome;
    final outflow = cal.totalExpense;
    final net = inflow - outflow;
    final savingsRate =
        inflow > 0 ? ((net / inflow) * 100).clamp(0.0, 100.0) : 0.0;
    final zeroDays = cal.zeroSpendDays(now);

    final Map<String, double> catTotals = {};
    AppTransaction? biggest;
    double biggestAmt = 0.0;

    for (final t in transactions) {
      if (t.date.year != month.year || t.date.month != month.month) continue;
      if (t.type != 'expense' || FinancialAggregations.isExcludedFromTotals(t)) {
        continue;
      }
      final txCur = txCurrency(t);
      final wholeAmt = convertToMain(t.amount, txCur);
      if (wholeAmt > biggestAmt) {
        biggestAmt = wholeAmt;
        biggest = t;
      }
      if (isTransactionSplit(t.id)) {
        for (final s in getSplits(t.id)) {
          if (s.categoryId.isEmpty) continue;
          final rootId = rootCategoryIdOf(s.categoryId);
          final amt = convertToMain(s.amount, txCur);
          catTotals[rootId] = (catTotals[rootId] ?? 0.0) + amt;
        }
      } else if (t.categoryId.isNotEmpty) {
        final rootId = rootCategoryIdOf(t.categoryId);
        catTotals[rootId] = (catTotals[rootId] ?? 0.0) + wholeAmt;
      }
    }

    String? topCatId;
    double topCatAmt = 0.0;
    for (final entry in catTotals.entries) {
      if (entry.value > topCatAmt) {
        topCatAmt = entry.value;
        topCatId = entry.key;
      }
    }
    final topCatPct =
        outflow > 0 ? (topCatAmt / outflow * 100).clamp(0.0, 100.0) : 0.0;

    final data = ExpensyWrappedData(
      month: month,
      totalInflow: inflow,
      totalOutflow: outflow,
      netSaved: net,
      savingsRate: savingsRate,
      topCategoryId: topCatId,
      topCategoryAmount: topCatAmt,
      topCategoryPercent: topCatPct,
      biggestSplurge: biggest,
      biggestSplurgeAmount: biggestAmt,
      zeroSpendDays: zeroDays,
      totalDaysInMonth: totalDays,
    );
    _wrappedCache[key] = data;
    return data;
  }

  // ── Savings Goals ──────────────────────────────────────────────────────────

  double get totalSaved {
    double sum = 0.0;
    for (final g in savingsGoals) {
      sum += convertToMain(g.currentAmount, g.currency);
    }
    return sum;
  }

  double goalProgress(SavingsGoal g) {
    if (g.targetAmount <= 0) return 0.0;
    return (g.currentAmount / g.targetAmount).clamp(0.0, 1.0);
  }

  Future<void> addSavingsGoal(SavingsGoal g) async {
    await _serializeMutation(() async {
      await DBHelper.insertSavingsGoal(g);
      savingsGoals = await DBHelper.getSavingsGoals();
      notifyListeners();
      recordNetWorthSnapshot();
      updateHomeWidgets();
    });
  }

  Future<void> updateSavingsGoal(SavingsGoal g) async {
    await _serializeMutation(() async {
      final shouldComplete =
          g.targetAmount > 0 && g.currentAmount >= g.targetAmount;
      final normalized = shouldComplete
          ? (g.isCompleted
              ? g
              : g.copyWith(isCompleted: true, completedAt: DateTime.now()))
          : (g.isCompleted
              ? g.copyWith(isCompleted: false, clearCompletedAt: true)
              : g);
      await DBHelper.updateSavingsGoal(normalized);
      savingsGoals = await DBHelper.getSavingsGoals();
      notifyListeners();
      recordNetWorthSnapshot();
      updateHomeWidgets();
    });
  }

  Future<void> deleteSavingsGoal(String id, {String? refundToAccountId}) async {
    await _serializeMutation(() async {
      final goal = savingsGoals.where((g) => g.id == id).firstOrNull;
      if (goal != null &&
          refundToAccountId != null &&
          goal.currentAmount > 0) {
        final toAcc = accountById(refundToAccountId);
        if (toAcc != null) {
          final double accountAmount;
          if (goal.currency == toAcc.currency) {
            accountAmount = goal.currentAmount;
          } else {
            if (exchangeRates.isEmpty) {
              throw const RatesUnavailableException();
            }
            accountAmount =
                convertBetween(goal.currentAmount, goal.currency, toAcc.currency) ??
                    (throw const RatesUnavailableException());
          }
          await _updateAccountBalance(refundToAccountId, accountAmount);
        }
      }
      for (final w in wishlist.where((w) => w.goalId == id)) {
        await DBHelper.updateWishlist(w.copyWith(clearGoalId: true));
      }
      wishlist = await DBHelper.getWishlist();
      await DBHelper.deleteSavingsGoal(id);
      savingsGoals = await DBHelper.getSavingsGoals();
      savingsContributions = await DBHelper.getAllSavingsContributions();
      notifyListeners();
      recordNetWorthSnapshot();
      updateHomeWidgets();
    });
  }

  Future<VoidCallback> deleteSavingsGoalWithUndo(
    String id, {
    String? refundToAccountId,
  }) async {
    final s = savingsGoals.firstWhere((s) => s.id == id);
    final contribSnapshots =
        savingsContributions.where((c) => c.goalId == id).toList();
    final linkedWishlistIds =
        wishlist.where((w) => w.goalId == id).map((w) => w.id).toList();
    double? refundedAmt;
    if (refundToAccountId != null && s.currentAmount > 0) {
      final toAcc = accountById(refundToAccountId);
      if (toAcc != null) {
        refundedAmt = s.currency == toAcc.currency
            ? s.currentAmount
            : (convertBetween(s.currentAmount, s.currency, toAcc.currency) ??
                s.currentAmount);
      }
    }
    await deleteSavingsGoal(id, refundToAccountId: refundToAccountId);
    return () async {
      await _serializeMutation(() async {
        await DBHelper.insertSavingsGoal(s);
        for (final c in contribSnapshots) {
          await DBHelper.insertSavingsContribution(c);
        }
        if (refundToAccountId != null && refundedAmt != null && refundedAmt > 0) {
          await _updateAccountBalance(refundToAccountId, -refundedAmt);
        }
        for (final wid in linkedWishlistIds) {
          final w = wishlist.where((x) => x.id == wid).firstOrNull;
          if (w != null) {
            await DBHelper.updateWishlist(w.copyWith(goalId: id));
          }
        }
        wishlist = await DBHelper.getWishlist();
        savingsGoals = await DBHelper.getSavingsGoals();
        savingsContributions = await DBHelper.getAllSavingsContributions();
        notifyListeners();
        recordNetWorthSnapshot();
        updateHomeWidgets();
      });
    };
  }

  List<SavingsContribution> contributionsFor(String goalId) {
    return savingsContributions.where((c) => c.goalId == goalId).toList();
  }

  Future<void> contributeToGoal({
    required String goalId,
    required String fromAccountId,
    required double amount,
    String note = '',
  }) async {
    await _serializeMutation(() async {
      final goal = savingsGoals.firstWhere((g) => g.id == goalId);
      final fromAcc = accountById(fromAccountId);
      if (fromAcc == null) return;

      // Amount is in the account's currency; convert to goal's currency.
      final double goalAmount;
      if (fromAcc.currency == goal.currency) {
        goalAmount = amount;
      } else {
        if (exchangeRates.isEmpty) throw const RatesUnavailableException();
        final converted = convertBetween(amount, fromAcc.currency, goal.currency);
        if (converted == null) throw const RatesUnavailableException();
        goalAmount = converted;
      }

      final contrib = SavingsContribution(
        id: newId(),
        goalId: goalId,
        amount: goalAmount,
        accountId: fromAccountId,
        type: 'contribution',
        date: DateTime.now(),
        note: note,
      );

      await DBHelper.insertSavingsContribution(contrib);
      await _updateAccountBalance(fromAccountId, -amount);

      final wasCompleted = goal.isCompleted;
      var updatedGoal = goal.copyWith(currentAmount: goal.currentAmount + goalAmount);

      if (!wasCompleted && updatedGoal.currentAmount >= updatedGoal.targetAmount) {
        updatedGoal = updatedGoal.copyWith(isCompleted: true, completedAt: DateTime.now());
        if (settings.budgetAlertsEnabled) {
          await _budgetNotif.showGoalCompleted(updatedGoal);
        }
      }

      await DBHelper.updateSavingsGoal(updatedGoal);
      savingsGoals = await DBHelper.getSavingsGoals();
      savingsContributions = await DBHelper.getAllSavingsContributions();
      notifyListeners();
      recordNetWorthSnapshot();
      updateHomeWidgets();
    });
  }

  Future<void> withdrawFromGoal({
    required String goalId,
    required String toAccountId,
    required double amount, // amount in goal currency
    String note = '',
  }) async {
    await _serializeMutation(() async {
      final goal = savingsGoals.firstWhere((g) => g.id == goalId);
      final toAcc = accountById(toAccountId);
      if (toAcc == null) return;

      if (amount > goal.currentAmount + 0.0001) return;

      final double accountAmount;
      if (goal.currency == toAcc.currency) {
        accountAmount = amount;
      } else {
        if (exchangeRates.isEmpty) throw const RatesUnavailableException();
        final converted = convertBetween(amount, goal.currency, toAcc.currency);
        if (converted == null) throw const RatesUnavailableException();
        accountAmount = converted;
      }

      final withdrawal = SavingsContribution(
        id: newId(),
        goalId: goalId,
        amount: amount,
        accountId: toAccountId,
        type: 'withdrawal',
        date: DateTime.now(),
        note: note,
      );

      await DBHelper.insertSavingsContribution(withdrawal);
      await _updateAccountBalance(toAccountId, accountAmount);

      var updatedGoal = goal.copyWith(
        currentAmount: math.max(0.0, goal.currentAmount - amount),
      );

      if (updatedGoal.isCompleted && updatedGoal.currentAmount < updatedGoal.targetAmount) {
        updatedGoal = updatedGoal.copyWith(isCompleted: false, clearCompletedAt: true);
      }

      await DBHelper.updateSavingsGoal(updatedGoal);
      savingsGoals = await DBHelper.getSavingsGoals();
      savingsContributions = await DBHelper.getAllSavingsContributions();
      notifyListeners();
      recordNetWorthSnapshot();
      updateHomeWidgets();
    });
  }

  // ── Loans ────────────────────────────────────────────────────────────
  double _loanAccountAmount(
    double loanAmount,
    String loanCurrency,
    String accountId, {
    bool requireRates = false,
  }) {
    final targetId = balanceAccountIdFor(accountId);
    final acc = accountById(targetId);
    final accCur = acc?.currency ?? loanCurrency;
    if (loanCurrency == accCur || loanAmount == 0) return loanAmount;
    if (exchangeRates.isEmpty) {
      if (requireRates) throw const RatesUnavailableException();
      return loanAmount;
    }
    final converted = convertBetween(loanAmount, loanCurrency, accCur);
    if (converted == null) {
      if (requireRates) throw const RatesUnavailableException();
      return loanAmount;
    }
    return converted;
  }

  Future<void> addLoan(Loan l) async {
    await _serializeMutation(() async {
      final double? principalDelta = l.transferAccountId != null
          ? _loanAccountAmount(
              l.principal,
              l.currency,
              l.transferAccountId!,
              requireRates: true,
            )
          : null;
      await DBHelper.insertLoan(l);
      if (l.transferAccountId != null && principalDelta != null) {
        await _updateAccountBalance(l.transferAccountId!, principalDelta);
      }
      loans = await DBHelper.getLoans();
      notifyListeners();
      recordNetWorthSnapshot();
      if (l.reminderEnabled && settings.loanRemindersEnabled) {
        await _loanNotif.scheduleReminder(l);
      }
    });
  }

  Future<void> updateLoan(Loan l) async {
    await _serializeMutation(() async {
      final oldL = loans.firstWhere((x) => x.id == l.id);

      // Validate new transfer conversion BEFORE reversing old principal or mutating DB.
      final double? newDelta = l.transferAccountId != null
          ? _loanAccountAmount(
              l.principal,
              l.currency,
              l.transferAccountId!,
              requireRates: true,
            )
          : null;

      await _loanNotif.cancelReminder(l.id);

      // Reverse old principal transfer if any
      if (oldL.transferAccountId != null) {
        final oldDelta = _loanAccountAmount(
          oldL.principal,
          oldL.currency,
          oldL.transferAccountId!,
        );
        await _updateAccountBalance(oldL.transferAccountId!, -oldDelta);
      }
      // Apply new principal transfer if any
      if (l.transferAccountId != null && newDelta != null) {
        await _updateAccountBalance(l.transferAccountId!, newDelta);
      }

      // Recompute settlement status against remaining payable balance.
      final shouldBeSettled = loanRemaining(l) <= 0.009 && l.totalPayable > 0;
      final normalized = l.copyWith(isSettled: shouldBeSettled);

      await DBHelper.updateLoan(normalized);
      loans = await DBHelper.getLoans();
      notifyListeners();
      recordNetWorthSnapshot();
      if (normalized.reminderEnabled &&
          !normalized.isSettled &&
          settings.loanRemindersEnabled) {
        await _loanNotif.scheduleReminder(normalized);
      }
    });
  }

  Future<void> deleteLoan(String id) async {
    await _serializeMutation(() async {
      await _loanNotif.cancelReminder(id);
      final l = loans.firstWhere((x) => x.id == id);

      // Reverse principal transfer if any
      if (l.transferAccountId != null) {
        final oldDelta = _loanAccountAmount(
          l.principal,
          l.currency,
          l.transferAccountId!,
        );
        await _updateAccountBalance(l.transferAccountId!, -oldDelta);
      }

      for (final p in loanPaymentsFor(id)) {
        if (p.accountId != null) {
          final payDelta = _loanAccountAmount(p.amount, p.currency, p.accountId!);
          await _updateAccountBalance(p.accountId!, payDelta);
        }
      }
      await DBHelper.deleteLoan(id);
      loans = await DBHelper.getLoans();
      loanPayments = await DBHelper.getAllLoanPayments();
      notifyListeners();
      recordNetWorthSnapshot();
    });
  }

  Future<VoidCallback> deleteLoanWithUndo(String id) async {
    final l = loans.firstWhere((x) => x.id == id);
    final payments = loanPaymentsFor(id);
    await deleteLoan(id);
    return () async {
      await _serializeMutation(() async {
        await DBHelper.insertLoan(l);
        if (l.transferAccountId != null) {
          final delta = _loanAccountAmount(
            l.principal,
            l.currency,
            l.transferAccountId!,
          );
          await _updateAccountBalance(l.transferAccountId!, delta);
        }
        for (final p in payments) {
          await DBHelper.insertLoanPayment(p);
          if (p.accountId != null) {
            final payDelta = _loanAccountAmount(p.amount, p.currency, p.accountId!);
            await _updateAccountBalance(p.accountId!, -payDelta);
          }
        }
        loans = await DBHelper.getLoans();
        loanPayments = await DBHelper.getAllLoanPayments();
        notifyListeners();
        recordNetWorthSnapshot();
        if (l.reminderEnabled && settings.loanRemindersEnabled) {
        await _loanNotif.scheduleReminder(l);
      }
      });
    };
  }

  Future<void> payLoanInstallment(Loan l, {double? amount, String? accountId, String notes = ''}) async {
    await _serializeMutation(() async {
      final payAmount = amount ?? l.monthlyPayment;
      final useAccount = accountId ?? l.accountId;

      final double? accDelta = useAccount != null
          ? _loanAccountAmount(payAmount, l.currency, useAccount, requireRates: true)
          : null;

      final payment = LoanPayment(
        id: newId(),
        loanId: l.id,
        date: DateTime.now(),
        amount: payAmount,
        currency: l.currency,
        accountId: useAccount,
        notes: notes,
      );
      await DBHelper.insertLoanPayment(payment);
      if (useAccount != null && accDelta != null) {
        await _updateAccountBalance(useAccount, -accDelta);
      }
      loanPayments = await DBHelper.getAllLoanPayments();

      // Auto-settle when the loan is fully paid off (loanTotalPaid already includes the inserted payment)
      final totalPaid = loanTotalPaid(l);
      if (totalPaid >= l.totalPayable && !l.isSettled) {
        final settled = l.copyWith(isSettled: true);
        await DBHelper.updateLoan(settled);
        loans = await DBHelper.getLoans();
        await _loanNotif.cancelReminder(l.id);
      } else if (l.reminderEnabled &&
          !l.isSettled &&
          settings.loanRemindersEnabled) {
        await _loanNotif.scheduleReminder(l);
      }
      notifyListeners();
      recordNetWorthSnapshot();
    });
  }

  Future<void> skipLoanInstallment(Loan l, {String notes = 'Skipped'}) async {
    await _serializeMutation(() async {
      final payment = LoanPayment(
        id: newId(),
        loanId: l.id,
        date: DateTime.now(),
        amount: 0.0,
        currency: l.currency,
        accountId: null,
        notes: notes,
      );
      await DBHelper.insertLoanPayment(payment);
      loanPayments = await DBHelper.getAllLoanPayments();
      if (l.reminderEnabled && !l.isSettled && settings.loanRemindersEnabled) {
        await _loanNotif.scheduleReminder(l);
      }
      notifyListeners();
    });
  }

  Future<void> deleteLoanPayment(String id) async {
    await _serializeMutation(() async {
      final p = loanPayments.firstWhere((x) => x.id == id);
      if (p.accountId != null) {
        final payDelta = _loanAccountAmount(p.amount, p.currency, p.accountId!);
        await _updateAccountBalance(p.accountId!, payDelta);
      }
      await DBHelper.deleteLoanPayment(id);
      loanPayments = await DBHelper.getAllLoanPayments();

      // Re-evaluate settlement if total paid fell below totalPayable (A2b)
      final loan = loans.where((l) => l.id == p.loanId).firstOrNull;
      if (loan != null &&
          loan.isSettled &&
          loanTotalPaid(loan) < loan.totalPayable) {
        final unsettled = loan.copyWith(isSettled: false);
        await DBHelper.updateLoan(unsettled);
        loans = await DBHelper.getLoans();
        if (unsettled.reminderEnabled && settings.loanRemindersEnabled) {
          await _loanNotif.scheduleReminder(unsettled);
        }
      }

      notifyListeners();
      recordNetWorthSnapshot();
    });
  }

  Future<VoidCallback> deleteLoanPaymentWithUndo(String id) async {
    final p = loanPayments.firstWhere((x) => x.id == id);
    await deleteLoanPayment(id);
    return () async {
      await _serializeMutation(() async {
        await DBHelper.insertLoanPayment(p);
        if (p.accountId != null) {
          final payDelta = _loanAccountAmount(p.amount, p.currency, p.accountId!);
          await _updateAccountBalance(p.accountId!, -payDelta);
        }
        loanPayments = await DBHelper.getAllLoanPayments();

        final loan = loans.where((l) => l.id == p.loanId).firstOrNull;
        if (loan != null &&
            !loan.isSettled &&
            loanTotalPaid(loan) >= loan.totalPayable) {
          final settled = loan.copyWith(isSettled: true);
          await DBHelper.updateLoan(settled);
          loans = await DBHelper.getLoans();
          await _loanNotif.cancelReminder(loan.id);
        }

        notifyListeners();
        recordNetWorthSnapshot();
      });
    };
  }

  List<LoanPayment> loanPaymentsFor(String loanId) =>
      _loanPaymentsByLoanId[loanId] ?? const [];

  double loanTotalPaid(Loan l) =>
      loanPaymentsFor(l.id).fold(0.0, (s, p) => s + p.amount);

  double loanRemaining(Loan l) =>
      (l.totalPayable - loanTotalPaid(l)).clamp(0.0, double.infinity);

  double loanProgress(Loan l) =>
      l.totalPayable <= 0 ? 0.0 : (loanTotalPaid(l) / l.totalPayable).clamp(0.0, 1.0);

  /// Total loan installment payments recorded within [start, end), converted to main currency (C11).
  double periodLoanPaymentsTotal(DateTime start, DateTime end) {
    return loanPayments
        .where((p) =>
            p.amount > 0 && !p.date.isBefore(start) && p.date.isBefore(end))
        .fold(0.0, (sum, p) {
      final cur = p.currency.isNotEmpty ? p.currency : settings.currency;
      return sum + convertToMain(p.amount, cur);
    });
  }

  double get totalMonthlyLoanObligation => loans
      .where((l) => !l.isSettled)
      .fold(0.0, (s, l) => s + convertToMain(l.monthlyPayment, l.currency));

  double get totalOutstandingLoanDebt => loans
      .where((l) => !l.isSettled)
      .fold(0.0, (s, l) => s + convertToMain(loanRemaining(l), l.currency));

  // ── Export ────────────────────────────────────────────────────────────
  ({String parent, String sub}) _resolveExportSplitLabels(
    AppTransaction t, {
    String separator = ', ',
  }) {
    final cat = categoryById(t.categoryId);
    if (isTransactionSplit(t.id)) {
      final txSplits = getSplits(t.id);
      final parent = txSplits
          .map((s) => rootCategoryOf(s.categoryId)?.name ?? '')
          .where((n) => n.isNotEmpty)
          .toSet()
          .join(separator);
      final sub = txSplits
          .map((s) => categoryDisplayName(s.categoryId))
          .where((n) => n.isNotEmpty)
          .join(separator);
      return (parent: parent, sub: sub);
    } else if (cat != null && cat.isSubcategory) {
      return (
        parent: categoryById(cat.parentId!)?.name ?? cat.name,
        sub: cat.name,
      );
    }
    return (parent: cat?.name ?? '', sub: '');
  }

  List<AppTransaction> _filterExportTransactions({
    required DateTime from,
    required DateTime to,
    String? accountId,
    String? categoryId,
    String? type,
  }) {
    final fromStart = DateTime(from.year, from.month, from.day);
    final toEnd = DateTime(to.year, to.month, to.day, 23, 59, 59, 999);
    final familyIds =
        (categoryId != null && categoryId.isNotEmpty) ? categoryFamilyIds(categoryId) : null;
    return transactions.where((t) {
      if (t.date.isBefore(fromStart) || t.date.isAfter(toEnd)) return false;
      if (accountId != null &&
          accountId.isNotEmpty &&
          t.accountId != accountId &&
          t.paidViaAccountId != accountId) {
        return false;
      }
      if (type != null && type.isNotEmpty && t.type != type) return false;
      if (familyIds != null) {
        if (isTransactionSplit(t.id)) {
          if (!getSplits(t.id).any((s) => familyIds.contains(s.categoryId))) {
            return false;
          }
        } else if (!familyIds.contains(t.categoryId)) {
          return false;
        }
      }
      return true;
    }).toList();
  }

  /// Returns the exact count of transactions that match export filters,
  /// including split transaction category matching.
  int countFilteredExportTransactions({
    required DateTime from,
    required DateTime to,
    String? accountId,
    String? categoryId,
    String? type,
  }) =>
      _filterExportTransactions(
        from: from,
        to: to,
        accountId: accountId,
        categoryId: categoryId,
        type: type,
      ).length;

  Future<String?> exportTransactionsExcel({
    required DateTime from,
    required DateTime to,
    String? dialogTitle,
    String? accountId,
    String? categoryId,
    String? type,
  }) async {
    final filtered = _filterExportTransactions(
      from: from,
      to: to,
      accountId: accountId,
      categoryId: categoryId,
      type: type,
    );
    final l10n = ServiceLocalizations.current;
    if (filtered.isEmpty) throw Exception(l10n.export_noTransactionsInRange);

    final excel = Excel.createExcel();
    final sheet = excel[l10n.export_excelSheetName];
    try { excel.delete('Sheet1'); } catch (_) {}

    final headers = [
      l10n.export_headerDate,
      l10n.export_headerDescription,
      l10n.export_headerType,
      l10n.export_headerAmount,
      l10n.export_headerCurrency,
      l10n.export_headerAccount,
      l10n.export_headerCategory,
      l10n.export_headerSubcategory,
      l10n.export_headerNote,
    ];
    for (int col = 0; col < headers.length; col++) {
      final cell = sheet.cell(
          CellIndex.indexByColumnRow(columnIndex: col, rowIndex: 0));
      cell.value = TextCellValue(headers[col]);
      cell.cellStyle = CellStyle(bold: true);
    }
    final dateFmt = DateFormat('yyyy-MM-dd', 'en_US');
    for (int i = 0; i < filtered.length; i++) {
      final t = filtered[i];
      final accCurrency = accountById(t.accountId)?.currency ?? '';
      final displayCurrency = t.currency.isEmpty ? accCurrency : t.currency;
      final labels = _resolveExportSplitLabels(t, separator: ', ');
      final exportType = t.isTransfer ? 'transfer' : t.type;
      final exportParent = t.isTransfer && labels.parent.isEmpty
          ? 'Transfer'
          : labels.parent;
      final vals = [
        dateFmt.format(t.date),
        t.description,
        exportType,
        t.amount.toStringAsFixed(currencyDecimals(displayCurrency)),
        displayCurrency,
        accountById(t.accountId)?.name ?? '',
        exportParent,
        labels.sub,
        t.note,
      ];
      for (int col = 0; col < vals.length; col++) {
        sheet.cell(CellIndex.indexByColumnRow(columnIndex: col, rowIndex: i + 1))
            .value = TextCellValue(vals[col]);
      }
    }

    final bytes = excel.encode();
    if (bytes == null) throw Exception(l10n.export_excelEncodeFailed);
    final uint8 = Uint8List.fromList(bytes);

    final fileName =
        'expensy_${from.year}-${from.month.toString().padLeft(2,'0')}'
        '_to_${to.year}-${to.month.toString().padLeft(2,'0')}.xlsx';

    final saveUri = await FilePickerPlatform.instance.saveFile(
      dialogTitle: dialogTitle,
      fileName: fileName,
      bytes: uint8,
      mimeType: 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
    );
    return saveUri?.toString();
  }

  /// Exports transactions in [from]..[to] as RFC-4180 CSV with UTF-8 BOM.
  Future<String?> exportTransactionsCsv({
    required DateTime from,
    required DateTime to,
    String? dialogTitle,
    String? accountId,
    String? categoryId,
    String? type,
  }) async {
    final filtered = _filterExportTransactions(
      from: from,
      to: to,
      accountId: accountId,
      categoryId: categoryId,
      type: type,
    );
    final l10n = ServiceLocalizations.current;
    if (filtered.isEmpty) throw Exception(l10n.export_noTransactionsInRange);

    String esc(String v) {
      if (v.contains(',') || v.contains('"') || v.contains('\n') || v.contains('\r')) {
        return '"${v.replaceAll('"', '""')}"';
      }
      return v;
    }

    final dateFmt = DateFormat('yyyy-MM-dd', 'en_US');
    final buf = StringBuffer('\uFEFF');
    buf.writeln([
      l10n.export_headerDate,
      l10n.export_headerDescription,
      l10n.export_headerType,
      l10n.export_headerAmount,
      l10n.export_headerCurrency,
      l10n.export_headerAccount,
      l10n.export_headerCategory,
      l10n.export_headerSubcategory,
      l10n.export_headerNote,
    ].map(esc).join(','));
    for (final t in filtered) {
      final accCurrency = accountById(t.accountId)?.currency ?? settings.currency;
      final displayCurrency = t.currency.isEmpty ? accCurrency : t.currency;
      final labels = _resolveExportSplitLabels(t, separator: '; ');
      final exportType = t.isTransfer ? 'transfer' : t.type;
      final exportParent = t.isTransfer && labels.parent.isEmpty
          ? 'Transfer'
          : labels.parent;
      buf.writeln([
        dateFmt.format(t.date),
        t.description,
        exportType,
        t.amount.toStringAsFixed(currencyDecimals(displayCurrency)),
        displayCurrency,
        accountById(t.accountId)?.name ?? '',
        exportParent,
        labels.sub,
        t.note,
      ].map(esc).join(','));
    }

    final bytes = Uint8List.fromList(utf8.encode(buf.toString()));
    final fileName =
        'expensy_${from.year}-${from.month.toString().padLeft(2, '0')}'
        '_to_${to.year}-${to.month.toString().padLeft(2, '0')}.csv';
    final saveUri = await FilePickerPlatform.instance.saveFile(
      dialogTitle: dialogTitle,
      fileName: fileName,
      bytes: bytes,
      mimeType: 'text/csv',
    );
    return saveUri?.toString();
  }

  // ── Standalone Invoices Vault (Schema v32) ─────────────────────────────
  Future<void> addInvoice(Invoice inv) async {
    await _serializeMutation(() async {
      await DBHelper.insertInvoice(inv);
      invoices = await DBHelper.getInvoices();
      notifyListeners();
      if (inv.warrantyReminderEnabled &&
          inv.warrantyEndDate != null &&
          settings.invoiceRemindersEnabled) {
        await InvoiceWarrantyReminderService()
            .scheduleReminder(inv, leadDays: _leadDays);
      }
    });
  }

  Future<void> updateInvoice(Invoice inv) async {
    await _serializeMutation(() async {
      await DBHelper.updateInvoice(inv);
      invoices = await DBHelper.getInvoices();
      notifyListeners();
      if (settings.invoiceRemindersEnabled) {
        await InvoiceWarrantyReminderService()
            .scheduleReminder(inv, leadDays: _leadDays);
      } else {
        await InvoiceWarrantyReminderService().cancelReminder(inv.id);
      }
    });
  }

  Future<void> deleteInvoice(String id, {bool deleteFiles = true}) async {
    await _serializeMutation(() async {
      _invoiceDeleteTimers.remove(id)?.cancel();
      _pendingDeleteInvoiceIds.remove(id);
      await InvoiceWarrantyReminderService().cancelReminder(id);
      await DBHelper.deleteInvoice(id);
      if (deleteFiles) {
        await InvoiceStorageService().deleteInvoiceFiles(id);
      }
      invoices = await DBHelper.getInvoices();
      notifyListeners();
    });
  }

  Future<VoidCallback> deleteInvoiceWithUndo(
    String id, {
    Duration undoWindow = const Duration(seconds: 10),
  }) async {
    final inv = invoices.firstWhere((x) => x.id == id);
    await deleteInvoice(id, deleteFiles: false);
    _pendingDeleteInvoiceIds.add(id);
    _invoiceDeleteTimers.remove(id)?.cancel();
    _invoiceDeleteTimers[id] = Timer(undoWindow, () {
      _invoiceDeleteTimers.remove(id);
      if (_pendingDeleteInvoiceIds.remove(id)) {
        unawaited(InvoiceStorageService().deleteInvoiceFiles(id));
      }
    });
    return () async {
      _invoiceDeleteTimers.remove(id)?.cancel();
      _pendingDeleteInvoiceIds.remove(id);
      await addInvoice(inv);
    };
  }

  // ── Auto Backup ────────────────────────────────────────────────────────
  AutoBackupState _autoBackup = const AutoBackupState(
    enabled: false,
    folderUri: '',
    folderName: '',
    retention: 7,
    encrypted: false,
    lastSuccessMs: 0,
    lastAttemptMs: 0,
    lastError: '',
    lastFile: '',
    lastSize: 0,
    nextRunMs: 0,
  );
  AutoBackupState get autoBackup => _autoBackup;
  bool _autoBackupRunning = false;
  bool get autoBackupRunning => _autoBackupRunning;

  Future<void> refreshAutoBackupState() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.reload();
    _autoBackup = AutoBackupState.fromPrefs(prefs);
    notifyListeners();
  }

  Future<void> runAutoBackupCatchUp() async {
    if (_autoBackupRunning) return;
    _autoBackupRunning = true;
    notifyListeners();
    try {
      await AutoBackupService.runCatchUpIfNeeded();
    } finally {
      _autoBackupRunning = false;
      await refreshAutoBackupState();
    }
  }

  Future<bool> chooseAutoBackupFolder() async {
    final picked = await ExpensySaf.pickDirectory();
    if (picked == null) return false;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('ab_tree_uri', picked.uri);
    await prefs.setString('ab_folder_name', picked.name);
    await prefs.remove('ab_last_error');
    await refreshAutoBackupState();
    await AutoBackupService.scheduleNext(force: true);
    return true;
  }

  Future<void> setAutoBackupEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    var folderPickedNow = false;
    if (enabled && (prefs.getString('ab_tree_uri')?.isEmpty ?? true)) {
      final success = await chooseAutoBackupFolder();
      if (!success) return;
      folderPickedNow = true;
    }
    await prefs.setBool('ab_enabled', enabled);
    if (!enabled) {
      final oldUri = prefs.getString('ab_tree_uri');
      if (oldUri != null && oldUri.isNotEmpty) {
        await ExpensySaf.releaseDirectory(oldUri);
      }
      await ExpensySaf.clearSecret(AutoBackupService.secretKey);
      await prefs.remove('ab_tree_uri');
      await prefs.remove('ab_folder_name');
      await prefs.remove('ab_last_error');
      await prefs.setBool('ab_encrypted', false);
    }
    await refreshAutoBackupState();
    if (!folderPickedNow) {
      await AutoBackupService.scheduleNext(force: true);
    }
    if (enabled) {
      // Run an immediate backup when enabling Auto Backup so the user gets
      // instant confirmation and a fresh backup right away.
      unawaited(runAutoBackupNow());
    }
  }

  Future<void> setAutoBackupRetention(int retention) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('ab_retention', retention.clamp(1, 365));
    await refreshAutoBackupState();
  }

  Future<void> setAutoBackupEncryption({required bool on, String? password}) async {
    final prefs = await SharedPreferences.getInstance();
    if (on) {
      if (password == null || password.isEmpty) {
        throw const FormatException('Password cannot be empty');
      }
      const sample = '{"test":true}';
      final enc = await BackupEncryptionService.encrypt(jsonStr: sample, password: password);
      final dec = await BackupEncryptionService.decrypt(bytes: enc, password: password);
      if (dec != sample) {
        throw const FormatException('Encryption self-test verification failed');
      }
      final saved = await ExpensySaf.setSecret(AutoBackupService.secretKey, password);
      if (!saved) {
        throw const FormatException('Failed to securely store encryption key in Android KeyStore');
      }
      await prefs.setBool('ab_encrypted', true);
    } else {
      await ExpensySaf.clearSecret(AutoBackupService.secretKey);
      await prefs.setBool('ab_encrypted', false);
    }
    await refreshAutoBackupState();
  }

  Future<AutoBackupResult> runAutoBackupNow() async {
    if (_autoBackupRunning) {
      return const AutoBackupResult(
        success: false,
        skipped: true,
        error: 'already_running',
      );
    }
    _autoBackupRunning = true;
    notifyListeners();
    try {
      final result = await AutoBackupService.runNow(BackupTrigger.manual);
      return result;
    } finally {
      _autoBackupRunning = false;
      await refreshAutoBackupState();
    }
  }

  // ── Certificates ──────────────────────────────────────────────────────────
  Future<void> addCertificate(Certificate c) async {
    await _serializeMutation(() async {
      final now = DateTime.now();
      final tx = AppTransaction(
        id: newId(),
        type: 'expense',
        amount: c.amount,
        description: 'Certificate Principal: ${c.name}',
        accountId: c.accountId,
        categoryId: 'sys_investment',
        date: now,
        note: 'Deposit for certificate: ${c.name} [cert:${c.id}]',
        currency: c.currency,
        certificateId: c.id,
      );
      await addTransaction(tx);

      await DBHelper.insertCertificate(c);
      certificates = [c, ...certificates];
      notifyListeners();
      recordNetWorthSnapshot();
      if (settings.certificateRemindersEnabled) {
        await CertificateReminderService()
            .scheduleReminder(c, leadDays: _leadDays);
      }
    });
  }

  Future<void> updateCertificate(Certificate c) async {
    await _serializeMutation(() async {
      final oldCert = certificates.firstWhereOrNull((item) => item.id == c.id);
      if (oldCert != null &&
          (oldCert.amount != c.amount ||
              oldCert.accountId != c.accountId ||
              oldCert.currency != c.currency)) {
        final principalTx = transactions.firstWhereOrNull((t) =>
            (t.certificateId == c.id || t.note.contains('[cert:${c.id}]')) &&
            (t.description.startsWith('Certificate Principal:') ||
                t.note.contains('Deposit for certificate:')));
        if (principalTx != null) {
          final updatedTx = principalTx.copyWith(
            amount: c.amount,
            accountId: c.accountId,
            currency: c.currency,
          );
          await updateTransaction(updatedTx, principalTx);
        }
      }
      await DBHelper.updateCertificate(c);
      final idx = certificates.indexWhere((item) => item.id == c.id);
      if (idx != -1) {
        final next = List<Certificate>.from(certificates);
        next[idx] = c;
        certificates = next;
      }
      notifyListeners();
      recordNetWorthSnapshot();
      if (settings.certificateRemindersEnabled) {
        await CertificateReminderService()
            .scheduleReminder(c, leadDays: _leadDays);
      } else {
        await CertificateReminderService().cancelReminder(c.id);
      }
    });
  }

  Future<void> deleteCertificate(String id) async {
    await _serializeMutation(() async {
      await CertificateReminderService().cancelReminder(id);
      final cert = certificates.firstWhereOrNull((c) => c.id == id);
      if (cert != null) {
        // Find all transactions associated with this certificate via ID, tag, or exact legacy prefix (B12)
        final relatedTxs = transactions.where((t) {
          final hasCertId = t.certificateId == id;
          final hasCertTag = t.note.contains('[cert:$id]');
          final matchesLegacyExact = t.certificateId == null &&
              t.accountId == cert.accountId &&
              (t.description == 'Certificate Principal: ${cert.name}' ||
                  t.description == 'Certificate Yield: ${cert.name}' ||
                  t.description == 'Certificate Redemption: ${cert.name}');
          return hasCertId || hasCertTag || matchesLegacyExact;
        }).toList();

        // Delete each transaction, automatically reverting its balance delta
        for (final tx in relatedTxs) {
          final delta = _txDelta(tx, reverse: true);
          final balAccId = balanceAccountIdFor(tx.accountId);
          await DBHelper.applyDeleteTransactionWithBalance(
              tx.id, balAccId, delta);
          _patchAccountBalance(balAccId, delta);
          _splitsByTxId.remove(tx.id);
        }
        if (relatedTxs.isNotEmpty) {
          final relIds = relatedTxs.map((t) => t.id).toSet();
          splits = splits.where((s) => !relIds.contains(s.transactionId)).toList();
          transactions = transactions.where((t) => !relIds.contains(t.id)).toList();
        }
      }

      await DBHelper.deleteCertificate(id);
      certificates = certificates.where((item) => item.id != id).toList();
      notifyListeners();
      updateHomeWidgets();
      recordNetWorthSnapshot();
    });
  }

  Future<void> redeemCertificate(String id, {bool returnPrincipal = true}) async {
    await _serializeMutation(() async {
      await CertificateReminderService().cancelReminder(id);
      final cert = certificates.firstWhereOrNull((c) => c.id == id);
      if (cert == null || cert.isSettled) return;

      if (returnPrincipal) {
        final now = DateTime.now();
        final tx = AppTransaction(
          id: newId(),
          type: 'income',
          amount: cert.amount,
          description: 'Certificate Redemption: ${cert.name}',
          accountId: cert.accountId,
          categoryId: 'sys_investment',
          date: now,
          note: 'Principal return for ${cert.name} [cert:${cert.id}]',
          currency: cert.currency,
          certificateId: cert.id,
        );
        await addTransaction(tx);
      }

      final settled = cert.copyWith(isSettled: true);
      await DBHelper.updateCertificate(settled);
      final idx = certificates.indexWhere((item) => item.id == id);
      if (idx != -1) {
        final next = List<Certificate>.from(certificates);
        next[idx] = settled;
        certificates = next;
      }
      notifyListeners();
      recordNetWorthSnapshot();
    });
  }

  Future<void> checkAndProcessCertificates() async {
    await _serializeMutation(() async {
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      final endOfToday =
          DateTime(now.year, now.month, now.day, 23, 59, 59, 999);
      for (var c in List<Certificate>.from(certificates)) {
        if (c.isSettled) continue;

        final endOfCert = DateTime(
          c.endDate.year,
          c.endDate.month,
          c.endDate.day,
          23,
          59,
          59,
          999,
        );

        // Catch-up due payouts up to maturity date (bounded to 3660 cycles / ~10 yrs daily)
        int iterations = 0;
        while (iterations < 3660) {
          final nextDate = c.nextUncollectedPeriodDate;
          if (nextDate != null &&
              !nextDate.isAfter(endOfToday) &&
              !nextDate.isAfter(endOfCert)) {
            final payout = c.periodicPayout;
            if (payout > 0) {
              final tx = AppTransaction(
                id: newId(),
                type: 'income',
                amount: payout,
                description: 'Certificate Yield: ${c.name}',
                accountId: c.accountId,
                categoryId: 'sys_investment',
                date: nextDate,
                note: 'Yield collection for ${c.name} [cert:${c.id}]',
                currency: c.currency,
                certificateId: c.id,
              );
              await addTransaction(tx);

              c = c.copyWith(
                lastCollectedDate: nextDate,
                totalCollectedAmount: c.totalCollectedAmount + payout,
              );
              await DBHelper.updateCertificate(c);
              final idx = certificates.indexWhere((item) => item.id == c.id);
              if (idx != -1) {
                final nextCerts = List<Certificate>.from(certificates);
                nextCerts[idx] = c;
                certificates = nextCerts;
              }
              iterations++;
            } else {
              break;
            }
          } else {
            break;
          }
        }

        // Only redeem after due yield has been collected up to endDate
        final endDay = DateTime(c.endDate.year, c.endDate.month, c.endDate.day);
        if (today.isAfter(endDay)) {
          await redeemCertificate(c.id, returnPrincipal: true);
        }
      }
    });
  }

  // ── Backup ────────────────────────────────────────────────────────────
  static const String _lastPreRestoreSnapshotKey =
      'last_prerestore_snapshot_path';

  static final Set<String> _validCurrencyCodes = {
    for (final c in kCurrencies) c.code.toUpperCase(),
  };

  /// Decodes raw text bytes as UTF-8, falling back to Latin-1 (Windows-1252)
  /// when spreadsheets emit non-UTF-8 CSVs.
  static String decodeTextBytes(List<int> bytes) {
    try {
      return BackupBuilder.stripUtf8Bom(utf8.decode(bytes));
    } on FormatException {
      return BackupBuilder.stripUtf8Bom(latin1.decode(bytes));
    }
  }

  /// RFC-4180 CSV parser preserving newlines inside quoted fields and `""` escapes.
  static List<List<String>> parseCsvRows(String input, {String delimiter = ','}) {
    final cleaned = BackupBuilder.stripUtf8Bom(input);
    final rows = <List<String>>[];
    var row = <String>[];
    final field = StringBuffer();
    bool inQuotes = false;
    bool rowHasContent = false;

    void finishField() {
      final value = field.toString();
      if (value.trim().isNotEmpty) rowHasContent = true;
      row.add(value);
      field.clear();
    }

    void finishRow() {
      finishField();
      if (rowHasContent) rows.add(row);
      row = <String>[];
      rowHasContent = false;
    }

    for (int i = 0; i < cleaned.length; i++) {
      final ch = cleaned[i];
      if (inQuotes) {
        if (ch == '"') {
          if (i + 1 < cleaned.length && cleaned[i + 1] == '"') {
            field.write('"');
            i++;
          } else {
            inQuotes = false;
          }
        } else {
          field.write(ch);
        }
      } else {
        if (ch == '"') {
          inQuotes = true;
        } else if (ch == delimiter) {
          finishField();
        } else if (ch == '\r') {
          if (i + 1 < cleaned.length && cleaned[i + 1] == '\n') i++;
          finishRow();
        } else if (ch == '\n') {
          finishRow();
        } else {
          field.write(ch);
        }
      }
    }
    if (field.isNotEmpty || row.isNotEmpty) {
      finishRow();
    }
    return rows;
  }

  bool get canUndoRestore =>
      lastPreRestoreSnapshotPath != null &&
      lastPreRestoreSnapshotPath!.isNotEmpty;

  Future<void> _restorePersistedSafetySnapshotPath(
    SharedPreferences prefs,
  ) async {
    final stored = prefs.getString(_lastPreRestoreSnapshotKey);
    if (stored != null && stored.isNotEmpty && File(stored).existsSync()) {
      lastPreRestoreSnapshotPath = stored;
      return;
    }
    // Fallback: inspect safety_snapshots/ for the newest expensy_prerestore_*.zip
    try {
      final dbFolder = await sqflite.getDatabasesPath();
      final primaryDir = Directory(p.join(dbFolder, 'safety_snapshots'));
      if (primaryDir.existsSync()) {
        final snaps = primaryDir
            .listSync()
            .whereType<File>()
            .where((f) {
              final name = p.basename(f.path);
              return name.startsWith('expensy_prerestore_') &&
                  name.endsWith('.zip');
            })
            .toList()
          ..sort(
              (a, b) => b.lastModifiedSync().compareTo(a.lastModifiedSync()));
        if (snaps.isNotEmpty) {
          lastPreRestoreSnapshotPath = snaps.first.path;
          await prefs.setString(
            _lastPreRestoreSnapshotKey,
            lastPreRestoreSnapshotPath!,
          );
          return;
        }
      }
    } catch (_) {}
    lastPreRestoreSnapshotPath = null;
    if (stored != null) {
      await prefs.remove(_lastPreRestoreSnapshotKey);
    }
  }

  Future<void> _persistSafetySnapshotPath(String? path) async {
    lastPreRestoreSnapshotPath = path;
    try {
      final prefs = await SharedPreferences.getInstance();
      if (path != null && path.isNotEmpty) {
        await prefs.setString(_lastPreRestoreSnapshotKey, path);
      } else {
        await prefs.remove(_lastPreRestoreSnapshotKey);
      }
    } catch (_) {}
  }

  Future<void> _restoreInvoiceFilesFromBackup(
    Map<String, dynamic> data,
    Map<String, Uint8List>? invoiceFilesBytes, {
    bool clearExisting = true,
  }) async {
    final storage = InvoiceStorageService();
    if (invoiceFilesBytes != null) {
      await storage.restoreFilesFromBytes(
        invoiceFilesBytes,
        clearExisting: clearExisting,
      );
    } else if (data['invoice_files'] is Map) {
      await storage.restoreFilesFromBase64(
        Map<String, dynamic>.from(data['invoice_files'] as Map),
        clearExisting: clearExisting,
      );
    } else if (clearExisting && data['invoices'] is List) {
      // Only wipe local invoice scans when an explicit invoices payload is
      // being restored with no embedded attachments.
      await storage.clearAllInvoiceFiles();
    }
  }

  Future<void> _mergeInvoiceFilesForIds(
    Map<String, dynamic> dbData,
    Map<String, Uint8List>? invoiceFilesBytes,
    Set<String> insertedInvoiceIds,
  ) async {
    if (insertedInvoiceIds.isEmpty) return;
    final rows = dbData['invoices'];
    if (rows is! List) return;
    final allowedPaths = <String>{};
    for (final row in rows) {
      if (row is! Map) continue;
      final id = row['id']?.toString();
      if (id == null || !insertedInvoiceIds.contains(id)) continue;
      for (final rel in BackupBuilder.decodeInvoiceFilePaths(row['file_paths'])) {
        allowedPaths.add(InvoiceStorageService.normalizeRelativePath(rel));
      }
    }
    if (allowedPaths.isEmpty) return;

    final storage = InvoiceStorageService();
    if (invoiceFilesBytes != null && invoiceFilesBytes.isNotEmpty) {
      final filtered = <String, Uint8List>{};
      for (final entry in invoiceFilesBytes.entries) {
        final norm = InvoiceStorageService.normalizeRelativePath(entry.key);
        if (allowedPaths.contains(norm)) {
          filtered[norm] = entry.value;
        }
      }
      if (filtered.isNotEmpty) {
        await storage.restoreFilesFromBytes(filtered, clearExisting: false);
      }
    } else if (dbData['invoice_files'] is Map) {
      final src = Map<String, dynamic>.from(dbData['invoice_files'] as Map);
      final filtered = <String, dynamic>{};
      for (final entry in src.entries) {
        final norm = InvoiceStorageService.normalizeRelativePath(entry.key);
        if (allowedPaths.contains(norm)) {
          filtered[norm] = entry.value;
        }
      }
      if (filtered.isNotEmpty) {
        await storage.restoreFilesFromBase64(filtered, clearExisting: false);
      }
    }
  }

  AppSettings _mergeRestoredSettings(AppSettings restored) {
    if (settings.onboarded) {
      restored.onboarded = true;
    }
    restored.lastManualBackupMs =
        math.max(settings.lastManualBackupMs, restored.lastManualBackupMs);
    return restored;
  }

  Future<String?> createBackup({String? dialogTitle, String? password}) async {
    final artifact = await BackupBuilder.build(
      settingsJson: settings.toJson(),
      password: password,
      namePrefix: 'expensy_backup',
    );

    final saveUri = await FilePickerPlatform.instance.saveFile(
      dialogTitle: dialogTitle,
      fileName: artifact.fileName,
      bytes: artifact.bytes,
      mimeType: artifact.mimeType,
    );
    if (saveUri != null) {
      settings.lastManualBackupMs = DateTime.now().millisecondsSinceEpoch;
      await _saveSettings();
    }
    return saveUri?.toString();
  }

  static bool _looksLikeJsonObjectBytes(List<int> bytes) {
    int i = 0;
    // Skip optional UTF-8 BOM
    if (bytes.length >= 3 &&
        bytes[0] == 0xEF &&
        bytes[1] == 0xBB &&
        bytes[2] == 0xBF) {
      i = 3;
    }
    while (i < bytes.length) {
      final b = bytes[i];
      if (b == 0x20 || b == 0x09 || b == 0x0A || b == 0x0D) {
        i++;
        continue;
      }
      return b == 0x7B || b == 0x5B; // '{' or '['
    }
    return false;
  }

  /// Parses and optionally decrypts raw backup [bytes].
  /// Sniffs magic bytes (`EXPENSY_ENC_V1`, `PK\x03\x04`, `{`) when extensions
  /// are missing/renamed/mismatched.
  /// Throws `FormatException('NEEDS_PASSWORD')` if the payload is encrypted and
  /// [password] is null or empty.
  Future<Map<String, dynamic>> parseBackupBytes(
    List<int> bytes, {
    String? password,
    String? extension,
  }) async {
    final ext = extension?.toLowerCase();
    final isEncMagic = BackupEncryptionService.isEncrypted(bytes);
    final isZipMagic = BackupBuilder.isZipBytes(bytes);
    final isJsonMagic = _looksLikeJsonObjectBytes(bytes);

    List<int> payloadBytes;
    if (isEncMagic || (ext == 'enc' && !isZipMagic && !isJsonMagic)) {
      if (password == null || password.isEmpty) {
        throw const FormatException('NEEDS_PASSWORD');
      }
      payloadBytes = await BackupEncryptionService.decryptBytes(
        bytes: bytes,
        password: password,
      );
    } else {
      payloadBytes = bytes;
    }

    String jsonStr;
    Map<String, Uint8List>? unpackedInvoiceFiles;
    final payloadIsZip = BackupBuilder.isZipBytes(payloadBytes);
    final payloadLooksJson = _looksLikeJsonObjectBytes(payloadBytes);
    if (payloadIsZip || (ext == 'zip' && !payloadLooksJson)) {
      try {
        final unpacked = await BackupBuilder.unpackZipBytesAsync(payloadBytes);
        jsonStr = BackupBuilder.stripUtf8Bom(unpacked.jsonStr);
        unpackedInvoiceFiles = unpacked.invoiceFiles;
      } on FormatException {
        rethrow;
      } catch (_) {
        throw const FormatException(
          'Please select a valid .zip, .json, or .enc Expensy backup file.',
        );
      }
    } else {
      try {
        jsonStr = BackupBuilder.stripUtf8Bom(utf8.decode(payloadBytes));
      } catch (_) {
        throw const FormatException(
          'Please select a valid .zip, .json, or .enc Expensy backup file.',
        );
      }
    }

    final dynamic decoded = jsonDecode(jsonStr);
    if (decoded is! Map) {
      throw const FormatException(
        'Invalid backup file: top-level value is not a JSON object.',
      );
    }
    final data = Map<String, dynamic>.from(decoded);
    if (unpackedInvoiceFiles != null && unpackedInvoiceFiles.isNotEmpty) {
      data['_invoice_files_bytes'] = unpackedInvoiceFiles;
    }

    const knownKeys = {
      'accounts',
      'categories',
      'transactions',
      'recurring_payments',
      'wishlist',
      'lended_people',
      'lended_money',
      'lended_payments',
      'assets',
      'budgets',
      'recurring_history',
      'certificates',
      'invoices',
      'invoice_files',
      'net_worth_snapshots',
      'version',
      'settings',
      'savings_goals',
      'savings_contributions',
      'loans',
      'loan_payments',
      'transaction_presets',
      'transaction_splits',
      'selective',
    };
    if (!data.keys.any(knownKeys.contains)) {
      throw const FormatException(
        'Invalid backup file: no recognisable Expensy data found.',
      );
    }
    return data;
  }

  /// Picks a backup file and returns its raw bytes + metadata so callers can
  /// retry wrong decryption passwords without re-opening the file picker.
  Future<({Uint8List bytes, String name, String? extension})?>
      pickBackupFileBytes() async {
    final pickedFiles = await FilePickerPlatform.instance.pickFiles();
    if (pickedFiles.isEmpty) return null;
    final picked = pickedFiles.first;
    final ext = picked.extension?.toLowerCase() ??
        (p.extension(picked.name).isNotEmpty
            ? p.extension(picked.name).substring(1).toLowerCase()
            : null);

    List<int> bytes;
    try {
      bytes = await picked.readAsBytes();
    } catch (_) {
      final path = picked.path;
      if (path != null) {
        bytes = await File(path).readAsBytes();
      } else {
        rethrow;
      }
    }
    return (
      bytes: bytes is Uint8List ? bytes : Uint8List.fromList(bytes),
      name: picked.name,
      extension: ext,
    );
  }

  /// Convenience wrapper around [parseBackupBytes] accepting a filename.
  Future<Map<String, dynamic>> parseBackupBytesWithPassword(
    Uint8List bytes,
    String fileName,
    String? password, {
    String? extension,
  }) {
    final ext = extension?.toLowerCase() ??
        (p.extension(fileName).isNotEmpty
            ? p.extension(fileName).substring(1).toLowerCase()
            : null);
    return parseBackupBytes(bytes, password: password, extension: ext);
  }

  /// Picks a backup file from the device and parses it.
  /// If [onPasswordRequired] is supplied and the file is encrypted, invokes it
  /// to prompt the user for the decryption password without re-opening the file picker.
  Future<Map<String, dynamic>?> pickAndParseBackupFile({
    String? password,
    Future<String?> Function()? onPasswordRequired,
  }) async {
    final picked = await pickBackupFileBytes();
    if (picked == null) return null;

    String? effectivePassword = password;
    if ((BackupEncryptionService.isEncrypted(picked.bytes) ||
            picked.extension == 'enc') &&
        (effectivePassword == null || effectivePassword.isEmpty) &&
        onPasswordRequired != null) {
      effectivePassword = await onPasswordRequired();
      if (effectivePassword == null || effectivePassword.isEmpty) {
        return null; // User cancelled password dialog
      }
    }

    return parseBackupBytes(
      picked.bytes,
      password: effectivePassword,
      extension: picked.extension,
    );
  }

  String? lastPreRestoreSnapshotPath;

  Future<void> _createSafetySnapshot() async {
    final snapshot = await DBHelper.exportAll();
    // Preserve raw binary invoice files in a .zip safety snapshot so Undo Restore recovers scans.
    Map<String, Uint8List> invoiceFiles = const {};
    try {
      final relPaths = BackupBuilder.collectInvoiceRelativePaths(snapshot);
      if (relPaths.isNotEmpty) {
        final exported =
            await InvoiceStorageService().exportFilesWithReport(relPaths);
        invoiceFiles = exported.bytes;
      }
    } catch (_) {}
    snapshot['settings'] = settings.toJson();
    snapshot['exported_at'] = DateTime.now().toIso8601String();
    final zipBytes = await BackupBuilder.buildZipFromDataAsync(
      snapshot,
      invoiceFiles: invoiceFiles,
    );
    final ts = DateTime.now()
        .toIso8601String()
        .replaceAll(':', '-')
        .replaceAll('.', '-');
    final fileName = 'expensy_prerestore_$ts.zip';

    Directory? targetDir;
    String savedPath;
    try {
      final dbFolder = await sqflite.getDatabasesPath();
      final primaryDir = Directory(p.join(dbFolder, 'safety_snapshots'));
      if (!primaryDir.existsSync()) {
        primaryDir.createSync(recursive: true);
      }
      final file = File(p.join(primaryDir.path, fileName));
      await file.writeAsBytes(zipBytes, flush: true);
      savedPath = file.path;
      targetDir = primaryDir;
    } catch (primaryErr) {
      try {
        final fallbackDir = Directory(
          p.join(Directory.systemTemp.path, 'expensy_safety_snapshots'),
        );
        if (!fallbackDir.existsSync()) {
          fallbackDir.createSync(recursive: true);
        }
        final file = File(p.join(fallbackDir.path, fileName));
        await file.writeAsBytes(zipBytes, flush: true);
        savedPath = file.path;
        targetDir = fallbackDir;
      } catch (fallbackErr) {
        throw StateError(
          'Pre-restore safety snapshot failed ($primaryErr / $fallbackErr). Restore aborted to protect existing data.',
        );
      }
    }
    await _persistSafetySnapshotPath(savedPath);

    // Retain only last 3 expensy_prerestore_*.zip snapshots in targetDir.
    try {
      final files = targetDir
          .listSync()
          .whereType<File>()
          .where((f) {
            final name = p.basename(f.path);
            return name.startsWith('expensy_prerestore_') &&
                name.endsWith('.zip');
          })
          .toList()
        ..sort((a, b) => b.lastModifiedSync().compareTo(a.lastModifiedSync()));
      if (files.length > 3) {
        for (int i = 3; i < files.length; i++) {
          try {
            files[i].deleteSync();
          } catch (_) {}
        }
      }
    } catch (_) {}
  }

  Future<bool> undoLastRestore() async {
    return _serializeMutation(() async {
      final path = lastPreRestoreSnapshotPath;
      if (path == null) return false;
      final file = File(path);
      if (!file.existsSync()) {
        await _persistSafetySnapshotPath(null);
        notifyListeners();
        return false;
      }
      final bytes = await file.readAsBytes();
      final ext = p.extension(path).replaceFirst('.', '');
      final data = await parseBackupBytes(bytes, extension: ext);
      final invoiceFilesBytes =
          data.remove('_invoice_files_bytes') as Map<String, Uint8List>?;

      AppSettings? restoredSettings;
      if (data['settings'] is Map) {
        restoredSettings = AppSettings.fromJson(
          Map<String, dynamic>.from(data['settings'] as Map),
        );
      }
      await _retryOnDbLock(() => DBHelper.importAll(data));
      await _restoreInvoiceFilesFromBackup(
        data,
        invoiceFilesBytes,
        clearExisting: true,
      );
      if (restoredSettings != null) {
        if (restoredSettings.appLockEnabled &&
            !(await AppLockService().hasPin())) {
          restoredSettings.appLockEnabled = false;
        }
        settings = restoredSettings;
        await _saveSettings(notify: false);
      }
      await _persistSafetySnapshotPath(null);
      _historyCache.clear();
      await load(skipSideEffects: true);
      return true;
    });
  }

  Future<int> restoreBackupData(Map<String, dynamic> data) async {
    return _serializeMutation(() async {
      if (data['selective'] == true) {
        throw const FormatException(
          'Cannot perform Full Restore on a selective backup. Please use Selective Restore instead.',
        );
      }
      final preview = BackupValidator.validate(data);
      if (!preview.isValid) {
        throw FormatException(
          preview.errorMessage ?? 'Invalid backup file: schema incompatible.',
        );
      }

      // Parse & validate settings before wiping the database (B9)
      AppSettings? parsedSettings;
      if (data['settings'] is Map) {
        parsedSettings = _mergeRestoredSettings(
          AppSettings.fromJson(
            Map<String, dynamic>.from(data['settings'] as Map),
          ),
        );
      }

      final dbData = Map<String, dynamic>.from(data);
      final invoiceFilesBytes =
          dbData.remove('_invoice_files_bytes') as Map<String, Uint8List>?;

      // Create safety snapshot outside _retryOnDbLock so lock retries never duplicate snapshots.
      await _createSafetySnapshot();
      await _retryOnDbLock(() => DBHelper.importAll(dbData));

      await _restoreInvoiceFilesFromBackup(
        dbData,
        invoiceFilesBytes,
        clearExisting: true,
      );

      if (parsedSettings != null) {
        if (parsedSettings.appLockEnabled &&
            !(await AppLockService().hasPin())) {
          parsedSettings.appLockEnabled = false;
        }
        settings = parsedSettings;
        await _saveSettings(notify: false);
      }

      _historyCache.clear();
      await load(skipSideEffects: true);

      return (dbData['_originalVersion'] as int?) ??
          (dbData['version'] as int?) ??
          1;
    });
  }

  /// Merges a backup into the existing database without overwriting existing rows.
  /// Existing rows are skipped by ID, existing account balances are preserved,
  /// and deltas are applied only for truly new transactions on existing accounts.
  Future<MergeRestoreResult> mergeBackupData(Map<String, dynamic> data) async {
    return _serializeMutation(() async {
      final preview = BackupValidator.validate(data);
      if (!preview.isValid) {
        throw FormatException(
          preview.errorMessage ?? 'Invalid backup file: schema incompatible.',
        );
      }

      final dbData = Map<String, dynamic>.from(data);
      final invoiceFilesBytes =
          dbData.remove('_invoice_files_bytes') as Map<String, Uint8List>?;

      final fxWarnings = <String>{};
      await _createSafetySnapshot();
      final result = await _retryOnDbLock(
        () => DBHelper.mergeBackup(
          dbData,
          resolveBalanceAmount: (tx, balAcc) {
            if (tx.currency.isEmpty || tx.currency == balAcc.currency) {
              return tx.amount;
            }
            final converted =
                convertBetween(tx.amount, tx.currency, balAcc.currency);
            if (converted != null) return converted;
            fxWarnings.add(
              'Exchange rate unavailable for ${tx.currency}→${balAcc.currency}; applied 1:1 on merge.',
            );
            return tx.amount;
          },
        ),
      );

      if (result.insertedInvoiceIds.isNotEmpty) {
        await _mergeInvoiceFilesForIds(
          dbData,
          invoiceFilesBytes,
          result.insertedInvoiceIds,
        );
      }

      _historyCache.clear();
      await load(skipSideEffects: true);

      if (fxWarnings.isEmpty) return result;
      return MergeRestoreResult(
        insertedByTable: result.insertedByTable,
        skippedByTable: result.skippedByTable,
        warnings: [...result.warnings, ...fxWarnings],
        insertedInvoiceIds: result.insertedInvoiceIds,
      );
    });
  }

  Future<int> restoreBackup({
    String? password,
    Future<String?> Function()? onPasswordRequired,
  }) async {
    final data = await pickAndParseBackupFile(
      password: password,
      onPasswordRequired: onPasswordRequired,
    );
    if (data == null) return 0;
    return restoreBackupData(data);
  }

  static const Map<String, List<String>> entityGroupTables = {
    'accounts': ['accounts'],
    'transactions': [
      'transactions',
      'transaction_splits',
      'transaction_presets'
    ],
    'categories': ['categories'],
    'recurring': ['recurring_payments', 'recurring_history'],
    'loans': ['loans', 'loan_payments'],
    'lent_money': ['lended_people', 'lended_money', 'lended_payments'],
    'certificates': ['certificates'],
    'invoices': ['invoices'],
    'budgets': ['budgets'],
    'assets': ['assets'],
    'wishlist_goals': ['wishlist', 'savings_goals', 'savings_contributions'],
    'net_worth': ['net_worth_snapshots'],
    'settings': [],
  };

  Future<String?> createSelectiveBackup(Set<String> selectedGroups,
      {String? dialogTitle, String? password}) async {
    final tables = <String>{};
    for (final group in selectedGroups) {
      final tList = entityGroupTables[group];
      if (tList != null) tables.addAll(tList);
    }
    final dt = DateTime.now();
    final timestamp = DateFormat('yyyyMMdd_HHmmss', 'en_US').format(dt);
    final data = await DBHelper.exportSelective(tables);
    Map<String, Uint8List> invoiceFiles = const {};
    if (selectedGroups.contains('invoices')) {
      final relPaths = BackupBuilder.collectInvoiceRelativePaths(data);
      if (relPaths.isNotEmpty) {
        final exported =
            await InvoiceStorageService().exportFilesWithReport(relPaths);
        invoiceFiles = exported.bytes;
      }
    }
    if (selectedGroups.contains('settings')) {
      data['settings'] = settings.toJson();
    }
    data['exported_at'] = dt.toIso8601String();

    final zipBytes = await BackupBuilder.buildZipFromDataAsync(
      data,
      invoiceFiles: invoiceFiles,
    );
    final bool encrypt = password != null && password.isNotEmpty;
    final Uint8List bytes = encrypt
        ? await BackupEncryptionService.encryptBytes(
            data: zipBytes,
            password: password,
          )
        : zipBytes;
    final fileName = encrypt
        ? 'expensy_selective_backup_$timestamp.enc'
        : 'expensy_selective_backup_$timestamp.zip';
    final mimeType =
        encrypt ? 'application/octet-stream' : 'application/zip';

    final saveUri = await FilePickerPlatform.instance.saveFile(
      dialogTitle: dialogTitle,
      fileName: fileName,
      bytes: bytes,
      mimeType: mimeType,
    );
    if (saveUri != null) {
      settings.lastManualBackupMs = DateTime.now().millisecondsSinceEpoch;
      await _saveSettings();
    }
    return saveUri?.toString();
  }

  Future<void> restoreSelective(
      Map<String, dynamic> data, Set<String> selectedGroups) async {
    await _serializeMutation(() async {
      final preview = BackupValidator.validate(data);
      if (!preview.isValid) {
        throw FormatException(
          preview.errorMessage ?? 'Invalid backup file: schema incompatible.',
        );
      }

      AppSettings? parsedSettings;
      if (selectedGroups.contains('settings') && data['settings'] is Map) {
        parsedSettings = _mergeRestoredSettings(
          AppSettings.fromJson(
            Map<String, dynamic>.from(data['settings'] as Map),
          ),
        );
      }

      final dbData = Map<String, dynamic>.from(data);
      final invoiceFilesBytes =
          dbData.remove('_invoice_files_bytes') as Map<String, Uint8List>?;

      final tables = <String>{};
      for (final group in selectedGroups) {
        final tList = entityGroupTables[group];
        if (tList != null) tables.addAll(tList);
      }

      await _createSafetySnapshot();
      await _retryOnDbLock(() async {
        if (tables.isNotEmpty) {
          await DBHelper.importSelective(dbData, tables);
        }
      });
      if (selectedGroups.contains('invoices') && dbData.containsKey('invoices')) {
        await _restoreInvoiceFilesFromBackup(
          dbData,
          invoiceFilesBytes,
          clearExisting: true,
        );
      }
      if (parsedSettings != null) {
        if (parsedSettings.appLockEnabled &&
            !(await AppLockService().hasPin())) {
          parsedSettings.appLockEnabled = false;
        }
        settings = parsedSettings;
        await _saveSettings(notify: false);
      }
      _historyCache.clear();
      await load(skipSideEffects: true);
    });
  }

  // ── Generic CSV Import, Template & Factory Reset (v1.3.0) ─────────────

  /// Saves a ready-to-fill generic CSV template file via the native file picker.
  Future<String?> saveGenericCsvTemplate({
    String dialogTitle = 'Save CSV Template',
  }) async {
    const csv = '\uFEFF'
        'Date,Type,Amount,Currency,Description,Category,Subcategory,Account,Note\r\n'
        '2026-12-01,expense,120.50,EGP,Supermarket Groceries,Food & Dining,Groceries,Main Bank,Weekly groceries\r\n'
        '2026-12-01,income,15000.00,EGP,Monthly Salary,Salary,,Main Bank,December salary\r\n';
    final bytes = Uint8List.fromList(utf8.encode(csv));
    final saveUri = await FilePickerPlatform.instance.saveFile(
      dialogTitle: dialogTitle,
      fileName: 'expensy_import_template.csv',
      mimeType: 'text/csv',
      bytes: bytes,
    );
    return saveUri?.toString();
  }

  static String _txFingerprint(
    DateTime date,
    double amount,
    String balanceAccountId,
    String description,
    String currency,
  ) {
    final day =
        '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
    final decimals = currencyDecimals(currency);
    final rounded = amount.abs().toStringAsFixed(decimals);
    final normDesc = description.trim().toLowerCase();
    return '$day|$rounded|$balanceAccountId|$normDesc';
  }

  static DateTime? _parseImportDate(String raw, {String dateFormat = 'auto'}) {
    final s = raw.trim();
    if (s.isEmpty) return null;

    bool isValidYmd(int y, int m, int d) {
      if (y < 1900 || y > 2150 || m < 1 || m > 12 || d < 1 || d > 31) {
        return false;
      }
      final dt = DateTime(y, m, d);
      return dt.year == y && dt.month == m && dt.day == d;
    }

    int expandYear(int y) {
      if (y >= 100) return y;
      return y >= 70 ? 1900 + y : 2000 + y;
    }

    // 1. Direct ISO-8601 (with optional time/offset) — validate calendar date
    //    explicitly so Dart's DateTime.tryParse never rolls 2026-02-31 -> 2026-03-03.
    final isoPrefix =
        RegExp(r'^(\d{4})-(\d{1,2})-(\d{1,2})(?:[T\s].*)?$').firstMatch(s);
    if (isoPrefix != null) {
      final y = int.tryParse(isoPrefix.group(1)!);
      final m = int.tryParse(isoPrefix.group(2)!);
      final d = int.tryParse(isoPrefix.group(3)!);
      if (y == null || m == null || d == null || !isValidYmd(y, m, d)) {
        return null;
      }
      final direct = DateTime.tryParse(s);
      if (direct != null) return direct;
    }

    // 2. Numeric Unix timestamps (seconds or milliseconds) or Excel serial dates
    if (RegExp(r'^\d+(?:\.\d+)?$').hasMatch(s)) {
      final numVal = double.tryParse(s);
      if (numVal != null && numVal.isFinite) {
        if (!s.contains('.') && s.length >= 12 && s.length <= 14) {
          final ms = int.tryParse(s);
          if (ms != null) {
            final dt = DateTime.fromMillisecondsSinceEpoch(ms);
            if (dt.year >= 1970 && dt.year <= 2150) return dt;
          }
        } else if (!s.contains('.') && s.length == 10) {
          final sec = int.tryParse(s);
          if (sec != null) {
            final dt = DateTime.fromMillisecondsSinceEpoch(sec * 1000);
            if (dt.year >= 1970 && dt.year <= 2150) return dt;
          }
        } else if (numVal >= 20000 && numVal <= 80000) {
          // Excel serial date (1899-12-30 epoch handles the 1900 leap-year bug).
          final wholeDays = numVal.floor();
          final fracMs = ((numVal - wholeDays) * 86400000).round();
          return DateTime(1899, 12, 30)
              .add(Duration(days: wholeDays, milliseconds: fracMs));
        }
      }
      return null;
    }

    // 3. YMD with '/', '.', or '-' plus optional time suffix
    final ymdMatch = RegExp(
      r'^(\d{4})[-/\.](\d{1,2})[-/\.](\d{1,2})(?:[T\s]+(\d{1,2}):(\d{2})(?::(\d{2}))?)?$',
    ).firstMatch(s);
    if (ymdMatch != null) {
      final y = int.tryParse(ymdMatch.group(1)!);
      final m = int.tryParse(ymdMatch.group(2)!);
      final d = int.tryParse(ymdMatch.group(3)!);
      if (y != null && m != null && d != null && isValidYmd(y, m, d)) {
        final hh = int.tryParse(ymdMatch.group(4) ?? '') ?? 0;
        final mm = int.tryParse(ymdMatch.group(5) ?? '') ?? 0;
        final ss = int.tryParse(ymdMatch.group(6) ?? '') ?? 0;
        return DateTime(y, m, d, hh, mm, ss);
      }
      return null;
    }

    // 4. DMY / MDY with 2- or 4-digit year and optional time suffix
    final dmyMatch = RegExp(
      r'^(\d{1,2})[-/\.](\d{1,2})[-/\.](\d{2}|\d{4})(?:[T\s]+(\d{1,2}):(\d{2})(?::(\d{2}))?)?$',
    ).firstMatch(s);
    if (dmyMatch != null) {
      final a = int.tryParse(dmyMatch.group(1)!);
      final b = int.tryParse(dmyMatch.group(2)!);
      final rawY = int.tryParse(dmyMatch.group(3)!);
      if (a != null && b != null && rawY != null) {
        final y = expandYear(rawY);
        final hh = int.tryParse(dmyMatch.group(4) ?? '') ?? 0;
        final mm = int.tryParse(dmyMatch.group(5) ?? '') ?? 0;
        final ss = int.tryParse(dmyMatch.group(6) ?? '') ?? 0;
        if (dateFormat == 'mdy') {
          if (isValidYmd(y, a, b)) return DateTime(y, a, b, hh, mm, ss);
          return null;
        }
        if (dateFormat == 'dmy' || dateFormat == 'auto') {
          if (isValidYmd(y, b, a)) return DateTime(y, b, a, hh, mm, ss);
          if (dateFormat == 'auto' && isValidYmd(y, a, b)) {
            return DateTime(y, a, b, hh, mm, ss);
          }
          return null;
        }
        // Fallback when user chose 'ymd' but row is DMY/MDY
        if (isValidYmd(y, b, a)) return DateTime(y, b, a, hh, mm, ss);
        if (isValidYmd(y, a, b)) return DateTime(y, a, b, hh, mm, ss);
      }
    }

    // 5. Common English month-name formats (e.g. "01 Dec 2026", "Dec 1, 2026")
    for (final pattern in const [
      'dd MMM yyyy',
      'd MMM yyyy',
      'MMM dd, yyyy',
      'MMM d, yyyy',
      'MMMM d, yyyy',
      'd MMMM yyyy',
    ]) {
      try {
        return DateFormat(pattern, 'en_US').parseStrict(s);
      } catch (_) {}
    }

    return null;
  }

  static double? _parseImportAmount(String raw, {String currency = 'USD'}) {
    var trimmed = raw.trim();
    if (trimmed.isEmpty) return null;

    bool negative = false;
    if (trimmed.startsWith('(') && trimmed.endsWith(')')) {
      negative = true;
      trimmed = trimmed.substring(1, trimmed.length - 1).trim();
    } else if (trimmed.endsWith('-') && !trimmed.startsWith('-')) {
      negative = true;
      trimmed = trimmed.substring(0, trimmed.length - 1).trim();
    }

    var cleaned = trimmed.replaceAll(RegExp(r'[^\d\.,\-+]'), '');
    if (cleaned.isEmpty) return null;
    if (cleaned.startsWith('-')) {
      negative = true;
      cleaned = cleaned.substring(1);
    } else if (cleaned.startsWith('+')) {
      cleaned = cleaned.substring(1);
    }
    if (cleaned.isEmpty || cleaned.contains('-') || cleaned.contains('+')) {
      return null;
    }

    final lastComma = cleaned.lastIndexOf(',');
    final lastDot = cleaned.lastIndexOf('.');
    if (lastComma != -1 && lastDot != -1) {
      if (lastComma > lastDot) {
        // European format: 1.234,56
        cleaned = cleaned.replaceAll('.', '').replaceAll(',', '.');
      } else {
        // US/UK format: 1,234.56
        cleaned = cleaned.replaceAll(',', '');
      }
    } else if (lastComma != -1) {
      final digitsAfter = cleaned.length - lastComma - 1;
      final commaCount = ','.allMatches(cleaned).length;
      final dec = currencyDecimals(currency);
      if (commaCount == 1 && (digitsAfter == 1 || digitsAfter == 2)) {
        cleaned = cleaned.replaceAll(',', '.');
      } else if (commaCount == 1 && digitsAfter == 3 && dec == 3) {
        // Respect 3-decimal currencies (KWD/BHD/JOD/OMR/TND/IQD): "12,345" -> 12.345
        cleaned = cleaned.replaceAll(',', '.');
      } else {
        cleaned = cleaned.replaceAll(',', '');
      }
    }

    final val = double.tryParse(cleaned);
    if (val == null || !val.isFinite) return null;
    return negative ? -val.abs() : val;
  }

  /// Classifies a CSV transaction type hint without false substring matches
  /// (`credit card`, `subscription`, `recurring`, `crypto`, `principal`, etc.).
  /// Returns `'income'`, `'expense'`, `'transfer'`, or `null` (ambiguous).
  static String? _classifyCsvTxType(String rawHint) {
    final norm = rawHint.trim().toLowerCase();
    if (norm.isEmpty) return null;
    if (norm == 'transfer' ||
        norm == 'internal transfer' ||
        norm == 'transfer in' ||
        norm == 'transfer out' ||
        norm == 'xfer') {
      return 'transfer';
    }
    const incomeExact = {
      'income',
      'inc',
      'cr',
      'credit',
      'deposit',
      'inflow',
      'earning',
      'salary',
      '+',
    };
    const expenseExact = {
      'expense',
      'exp',
      'dr',
      'debit',
      'withdrawal',
      'withdraw',
      'outflow',
      'spend',
      'payment',
      'purchase',
      '-',
    };
    if (incomeExact.contains(norm)) return 'income';
    if (expenseExact.contains(norm)) return 'expense';

    final tokens = norm
        .split(RegExp(r'[^a-z]+'))
        .where((t) => t.isNotEmpty)
        .toSet();
    if (tokens.contains('transfer') || tokens.contains('xfer')) {
      return 'transfer';
    }
    if (tokens.contains('income') ||
        tokens.contains('deposit') ||
        tokens.contains('inflow') ||
        tokens.contains('cr')) {
      if (!tokens.contains('card') &&
          !tokens.contains('expense') &&
          !tokens.contains('debit')) {
        return 'income';
      }
    }
    if (tokens.contains('expense') ||
        tokens.contains('debit') ||
        tokens.contains('dr') ||
        tokens.contains('withdrawal') ||
        tokens.contains('withdraw') ||
        tokens.contains('outflow')) {
      return 'expense';
    }
    return null;
  }

  static int _trackWalletCategoryIcon(String name, String type) {
    final lower = name.toLowerCase();
    if (lower.contains('food') || lower.contains('dining') || lower.contains('restaurant')) {
      return 13;
    }
    if (lower.contains('grocer')) return 16;
    if (lower.contains('coffee') || lower.contains('cafe')) return 14;
    if (lower.contains('bill') || lower.contains('util')) return 10;
    if (lower.contains('home') || lower.contains('rent') || lower.contains('house')) {
      return 17;
    }
    if (lower.contains('transport') || lower.contains('car') || lower.contains('fuel')) {
      return 23;
    }
    if (lower.contains('gift')) return 12;
    if (lower.contains('invest')) return 5;
    if (lower.contains('saving')) return 4;
    if (lower.contains('salary') || type == 'income') return 8;
    return 1;
  }

  /// Imports column-mapped rows from a generic CSV file inside a mutex with an
  /// automatic pre-import safety snapshot (supporting Undo Restore), duplicate
  /// skipping, strict date/amount parsing, subcategory creation, and transfer
  /// category (`sys_transfer`) enforcement.
  Future<ImportResult> importGenericCsv({
    required List<List<String>> rows,
    required int dateCol,
    required int amountCol,
    int? typeCol,
    int? descCol,
    int? accountCol,
    int? categoryCol,
    int? subcategoryCol,
    int? currencyCol,
    int? noteCol,
    String dateFormat = 'auto',
    String? fallbackAccountId,
  }) async {
    if (dateCol < 0 || amountCol < 0) {
      throw const FormatException('Date and Amount column indices must be >= 0.');
    }
    return await _serializeMutation<ImportResult>(() async {
      final nonGoldAccounts = accounts.where((a) => !a.isGold).toList();
      final fallbackAcc = (fallbackAccountId != null &&
              fallbackAccountId.isNotEmpty)
          ? nonGoldAccounts.firstWhereOrNull((a) => a.id == fallbackAccountId)
          : null;
      final defaultAcc = fallbackAcc ?? nonGoldAccounts.firstOrNull;
      if (defaultAcc == null) {
        throw StateError(
          'No non-gold account available to import CSV transactions into.',
        );
      }

      final defaultExpCat =
          userCategories.where((c) => c.type == 'expense' && !c.isSubcategory).firstOrNull ??
              userCategories.where((c) => c.type == 'expense').firstOrNull;
      final defaultIncCat =
          userCategories.where((c) => c.type == 'income' && !c.isSubcategory).firstOrNull ??
              userCategories.where((c) => c.type == 'income').firstOrNull;

      String cell(List<String> row, int? idx) =>
          (idx != null && idx >= 0 && idx < row.length) ? row[idx].trim() : '';

      final existingFingerprints = <String>{
        for (final t in transactions)
          _txFingerprint(
            t.date,
            t.amount,
            t.accountId,
            t.description,
            t.currency.isEmpty
                ? (accountById(t.accountId)?.currency ?? settings.currency)
                : t.currency,
          ),
      };

      const palette = <int>[
        0xFF1565C0,
        0xFFE65100,
        0xFF2E7D32,
        0xFF880E4F,
        0xFF00838F,
        0xFF6A1B9A,
        0xFFF9A825,
        0xFFAD1457,
      ];
      final workingCategories = List<AppCategory>.from(categories);
      final newCategories = <AppCategory>[];
      final warnings = <String>{};

      AppCategory? resolveCategoryAndSub(
        String rawCat,
        String rawSub,
        String catType,
      ) {
        final fallback = catType == 'income' ? defaultIncCat : defaultExpCat;
        if (rawCat.isEmpty && rawSub.isEmpty) return fallback;

        AppCategory? parent;
        if (rawCat.isNotEmpty) {
          parent = workingCategories.firstWhereOrNull(
            (c) =>
                !c.isSystem &&
                !c.isSubcategory &&
                c.type == catType &&
                c.name.toLowerCase() == rawCat.toLowerCase(),
          );
          if (parent == null && rawSub.isNotEmpty) {
            parent = AppCategory(
              id: newId(),
              name: rawCat,
              type: catType,
              colorValue: palette[workingCategories.length % palette.length],
              iconCodePoint: _trackWalletCategoryIcon(rawCat, catType),
              orderIndex: workingCategories.length,
            );
            workingCategories.add(parent);
            newCategories.add(parent);
          } else if (parent == null) {
            return fallback;
          }
        }

        if (rawSub.isNotEmpty && parent != null) {
          final existingSub = workingCategories.firstWhereOrNull(
            (c) =>
                !c.isSystem &&
                c.parentId == parent!.id &&
                c.name.toLowerCase() == rawSub.toLowerCase(),
          );
          if (existingSub != null) return existingSub;
          final sub = AppCategory(
            id: newId(),
            name: rawSub,
            type: parent.type,
            colorValue: parent.colorValue,
            iconCodePoint: parent.iconCodePoint > 0 ? parent.iconCodePoint : 1,
            orderIndex: workingCategories.length,
            parentId: parent.id,
          );
          workingCategories.add(sub);
          newCategories.add(sub);
          return sub;
        }
        return parent ?? fallback;
      }

      int skipped = 0;
      int duplicates = 0;

      final candidateRows = <({
        DateTime date,
        double parsedAmt,
        String txType,
        Account acc,
        String balAccId,
        Account balAcc,
        String rawCat,
        String rawSub,
        String desc,
        String note,
        String resolvedCur,
      })>[];

      for (final row in rows) {
        final date = _parseImportDate(cell(row, dateCol), dateFormat: dateFormat);
        if (date == null) {
          skipped++;
          continue;
        }

        final accName = cell(row, accountCol);
        var acc = accName.isNotEmpty
            ? nonGoldAccounts.firstWhereOrNull(
                (a) => a.name.toLowerCase() == accName.toLowerCase(),
              )
            : null;
        if (accName.isNotEmpty && acc == null) {
          final goldMatch = accounts.firstWhereOrNull(
            (a) => a.isGold && a.name.toLowerCase() == accName.toLowerCase(),
          );
          if (goldMatch != null) {
            warnings.add(
              'Account "${goldMatch.name}" is a gold account; routed row(s) to "${defaultAcc.name}".',
            );
          }
        }
        acc ??= defaultAcc;

        final rawCur = cell(row, currencyCol).toUpperCase();
        String resolvedCur;
        if (rawCur.isEmpty) {
          resolvedCur = acc.currency;
        } else if (_validCurrencyCodes.contains(rawCur)) {
          resolvedCur = rawCur;
        } else {
          warnings.add(
            'Unknown currency "$rawCur"; used "${acc.currency}" instead.',
          );
          resolvedCur = acc.currency;
        }

        final parsedAmt = _parseImportAmount(
          cell(row, amountCol),
          currency: resolvedCur,
        );
        if (parsedAmt == null || parsedAmt == 0 || !parsedAmt.isFinite) {
          skipped++;
          continue;
        }

        final typeHint = cell(row, typeCol);
        final classified = _classifyCsvTxType(typeHint);
        final txType = classified ?? (parsedAmt > 0 ? 'income' : 'expense');

        final balAccId = balanceAccountIdFor(acc.id);
        final balAcc = accountById(balAccId) ?? acc;
        if (balAcc.isGold) {
          skipped++;
          continue;
        }

        candidateRows.add((
          date: date,
          parsedAmt: parsedAmt,
          txType: txType,
          acc: acc,
          balAccId: balAccId,
          balAcc: balAcc,
          rawCat: cell(row, categoryCol),
          rawSub: cell(row, subcategoryCol),
          desc: cell(row, descCol),
          note: cell(row, noteCol),
          resolvedCur: resolvedCur,
        ));
      }

      // Pair matching opposite-sign transfer rows within 5s.
      final transferGroupByIdx = <int, String>{};
      for (int i = 0; i < candidateRows.length; i++) {
        final r = candidateRows[i];
        if (r.txType != 'transfer' || transferGroupByIdx.containsKey(i)) {
          continue;
        }
        final absAmt = r.parsedAmt.abs();
        int? matchIdx;
        for (int j = i + 1; j < candidateRows.length; j++) {
          if (transferGroupByIdx.containsKey(j)) continue;
          final cand = candidateRows[j];
          if (cand.txType != 'transfer') continue;
          if (cand.balAccId == r.balAccId) continue;
          if (cand.date.difference(r.date).inSeconds.abs() <= 5 &&
              cand.parsedAmt * r.parsedAmt < 0 &&
              (cand.resolvedCur != r.resolvedCur ||
                  (cand.parsedAmt.abs() - absAmt).abs() < 0.001)) {
            matchIdx = j;
            break;
          }
        }
        final gid = matchIdx != null ? newId() : 'tr_csv_single_${newId()}';
        transferGroupByIdx[i] = gid;
        if (matchIdx != null) transferGroupByIdx[matchIdx] = gid;
      }

      final newTransactions = <AppTransaction>[];
      final accountDeltas = <String, double>{};

      for (int i = 0; i < candidateRows.length; i++) {
        final r = candidateRows[i];
        final absAmt = r.parsedAmt.abs();
        final isTransfer = r.txType == 'transfer';
        final isIncome = isTransfer
            ? (r.desc.toLowerCase().contains('transfer in') || r.parsedAmt > 0)
            : r.txType == 'income';

        final cat = isTransfer
            ? null
            : resolveCategoryAndSub(
                r.rawCat,
                r.rawSub,
                isIncome ? 'income' : 'expense',
              );
        final resolvedDesc = r.desc.isNotEmpty
            ? r.desc
            : (isTransfer
                ? (isIncome ? 'Transfer in' : 'Transfer out')
                : (cat?.name ?? 'Imported'));

        final fp = _txFingerprint(
          r.date,
          absAmt,
          r.balAccId,
          resolvedDesc,
          r.resolvedCur,
        );
        if (existingFingerprints.contains(fp)) {
          duplicates++;
          continue;
        }
        existingFingerprints.add(fp);

        final tx = AppTransaction(
          id: newId(),
          type: isIncome ? 'income' : 'expense',
          amount: absAmt,
          description: resolvedDesc,
          accountId: r.balAccId,
          paidViaAccountId: r.balAccId != r.acc.id ? r.acc.id : null,
          categoryId: isTransfer ? 'sys_transfer' : (cat?.id ?? ''),
          date: r.date,
          note: r.note,
          currency: r.resolvedCur == r.balAcc.currency ? '' : r.resolvedCur,
          transferGroupId: isTransfer ? transferGroupByIdx[i] : null,
        );

        final double accAmt;
        if (r.resolvedCur == r.balAcc.currency) {
          accAmt = absAmt;
        } else {
          final converted =
              convertBetween(absAmt, r.resolvedCur, r.balAcc.currency);
          if (converted == null) {
            warnings.add(
              'Exchange rate unavailable for ${r.resolvedCur}→${r.balAcc.currency}; applied 1:1.',
            );
            accAmt = absAmt;
          } else {
            accAmt = converted;
          }
        }
        newTransactions.add(tx);
        accountDeltas[r.balAccId] =
            (accountDeltas[r.balAccId] ?? 0.0) + (isIncome ? accAmt : -accAmt);
      }

      if (newTransactions.isNotEmpty) {
        await _createSafetySnapshot();
        await _retryOnDbLock(
          () => DBHelper.batchImportExternal(
            newAccounts: const [],
            newCategories: newCategories,
            newTransactions: newTransactions,
            accountBalanceDeltas: accountDeltas,
          ),
        );
        if (newCategories.isNotEmpty) {
          categories = await DBHelper.getCategories();
        }
        transactions = await DBHelper.getTransactions();
        accounts = await DBHelper.getAccounts();
        notifyListeners();
        updateHomeWidgets();
        recordNetWorthSnapshot();
      }
      final result = ImportResult(
        source: 'csv',
        imported: newTransactions.length,
        skipped: skipped,
        duplicates: duplicates,
        warnings: warnings.toList(),
      );
      lastExternalImportCount = result.imported;
      lastImportResult = result;
      return result;
    });
  }

  /// Creates a local safety snapshot (kept on disk so the user can undo an
  /// accidental factory reset), wipes all data tables, deletes local invoice
  /// files, cancels notifications, disables auto-backup, clears App Lock PIN,
  /// resets settings to defaults, and reloads cleanly.
  Future<void> factoryResetAllData() async {
    await _serializeMutation(() async {
      await _createSafetySnapshot();

      // Disable background auto-backup so it can never overwrite backups with an empty DB.
      try {
        await AutoBackupService.disableAndClearConfig();
      } catch (_) {}

      // Cancel all pending reminders across every notification domain.
      try {
        await _notif.cancelAll();
        await _lendedNotif.cancelAll();
        await _budgetNotif.cancelAll();
        await _loanNotif.cancelAll();
        await CreditReminderService().cancelAll();
        await CertificateReminderService().cancelAll();
        await InvoiceWarrantyReminderService().cancelAll();
        await _dailyNotif.cancelDailyReminder();
        await NotificationCore.cancel(AutoBackupService.failureNotificationId);
      } catch (_) {}

      // Clear queued installment celebrations so stale popups never appear post-reset.
      try {
        final prefs = await SharedPreferences.getInstance();
        await prefs.remove('pending_installment_celebrations');
      } catch (_) {}

      // Clear all local invoice scans & orphaned directories
      await InvoiceStorageService().clearAllInvoiceFiles();

      // Wipe all 20 tables via empty importAll (re-seeds default + system categories)
      final emptyData = <String, dynamic>{
        'version': AppDatabase.currentSchemaVersion,
        for (final t in AppDatabase.backupTables) t: <Map<String, dynamic>>[],
      };
      await _retryOnDbLock(() => DBHelper.importAll(emptyData));

      // Clear App Lock PIN and privacy flag
      await AppLockService().clearPin();
      await AppLockService().setSecureFlag(false);

      // Reset settings while keeping onboarded=true so user stays in app cleanly
      final preservedLang = settings.languageCode;
      settings = AppSettings(
        onboarded: true,
        languageCode: preservedLang,
      );
      setNumberFormatConfig(settings.numberFormat);
      setDateFormatConfig(settings.dateFormat);
      await _saveSettings(notify: false);

      _historyCache.clear();
      _alertedBudgetPeriods.clear();
      _blockedAutoPayIds.clear();
      lastExternalImportCount = 0;
      lastImportResult = null;
      isTransactionSelectionMode = false;
      await load(skipSideEffects: true);
      updateHomeWidgets();
    });
  }

  // ── External Backups ──────────────────────────────────────────────────
  int lastExternalImportCount = 0;
  ImportResult? lastImportResult;

  Future<bool> restoreExternalBackup(String source) async {
    if (source != 'greenstash' && source != 'trackwallet') {
      throw ArgumentError.value(source, 'source', 'Unsupported external source.');
    }
    final isJson = source == 'greenstash';
    final isCsv = source == 'trackwallet';
    final pickedFiles = await FilePickerPlatform.instance.pickFiles(
      type: (isJson || isCsv) ? FileType.custom : FileType.any,
      allowedExtensions: isJson ? ['json'] : (isCsv ? ['csv'] : null),
    );
    if (pickedFiles.isEmpty) return false;

    final picked = pickedFiles.first;
    final rawExt = picked.extension?.toLowerCase();
    final nameLower = picked.name.toLowerCase();
    final matchesJson = rawExt == 'json' ||
        ((rawExt == null || rawExt.isEmpty) && nameLower.endsWith('.json'));
    final matchesCsv = rawExt == 'csv' ||
        ((rawExt == null || rawExt.isEmpty) && nameLower.endsWith('.csv'));
    if (isJson && !matchesJson) {
      throw const FormatException('Please select a .json file.');
    }
    if (isCsv && !matchesCsv) {
      throw const FormatException('Please select a .csv file.');
    }

    List<int> rawBytes;
    final path = picked.path;
    try {
      rawBytes = await picked.readAsBytes();
    } catch (_) {
      if (path != null) {
        rawBytes = await File(path).readAsBytes();
      } else {
        rethrow;
      }
    }
    final contentStr = decodeTextBytes(rawBytes);

    if (source == 'greenstash') {
      final result = await _restoreGreenStash(contentStr);
      lastImportResult = result;
      lastExternalImportCount = result.imported;
    } else {
      final result = await restoreTrackWallet(contentStr);
      lastImportResult = result;
      lastExternalImportCount = result.imported;
    }
    return true;
  }

  /// Imports transactions, accounts, parent categories, subcategories, and
  /// paired/single-leg transfers from a TrackWallet CSV export.
  Future<ImportResult> restoreTrackWallet(String csvContent) async {
    return await _serializeMutation<ImportResult>(() async {
      final allRows = parseCsvRows(csvContent, delimiter: ',');

      int startIndex = -1;
      for (int i = 0; i < allRows.length; i++) {
        final r = allRows[i];
        if (r.length >= 5 &&
            r[0].trim().toLowerCase() == 'date' &&
            r[1].trim().toLowerCase() == 'transaction' &&
            r[2].trim().toLowerCase() == 'account' &&
            r[3].trim().toLowerCase() == 'currency' &&
            r[4].trim().toLowerCase() == 'amount') {
          startIndex = i + 1;
          break;
        }
      }
      if (startIndex == -1) {
        throw const FormatException(
          'Invalid TrackWallet CSV format: Header row not found.',
        );
      }

      const palette = <int>[
        0xFF1565C0,
        0xFFE65100,
        0xFF2E7D32,
        0xFF880E4F,
        0xFF00838F,
        0xFF6A1B9A,
        0xFFF9A825,
        0xFFAD1457,
        0xFF00695C,
        0xFFD84315,
        0xFF283593,
        0xFF558B2F,
      ];

      // Smart parent category aliases (TrackWallet -> Expensy default names).
      const parentAliases = <String, List<String>>{
        'food': ['food & dining', 'food'],
        'bills': ['bills & utilities', 'bills'],
        'transport': ['transport', 'transportation'],
        'shopping': ['shopping'],
        'health': ['health', 'medical'],
        'leisure': ['entertainment', 'leisure'],
        'personal care': ['personal care'],
        'misc': ['other expense', 'misc', 'miscellaneous'],
        'miscellaneous': ['other expense', 'miscellaneous', 'misc'],
        'salary': ['salary'],
        'investments': ['investments'],
        'gifts': ['gifts'],
        'education': ['education'],
      };

      final parsedRows = <({
        DateTime date,
        String txType,
        String accountName,
        String currency,
        double signedAmount,
        String categoryName,
        String subcategoryName,
        String note,
      })>[];

      final currencyCounts = <String, int>{};
      int skipped = 0;

      for (int i = startIndex; i < allRows.length; i++) {
        final row = allRows[i];
        if (row.length < 7) {
          skipped++;
          continue;
        }

        final date = _parseImportDate(row[0]);
        if (date == null) {
          skipped++;
          continue;
        }
        final txType = row[1].trim();
        final accountName = row[2].trim();
        final rawCur = row[3].trim().toUpperCase();
        final currency = rawCur.isNotEmpty ? rawCur : settings.currency;
        final signedAmount = _parseImportAmount(row[4], currency: currency);
        if (signedAmount == null || signedAmount == 0 || !signedAmount.isFinite) {
          skipped++;
          continue;
        }

        final categoryName = row[6].trim();
        final subcategoryName = row.length > 7 ? row[7].trim() : '';
        final note = row.length > 8 ? row[8].trim() : '';

        currencyCounts[currency] = (currencyCounts[currency] ?? 0) + 1;
        parsedRows.add((
          date: date,
          txType: txType,
          accountName: accountName.isEmpty ? 'Imported Account' : accountName,
          currency: currency,
          signedAmount: signedAmount,
          categoryName: categoryName,
          subcategoryName: subcategoryName,
          note: note,
        ));
      }

      if (parsedRows.isEmpty) {
        throw const FormatException(
          'No valid transactions found in TrackWallet CSV.',
        );
      }

      // Adopt CSV primary currency during initial onboarding (persisted before reload!).
      String? adoptedPrimaryCur;
      if (!settings.onboarded && currencyCounts.isNotEmpty) {
        final primaryCur = (currencyCounts.entries.toList()
              ..sort((a, b) => b.value.compareTo(a.value)))
            .first
            .key;
        if (primaryCur.isNotEmpty) {
          adoptedPrimaryCur = primaryCur;
        }
      }

      final workingAccounts = List<Account>.from(accounts);
      final newAccounts = <Account>[];
      final accountDeltas = <String, double>{};
      final warnings = <String>{};

      Account resolveAccount(String name, String currency) {
        final existing = workingAccounts.firstWhereOrNull(
          (a) => !a.isGold && a.name.toLowerCase() == name.toLowerCase(),
        );
        if (existing != null) return existing;
        final goldConflict = workingAccounts.any(
          (a) => a.isGold && a.name.toLowerCase() == name.toLowerCase(),
        );
        final resolvedName = goldConflict ? '$name (Imported)' : name;
        if (goldConflict) {
          warnings.add(
            'Account "$name" matched an existing gold account; created "$resolvedName".',
          );
        }
        final acc = Account(
          id: newId(),
          name: resolvedName,
          type: 'bank',
          currency: currency,
          balance: 0,
          colorValue: palette[workingAccounts.length % palette.length],
          orderIndex: workingAccounts.length,
        );
        workingAccounts.add(acc);
        newAccounts.add(acc);
        return acc;
      }

      final workingCategories = List<AppCategory>.from(categories);
      final newCategories = <AppCategory>[];

      AppCategory resolveParentCategory(String rawName, String catType) {
        final cleanName = rawName.isEmpty
            ? (catType == 'income' ? 'Other Income' : 'Other Expense')
            : rawName;
        final lower = cleanName.toLowerCase();
        final aliases = parentAliases[lower] ?? [lower];

        final existing = workingCategories.firstWhereOrNull(
          (c) =>
              !c.isSystem &&
              !c.isSubcategory &&
              c.type == catType &&
              aliases.contains(c.name.toLowerCase()),
        );
        if (existing != null) return existing;

        final cat = AppCategory(
          id: newId(),
          name: cleanName,
          type: catType,
          colorValue: palette[workingCategories.length % palette.length],
          iconCodePoint: _trackWalletCategoryIcon(cleanName, catType),
          orderIndex: workingCategories.length,
        );
        workingCategories.add(cat);
        newCategories.add(cat);
        return cat;
      }

      AppCategory resolveSubcategory(AppCategory parent, String subName) {
        final lower = subName.toLowerCase();
        final existing = workingCategories.firstWhereOrNull(
          (c) =>
              !c.isSystem &&
              c.parentId == parent.id &&
              c.name.toLowerCase() == lower,
        );
        if (existing != null) return existing;

        final sub = AppCategory(
          id: newId(),
          name: subName,
          type: parent.type,
          colorValue: parent.colorValue,
          iconCodePoint: parent.iconCodePoint > 0
              ? parent.iconCodePoint
              : _trackWalletCategoryIcon(subName, parent.type),
          orderIndex: workingCategories.length,
          parentId: parent.id,
        );
        workingCategories.add(sub);
        newCategories.add(sub);
        return sub;
      }

      // Pair matching opposite-sign Transfer rows:
      // 1. Same-currency exact amount within 5s.
      // 2. Cross-currency unique opposite-sign match within 5s on distinct accounts.
      final transferGroupByIndex = <int, String>{};
      for (int i = 0; i < parsedRows.length; i++) {
        final r = parsedRows[i];
        if (r.txType.toLowerCase() != 'transfer' ||
            transferGroupByIndex.containsKey(i)) {
          continue;
        }
        final absAmt = r.signedAmount.abs();
        int? matchIdx;
        for (int j = i + 1; j < parsedRows.length; j++) {
          if (transferGroupByIndex.containsKey(j)) continue;
          final cand = parsedRows[j];
          if (cand.txType.toLowerCase() != 'transfer') continue;
          if (cand.currency == r.currency &&
              (cand.signedAmount.abs() - absAmt).abs() < 0.001 &&
              cand.signedAmount * r.signedAmount < 0 &&
              cand.accountName.toLowerCase() != r.accountName.toLowerCase() &&
              cand.date.difference(r.date).inSeconds.abs() <= 5) {
            matchIdx = j;
            break;
          }
        }
        if (matchIdx == null) {
          final crossCandidates = <int>[];
          for (int j = i + 1; j < parsedRows.length; j++) {
            if (transferGroupByIndex.containsKey(j)) continue;
            final cand = parsedRows[j];
            if (cand.txType.toLowerCase() != 'transfer') continue;
            if (cand.currency != r.currency &&
                cand.signedAmount * r.signedAmount < 0 &&
                cand.accountName.toLowerCase() != r.accountName.toLowerCase() &&
                cand.date.difference(r.date).inSeconds.abs() <= 5) {
              crossCandidates.add(j);
            }
          }
          if (crossCandidates.length == 1) {
            matchIdx = crossCandidates.first;
          }
        }
        final groupId = matchIdx != null ? newId() : 'tr_tw_single_${newId()}';
        transferGroupByIndex[i] = groupId;
        if (matchIdx != null) {
          transferGroupByIndex[matchIdx] = groupId;
        }
      }

      final existingFingerprints = <String>{
        for (final t in transactions)
          _txFingerprint(
            t.date,
            t.amount,
            t.accountId,
            t.description,
            t.currency.isEmpty
                ? (accountById(t.accountId)?.currency ?? settings.currency)
                : t.currency,
          ),
      };

      final newTransactions = <AppTransaction>[];
      int duplicates = 0;

      Account resolveBalanceAcc(Account acc) {
        if (acc.isDebit &&
            acc.linkedAccountId != null &&
            acc.linkedAccountId!.isNotEmpty) {
          final parent = workingAccounts
              .firstWhereOrNull((a) => a.id == acc.linkedAccountId && !a.isGold);
          if (parent != null) return parent;
        }
        return acc;
      }

      for (int i = 0; i < parsedRows.length; i++) {
        final r = parsedRows[i];
        final acc = resolveAccount(r.accountName, r.currency);
        final balAcc = resolveBalanceAcc(acc);
        final absAmt = r.signedAmount.abs();
        final lowerType = r.txType.toLowerCase();

        if (lowerType == 'transfer') {
          final isIncoming = r.signedAmount > 0;
          final desc = isIncoming ? 'Transfer in' : 'Transfer out';
          final fp = _txFingerprint(r.date, absAmt, balAcc.id, desc, r.currency);
          if (existingFingerprints.contains(fp)) {
            duplicates++;
            continue;
          }
          existingFingerprints.add(fp);

          final tx = AppTransaction(
            id: newId(),
            type: isIncoming ? 'income' : 'expense',
            amount: absAmt,
            description: desc,
            accountId: balAcc.id,
            paidViaAccountId: balAcc.id != acc.id ? acc.id : null,
            categoryId: 'sys_transfer',
            date: r.date,
            note: r.note,
            currency: r.currency == balAcc.currency ? '' : r.currency,
            transferGroupId: transferGroupByIndex[i],
          );
          newTransactions.add(tx);
          final double deltaAmt;
          if (r.currency == balAcc.currency) {
            deltaAmt = absAmt;
          } else {
            final converted = convertBetween(absAmt, r.currency, balAcc.currency);
            if (converted == null) {
              warnings.add(
                'Exchange rate unavailable for ${r.currency}→${balAcc.currency}; applied 1:1.',
              );
              deltaAmt = absAmt;
            } else {
              deltaAmt = converted;
            }
          }
          accountDeltas[balAcc.id] = (accountDeltas[balAcc.id] ?? 0.0) +
              (isIncoming ? deltaAmt : -deltaAmt);
        } else {
          final isIncome = lowerType == 'income' ||
              (lowerType != 'expense' && r.signedAmount > 0);
          final catType = isIncome ? 'income' : 'expense';
          final parentCat = resolveParentCategory(r.categoryName, catType);
          final targetCat = r.subcategoryName.isNotEmpty
              ? resolveSubcategory(parentCat, r.subcategoryName)
              : parentCat;

          final desc = r.note.isNotEmpty
              ? r.note
              : (r.subcategoryName.isNotEmpty
                  ? r.subcategoryName
                  : parentCat.name);

          final fp = _txFingerprint(r.date, absAmt, balAcc.id, desc, r.currency);
          if (existingFingerprints.contains(fp)) {
            duplicates++;
            continue;
          }
          existingFingerprints.add(fp);

          final tx = AppTransaction(
            id: newId(),
            type: catType,
            amount: absAmt,
            description: desc,
            accountId: balAcc.id,
            paidViaAccountId: balAcc.id != acc.id ? acc.id : null,
            categoryId: targetCat.id,
            date: r.date,
            note: r.note,
            currency: r.currency == balAcc.currency ? '' : r.currency,
          );
          newTransactions.add(tx);
          final double deltaAmt;
          if (r.currency == balAcc.currency) {
            deltaAmt = absAmt;
          } else {
            final converted = convertBetween(absAmt, r.currency, balAcc.currency);
            if (converted == null) {
              warnings.add(
                'Exchange rate unavailable for ${r.currency}→${balAcc.currency}; applied 1:1.',
              );
              deltaAmt = absAmt;
            } else {
              deltaAmt = converted;
            }
          }
          accountDeltas[balAcc.id] =
              (accountDeltas[balAcc.id] ?? 0.0) + (isIncome ? deltaAmt : -deltaAmt);
        }
      }

      if (newTransactions.isNotEmpty) {
        await _createSafetySnapshot();
        if (adoptedPrimaryCur != null) {
          settings.currency = adoptedPrimaryCur;
          await _saveSettings(notify: false);
        }
        await _retryOnDbLock(
          () => DBHelper.batchImportExternal(
            newAccounts: newAccounts,
            newCategories: newCategories,
            newTransactions: newTransactions,
            accountBalanceDeltas: accountDeltas,
          ),
        );
        await load(skipSideEffects: true);
      }

      final result = ImportResult(
        source: 'trackwallet',
        imported: newTransactions.length,
        skipped: skipped,
        duplicates: duplicates,
        warnings: warnings.toList(),
      );
      lastExternalImportCount = result.imported;
      lastImportResult = result;
      return result;
    });
  }

  static double? _parseJsonDouble(dynamic raw) {
    if (raw is num) {
      final d = raw.toDouble();
      return d.isFinite ? d : null;
    }
    if (raw is String) {
      final d = double.tryParse(raw.trim());
      return (d != null && d.isFinite) ? d : null;
    }
    return null;
  }

  static DateTime? _parseJsonTimestamp(dynamic raw) {
    if (raw is num && raw.isFinite) {
      final v = raw.toInt();
      if (v <= 0) return null;
      // Seconds vs milliseconds heuristic
      final ms = v < 100000000000 ? v * 1000 : v;
      final dt = DateTime.fromMillisecondsSinceEpoch(ms);
      return (dt.year >= 1970 && dt.year <= 2150) ? dt : null;
    }
    if (raw is String && raw.trim().isNotEmpty) {
      return _parseImportDate(raw);
    }
    return null;
  }

  Future<ImportResult> _restoreGreenStash(String jsonStr) async {
    return _serializeMutation<ImportResult>(() async {
      final dynamic decoded = jsonDecode(BackupBuilder.stripUtf8Bom(jsonStr));
      if (decoded is! Map || decoded['data'] is! List) {
        throw const FormatException('Invalid GreenStash format.');
      }
      final items = decoded['data'] as List;
      if (items.isEmpty) {
        throw const FormatException('No savings goals found in GreenStash backup.');
      }

      final existingGoalKeys = <String>{
        for (final g in savingsGoals)
          '${g.name.trim().toLowerCase()}|${g.targetAmount.toStringAsFixed(2)}',
      };
      final existingContribKeys = <String>{
        for (final c in savingsContributions)
          '${c.goalId}|${c.date.millisecondsSinceEpoch ~/ 1000}|${c.amount.toStringAsFixed(2)}|${c.type}',
      };

      final goalsToInsert = <SavingsGoal>[];
      final contribsToInsert = <SavingsContribution>[];
      final warnings = <String>{};
      int skipped = 0;
      int duplicates = 0;

      for (final rawItem in items) {
        if (rawItem is! Map || rawItem['goal'] is! Map) {
          skipped++;
          continue;
        }
        final goal = rawItem['goal'] as Map;
        final rawTitle = goal['title'];
        final name = (rawTitle is String && rawTitle.trim().isNotEmpty)
            ? rawTitle.trim()
            : 'GreenStash Goal';
        final targetAmount = _parseJsonDouble(goal['targetAmount'])?.abs() ?? 0.0;
        if (!targetAmount.isFinite || targetAmount < 0) {
          skipped++;
          continue;
        }

        final goalKey = '${name.toLowerCase()}|${targetAmount.toStringAsFixed(2)}';
        if (existingGoalKeys.contains(goalKey)) {
          duplicates++;
          continue;
        }
        existingGoalKeys.add(goalKey);

        final targetDate = _parseJsonTimestamp(goal['deadline']);
        final goalId = newId();
        double currentAmount = 0.0;

        final rawTxs = rawItem['transactions'];
        if (rawTxs is List) {
          for (final rawTx in rawTxs) {
            if (rawTx is! Map) {
              skipped++;
              continue;
            }
            bool isDeposit = true;
            if (rawTx['type'] == 1 ||
                rawTx['type'] == 'withdrawal' ||
                rawTx['type'] == 'Withdraw' ||
                rawTx['isDeposit'] == false) {
              isDeposit = false;
            }
            final amt = _parseJsonDouble(rawTx['amount'])?.abs();
            if (amt == null || amt == 0 || !amt.isFinite) {
              skipped++;
              continue;
            }
            final txDate = _parseJsonTimestamp(rawTx['timeStamp']) ?? DateTime.now();
            final txType = isDeposit ? 'contribution' : 'withdrawal';
            final cKey =
                '$goalId|${txDate.millisecondsSinceEpoch ~/ 1000}|${amt.toStringAsFixed(2)}|$txType';
            if (existingContribKeys.contains(cKey)) {
              duplicates++;
              continue;
            }
            existingContribKeys.add(cKey);

            final note = rawTx['notes'] is String ? rawTx['notes'] as String : '';
            contribsToInsert.add(SavingsContribution(
              id: newId(),
              goalId: goalId,
              amount: amt,
              accountId: '',
              type: txType,
              date: txDate,
              note: note,
            ));
            currentAmount += isDeposit ? amt : -amt;
          }
        }

        goalsToInsert.add(SavingsGoal(
          id: goalId,
          name: name,
          targetAmount: targetAmount,
          currentAmount: currentAmount,
          currency: settings.currency,
          colorValue: 0xFF386A1F,
          targetDate: targetDate,
        ));
      }

      if (goalsToInsert.isEmpty && duplicates == 0) {
        throw const FormatException(
          'No valid savings goals found in GreenStash backup.',
        );
      }

      if (goalsToInsert.isNotEmpty) {
        await _createSafetySnapshot();
        await _retryOnDbLock(
          () => DBHelper.batchImportSavingsGoalsAndContributions(
            goals: goalsToInsert,
            contributions: contribsToInsert,
          ),
        );
        await load(skipSideEffects: true);
      }

      final result = ImportResult(
        source: 'greenstash',
        imported: goalsToInsert.length,
        skipped: skipped,
        duplicates: duplicates,
        contributions: contribsToInsert.length,
        warnings: warnings.toList(),
      );
      lastExternalImportCount = result.imported;
      lastImportResult = result;
      return result;
    });
  }

  bool isTransactionSelectionMode = false;
  void setTransactionSelectionMode(bool value) {
    if (isTransactionSelectionMode != value) {
      isTransactionSelectionMode = value;
      notifyListeners();
    }
  }
  final ValueNotifier<int> tabIndexNotifier = ValueNotifier<int>(0);
  final ValueNotifier<int> accountsTabNotifier = ValueNotifier<int>(0);

  Set<String> get _linkedBankAccountIds => accounts
      .where((a) =>
          a.isDebit &&
          a.linkedAccountId != null &&
          a.linkedAccountId!.isNotEmpty)
      .map((a) => a.linkedAccountId!)
      .toSet();

  List<Account> get nonBankAccounts {
    final linkedBankIds = _linkedBankAccountIds;
    return accounts
        .where((a) =>
            a.type != 'bank' ||
            a.dontLinkToCard ||
            !linkedBankIds.contains(a.id))
        .toList();
  }

  /// Accounts directly usable for expense/income/loan/lended transactions:
  /// Cards, Cash, Wallets, Savings, plus Bank accounts with no linked Debit Card
  /// (or [dontLinkToCard] enabled). Excludes Gold accounts.
  List<Account> get spendableAccounts {
    final linkedBankIds = _linkedBankAccountIds;
    final primary = accounts.where((a) {
      if (a.isGold) return false;
      if (a.type == 'bank') {
        return a.dontLinkToCard || !linkedBankIds.contains(a.id);
      }
      return true;
    }).toList();
    if (primary.isNotEmpty) return primary;
    return accounts.where((a) => !a.isGold).toList();
  }

  /// Accounts eligible for internal transfers (Bank, Cash, Savings — excludes Cards & Gold).
  List<Account> get transferableAccounts =>
      accounts.where((a) => !a.isCard && !a.isGold).toList();

  void reorderCategories(int oldIndex, int newIndex, String type,
      {String? parentId}) {
    if (oldIndex < newIndex) newIndex -= 1;

    final scoped = categories
        .where((c) =>
            !c.isSystem &&
            c.type == type &&
            (parentId == null ? !c.isSubcategory : c.parentId == parentId))
        .toList();
    if (oldIndex < 0 ||
        oldIndex >= scoped.length ||
        newIndex < 0 ||
        newIndex >= scoped.length) {
      return;
    }

    final item = scoped[oldIndex];
    final next = List<AppCategory>.from(categories)..remove(item);

    int insertionIndex = 0;
    int currentScopedIndex = 0;
    for (int i = 0; i < next.length; i++) {
      final c = next[i];
      final inScope = !c.isSystem &&
          c.type == type &&
          (parentId == null ? !c.isSubcategory : c.parentId == parentId);
      if (inScope) {
        if (currentScopedIndex == newIndex) {
          insertionIndex = i;
          break;
        }
        currentScopedIndex++;
      }
      insertionIndex = i + 1;
    }

    next.insert(insertionIndex, item);
    for (int i = 0; i < next.length; i++) {
      next[i] = next[i].copyWith(orderIndex: i);
    }
    categories = next;
    notifyListeners();
    final ids = next.map((c) => c.id).toList();
    _serializeMutation(() async {
      await DBHelper.updateCategoryOrder(ids);
    });
  }

  ({int budgets, int recurring, int presets, int transactions, int splits})
      getCategoryDeletionUsage(String id) {
    final family = categoryFamilyIds(id);
    return (
      budgets: budgets.where((b) => family.contains(b.categoryId)).length,
      recurring: recurring.where((r) => family.contains(r.categoryId)).length,
      presets: presets.where((p) => family.contains(p.categoryId)).length,
      transactions: transactions.where((t) => family.contains(t.categoryId)).length,
      splits: splits.where((s) => family.contains(s.categoryId)).length,
    );
  }

  Future<VoidCallback> deleteCategoryWithUndo(String id) async {
    return await _serializeMutation<VoidCallback>(() async {
      final cat = categories.firstWhere((c) => c.id == id);
      final idx = categories.indexOf(cat);
      final childSnapshots = categories
          .where((c) => c.parentId == id)
          .map((c) => c)
          .toList();
      final orphanBudgets =
          budgets.where((b) => b.categoryId == id).toList();
      await DBHelper.deleteCategory(id);
      for (final ob in orphanBudgets) {
        await DBHelper.deleteBudget(ob.id);
      }
      categories = categories
          .where((c) => c.id != id)
          .map((c) => c.parentId == id ? c.copyWith(clearParentId: true) : c)
          .toList();
      budgets = budgets.where((b) => b.categoryId != id).toList();
      notifyListeners();
      updateHomeWidgets();
      return () {
        // Restore in-memory state synchronously for VoidCallback callers,
        // then persist all DB mutations serialized inside _serializeMutation.
        final next = List<AppCategory>.from(categories);
        final restoreIdx = idx.clamp(0, next.length);
        next.insert(restoreIdx, cat);
        for (int i = 0; i < next.length; i++) {
          if (childSnapshots.any((cs) => cs.id == next[i].id)) {
            next[i] = next[i].copyWith(parentId: id);
          }
        }
        categories = next;
        if (orphanBudgets.isNotEmpty) {
          budgets = [...budgets, ...orphanBudgets];
        }
        notifyListeners();
        unawaited(_serializeMutation(() async {
          await DBHelper.insertCategory(cat);
          for (final child in childSnapshots) {
            await DBHelper.updateCategory(child);
          }
          for (final ob in orphanBudgets) {
            await DBHelper.insertBudget(ob);
          }
          updateHomeWidgets();
        }));
      };
    });
  }

  void reorderAccounts(int oldIndex, int newIndex) {
    if (oldIndex < newIndex) newIndex -= 1;
    final next = List<Account>.from(accounts);
    final item = next.removeAt(oldIndex);
    next.insert(newIndex, item);
    for (int i = 0; i < next.length; i++) {
      next[i] = next[i].copyWith(orderIndex: i);
    }
    accounts = next;
    notifyListeners();
    final ids = next.map((a) => a.id).toList();
    _serializeMutation(() async {
      await DBHelper.updateAccountOrder(ids);
    });
  }

  double getBankTotalBalance(String id) {
    final acc = accountById(id);
    if (acc == null) return 0;
    return acc.balance; // Simplified. You could sum transactions if needed.
  }

  Future<VoidCallback> deleteTransactionWithUndo(String id) async {
    final tx = transactions.firstWhere((t) => t.id == id);
    if (tx.transferGroupId != null && tx.transferGroupId!.isNotEmpty) {
      final groupMembers = transactions
          .where((t) => t.transferGroupId == tx.transferGroupId)
          .toList();
      final groupSplits = <String, List<TransactionSplit>>{
        for (final m in groupMembers)
          m.id: List<TransactionSplit>.from(getSplits(m.id)),
      };
      await deleteTransaction(id);
      return () async {
        await _serializeMutation(() async {
          for (final member in groupMembers) {
            final delta = _txDelta(member);
            final balAccId = balanceAccountIdFor(member.accountId);
            await DBHelper.applyTransactionWithBalance(member, delta);
            _patchAccountBalance(balAccId, delta);
            _insertTransactionInMemory(member);
            final mSplits = groupSplits[member.id] ?? const [];
            if (mSplits.isNotEmpty) {
              await DBHelper.saveTransactionSplits(member.id, mSplits);
            }
          }
          splits = await DBHelper.getAllSplits();
          _rebuildSplitsCache();
          notifyListeners();
          updateHomeWidgets();
          recordNetWorthSnapshot();
        });
      };
    }

    final txSplits = List<TransactionSplit>.from(getSplits(id));
    await deleteTransaction(id);
    return () async {
      await addTransaction(tx, splits: txSplits.isNotEmpty ? txSplits : null);
    };
  }

  Future<VoidCallback> deleteLendedPersonWithUndo(String id) async {
    final person = lendedPeople.firstWhere((p) => p.id == id);
    final personLended = lended.where((l) => l.personId == id).toList();
    
    await deleteLendedPerson(id);
    return () async {
      await addLendedPerson(person);
      for (final l in personLended) {
        await addLended(l);
      }
    };
  }

  Future<VoidCallback> deleteRecurringWithUndo(String id) async {
    return await _serializeMutation<VoidCallback>(() async {
      final rec = recurring.firstWhere((r) => r.id == id);
      final history = await DBHelper.getRecurringHistory(id);
      await deleteRecurring(id);
      return () async {
        await _serializeMutation(() async {
          // Restore history BEFORE addRecurring so auto-pay idempotency sees it.
          for (final h in history) {
            await DBHelper.insertRecurringHistory(h);
          }
          _historyCache.remove(id);
          await addRecurring(rec);
          recurringHistoryCount = await DBHelper.getRecurringHistoryCount();
          notifyListeners();
        });
      };
    });
  }

  Future<VoidCallback> deleteWishlistWithUndo(String id) async {
    final item = wishlist.firstWhere((w) => w.id == id);
    final linkedGoalIds = savingsGoals
        .where((g) => g.wishlistItemId == id)
        .map((g) => g.id)
        .toList();
    await deleteWishlist(id);
    return () async {
      await _serializeMutation(() async {
        await DBHelper.insertWishlist(item);
        for (final gid in linkedGoalIds) {
          final g = savingsGoals.where((x) => x.id == gid).firstOrNull;
          if (g != null) {
            await DBHelper.updateSavingsGoal(g.copyWith(wishlistItemId: id));
          }
        }
        wishlist = await DBHelper.getWishlist();
        savingsGoals = await DBHelper.getSavingsGoals();
        notifyListeners();
      });
    };
  }

  /// Memoized single-pass per-account stats (income/expense converted to
  /// account currency, plus total tx count including transfers/investments).
  AccountStats accountStats(String id) {
    _ensureCachesFresh();
    final cached = _accountStatsCache[id];
    if (cached != null) return cached;

    final accCur = accountById(id)?.currency ?? settings.currency;
    double income = 0.0;
    double expense = 0.0;
    int txCount = 0;

    for (final t in transactions) {
      if (t.accountId != id && t.paidViaAccountId != id) continue;
      txCount++;
      if (FinancialAggregations.isExcludedFromTotals(t)) continue;
      final tCur = txCurrency(t);
      final amt = tCur == accCur
          ? t.amount
          : (convertBetween(t.amount, tCur, accCur) ?? t.amount);
      if (t.type == 'income') {
        income += amt;
      } else if (t.type == 'expense') {
        expense += amt;
      }
    }

    final stats = AccountStats(income: income, expense: expense, txCount: txCount);
    _accountStatsCache[id] = stats;
    return stats;
  }

  List<AppTransaction> getAccountTransactions(String id) {
    return transactions
        .where((t) => t.accountId == id || t.paidViaAccountId == id)
        .toList();
  }

  double getAccountIncome(String id) => accountStats(id).income;

  double getAccountExpense(String id) => accountStats(id).expense;

  List<AppTransaction> findPossibleDuplicates(AppTransaction tx, {String? excludeId}) {
    if (tx.isTransfer || tx.isInvestment) return const [];
    return transactions.where((t) =>
      t.id != excludeId &&
      !t.isTransfer &&
      !t.isInvestment &&
      t.accountId == tx.accountId &&
      t.amount == tx.amount &&
      t.type == tx.type &&
      t.date.difference(tx.date).inDays.abs() <= 2
    ).toList();
  }
}
