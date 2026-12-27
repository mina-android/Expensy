// lib/services/budget_notification_service.dart
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:intl/intl.dart';
import '../models/models.dart';
import '../providers/app_provider.dart';
import '../utils/service_localizations.dart';
import 'notification_core.dart';

class BudgetNotificationService {
  static final BudgetNotificationService _instance =
      BudgetNotificationService._internal();
  factory BudgetNotificationService() => _instance;
  BudgetNotificationService._internal();

  static const int rangeStart = 4000000;
  static const int rangeEnd = 4399999;

  static const _channelId = 'expensy_budget';
  static String get _channelName =>
      ServiceLocalizations.current.notifChannel_budget_name;
  static String get _channelDesc =>
      ServiceLocalizations.current.notifChannel_budget_desc;

  bool _initialized = false;

  Future<void> initialize() async {
    if (_initialized) return;
    final ready = await NotificationCore.ensureInitialized();
    if (!ready) return;
    _initialized = true;
  }

  Future<void> _ensureInit() async {
    if (!_initialized) await initialize();
  }

  Future<void> requestPermissions() async {
    await _ensureInit();
    await NotificationCore.requestPermissions();
  }

  Future<bool> hasPermission() async {
    await _ensureInit();
    return NotificationCore.hasPermission();
  }

  Future<void> cancelAll() async {
    await _ensureInit();
    await NotificationCore.cancelRange(rangeStart, rangeEnd);
  }

  static NotificationDetails get _details => NotificationDetails(
    android: AndroidNotificationDetails(
      _channelId,
      _channelName,
      channelDescription: _channelDesc,
      importance: Importance.high,
      priority: Priority.high,
      category: AndroidNotificationCategory.reminder,
      enableVibration: true,
      playSound: true,
      styleInformation: BigTextStyleInformation(''),
    ),
  );

  Future<void> showBudgetExceeded(
      Budget budget, AppCategory category, double spentAmount,
      [double? allowanceAmount, int thresholdPercent = 100]) async {
    await _ensureInit();
    if (!(await hasPermission())) return;
    final limit = allowanceAmount ?? budget.amount;
    if (limit <= 0) return;

    final pct = (spentAmount / limit * 100.0);
    final isOver = spentAmount > limit;
    if (!isOver && pct < thresholdPercent) return;

    final nf = NumberFormat.currency(symbol: '');
    final tier = isOver ? 100 : thresholdPercent;

    // Stable ID that resets daily per tier so 75%/80%/90% warnings and 100%
    // exceeded alerts never suppress each other (range 4,000,000..4,399,999).
    final today = DateFormat('yyyy-MM-dd', 'en_US').format(DateTime.now());
    final id = rangeStart +
        (NotificationCore.stableHash('budget_${budget.id}_${tier}_$today') %
            400000);

    final loc = ServiceLocalizations.current;
    final catName = AppProvider.localizeCategoryName(category, loc);
    final periodStr =
        budget.period == 'weekly' ? loc.budget_weekly : loc.budget_monthly;

    final String title;
    final String body;
    if (isOver) {
      final amountStr = nf.format(spentAmount - limit).trim();
      title = loc.notif_overBudgetTitle;
      body = loc.notif_overBudgetBody(catName, amountStr, periodStr);
    } else {
      final pctInt = pct.round().clamp(1, 100);
      final remainingStr =
          nf.format((limit - spentAmount).clamp(0.0, limit)).trim();
      title = loc.notif_budgetWarningTitle(pctInt);
      body = loc.notif_budgetWarningBody(
          pctInt, periodStr, catName, remainingStr);
    }

    await NotificationCore.show(
      id: id,
      title: title,
      body: body,
      notificationDetails: _details,
    );
  }

  Future<void> showGoalCompleted(SavingsGoal goal) async {
    await _ensureInit();
    if (!(await hasPermission())) return;

    final nf = NumberFormat.currency(symbol: '');
    final amountStr = nf.format(goal.targetAmount).trim();

    // Stable ID that resets daily (range 4,000,000..4,399,999).
    final today = DateFormat('yyyy-MM-dd', 'en_US').format(DateTime.now());
    final id = rangeStart +
        (NotificationCore.stableHash('goal_${goal.id}_$today') % 400000);

    final loc = ServiceLocalizations.current;
    await NotificationCore.show(
      id: id,
      title: loc.notif_goalReachedTitle,
      body: loc.notif_goalReachedBody(amountStr, goal.name),
      notificationDetails: _details,
    );
  }
}
