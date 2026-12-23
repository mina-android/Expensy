// note: Application preferences screen controlling theme palette, AMOLED mode, typography, base currency, security lock, and notifications.
// All state mutations and queries route through AppProvider to preserve UI-DB decoupling.
// Follows Material 3 and AMOLED surface conventions via popupSurfaceColor(cs) and semantic constants.
// lib/screens/settings_screen.dart
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../providers/app_provider.dart';
import '../services/app_lock_service.dart';
import 'app_lock_screen.dart';
import '../utils/notification_permissions.dart';
import '../utils/snackbar.dart';
import '../theme/app_theme.dart';
import '../widgets/shared_widgets.dart';
import '../l10n/app_localizations.dart';
import '../utils/haptics.dart';
import 'package:package_info_plus/package_info_plus.dart';

// ── class SettingsScreen ──────────────────────────────────────────────────────────
// Encapsulates UI state and rendering logic for SettingsScreen.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  // Builds the widget subtree using theme-adaptive colors and localization.
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final s = app.settings;
    final l10n = AppLocalizations.of(context)!;

    // Render Scaffold layout container.
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.settings_title,
            style: const TextStyle(fontWeight: FontWeight.w800)),
      ),
      body: SafeArea(
          bottom: true,
          child: ListTileTheme(
            data: Theme.of(context).listTileTheme.copyWith(
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
                  minVerticalPadding: 10,
                ),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 60),
              children: [
              // ── Appearance ────────────────────────────────────────────────
              SectionHeader(title: l10n.settings_appearance),
              Container(
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: cs.surfaceContainer.withValues(alpha: isDark ? 0.45 : 0.65),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: hairlineBorderColor(cs),
                  ),
                ),
                child: Column(children: [
                    // Theme mode
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(children: [
                              Icon(Icons.brightness_6_outlined,
                                  color: cs.primary, size: 20),
                              const SizedBox(width: 10),
                              Text(l10n.settings_theme,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 14)),
                            ]),
                            const SizedBox(height: 10),
                            // 3-option row: System | Light | Dark
                            Row(children: [
                              Expanded(
                                  child: _ThemeCard(
                                      icon: Icons.brightness_auto_outlined,
                                      label: l10n.settings_system,
                                      value: 'system',
                                      selected: s.themeMode,
                                      cs: cs,
                                      onTap: () => app.updateSetting(
                                          'themeMode', 'system'))),
                              const SizedBox(width: 8),
                              Expanded(
                                  child: _ThemeCard(
                                      icon: Icons.light_mode_outlined,
                                      label: l10n.settings_light,
                                      value: 'light',
                                      selected: s.themeMode,
                                      cs: cs,
                                      onTap: () => app.updateSetting(
                                          'themeMode', 'light'))),
                              const SizedBox(width: 8),
                              Expanded(
                                  child: _ThemeCard(
                                      icon: Icons.dark_mode_outlined,
                                      label: l10n.settings_dark,
                                      value: 'dark',
                                      selected: s.themeMode,
                                      cs: cs,
                                      onTap: () => app.updateSetting(
                                          'themeMode', 'dark'))),
                            ]),
                          ]),
                    ),

                    // AMOLED toggle — hidden in light-only mode
                    const Divider(height: 1, indent: 16, endIndent: 16),
                    SwitchListTile(
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 2),
                      secondary: Icon(Icons.format_paint_outlined,
                          color: cs.primary, size: 20),
                      title: Text(l10n.settings_dynamicColor,
                          style: const TextStyle(
                              fontWeight: FontWeight.w700, fontSize: 14)),
                      subtitle: Text(l10n.settings_dynamicColorSubtitle,
                          style: TextStyle(
                              fontSize: 12,
                              color: cs.onSurface.withValues(alpha: 0.55))),
                      value: s.dynamicColorEnabled,
                      onChanged: (v) {
                        AppHaptics.tap(context, HapticStrength.selection);
                        app.updateSetting('dynamicColorEnabled', v);
                      },
                    ),

                    if (s.themeMode != 'light') ...[
                      const Divider(height: 1, indent: 16, endIndent: 16),
                      SwitchListTile(
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 2),
                        secondary: Icon(Icons.contrast_outlined,
                            color: cs.primary, size: 20),
                        title: Text(l10n.settings_amoledTitle,
                            style: const TextStyle(
                                fontWeight: FontWeight.w700, fontSize: 14)),
                        subtitle: Text(l10n.settings_amoledSubtitle,
                            style: TextStyle(
                                fontSize: 12,
                                color: cs.onSurface.withValues(alpha: 0.55))),
                        value: s.amoledSurfaces,
                        onChanged: (v) {
                          AppHaptics.tap(context, HapticStrength.selection);
                          app.updateSetting('amoledSurfaces', v);
                        },
                      ),
                    ],

                    if (!s.dynamicColorEnabled) ...[
                      const Divider(height: 1, indent: 16, endIndent: 16),

                      // Accent colour
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(children: [
                                Icon(Icons.palette_outlined,
                                    color: cs.primary, size: 20),
                                const SizedBox(width: 10),
                                Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(l10n.settings_accentColor,
                                          style: const TextStyle(
                                              fontWeight: FontWeight.w700,
                                              fontSize: 14)),
                                      Text(
                                          kSeedLabels[s.themeSeed] ??
                                              s.themeSeed,
                                          style: TextStyle(
                                              fontSize: 12,
                                              color: cs.onSurface
                                                  .withValues(alpha: 0.55))),
                                    ]),
                              ]),
                              const SizedBox(height: 12),
                              Wrap(
                                  spacing: 8,
                                  runSpacing: 8,
                                  children: kSeedColors.entries.map((e) {
                                    final sel = s.themeSeed == e.key;
                                    return GestureDetector(
                                      onTap: () =>
                                          app.updateSetting('themeSeed', e.key),
                                      child: AnimatedContainer(
                                        duration:
                                            const Duration(milliseconds: 100),
                                        width: 32,
                                        height: 32,
                                        decoration: BoxDecoration(
                                          color: e.value,
                                          shape: BoxShape.circle,
                                          border: Border.all(
                                              color: sel
                                                  ? cs.onSurface
                                                  : Colors.transparent,
                                              width: 3),
                                          boxShadow: sel
                                              ? [
                                                  BoxShadow(
                                                      color: e.value.withValues(
                                                          alpha: 0.5),
                                                      blurRadius: 6,
                                                      spreadRadius: 1)
                                                ]
                                              : null,
                                        ),
                                      ),
                                    );
                                  }).toList()),
                            ]),
                      ),
                    ],
                  ])),

              // ── App Font ──────────────────────────────────────────────────
              SectionHeader(title: l10n.settings_appFont),
              Container(
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: cs.surfaceContainer.withValues(alpha: isDark ? 0.45 : 0.65),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: hairlineBorderColor(cs),
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(children: [
                          Icon(Icons.text_fields_rounded,
                              color: cs.primary, size: 20),
                          const SizedBox(width: 10),
                          Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(l10n.settings_appFont,
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 14)),
                                Text(
                                    kFonts[s.appFont] ??
                                        l10n.settings_systemDefault,
                                    style: TextStyle(
                                        fontSize: 12,
                                        color: cs.onSurface
                                            .withValues(alpha: 0.55))),
                              ]),
                        ]),
                        const SizedBox(height: 12),
                        Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: kFonts.entries.map((e) {
                              final sel = s.appFont == e.key;
                              return GestureDetector(
                                onTap: () =>
                                    app.updateSetting('appFont', e.key),
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 100),
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 14, vertical: 8),
                                  decoration: BoxDecoration(
                                    color: sel
                                        ? cs.primary
                                        : cs.surfaceContainerHighest.withValues(alpha: 0.4),
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(
                                      color: sel
                                          ? cs.primary
                                          : (isDark
                                              ? Colors.white.withValues(alpha: 0.08)
                                              : Colors.black.withValues(alpha: 0.06)),
                                    ),
                                  ),
                                  child: Text(e.value,
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: sel
                                            ? FontWeight.w700
                                            : FontWeight.w400,
                                        color:
                                            sel ? cs.onPrimary : cs.onSurface,
                                      )),
                                ),
                              );
                            }).toList()),
                      ]),
                ),
              ),

              // ── Currency ──────────────────────────────────────────────────
              SectionHeader(title: l10n.settings_currency),
              Container(
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: cs.surfaceContainer.withValues(alpha: isDark ? 0.45 : 0.65),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: hairlineBorderColor(cs),
                  ),
                ),
                child: ListTile(
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20)),
                  leading:
                      Icon(Icons.monetization_on_outlined, color: cs.primary),
                  title: Text(l10n.settings_defaultCurrency,
                      style: const TextStyle(
                          fontWeight: FontWeight.w700, fontSize: 14)),
                  subtitle: Text(
                      '${currencyInfo(s.currency).name} (${currencyInfo(s.currency).symbol})',
                      style: TextStyle(
                          fontSize: 12,
                          color: cs.onSurface.withValues(alpha: 0.55))),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () async {
                    final picked = await showCurrencyPicker(context,
                        current: s.currency);
                    if (picked != null && context.mounted) {
                      context
                          .read<AppProvider>()
                          .updateSetting('currency', picked);
                    }
                  },
                ),
              ),

              // ── Language ──────────────────────────────────────────────────
              SectionHeader(title: l10n.settings_language),
              Container(
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: cs.surfaceContainer.withValues(alpha: isDark ? 0.45 : 0.65),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: hairlineBorderColor(cs),
                  ),
                ),
                child: ListTile(
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20)),
                  leading: Icon(Icons.language_outlined, color: cs.primary),
                  title: Text(l10n.settings_language,
                      style: const TextStyle(
                          fontWeight: FontWeight.w700, fontSize: 14)),
                  subtitle: Text(_langName(context, s.languageCode),
                      style: TextStyle(
                          fontSize: 12,
                          color: cs.onSurface.withValues(alpha: 0.55))),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () async {
                    final picked = await _showLanguagePicker(context,
                        current: s.languageCode);
                    if (picked != null && context.mounted) {
                      context
                          .read<AppProvider>()
                          .updateSetting('languageCode', picked);
                    }
                  },
                ),
              ),

              // ── Security & App Lock ──────────────────────────────────────
              const SectionHeader(title: 'Security & App Lock'),
              Container(
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: cs.surfaceContainer.withValues(alpha: isDark ? 0.45 : 0.65),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: hairlineBorderColor(cs)),
                ),
                child: Column(children: [
                  SwitchListTile.adaptive(
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16)),
                    secondary: Icon(Icons.lock_outline_rounded, color: cs.primary),
                    title: const Text('App Lock (PIN / Biometrics)',
                        style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                    subtitle: Text(
                      s.appLockEnabled
                          ? 'Protected with PIN${s.biometricUnlockEnabled ? " & biometrics" : ""}'
                          : 'Require authentication when opening Expensy',
                      style: TextStyle(
                        fontSize: 12,
                        color: cs.onSurface.withValues(alpha: 0.55),
                      ),
                    ),
                    value: s.appLockEnabled,
                    onChanged: (v) async {
                      if (v) {
                        final hasPin = await AppLockService().hasPin();
                        if (!hasPin && context.mounted) {
                          final pin = await showSetupPinDialog(context);
                          if (pin == null) return;
                          final saved = await AppLockService().setPin(pin);
                          if (!saved) return;
                        }
                        app.updateSetting('appLockEnabled', true);
                      } else {
                        app.updateSetting('appLockEnabled', false);
                      }
                    },
                  ),
                  if (s.appLockEnabled) ...[
                    const Divider(height: 1, indent: 16, endIndent: 16),
                    ListTile(
                      leading: Icon(Icons.pin_outlined, color: cs.primary),
                      title: const Text('Change PIN',
                          style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                      onTap: () async {
                        final pin = await showSetupPinDialog(context);
                        if (pin != null) {
                          await AppLockService().setPin(pin);
                          if (context.mounted) {
                            showAppSnackbar(context, 'PIN updated.');
                          }
                        }
                      },
                    ),
                    const Divider(height: 1, indent: 16, endIndent: 16),
                    SwitchListTile.adaptive(
                      secondary: Icon(Icons.fingerprint_rounded, color: cs.primary),
                      title: const Text('Biometric Unlock',
                          style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                      value: s.biometricUnlockEnabled,
                      onChanged: (v) =>
                          app.updateSetting('biometricUnlockEnabled', v),
                    ),
                    const Divider(height: 1, indent: 16, endIndent: 16),
                    SwitchListTile.adaptive(
                      secondary: Icon(Icons.visibility_off_outlined, color: cs.primary),
                      title: const Text('Hide in Recent Apps',
                          style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                      subtitle: Text(
                        'Blanks screen preview in app switcher',
                        style: TextStyle(
                          fontSize: 11.5,
                          color: cs.onSurface.withValues(alpha: 0.55),
                        ),
                      ),
                      value: s.privacyScreenEnabled,
                      onChanged: (v) =>
                          app.updateSetting('privacyScreenEnabled', v),
                    ),
                    const Divider(height: 1, indent: 16, endIndent: 16),
                    ListTile(
                      leading: Icon(Icons.timer_outlined, color: cs.primary),
                      title: const Text('Auto-Lock Timeout',
                          style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                      trailing: AppDropdown<int>(
                        value: const {0, 60, 300, 900}
                                .contains(s.appLockTimeoutSeconds)
                            ? s.appLockTimeoutSeconds
                            : 0,
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                        items: const [
                          DropdownMenuItem(value: 0, child: Text('Immediately')),
                          DropdownMenuItem(value: 60, child: Text('1 min')),
                          DropdownMenuItem(value: 300, child: Text('5 min')),
                          DropdownMenuItem(value: 900, child: Text('15 min')),
                        ],
                        onChanged: (v) {
                          if (v != null) app.updateSetting('appLockTimeoutSeconds', v);
                        },
                      ),
                    ),
                  ],
                ]),
              ),

              // ── Preferences ───────────────────────────────────────────────
              SectionHeader(title: l10n.settings_preferences),
              Container(
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: cs.surfaceContainer.withValues(alpha: isDark ? 0.45 : 0.65),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: hairlineBorderColor(cs),
                  ),
                ),
                child: Column(children: [
                    ListTile(
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16)),
                      leading:
                          Icon(Icons.date_range_outlined, color: cs.primary),
                      title: Text(l10n.settings_weekStartsOn,
                          style: const TextStyle(
                              fontWeight: FontWeight.w700, fontSize: 14)),
                      trailing: AppDropdown<String>(
                        value: s.weekStart,
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                        items: [
                          DropdownMenuItem(
                              value: 'monday',
                              child: Text(
                                l10n.settings_monday,
                                style: const TextStyle(
                                    fontSize: 13, fontWeight: FontWeight.w600),
                              )),
                          DropdownMenuItem(
                              value: 'sunday',
                              child: Text(
                                l10n.settings_sunday,
                                style: const TextStyle(
                                    fontSize: 13, fontWeight: FontWeight.w600),
                              )),
                        ],
                        onChanged: (v) {
                          if (v != null) app.updateSetting('weekStart', v);
                        },
                      ),
                    ),
                    const Divider(height: 1, indent: 56),
                    SwitchListTile.adaptive(
                      secondary: Icon(Icons.visibility_off_outlined,
                          color: cs.primary),
                      title: Text(l10n.settings_hideBalance,
                          style: const TextStyle(
                              fontWeight: FontWeight.w700, fontSize: 14)),
                      subtitle: Text(l10n.settings_hideBalanceSubtitle),
                      value: s.hideBalance,
                      onChanged: (v) {
                        AppHaptics.tap(context, HapticStrength.selection);
                        app.updateSetting('hideBalance', v);
                      },
                    ),
                    const Divider(height: 1, indent: 56),
                    SwitchListTile.adaptive(
                      secondary: Icon(Icons.notifications_active_outlined,
                          color: cs.primary),
                      title: Text(l10n.settings_budgetAlerts,
                          style: const TextStyle(
                              fontWeight: FontWeight.w700, fontSize: 14)),
                      subtitle:
                          Text(l10n.settings_budgetAlertsSub),
                      value: s.budgetAlertsEnabled,
                      onChanged: (v) async {
                        AppHaptics.tap(context, HapticStrength.selection);
                        if (v) {
                          final granted =
                              await NotificationPermissions.ensure(context);
                          if (!granted) return;
                        }
                        app.updateSetting('budgetAlertsEnabled', v);
                      },
                    ),
                    const Divider(height: 1, indent: 56),
                    SwitchListTile.adaptive(
                      secondary:
                          Icon(Icons.access_time_rounded, color: cs.primary),
                      title: Text(l10n.settings_dailyReminder,
                          style: const TextStyle(
                              fontWeight: FontWeight.w700, fontSize: 14)),
                      subtitle: Text(l10n.settings_dailyReminderSub),
                      value: s.dailyReminderEnabled,
                      onChanged: (v) async {
                        AppHaptics.tap(context, HapticStrength.selection);
                        if (v) {
                          final granted =
                              await NotificationPermissions.ensure(context);
                          if (!granted) return;
                        }
                        app.updateSetting('dailyReminderEnabled', v);
                      },
                    ),
                    if (s.dailyReminderEnabled) ...[
                      ListTile(
                        contentPadding:
                            const EdgeInsets.only(left: 72, right: 16),
                        title: Text(l10n.settings_reminderTime,
                            style: const TextStyle(fontSize: 14)),
                        trailing: Text(s.dailyReminderTime,
                            style: TextStyle(
                                color: cs.primary,
                                fontWeight: FontWeight.bold)),
                        onTap: () async {
                          final initial = TimeOfDay(
                            hour: int.tryParse(
                                    s.dailyReminderTime.split(':')[0]) ??
                                22,
                            minute: int.tryParse(
                                    s.dailyReminderTime.split(':')[1]) ??
                                0,
                          );
                          final picked = await showTimePicker(
                              context: context, initialTime: initial);
                          if (picked != null && context.mounted) {
                            final timeStr =
                                '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}';
                            app.updateSetting('dailyReminderTime', timeStr);
                          }
                        },
                      ),
                    ],
                    const Divider(height: 1, indent: 56),
                    SwitchListTile.adaptive(
                      secondary:
                          Icon(Icons.vibration_rounded, color: cs.primary),
                      title: Text(l10n.settings_hapticFeedback,
                          style: const TextStyle(
                              fontWeight: FontWeight.w700, fontSize: 14)),
                      subtitle: Text(l10n.settings_hapticFeedbackSub),
                      value: s.hapticsEnabled,
                      onChanged: (v) {
                        AppHaptics.tap(context, HapticStrength.selection);
                        app.updateSetting('hapticsEnabled', v);
                      },
                    ),
                    const Divider(height: 1, indent: 56),
                    SwitchListTile.adaptive(
                      secondary: Icon(Icons.view_agenda_outlined,
                          color: cs.primary),
                      title: const Text('Compact List Density',
                          style: TextStyle(
                              fontWeight: FontWeight.w700, fontSize: 14)),
                      subtitle: const Text(
                          'Tighter rows in Transactions & Recurring'),
                      value: s.compactLists,
                      onChanged: (v) {
                        AppHaptics.tap(context, HapticStrength.selection);
                        app.updateSetting('compactLists', v);
                      },
                    ),
                    const Divider(height: 1, indent: 56),
                    SwitchListTile.adaptive(
                      secondary: Icon(Icons.auto_awesome_outlined,
                          color: cs.primary),
                      title: const Text('Smart Category Suggestions',
                          style: TextStyle(
                              fontWeight: FontWeight.w700, fontSize: 14)),
                      subtitle: const Text(
                          'Suggest past category when typing description'),
                      value: s.smartCategorySuggestions,
                      onChanged: (v) {
                        AppHaptics.tap(context, HapticStrength.selection);
                        app.updateSetting('smartCategorySuggestions', v);
                      },
                    ),
                    const Divider(height: 1, indent: 56),
                    SwitchListTile.adaptive(
                      secondary: Icon(Icons.remove_red_eye_outlined,
                          color: cs.primary),
                      title: const Text('Auto-Mask Balances on Launch',
                          style: TextStyle(
                              fontWeight: FontWeight.w700, fontSize: 14)),
                      subtitle: const Text(
                          'Always start with balances hidden'),
                      value: s.autoMaskOnLaunch,
                      onChanged: (v) {
                        AppHaptics.tap(context, HapticStrength.selection);
                        app.updateSetting('autoMaskOnLaunch', v);
                      },
                    ),
                  ])),

              // ── Display, Cycle & Behavior ────────────────────────────────
              const SectionHeader(title: 'Display & Financial Cycle'),
              Container(
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: cs.surfaceContainer.withValues(alpha: isDark ? 0.45 : 0.65),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: hairlineBorderColor(cs)),
                ),
                child: Column(children: [
                  ListTile(
                    leading: Icon(Icons.calendar_today_outlined, color: cs.primary),
                    title: const Text('Monthly Cycle Start Day',
                        style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                    subtitle: Text('Align budgets to payday (day ${s.monthStartDay})',
                        style: TextStyle(fontSize: 11.5, color: cs.onSurface.withValues(alpha: 0.55))),
                    trailing: AppDropdown<int>(
                      value: s.monthStartDay.clamp(1, 28),
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      items: [
                        for (int d = 1; d <= 28; d++)
                          DropdownMenuItem(value: d, child: Text('Day $d')),
                      ],
                      onChanged: (v) {
                        if (v != null) app.updateSetting('monthStartDay', v);
                      },
                    ),
                  ),
                  const Divider(height: 1, indent: 56),
                  ListTile(
                    leading: Icon(Icons.numbers_rounded, color: cs.primary),
                    title: const Text('Number Formatting',
                        style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                    trailing: AppDropdown<String>(
                      value: const {'standard', 'whole', 'compact'}.contains(s.numberFormat)
                          ? s.numberFormat
                          : 'standard',
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      items: const [
                        DropdownMenuItem(value: 'standard', child: Text('1,250.50')),
                        DropdownMenuItem(value: 'whole', child: Text('1,251')),
                        DropdownMenuItem(value: 'compact', child: Text('1.3K')),
                      ],
                      onChanged: (v) {
                        if (v != null) app.updateSetting('numberFormat', v);
                      },
                    ),
                  ),
                  const Divider(height: 1, indent: 56),
                  ListTile(
                    leading: Icon(Icons.home_outlined, color: cs.primary),
                    title: const Text('Default Start Tab',
                        style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                    trailing: AppDropdown<int>(
                      value: s.defaultStartTab.clamp(0, 4),
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      items: const [
                        DropdownMenuItem(value: 0, child: Text('Home')),
                        DropdownMenuItem(value: 1, child: Text('Transactions')),
                        DropdownMenuItem(value: 2, child: Text('Recurring')),
                        DropdownMenuItem(value: 3, child: Text('Accounts')),
                        DropdownMenuItem(value: 4, child: Text('Budget')),
                      ],
                      onChanged: (v) {
                        if (v != null) app.updateSetting('defaultStartTab', v);
                      },
                    ),
                  ),
                  const Divider(height: 1, indent: 56),
                  ListTile(
                    leading: Icon(Icons.warning_amber_rounded, color: cs.primary),
                    title: const Text('Budget Alert Threshold',
                        style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                    trailing: AppDropdown<int>(
                      value: const {75, 80, 90, 100}.contains(s.budgetAlertThreshold)
                          ? s.budgetAlertThreshold
                          : 100,
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      items: const [
                        DropdownMenuItem(value: 75, child: Text('75%')),
                        DropdownMenuItem(value: 80, child: Text('80%')),
                        DropdownMenuItem(value: 90, child: Text('90%')),
                        DropdownMenuItem(value: 100, child: Text('100%')),
                      ],
                      onChanged: (v) {
                        if (v != null) app.updateSetting('budgetAlertThreshold', v);
                      },
                    ),
                  ),
                  const Divider(height: 1, indent: 56),
                  ListTile(
                    leading: Icon(Icons.sync_rounded, color: cs.primary),
                    title: const Text('Rate Sync Policy',
                        style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                    trailing: AppDropdown<String>(
                      value: const {'app_open', 'daily', 'wifi_only', 'manual'}.contains(s.rateSyncPolicy)
                          ? s.rateSyncPolicy
                          : 'daily',
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      items: const [
                        DropdownMenuItem(value: 'app_open', child: Text('App Open')),
                        DropdownMenuItem(value: 'daily', child: Text('Daily')),
                        DropdownMenuItem(value: 'wifi_only', child: Text('Wi-Fi Only')),
                        DropdownMenuItem(value: 'manual', child: Text('Manual')),
                      ],
                      onChanged: (v) {
                        if (v != null) app.updateSetting('rateSyncPolicy', v);
                      },
                    ),
                  ),
                ]),
              ),

              // ── Granular Reminders ───────────────────────────────────────
              const SectionHeader(title: 'Reminder Controls'),
              Container(
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: cs.surfaceContainer.withValues(alpha: isDark ? 0.45 : 0.65),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: hairlineBorderColor(cs)),
                ),
                child: Column(children: [
                  SwitchListTile.adaptive(
                    secondary: Icon(Icons.repeat_rounded, color: cs.primary),
                    title: const Text('Recurring Bills', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                    value: s.recurringRemindersEnabled,
                    onChanged: (v) => app.updateSetting('recurringRemindersEnabled', v),
                  ),
                  const Divider(height: 1, indent: 56),
                  SwitchListTile.adaptive(
                    secondary: Icon(Icons.credit_card_outlined, color: cs.primary),
                    title: const Text('Credit Card Due Dates', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                    value: s.creditRemindersEnabled,
                    onChanged: (v) => app.updateSetting('creditRemindersEnabled', v),
                  ),
                  const Divider(height: 1, indent: 56),
                  SwitchListTile.adaptive(
                    secondary: Icon(Icons.account_balance_outlined, color: cs.primary),
                    title: const Text('Loan Installments', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                    value: s.loanRemindersEnabled,
                    onChanged: (v) => app.updateSetting('loanRemindersEnabled', v),
                  ),
                  const Divider(height: 1, indent: 56),
                  SwitchListTile.adaptive(
                    secondary: Icon(Icons.card_membership_outlined, color: cs.primary),
                    title: const Text('Certificate Payouts', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                    value: s.certificateRemindersEnabled,
                    onChanged: (v) => app.updateSetting('certificateRemindersEnabled', v),
                  ),
                  const Divider(height: 1, indent: 56),
                  SwitchListTile.adaptive(
                    secondary: Icon(Icons.handshake_outlined, color: cs.primary),
                    title: const Text('Lent / Borrowed Dues', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                    value: s.lendedRemindersEnabled,
                    onChanged: (v) => app.updateSetting('lendedRemindersEnabled', v),
                  ),
                  const Divider(height: 1, indent: 56),
                  SwitchListTile.adaptive(
                    secondary: Icon(Icons.document_scanner_outlined, color: cs.primary),
                    title: const Text('Invoice Warranties', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                    value: s.invoiceRemindersEnabled,
                    onChanged: (v) => app.updateSetting('invoiceRemindersEnabled', v),
                  ),
                ]),
              ),

              // ── Danger Zone ──────────────────────────────────────────────
              const SectionHeader(title: 'Danger Zone'),
              Container(
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: kDangerColor.withValues(alpha: isDark ? 0.12 : 0.06),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: kDangerColor.withValues(alpha: 0.35),
                  ),
                ),
                child: ListTile(
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20)),
                  leading: const Icon(Icons.delete_forever_rounded,
                      color: kDangerColor),
                  title: const Text('Reset All Data',
                      style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                          color: kDangerColor)),
                  subtitle: Text(
                    'Wipes all records & invoice scans (saves a local safety snapshot first)',
                    style: TextStyle(
                      fontSize: 11.5,
                      color: cs.onSurface.withValues(alpha: 0.65),
                    ),
                  ),
                  onTap: () async {
                    final ok = await showDialog<bool>(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        icon: const Icon(Icons.warning_amber_rounded,
                            color: kDangerColor, size: 32),
                        title: const Text('Reset All Data?',
                            textAlign: TextAlign.center),
                        content: const Text(
                          'This will permanently clear all accounts, transactions, budgets, loans, certificates, lent records, invoices, and settings. A local pre-reset safety snapshot will be created first.',
                          textAlign: TextAlign.center,
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(ctx, false),
                            child: const Text('Cancel'),
                          ),
                          FilledButton(
                            style: FilledButton.styleFrom(
                              backgroundColor: kDangerColor,
                              foregroundColor: Colors.white,
                            ),
                            onPressed: () => Navigator.pop(ctx, true),
                            child: const Text('Reset Everything'),
                          ),
                        ],
                      ),
                    );
                    if (ok != true || !context.mounted) return;
                    if (s.appLockEnabled && s.biometricUnlockEnabled) {
                      final authed = await AppLockService().authenticateBiometric(
                        title: 'Confirm Factory Reset',
                        subtitle: 'Authenticate to erase all Expensy data',
                        cancelLabel: 'Cancel',
                      );
                      if (!authed) return;
                    }
                    await app.factoryResetAllData();
                    if (context.mounted) {
                      showAppSnackbar(context, 'All data has been reset.');
                    }
                  },
                ),
              ),

              // ── Profile ───────────────────────────────────────────────────
              SectionHeader(title: l10n.settings_profile),
              Container(
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: cs.surfaceContainer.withValues(alpha: isDark ? 0.45 : 0.65),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: hairlineBorderColor(cs),
                  ),
                ),
                child: ListTile(
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20)),
                  leading:
                      Icon(Icons.person_outline_rounded, color: cs.primary),
                  title: Text(l10n.settings_displayName,
                      style: const TextStyle(
                          fontWeight: FontWeight.w700, fontSize: 14)),
                  subtitle: Text(
                      s.userName.isNotEmpty
                          ? s.userName
                          : l10n.settings_notSet,
                      style: TextStyle(
                          fontSize: 12,
                          color: cs.onSurface.withValues(alpha: 0.55))),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => _editName(context, app),
                ),
              ),

              // ── About ──────────────────────────────────────────────────────
              SectionHeader(title: l10n.settings_about),
              Container(
                margin: const EdgeInsets.only(bottom: 24),
                decoration: BoxDecoration(
                  color: cs.surfaceContainer.withValues(alpha: isDark ? 0.45 : 0.65),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: hairlineBorderColor(cs),
                  ),
                ),
                child: Column(children: [
                    ListTile(
                      leading:
                          Icon(Icons.info_outline_rounded, color: cs.primary),
                      title: Text(l10n.settings_version,
                          style: const TextStyle(fontWeight: FontWeight.w700)),
                      trailing: FutureBuilder<PackageInfo>(
                        future: PackageInfo.fromPlatform(),
                        builder: (context, snapshot) {
                          final versionText = snapshot.hasData
                              ? 'v${snapshot.data!.version} (${snapshot.data!.buildNumber})'
                              : 'v...';
                          // Render Container layout container.
                          return Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                                color: cs.primaryContainer,
                                borderRadius: BorderRadius.circular(20)),
                            child: Text(versionText,
                                style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: cs.primary)),
                          );
                        },
                      ),
                    ),
                    const Divider(height: 1, indent: 56),
                    ListTile(
                      leading: Icon(Icons.shield_outlined, color: cs.primary),
                      title: Text(l10n.settings_privacy,
                          style: const TextStyle(fontWeight: FontWeight.w700)),
                      subtitle: Text(l10n.settings_privacySubtitle),
                      trailing: const Icon(Icons.check_circle_outline,
                          color: kSuccessColor),
                    ),
                    const Divider(height: 1, indent: 56),
                    ListTile(
                      leading: Icon(Icons.code_rounded, color: cs.primary),
                      title: Text(l10n.settings_github,
                          style: const TextStyle(fontWeight: FontWeight.w700)),
                      subtitle: Text(l10n.settings_githubSubtitle),
                      trailing: Icon(Icons.open_in_new_rounded,
                          size: 18, color: cs.onSurface.withValues(alpha: 0.4)),
                      onTap: () async {
                        final uri = Uri.parse(
                            'https://github.com/mina-android/Expensy');
                        if (await canLaunchUrl(uri)) {
                          await launchUrl(uri,
                              mode: LaunchMode.externalApplication);
                        }
                      },
                    ),
                    const Divider(height: 1, indent: 56),
                    ListTile(
                      leading:
                          Icon(Icons.person_outline_rounded, color: cs.primary),
                      title: Text(l10n.settings_developer,
                          style: const TextStyle(fontWeight: FontWeight.w700)),
                      subtitle: Text(l10n.settings_developerSubtitle),
                      trailing: Icon(Icons.open_in_new_rounded,
                          size: 18, color: cs.onSurface.withValues(alpha: 0.4)),
                      onTap: () {
                        showDialog(
                          context: context,
                          builder: (ctx) => AlertDialog(
                            title: Text(l10n.settings_developer,
                                style: const TextStyle(
                                    fontWeight: FontWeight.w700)),
                            contentPadding:
                                const EdgeInsets.only(top: 16, bottom: 8),
                            content: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                ListTile(
                                  leading: const Icon(Icons.code_rounded),
                                  title: Text(l10n.settings_githubProfile),
                                  onTap: () async {
                                    Navigator.pop(ctx);
                                    final uri = Uri.parse(
                                        'https://github.com/mina-android');
                                    if (await canLaunchUrl(uri)) {
                                      await launchUrl(uri,
                                          mode: LaunchMode.externalApplication);
                                    }
                                  },
                                ),
                                ListTile(
                                  leading: const Icon(Icons.language_rounded),
                                  title: Text(l10n.settings_developerWebsite),
                                  onTap: () async {
                                    Navigator.pop(ctx);
                                    final uri = Uri.parse(
                                        'https://portfolio.minaashraf285.workers.dev');
                                    if (await canLaunchUrl(uri)) {
                                      await launchUrl(uri,
                                          mode: LaunchMode.externalApplication);
                                    }
                                  },
                                ),
                              ],
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(ctx),
                                child: Text(l10n.settings_close),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ])),
            ],
          ))),
    );
  }

  // Helper method `_editName`: handles user action or computes derived UI state.
  void _editName(BuildContext context, AppProvider app) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final ctrl = TextEditingController(text: app.settings.userName);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        icon: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: cs.primary.withValues(alpha: 0.12),
            shape: BoxShape.circle,
          ),
          child: Icon(Icons.person_rounded, color: cs.primary, size: 24),
        ),
        title: Text(l10n.settings_displayName, textAlign: TextAlign.center),
        content: TextField(
            controller: ctrl,
            autofocus: true,
            decoration: InputDecoration(
              labelText: l10n.settings_yourName,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            )),
        actions: [
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                  ),
                  onPressed: () => Navigator.pop(ctx),
                  child: Text(l10n.settings_cancel),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                  ),
                  onPressed: () {
                    app.updateSetting('userName', ctrl.text.trim());
                    Navigator.pop(ctx);
                  },
                  child: Text(l10n.settings_save),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Helper method `_langName`: handles user action or computes derived UI state.
  String _langName(BuildContext context, String code) {
    final l10n = AppLocalizations.of(context)!;
    switch (code) {
      case 'en':
        return 'English';
      case 'ar':
        return 'العربية';
      case 'fr':
        return 'Français';
      case 'de':
        return 'Deutsch';
      case 'hi':
        return 'हिन्दी';
      case 'bn':
        return 'বাংলা';
      case 'es':
        return 'Español';
      case 'pt':
        return 'Português';
      case 'zh':
        return '中文';
      case 'ja':
        return '日本語';
      case 'ru':
        return 'Русский';
      case 'it':
        return 'Italiano';
      default:
        return l10n.settings_systemDefault;
    }
  }

  // Helper method `_showLanguagePicker`: handles user action or computes derived UI state.
  Future<String?> _showLanguagePicker(BuildContext context,
      {required String current}) {
    final l10n = AppLocalizations.of(context)!;
    return showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.settings_language),
        contentPadding: const EdgeInsets.only(top: 16, bottom: 8),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _langTile(l10n.settings_systemDefault, 'system', current, ctx),
              _langTile('English', 'en', current, ctx),
              _langTile('العربية', 'ar', current, ctx),
              _langTile('Français', 'fr', current, ctx),
              _langTile('Deutsch', 'de', current, ctx),
              _langTile('हिन्दी', 'hi', current, ctx),
              _langTile('বাংলা', 'bn', current, ctx),
              _langTile('Español', 'es', current, ctx),
              _langTile('Português', 'pt', current, ctx),
              _langTile('中文', 'zh', current, ctx),
              _langTile('日本語', 'ja', current, ctx),
              _langTile('Русский', 'ru', current, ctx),
              _langTile('Italiano', 'it', current, ctx),
            ],
          ),
        ),
      ),
    );
  }

  // Helper method `_langTile`: handles user action or computes derived UI state.
  Widget _langTile(
      String label, String code, String current, BuildContext ctx) {
    final sel = code == current;
    final cs = Theme.of(ctx).colorScheme;
    return ListTile(
      leading: sel
          ? Icon(Icons.check, color: cs.primary)
          : const SizedBox(width: 24),
      title: Text(label,
          style:
              TextStyle(fontWeight: sel ? FontWeight.bold : FontWeight.normal)),
      onTap: () => Navigator.pop(ctx, code),
    );
  }
}

// ── class _ThemeCard ──────────────────────────────────────────────────────────
// Encapsulates UI state and rendering logic for _ThemeCard.
class _ThemeCard extends StatelessWidget {
  final IconData icon;
  final String label, value, selected;
  final ColorScheme cs;
  final VoidCallback onTap;
  const _ThemeCard(
      {required this.icon,
      required this.label,
      required this.value,
      required this.selected,
      required this.cs,
      required this.onTap});

  @override
  // Builds the widget subtree using theme-adaptive colors and localization.
  Widget build(BuildContext context) {
    final sel = selected == value;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        height: 68,
        decoration: BoxDecoration(
          color: sel ? cs.primary : cs.surfaceContainerHighest.withValues(alpha: 0.4),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: sel
                ? cs.primary
                : (isDark
                    ? Colors.white.withValues(alpha: 0.08)
                    : Colors.black.withValues(alpha: 0.06)),
            width: sel ? 0 : 1,
          ),
        ),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(icon,
              size: 22,
              color: sel ? cs.onPrimary : cs.onSurface.withValues(alpha: 0.65)),
          const SizedBox(height: 5),
          Text(label,
              style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: sel ? cs.onPrimary : cs.onSurface)),
        ]),
      ),
    );
  }
}
