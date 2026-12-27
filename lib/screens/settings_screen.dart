// note: Application preferences screen controlling theme palette, AMOLED mode, typography, base currency, security lock, and notifications.
// All state mutations and queries route through AppProvider to preserve UI-DB decoupling.
// Follows Material 3 and AMOLED surface conventions via popupSurfaceColor(cs) and semantic constants.
// lib/screens/settings_screen.dart
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../providers/app_provider.dart';
import '../services/app_lock_service.dart';
import '../services/notification_core.dart';
import 'app_lock_screen.dart';
import '../utils/notification_permissions.dart';
import '../utils/snackbar.dart';
import '../theme/app_theme.dart';
import '../widgets/fintech_components.dart';
import '../widgets/shared_widgets.dart';
import '../l10n/app_localizations.dart';
import '../utils/haptics.dart';
import 'package:package_info_plus/package_info_plus.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final cs = Theme.of(context).colorScheme;
    final brightness = Theme.of(context).brightness;
    final isDark = brightness == Brightness.dark;
    final dangerCol = dangerColor(brightness);
    final successCol = successColor(brightness);
    final s = app.settings;
    final l10n = AppLocalizations.of(context)!;
    final isRtl = Directionality.of(context) == TextDirection.rtl;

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
                  color:
                      cs.surfaceContainer.withValues(alpha: isDark ? 0.45 : 0.65),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: hairlineBorderColor(cs)),
                ),
                child: Column(children: [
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
                                  fontWeight: FontWeight.w700, fontSize: 14)),
                        ]),
                        const SizedBox(height: 10),
                        Row(children: [
                          Expanded(
                            child: _ThemeCard(
                              icon: Icons.brightness_auto_outlined,
                              label: l10n.settings_system,
                              value: 'system',
                              selected: s.themeMode,
                              cs: cs,
                              onTap: () =>
                                  app.updateSetting('themeMode', 'system'),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _ThemeCard(
                              icon: Icons.light_mode_outlined,
                              label: l10n.settings_light,
                              value: 'light',
                              selected: s.themeMode,
                              cs: cs,
                              onTap: () =>
                                  app.updateSetting('themeMode', 'light'),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _ThemeCard(
                              icon: Icons.dark_mode_outlined,
                              label: l10n.settings_dark,
                              value: 'dark',
                              selected: s.themeMode,
                              cs: cs,
                              onTap: () =>
                                  app.updateSetting('themeMode', 'dark'),
                            ),
                          ),
                        ]),
                      ],
                    ),
                  ),

                  const Divider(height: 1, indent: 16, endIndent: 16),
                  SwitchListTile.adaptive(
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
                    SwitchListTile.adaptive(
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
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(l10n.settings_accentColor,
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 14)),
                                Text(
                                  localizedSeedLabel(s.themeSeed, l10n),
                                  style: TextStyle(
                                    fontSize: 12,
                                    color:
                                        cs.onSurface.withValues(alpha: 0.55),
                                  ),
                                ),
                              ],
                            ),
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
                                  duration: const Duration(milliseconds: 100),
                                  width: 32,
                                  height: 32,
                                  decoration: BoxDecoration(
                                    color: e.value,
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: sel
                                          ? cs.onSurface
                                          : Colors.transparent,
                                      width: 3,
                                    ),
                                    boxShadow: sel
                                        ? [
                                            BoxShadow(
                                              color: e.value
                                                  .withValues(alpha: 0.5),
                                              blurRadius: 6,
                                              spreadRadius: 1,
                                            )
                                          ]
                                        : null,
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        ],
                      ),
                    ),
                  ],
                ]),
              ),

              // ── App Font ──────────────────────────────────────────────────
              SectionHeader(title: l10n.settings_appFont),
              Container(
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color:
                      cs.surfaceContainer.withValues(alpha: isDark ? 0.45 : 0.65),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: hairlineBorderColor(cs)),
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
                                    fontWeight: FontWeight.w700, fontSize: 14)),
                            Text(
                              localizedFontName(s.appFont, l10n),
                              style: TextStyle(
                                fontSize: 12,
                                color: cs.onSurface.withValues(alpha: 0.55),
                              ),
                            ),
                          ],
                        ),
                      ]),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: kFonts.entries.map((e) {
                          final sel = s.appFont == e.key;
                          return GestureDetector(
                            onTap: () => app.updateSetting('appFont', e.key),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 100),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 14, vertical: 8),
                              decoration: BoxDecoration(
                                color: sel
                                    ? cs.primary
                                    : cs.surfaceContainerHighest
                                        .withValues(alpha: 0.4),
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: sel
                                      ? cs.primary
                                      : hairlineBorderColor(cs),
                                ),
                              ),
                              child: Text(
                                localizedFontName(e.key, l10n),
                                style: TextStyle(
                                  fontFamily: resolveFontFamily(e.key),
                                  fontSize: 13,
                                  fontWeight:
                                      sel ? FontWeight.w700 : FontWeight.w400,
                                  color: sel ? cs.onPrimary : cs.onSurface,
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ),
              ),

              // ── Currency ──────────────────────────────────────────────────
              SectionHeader(title: l10n.settings_currency),
              Container(
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color:
                      cs.surfaceContainer.withValues(alpha: isDark ? 0.45 : 0.65),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: hairlineBorderColor(cs)),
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
                    '${localizedCurrencyName(s.currency, l10n)} (${currencyInfo(s.currency).symbol})',
                    style: TextStyle(
                      fontSize: 12,
                      color: cs.onSurface.withValues(alpha: 0.55),
                    ),
                  ),
                  trailing: Icon(isRtl
                      ? Icons.chevron_left_rounded
                      : Icons.chevron_right_rounded),
                  onTap: () async {
                    final picked =
                        await showCurrencyPicker(context, current: s.currency);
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
                  color:
                      cs.surfaceContainer.withValues(alpha: isDark ? 0.45 : 0.65),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: hairlineBorderColor(cs)),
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
                  trailing: Icon(isRtl
                      ? Icons.chevron_left_rounded
                      : Icons.chevron_right_rounded),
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
              SectionHeader(title: l10n.settings_securityAppLock),
              Container(
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color:
                      cs.surfaceContainer.withValues(alpha: isDark ? 0.45 : 0.65),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: hairlineBorderColor(cs)),
                ),
                child: Column(children: [
                  SwitchListTile.adaptive(
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16)),
                    secondary:
                        Icon(Icons.lock_outline_rounded, color: cs.primary),
                    title: Text(l10n.settings_appLockTitle,
                        style: const TextStyle(
                            fontWeight: FontWeight.w700, fontSize: 14)),
                    subtitle: Text(
                      s.appLockEnabled
                          ? (s.biometricUnlockEnabled
                              ? l10n.settings_appLockProtectedBiometricSub
                              : l10n.settings_appLockProtectedSub)
                          : l10n.settings_appLockDisabledSub,
                      style: TextStyle(
                        fontSize: 12,
                        color: cs.onSurface.withValues(alpha: 0.55),
                      ),
                    ),
                    value: s.appLockEnabled,
                    onChanged: (v) async {
                      if (v) {
                        final hasPin = await AppLockService().hasPin();
                        if (!hasPin) {
                          if (!context.mounted) return;
                          final pin = await showSetupPinDialog(context);
                          if (pin == null) return;
                          final saved = await AppLockService().setPin(pin);
                          if (!saved) {
                            if (context.mounted) {
                              showAppSnackbar(
                                context,
                                l10n.settings_pinSaveFailed,
                              );
                            }
                            return;
                          }
                        }
                        if (!context.mounted) return;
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
                      title: Text(l10n.settings_changePin,
                          style: const TextStyle(
                              fontWeight: FontWeight.w600, fontSize: 14)),
                      onTap: () async {
                        final pin = await showSetupPinDialog(context);
                        if (pin == null) return;
                        final saved = await AppLockService().setPin(pin);
                        if (!context.mounted) return;
                        showAppSnackbar(
                          context,
                          saved
                              ? l10n.settings_pinUpdated
                              : l10n.settings_pinSaveFailed,
                        );
                      },
                    ),
                    const Divider(height: 1, indent: 16, endIndent: 16),
                    SwitchListTile.adaptive(
                      secondary:
                          Icon(Icons.fingerprint_rounded, color: cs.primary),
                      title: Text(l10n.settings_biometricUnlock,
                          style: const TextStyle(
                              fontWeight: FontWeight.w600, fontSize: 14)),
                      value: s.biometricUnlockEnabled,
                      onChanged: (v) =>
                          app.updateSetting('biometricUnlockEnabled', v),
                    ),
                    const Divider(height: 1, indent: 16, endIndent: 16),
                    SwitchListTile.adaptive(
                      secondary: Icon(Icons.visibility_off_outlined,
                          color: cs.primary),
                      title: Text(l10n.settings_hideInRecentApps,
                          style: const TextStyle(
                              fontWeight: FontWeight.w600, fontSize: 14)),
                      subtitle: Text(
                        l10n.settings_hideInRecentAppsSub,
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
                      title: Text(l10n.settings_autoLockTimeout,
                          style: const TextStyle(
                              fontWeight: FontWeight.w600, fontSize: 14)),
                      trailing: AppDropdown<int>(
                        value: const {0, 60, 300, 900}
                                .contains(s.appLockTimeoutSeconds)
                            ? s.appLockTimeoutSeconds
                            : 0,
                        items: [
                          DropdownMenuItem(
                              value: 0,
                              child: Text(l10n.settings_timeoutImmediately)),
                          DropdownMenuItem(
                              value: 60,
                              child: Text(l10n.settings_timeout1Min)),
                          DropdownMenuItem(
                              value: 300,
                              child: Text(l10n.settings_timeout5Min)),
                          DropdownMenuItem(
                              value: 900,
                              child: Text(l10n.settings_timeout15Min)),
                        ],
                        onChanged: (v) {
                          if (v != null) {
                            app.updateSetting('appLockTimeoutSeconds', v);
                          }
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
                  color:
                      cs.surfaceContainer.withValues(alpha: isDark ? 0.45 : 0.65),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: hairlineBorderColor(cs)),
                ),
                child: Column(children: [
                  ListTile(
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16)),
                    leading: Icon(Icons.date_range_outlined, color: cs.primary),
                    title: Text(l10n.settings_weekStartsOn,
                        style: const TextStyle(
                            fontWeight: FontWeight.w700, fontSize: 14)),
                    trailing: AppDropdown<String>(
                      value: s.weekStart,
                      items: [
                        DropdownMenuItem(
                          value: 'monday',
                          child: Text(
                            l10n.settings_monday,
                            style: const TextStyle(
                                fontSize: 13, fontWeight: FontWeight.w600),
                          ),
                        ),
                        DropdownMenuItem(
                          value: 'sunday',
                          child: Text(
                            l10n.settings_sunday,
                            style: const TextStyle(
                                fontSize: 13, fontWeight: FontWeight.w600),
                          ),
                        ),
                      ],
                      onChanged: (v) {
                        if (v != null) app.updateSetting('weekStart', v);
                      },
                    ),
                  ),
                  const Divider(height: 1, indent: 56),
                  SwitchListTile.adaptive(
                    secondary:
                        Icon(Icons.visibility_off_outlined, color: cs.primary),
                    title: Text(l10n.settings_hideBalance,
                        style: const TextStyle(
                            fontWeight: FontWeight.w700, fontSize: 14)),
                    subtitle: Text(l10n.settings_hideBalanceSubtitle),
                    value: s.hideBalance,
                    onChanged: (v) async {
                      AppHaptics.tap(context, HapticStrength.selection);
                      if (!v) {
                        final ok = await confirmRevealBalances(context, app);
                        if (!ok || !context.mounted) return;
                      }
                      app.updateSetting('hideBalance', v);
                    },
                  ),
                  const Divider(height: 1, indent: 56),
                  SwitchListTile.adaptive(
                    secondary: Icon(Icons.vibration_rounded, color: cs.primary),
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
                    secondary:
                        Icon(Icons.view_agenda_outlined, color: cs.primary),
                    title: Text(l10n.settings_compactLists,
                        style: const TextStyle(
                            fontWeight: FontWeight.w700, fontSize: 14)),
                    subtitle: Text(l10n.settings_compactListsSub),
                    value: s.compactLists,
                    onChanged: (v) {
                      AppHaptics.tap(context, HapticStrength.selection);
                      app.updateSetting('compactLists', v);
                    },
                  ),
                  const Divider(height: 1, indent: 56),
                  SwitchListTile.adaptive(
                    secondary:
                        Icon(Icons.auto_awesome_outlined, color: cs.primary),
                    title: Text(l10n.settings_smartCategorySuggestions,
                        style: const TextStyle(
                            fontWeight: FontWeight.w700, fontSize: 14)),
                    subtitle: Text(l10n.settings_smartCategorySuggestionsSub),
                    value: s.smartCategorySuggestions,
                    onChanged: (v) {
                      AppHaptics.tap(context, HapticStrength.selection);
                      app.updateSetting('smartCategorySuggestions', v);
                    },
                  ),
                ]),
              ),

              // ── Display, Cycle & Behavior ────────────────────────────────
              SectionHeader(title: l10n.settings_displayFinancialCycle),
              Container(
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color:
                      cs.surfaceContainer.withValues(alpha: isDark ? 0.45 : 0.65),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: hairlineBorderColor(cs)),
                ),
                child: Column(children: [
                  ListTile(
                    leading:
                        Icon(Icons.calendar_today_outlined, color: cs.primary),
                    title: Text(l10n.settings_monthlyCycleStartDay,
                        style: const TextStyle(
                            fontWeight: FontWeight.w700, fontSize: 14)),
                    subtitle: Text(
                      l10n.settings_monthlyCycleStartDaySub(s.monthStartDay),
                      style: TextStyle(
                        fontSize: 11.5,
                        color: cs.onSurface.withValues(alpha: 0.55),
                      ),
                    ),
                    trailing: AppDropdown<int>(
                      value: s.monthStartDay.clamp(1, 30),
                      items: [
                        for (int d = 1; d <= 30; d++)
                          DropdownMenuItem(
                              value: d, child: Text(l10n.settings_dayNumber(d))),
                      ],
                      onChanged: (v) {
                        if (v != null) app.updateSetting('monthStartDay', v);
                      },
                    ),
                  ),
                  const Divider(height: 1, indent: 56),
                  ListTile(
                    leading: Icon(Icons.numbers_rounded, color: cs.primary),
                    title: Text(l10n.settings_numberFormatting,
                        style: const TextStyle(
                            fontWeight: FontWeight.w700, fontSize: 14)),
                    trailing: AppDropdown<String>(
                      value: const {'standard', 'whole', 'compact'}
                              .contains(s.numberFormat)
                          ? s.numberFormat
                          : 'standard',
                      items: [
                        const DropdownMenuItem(
                            value: 'standard', child: Text('1,250.50')),
                        const DropdownMenuItem(
                            value: 'whole', child: Text('1,251')),
                        DropdownMenuItem(
                            value: 'compact',
                            child: Text(l10n.settings_compactFormatExample)),
                      ],
                      onChanged: (v) {
                        if (v != null) app.updateSetting('numberFormat', v);
                      },
                    ),
                  ),
                  const Divider(height: 1, indent: 56),
                  ListTile(
                    leading: Icon(Icons.home_outlined, color: cs.primary),
                    title: Text(l10n.settings_defaultStartTab,
                        style: const TextStyle(
                            fontWeight: FontWeight.w700, fontSize: 14)),
                    trailing: AppDropdown<int>(
                      value: s.defaultStartTab.clamp(0, 4),
                      items: [
                        DropdownMenuItem(
                            value: 0, child: Text(l10n.main_home)),
                        DropdownMenuItem(
                            value: 1, child: Text(l10n.main_transactions)),
                        DropdownMenuItem(
                            value: 2, child: Text(l10n.main_recurring)),
                        DropdownMenuItem(
                            value: 3, child: Text(l10n.main_accounts)),
                        DropdownMenuItem(
                            value: 4, child: Text(l10n.budget_budget)),
                      ],
                      onChanged: (v) {
                        if (v != null) app.updateSetting('defaultStartTab', v);
                      },
                    ),
                  ),
                  const Divider(height: 1, indent: 56),
                  ListTile(
                    leading: Icon(Icons.sync_rounded, color: cs.primary),
                    title: Text(l10n.settings_rateSyncPolicy,
                        style: const TextStyle(
                            fontWeight: FontWeight.w700, fontSize: 14)),
                    trailing: AppDropdown<String>(
                      value: const {'app_open', 'daily', 'wifi_only', 'manual'}
                              .contains(s.rateSyncPolicy)
                          ? s.rateSyncPolicy
                          : 'daily',
                      items: [
                        DropdownMenuItem(
                            value: 'app_open',
                            child: Text(l10n.settings_rateSyncAppOpen)),
                        DropdownMenuItem(
                            value: 'daily', child: Text(l10n.freq_daily)),
                        DropdownMenuItem(
                            value: 'wifi_only',
                            child: Text(l10n.settings_rateSyncWifiOnly)),
                        DropdownMenuItem(
                            value: 'manual',
                            child: Text(l10n.settings_rateSyncManual)),
                      ],
                      onChanged: (v) {
                        if (v != null) app.updateSetting('rateSyncPolicy', v);
                      },
                    ),
                  ),
                ]),
              ),

              // ── Granular Reminders ───────────────────────────────────────
              SectionHeader(title: l10n.settings_reminderControls),
              Container(
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color:
                      cs.surfaceContainer.withValues(alpha: isDark ? 0.45 : 0.65),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: hairlineBorderColor(cs)),
                ),
                child: Column(children: [
                  SwitchListTile.adaptive(
                    secondary: Icon(Icons.notifications_active_outlined,
                        color: cs.primary),
                    title: Text(l10n.settings_budgetAlerts,
                        style: const TextStyle(
                            fontWeight: FontWeight.w700, fontSize: 14)),
                    subtitle: Text(l10n.settings_budgetAlertsSub),
                    value: s.budgetAlertsEnabled,
                    onChanged: (v) async {
                      AppHaptics.tap(context, HapticStrength.selection);
                      if (v) {
                        final granted =
                            await NotificationPermissions.ensure(context);
                        if (!granted) return;
                      }
                      if (!context.mounted) return;
                      app.updateSetting('budgetAlertsEnabled', v);
                    },
                  ),
                  const Divider(height: 1, indent: 56),
                  ListTile(
                    leading:
                        Icon(Icons.warning_amber_rounded, color: cs.primary),
                    title: Text(l10n.settings_budgetAlertThreshold,
                        style: const TextStyle(
                            fontWeight: FontWeight.w700, fontSize: 14)),
                    trailing: AppDropdown<int>(
                      value: const {75, 80, 90, 100}
                              .contains(s.budgetAlertThreshold)
                          ? s.budgetAlertThreshold
                          : 100,
                      items: const [
                        DropdownMenuItem(value: 75, child: Text('75%')),
                        DropdownMenuItem(value: 80, child: Text('80%')),
                        DropdownMenuItem(value: 90, child: Text('90%')),
                        DropdownMenuItem(value: 100, child: Text('100%')),
                      ],
                      onChanged: (v) {
                        if (v != null) {
                          app.updateSetting('budgetAlertThreshold', v);
                        }
                      },
                    ),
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
                      if (!context.mounted) return;
                      app.updateSetting('dailyReminderEnabled', v);
                    },
                  ),
                  if (s.dailyReminderEnabled) ...[
                    ListTile(
                      contentPadding:
                          const EdgeInsetsDirectional.only(start: 72, end: 16),
                      title: Text(l10n.settings_reminderTime,
                          style: const TextStyle(fontSize: 14)),
                      trailing: Text(s.dailyReminderTime,
                          style: TextStyle(
                              color: cs.primary, fontWeight: FontWeight.bold)),
                      onTap: () async {
                        final hm = NotificationCore.parseHourMinute(
                          s.dailyReminderTime,
                          defaultHour: 22,
                          defaultMinute: 0,
                        );
                        final initial =
                            TimeOfDay(hour: hm.hour, minute: hm.minute);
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
                    secondary: Icon(Icons.repeat_rounded, color: cs.primary),
                    title: Text(l10n.settings_recurringBills,
                        style: const TextStyle(
                            fontWeight: FontWeight.w600, fontSize: 14)),
                    value: s.recurringRemindersEnabled,
                    onChanged: (v) =>
                        app.updateSetting('recurringRemindersEnabled', v),
                  ),
                  const Divider(height: 1, indent: 56),
                  SwitchListTile.adaptive(
                    secondary:
                        Icon(Icons.credit_card_outlined, color: cs.primary),
                    title: Text(l10n.settings_creditCardDueDates,
                        style: const TextStyle(
                            fontWeight: FontWeight.w600, fontSize: 14)),
                    value: s.creditRemindersEnabled,
                    onChanged: (v) =>
                        app.updateSetting('creditRemindersEnabled', v),
                  ),
                  const Divider(height: 1, indent: 56),
                  SwitchListTile.adaptive(
                    secondary:
                        Icon(Icons.account_balance_outlined, color: cs.primary),
                    title: Text(l10n.settings_loanInstallments,
                        style: const TextStyle(
                            fontWeight: FontWeight.w600, fontSize: 14)),
                    value: s.loanRemindersEnabled,
                    onChanged: (v) =>
                        app.updateSetting('loanRemindersEnabled', v),
                  ),
                  const Divider(height: 1, indent: 56),
                  SwitchListTile.adaptive(
                    secondary:
                        Icon(Icons.card_membership_outlined, color: cs.primary),
                    title: Text(l10n.settings_certificatePayouts,
                        style: const TextStyle(
                            fontWeight: FontWeight.w600, fontSize: 14)),
                    value: s.certificateRemindersEnabled,
                    onChanged: (v) =>
                        app.updateSetting('certificateRemindersEnabled', v),
                  ),
                  const Divider(height: 1, indent: 56),
                  SwitchListTile.adaptive(
                    secondary:
                        Icon(Icons.handshake_outlined, color: cs.primary),
                    title: Text(l10n.settings_lentBorrowedDues,
                        style: const TextStyle(
                            fontWeight: FontWeight.w600, fontSize: 14)),
                    value: s.lendedRemindersEnabled,
                    onChanged: (v) =>
                        app.updateSetting('lendedRemindersEnabled', v),
                  ),
                  const Divider(height: 1, indent: 56),
                  SwitchListTile.adaptive(
                    secondary: Icon(Icons.document_scanner_outlined,
                        color: cs.primary),
                    title: Text(l10n.settings_invoiceWarranties,
                        style: const TextStyle(
                            fontWeight: FontWeight.w600, fontSize: 14)),
                    value: s.invoiceRemindersEnabled,
                    onChanged: (v) =>
                        app.updateSetting('invoiceRemindersEnabled', v),
                  ),
                ]),
              ),

              // ── Danger Zone ──────────────────────────────────────────────
              SectionHeader(title: l10n.settings_dangerZone),
              Container(
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: dangerCol.withValues(alpha: isDark ? 0.12 : 0.06),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: dangerCol.withValues(alpha: 0.35),
                  ),
                ),
                child: ListTile(
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20)),
                  leading: Icon(Icons.delete_forever_rounded, color: dangerCol),
                  title: Text(l10n.settings_resetAllData,
                      style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                          color: dangerCol)),
                  subtitle: Text(
                    l10n.settings_resetAllDataSub,
                    style: TextStyle(
                      fontSize: 11.5,
                      color: cs.onSurface.withValues(alpha: 0.65),
                    ),
                  ),
                  onTap: () async {
                    final ok = await FintechDialog.show(
                      context,
                      icon: Icon(Icons.warning_amber_rounded,
                          color: dangerCol, size: 28),
                      title: l10n.settings_resetAllDataConfirmTitle,
                      content: l10n.settings_resetAllDataConfirmBody,
                      cancelText: l10n.settings_cancel,
                      confirmText: l10n.settings_resetEverything,
                      isDestructive: true,
                    );
                    if (ok != true || !context.mounted) return;
                    if (s.appLockEnabled) {
                      bool authed = false;
                      if (s.biometricUnlockEnabled) {
                        authed = await AppLockService().authenticateBiometric(
                          title: l10n.settings_confirmFactoryReset,
                          subtitle: l10n.settings_confirmFactoryResetSub,
                          cancelLabel: l10n.settings_cancel,
                        );
                      }
                      if (!authed && context.mounted) {
                        // Fall back to PIN verification when biometric is disabled or fails.
                        final hasPin = await AppLockService().hasPin();
                        if (hasPin && context.mounted) {
                          authed = await showVerifyPinDialog(context);
                        }
                      }
                      if (!authed || !context.mounted) return;
                    }
                    await app.factoryResetAllData();
                    if (context.mounted) {
                      showAppSnackbar(context, l10n.settings_allDataReset);
                    }
                  },
                ),
              ),

              // ── Profile ───────────────────────────────────────────────────
              SectionHeader(title: l10n.settings_profile),
              Container(
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color:
                      cs.surfaceContainer.withValues(alpha: isDark ? 0.45 : 0.65),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: hairlineBorderColor(cs)),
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
                    s.userName.isNotEmpty ? s.userName : l10n.settings_notSet,
                    style: TextStyle(
                      fontSize: 12,
                      color: cs.onSurface.withValues(alpha: 0.55),
                    ),
                  ),
                  trailing: Icon(isRtl
                      ? Icons.chevron_left_rounded
                      : Icons.chevron_right_rounded),
                  onTap: () => _editName(context, app),
                ),
              ),

              // ── About ──────────────────────────────────────────────────────
              SectionHeader(title: l10n.settings_about),
              Container(
                margin: const EdgeInsets.only(bottom: 24),
                decoration: BoxDecoration(
                  color:
                      cs.surfaceContainer.withValues(alpha: isDark ? 0.45 : 0.65),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: hairlineBorderColor(cs)),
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
                        return Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: cs.primaryContainer,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            versionText,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: cs.primary,
                            ),
                          ),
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
                    trailing:
                        Icon(Icons.check_circle_outline, color: successCol),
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
                      final uri =
                          Uri.parse('https://github.com/mina-android/Expensy');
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
                        builder: (ctx) => FintechDialog(
                          title: l10n.settings_developer,
                          contentPadding:
                              const EdgeInsets.only(top: 16, bottom: 8),
                          body: Column(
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
                ]),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _editName(BuildContext context, AppProvider app) async {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final ctrl = TextEditingController(text: app.settings.userName);
    try {
      await showDialog<void>(
        context: context,
        builder: (ctx) => FintechDialog(
          icon: Icon(Icons.person_rounded, color: cs.primary, size: 24),
          title: l10n.settings_displayName,
          body: TextField(
            controller: ctrl,
            autofocus: true,
            decoration: InputDecoration(
              labelText: l10n.settings_yourName,
            ),
          ),
          actions: [
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(ctx),
                    child: Text(l10n.settings_cancel),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: FilledButton(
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
    } finally {
      ctrl.dispose();
    }
  }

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

  Future<String?> _showLanguagePicker(BuildContext context,
      {required String current}) {
    final l10n = AppLocalizations.of(context)!;
    return showDialog<String>(
      context: context,
      builder: (ctx) => FintechDialog(
        title: l10n.settings_language,
        contentPadding: const EdgeInsets.only(top: 16, bottom: 8),
        body: SingleChildScrollView(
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
        actions: const [],
      ),
    );
  }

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

class _ThemeCard extends StatelessWidget {
  final IconData icon;
  final String label, value, selected;
  final ColorScheme cs;
  final VoidCallback onTap;
  const _ThemeCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.selected,
    required this.cs,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final sel = selected == value;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        height: 68,
        decoration: BoxDecoration(
          color: sel
              ? cs.primary
              : cs.surfaceContainerHighest.withValues(alpha: 0.4),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: sel ? cs.primary : hairlineBorderColor(cs),
            width: sel ? 0 : 1,
          ),
        ),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(icon,
              size: 22,
              color: sel ? cs.onPrimary : cs.onSurface.withValues(alpha: 0.65)),
          const SizedBox(height: 5),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: sel ? cs.onPrimary : cs.onSurface,
            ),
          ),
        ]),
      ),
    );
  }
}
