// lib/theme/app_theme.dart
import 'package:material_ui/material_ui.dart';
import 'package:flutter/cupertino.dart' show CupertinoPageTransitionsBuilder;
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import '../l10n/app_localizations.dart';
import '../widgets/rounded_square_border.dart';

// ── Seed colors ─────────────────────────────────────────────────────────────
const Map<String, Color> kSeedColors = {
  'violet': Color(0xFF6750A4),
  'blue': Color(0xFF0061A4),
  'green': Color(0xFF386A1F),
  'rose': Color(0xFF9C4257),
  'amber': Color(0xFF785900),
  'teal': Color(0xFF006874),
  'orange': Color(0xFFBF360C),
  'indigo': Color(0xFF283593),
  'cyan': Color(0xFF00838F),
  'pink': Color(0xFFAD1457),
  'lime': Color(0xFF558B2F),
  'deep_purple': Color(0xFF4527A0),
  'crimson': Color(0xFFB71C1C),
  'midnight': Color(0xFF1A237E),
  // Greens
  'forest': Color(0xFF1B5E20),
  'mint': Color(0xFF00695C),
  'olive': Color(0xFF827717),
  'sage': Color(0xFF33691E),
  // Blues
  'sky': Color(0xFF0277BD),
  'navy': Color(0xFF0D47A1),
  'cobalt': Color(0xFF1565C0),
  'ocean': Color(0xFF006064),
  // Others
  'coral': Color(0xFFD84315),
  'gold': Color(0xFFF9A825),
  'slate': Color(0xFF37474F),
  'magenta': Color(0xFF880E4F),
  'turquoise': Color(0xFF004D40),
  'brown': Color(0xFF4E342E),
  'lavender': Color(0xFF6A1B9A),
};

const Map<String, String> kSeedLabels = {
  'violet': 'Violet',
  'blue': 'Blue',
  'green': 'Green',
  'rose': 'Rose',
  'amber': 'Amber',
  'teal': 'Teal',
  'orange': 'Orange',
  'indigo': 'Indigo',
  'cyan': 'Cyan',
  'pink': 'Pink',
  'lime': 'Lime',
  'deep_purple': 'Deep Purple',
  'crimson': 'Crimson',
  'midnight': 'Midnight',
  'forest': 'Forest',
  'mint': 'Mint',
  'olive': 'Olive',
  'sage': 'Sage',
  'sky': 'Sky Blue',
  'navy': 'Navy',
  'cobalt': 'Cobalt',
  'ocean': 'Ocean',
  'coral': 'Coral',
  'gold': 'Gold',
  'slate': 'Slate',
  'magenta': 'Magenta',
  'turquoise': 'Turquoise',
  'brown': 'Brown',
  'lavender': 'Lavender',
};

// ── Semantic Accent Colors ──────────────────────────────────────────────────
const int kSuccessColorValue = 0xFF2E7D32;
const int kDangerColorValue = 0xFFC62828;
const int kCertificateColorValue = 0xFF00897B;
const int kWarningColorValue = 0xFFE65100;
const int kAssetsColorValue = 0xFF1565C0;
const int kGoldColorValue = 0xFFB8860B;

const Color kSuccessColor = Color(kSuccessColorValue);
const Color kDangerColor = Color(kDangerColorValue);
const Color kCertificateColor = Color(kCertificateColorValue);
const Color kWarningColor = Color(kWarningColorValue);
const Color kAssetsColor = Color(kAssetsColorValue);
const Color kGoldColor = Color(kGoldColorValue);

/// Returns a semantic pace/tier color based on a 0..1+ budget or utilization ratio.
Color paceTierColor(double ratio) {
  if (ratio > 1.0) return kDangerColor;
  if (ratio >= 0.85) return kWarningColor;
  return kSuccessColor;
}

/// High-contrast accent color for Loans across light, dark, and AMOLED themes.
Color loanAccentColor(Brightness brightness) => brightness == Brightness.dark
    ? const Color(0xFFCE93D8)
    : const Color(0xFF6A1B9A);

/// High-contrast warning color for Skip actions across light, dark, and AMOLED themes.
Color skipWarningColor(Brightness brightness) => brightness == Brightness.dark
    ? const Color(0xFFFFB74D)
    : const Color(0xFF8C6200);

/// High-contrast yellow/amber accent for Invoices across light, dark, and AMOLED themes.
Color invoiceAccentColor(Brightness brightness) => brightness == Brightness.dark
    ? const Color(0xFFFFD54F)
    : const Color(0xFFD99B00);

/// Brightness-aware semantic success (income / positive) color for text & icons.
Color successColor(Brightness brightness) => brightness == Brightness.dark
    ? const Color(0xFF81C784)
    : kSuccessColor;

/// Brightness-aware semantic danger (expense / error) color for text & icons.
Color dangerColor(Brightness brightness) => brightness == Brightness.dark
    ? const Color(0xFFEF5350)
    : kDangerColor;

/// Brightness-aware semantic warning color for text & icons.
Color warningColor(Brightness brightness) => brightness == Brightness.dark
    ? const Color(0xFFFFB74D)
    : kWarningColor;

/// Brightness-aware semantic assets / blue accent color for text & icons.
Color assetsColor(Brightness brightness) => brightness == Brightness.dark
    ? const Color(0xFF64B5F6)
    : kAssetsColor;

/// Brightness-aware accent color for Lent / Borrowed feature.
Color lendedAccentColor(Brightness brightness) => brightness == Brightness.dark
    ? const Color(0xFFFF8A65)
    : const Color(0xFFE65140);

/// Brightness-aware accent color for Wishlist feature.
Color wishlistAccentColor(Brightness brightness) => brightness == Brightness.dark
    ? const Color(0xFFF48FB1)
    : const Color(0xFF7D5260);

/// Brightness-aware accent color for Wrapped / Yearly Analysis highlights.
Color wrappedAccentColor(Brightness brightness) => brightness == Brightness.dark
    ? const Color(0xFFCE93D8)
    : const Color(0xFF7B1FA2);

/// Unified brightness-aware accent colors for the 6 main navigation tabs.
Color tabAccentColor(int index, Brightness brightness) {
  final isDark = brightness == Brightness.dark;
  switch (index) {
    case 0: // Home
      return isDark ? const Color(0xFF64B5F6) : const Color(0xFF1972E8);
    case 1: // Transactions
      return successColor(brightness);
    case 2: // Recurring
      return isDark ? const Color(0xFFBA68C8) : const Color(0xFF8E24AA);
    case 3: // Accounts
      return isDark ? const Color(0xFFFFB74D) : const Color(0xFFF57C00);
    case 4: // Budgets
      return isDark ? const Color(0xFFF06292) : const Color(0xFFD81B60);
    case 5: // More
      return isDark ? const Color(0xFF4DB6AC) : kCertificateColor;
    default:
      return isDark ? const Color(0xFF64B5F6) : const Color(0xFF1972E8);
  }
}

/// High-contrast foreground color (white or dark charcoal) for any background color.
Color onColorFor(Color bg) =>
    ThemeData.estimateBrightnessForColor(bg) == Brightness.dark
        ? Colors.white
        : Colors.black87;

/// Standard subtle hairline border color across cards and containers.
Color hairlineBorderColor(ColorScheme cs) =>
    cs.outlineVariant.withValues(alpha: 0.4);

/// Whether the given ColorScheme is rendered on a pitch-black AMOLED surface.
bool isAmoledSurface(ColorScheme cs) =>
    cs.brightness == Brightness.dark && cs.surface == Colors.black;

// ── Localization Lookup Helpers ─────────────────────────────────────────────
/// Localized currency display name (`currency_<CODE>` ARB keys); falls back to
/// the English name from [kCurrencies] when [l10n] is null or the code is unknown.
String localizedCurrencyName(String code, AppLocalizations? l10n) {
  if (l10n == null) return currencyInfo(code).name;
  return switch (code) {
    'USD' => l10n.currency_USD,
    'EUR' => l10n.currency_EUR,
    'GBP' => l10n.currency_GBP,
    'BRL' => l10n.currency_BRL,
    'PEN' => l10n.currency_PEN,
    'MXN' => l10n.currency_MXN,
    'COP' => l10n.currency_COP,
    'CLP' => l10n.currency_CLP,
    'ARS' => l10n.currency_ARS,
    'CAD' => l10n.currency_CAD,
    'AUD' => l10n.currency_AUD,
    'EGP' => l10n.currency_EGP,
    'SAR' => l10n.currency_SAR,
    'AED' => l10n.currency_AED,
    'KWD' => l10n.currency_KWD,
    'QAR' => l10n.currency_QAR,
    'BHD' => l10n.currency_BHD,
    'OMR' => l10n.currency_OMR,
    'JOD' => l10n.currency_JOD,
    'MAD' => l10n.currency_MAD,
    'TND' => l10n.currency_TND,
    'LYD' => l10n.currency_LYD,
    'DZD' => l10n.currency_DZD,
    'SDG' => l10n.currency_SDG,
    'NGN' => l10n.currency_NGN,
    'GHS' => l10n.currency_GHS,
    'KES' => l10n.currency_KES,
    'ZAR' => l10n.currency_ZAR,
    'ETB' => l10n.currency_ETB,
    'TZS' => l10n.currency_TZS,
    'UGX' => l10n.currency_UGX,
    'RWF' => l10n.currency_RWF,
    'XOF' => l10n.currency_XOF,
    'XAF' => l10n.currency_XAF,
    'MZN' => l10n.currency_MZN,
    'ZMW' => l10n.currency_ZMW,
    'JPY' => l10n.currency_JPY,
    'CNY' => l10n.currency_CNY,
    'INR' => l10n.currency_INR,
    'KRW' => l10n.currency_KRW,
    'IDR' => l10n.currency_IDR,
    'MYR' => l10n.currency_MYR,
    'SGD' => l10n.currency_SGD,
    'THB' => l10n.currency_THB,
    'VND' => l10n.currency_VND,
    'PHP' => l10n.currency_PHP,
    'PKR' => l10n.currency_PKR,
    'BDT' => l10n.currency_BDT,
    'LKR' => l10n.currency_LKR,
    'NPR' => l10n.currency_NPR,
    'MMK' => l10n.currency_MMK,
    'TWD' => l10n.currency_TWD,
    'HKD' => l10n.currency_HKD,
    'ILS' => l10n.currency_ILS,
    'TRY' => l10n.currency_TRY,
    'CHF' => l10n.currency_CHF,
    'SEK' => l10n.currency_SEK,
    'NOK' => l10n.currency_NOK,
    'DKK' => l10n.currency_DKK,
    'PLN' => l10n.currency_PLN,
    'CZK' => l10n.currency_CZK,
    'HUF' => l10n.currency_HUF,
    'RON' => l10n.currency_RON,
    'BGN' => l10n.currency_BGN,
    'RUB' => l10n.currency_RUB,
    'UAH' => l10n.currency_UAH,
    'GEL' => l10n.currency_GEL,
    'AFN' => l10n.currency_AFN,
    'ALL' => l10n.currency_ALL,
    'AMD' => l10n.currency_AMD,
    'AOA' => l10n.currency_AOA,
    'AWG' => l10n.currency_AWG,
    'AZN' => l10n.currency_AZN,
    'BAM' => l10n.currency_BAM,
    'BBD' => l10n.currency_BBD,
    'BIF' => l10n.currency_BIF,
    'BMD' => l10n.currency_BMD,
    'BND' => l10n.currency_BND,
    'BOB' => l10n.currency_BOB,
    'BSD' => l10n.currency_BSD,
    'BTN' => l10n.currency_BTN,
    'BWP' => l10n.currency_BWP,
    'BYN' => l10n.currency_BYN,
    'BZD' => l10n.currency_BZD,
    'CDF' => l10n.currency_CDF,
    'CRC' => l10n.currency_CRC,
    'CUP' => l10n.currency_CUP,
    'CVE' => l10n.currency_CVE,
    'DJF' => l10n.currency_DJF,
    'DOP' => l10n.currency_DOP,
    'ERN' => l10n.currency_ERN,
    'FJD' => l10n.currency_FJD,
    'GIP' => l10n.currency_GIP,
    'GMD' => l10n.currency_GMD,
    'GNF' => l10n.currency_GNF,
    'GTQ' => l10n.currency_GTQ,
    'GYD' => l10n.currency_GYD,
    'HNL' => l10n.currency_HNL,
    'HTG' => l10n.currency_HTG,
    'IQD' => l10n.currency_IQD,
    'IRR' => l10n.currency_IRR,
    'ISK' => l10n.currency_ISK,
    'JMD' => l10n.currency_JMD,
    'KGS' => l10n.currency_KGS,
    'KHR' => l10n.currency_KHR,
    'KMF' => l10n.currency_KMF,
    'KYD' => l10n.currency_KYD,
    'KZT' => l10n.currency_KZT,
    'LAK' => l10n.currency_LAK,
    'LBP' => l10n.currency_LBP,
    'LRD' => l10n.currency_LRD,
    'LSL' => l10n.currency_LSL,
    'MDL' => l10n.currency_MDL,
    'MGA' => l10n.currency_MGA,
    'MKD' => l10n.currency_MKD,
    'MNT' => l10n.currency_MNT,
    'MOP' => l10n.currency_MOP,
    'MRU' => l10n.currency_MRU,
    'MUR' => l10n.currency_MUR,
    'MVR' => l10n.currency_MVR,
    'MWK' => l10n.currency_MWK,
    'NAD' => l10n.currency_NAD,
    'NIO' => l10n.currency_NIO,
    'NZD' => l10n.currency_NZD,
    'PAB' => l10n.currency_PAB,
    'PGK' => l10n.currency_PGK,
    'PYG' => l10n.currency_PYG,
    'RSD' => l10n.currency_RSD,
    'SBD' => l10n.currency_SBD,
    'SCR' => l10n.currency_SCR,
    'SHP' => l10n.currency_SHP,
    'SLE' => l10n.currency_SLE,
    'SOS' => l10n.currency_SOS,
    'SRD' => l10n.currency_SRD,
    'SSP' => l10n.currency_SSP,
    'STN' => l10n.currency_STN,
    'SYP' => l10n.currency_SYP,
    'SZL' => l10n.currency_SZL,
    'TJS' => l10n.currency_TJS,
    'TMT' => l10n.currency_TMT,
    'TOP' => l10n.currency_TOP,
    'TTD' => l10n.currency_TTD,
    'UYU' => l10n.currency_UYU,
    'UZS' => l10n.currency_UZS,
    'VES' => l10n.currency_VES,
    'VUV' => l10n.currency_VUV,
    'WST' => l10n.currency_WST,
    'XCD' => l10n.currency_XCD,
    'XCG' => l10n.currency_XCG,
    'XPF' => l10n.currency_XPF,
    'YER' => l10n.currency_YER,
    'ZWG' => l10n.currency_ZWG,
    _ => currencyInfo(code).name,
  };
}

/// Localized theme seed color label (`seed_<key>` ARB keys).
String localizedSeedLabel(String key, AppLocalizations? l10n) {
  if (l10n == null) return kSeedLabels[key] ?? key;
  return switch (key) {
    'violet' => l10n.seed_violet,
    'blue' => l10n.seed_blue,
    'green' => l10n.seed_green,
    'rose' => l10n.seed_rose,
    'amber' => l10n.seed_amber,
    'teal' => l10n.seed_teal,
    'orange' => l10n.seed_orange,
    'indigo' => l10n.seed_indigo,
    'cyan' => l10n.seed_cyan,
    'pink' => l10n.seed_pink,
    'lime' => l10n.seed_lime,
    'deep_purple' => l10n.seed_deep_purple,
    'crimson' => l10n.seed_crimson,
    'midnight' => l10n.seed_midnight,
    'forest' => l10n.seed_forest,
    'mint' => l10n.seed_mint,
    'olive' => l10n.seed_olive,
    'sage' => l10n.seed_sage,
    'sky' => l10n.seed_sky,
    'navy' => l10n.seed_navy,
    'cobalt' => l10n.seed_cobalt,
    'ocean' => l10n.seed_ocean,
    'coral' => l10n.seed_coral,
    'gold' => l10n.seed_gold,
    'slate' => l10n.seed_slate,
    'magenta' => l10n.seed_magenta,
    'turquoise' => l10n.seed_turquoise,
    'brown' => l10n.seed_brown,
    'lavender' => l10n.seed_lavender,
    _ => kSeedLabels[key] ?? key,
  };
}

/// Localized font display label (settings_systemDefault for 'default').
String localizedFontName(String key, AppLocalizations? l10n) {
  if (key == 'default' && l10n != null) {
    return l10n.settings_systemDefault;
  }
  return kFonts[key] ?? key;
}
// ── Fonts ─────────────────────────────────────────────────────────────────────
/// Key stored in AppSettings.appFont → display label shown in Settings UI.
const Map<String, String> kFonts = {
  'default': 'System Default',
  'plus_jakarta_sans': 'Plus Jakarta Sans',
  'dm_sans': 'DM Sans',
  'inter': 'Inter',
  'nunito_sans': 'Nunito Sans',
  'space_grotesk': 'Space Grotesk',
  'outfit': 'Outfit',
  'sora': 'Sora',
  'poppins': 'Poppins',
  'nunito': 'Nunito',
};

String? resolveFontFamily(String font) {
  if (font == 'default') return null;
  return kFonts[font];
}

TextTheme _applyFont(String font, TextTheme base) {
  final family = resolveFontFamily(font);
  if (family == null) return base; // Flutter/Roboto default
  return base.apply(fontFamily: family);
}

/// themeMode: 'system' | 'light' | 'dark'
/// AMOLED is now a separate bool (amoledSurfaces) decoupled from the mode.
ThemeMode resolveThemeMode(String mode) {
  switch (mode) {
    case 'light':
      return ThemeMode.light;
    case 'dark':
      return ThemeMode.dark;
    default:
      return ThemeMode.system;
  }
}

/// [dynamicScheme] — when provided (Android 12+ with themeMode='system'),
/// uses the device's wallpaper-extracted palette instead of [seed].
/// [amoled]        — forces pure-black surfaces on any dark theme.
ThemeData buildTheme({
  required String seed,
  required bool dark,
  bool amoled = false,
  String appFont = 'default',
  ColorScheme? dynamicScheme,
}) {
  final ColorScheme base;

  if (dynamicScheme != null) {
    // Device palette: apply AMOLED surface override if requested.
    base = (dark && amoled)
        ? dynamicScheme.copyWith(
            surface: Colors.black,
            surfaceContainerLow: const Color(0xFF0A0A0A),
            surfaceContainer: const Color(0xFF111111),
            surfaceContainerHigh: const Color(0xFF1A1A1A),
            surfaceContainerHighest: const Color(0xFF222222),
          )
        : dynamicScheme;
  } else {
    final seedColor = kSeedColors[seed] ?? const Color(0xFF6750A4);
    final seeded = ColorScheme.fromSeed(
      seedColor: seedColor,
      brightness: dark ? Brightness.dark : Brightness.light,
    );
    base = (dark && amoled)
        ? seeded.copyWith(
            surface: Colors.black,
            surfaceContainerLow: const Color(0xFF0A0A0A),
            surfaceContainer: const Color(0xFF111111),
            surfaceContainerHigh: const Color(0xFF1A1A1A),
            surfaceContainerHighest: const Color(0xFF222222),
          )
        : seeded;
  }

  return _base(base, appFont);
}

/// Resolves popup/sheet surface color based on theme and AMOLED state.
Color popupSurfaceColor(ColorScheme cs) {
  final isDark = cs.brightness == Brightness.dark;
  if (isAmoledSurface(cs)) {
    return Colors.black;
  }
  return isDark ? cs.surfaceContainerHigh : cs.surface;
}

/// Resolves popup/sheet border side based on theme and AMOLED state.
BorderSide popupBorderSide(ColorScheme cs) {
  final isDark = cs.brightness == Brightness.dark;
  if (isAmoledSurface(cs)) {
    return BorderSide(color: cs.outlineVariant.withValues(alpha: 0.45), width: 1);
  }
  if (isDark) {
    return BorderSide(color: cs.outlineVariant.withValues(alpha: 0.2), width: 1);
  }
  return BorderSide.none;
}

ThemeData _base(ColorScheme cs, String appFont) {
  final popupBg = popupSurfaceColor(cs);
  final popupBorder = popupBorderSide(cs);
  final baseTextTheme = ThemeData(brightness: cs.brightness).textTheme;
  final fontFamily = resolveFontFamily(appFont);
  final fontTextTheme = _applyFont(appFont, baseTextTheme);

  return ThemeData(
    colorScheme: cs,
    scaffoldBackgroundColor: cs.surface,
    useMaterial3: true,
    fontFamily: fontFamily,
    textTheme: fontTextTheme,
    // Android 15+ predictive back gesture support with smooth transitions.
    pageTransitionsTheme: const PageTransitionsTheme(builders: {
      TargetPlatform.android: CupertinoPageTransitionsBuilder(),
      TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
    }),
    appBarTheme: AppBarTheme(
      centerTitle: false,
      elevation: 0,
      backgroundColor: Colors.transparent,
      foregroundColor: cs.onSurface,
      systemOverlayStyle: SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness:
            cs.brightness == Brightness.dark ? Brightness.light : Brightness.dark,
        statusBarBrightness:
            cs.brightness == Brightness.dark ? Brightness.dark : Brightness.light,
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      indicatorShape: const RoundedSquareBorder(
        borderRadius: 14,
        size: 40,
      ),
      overlayColor: WidgetStateProperty.all(Colors.transparent),
      labelTextStyle: WidgetStateProperty.resolveWith((states) {
        final style = fontTextTheme.labelMedium ?? const TextStyle();
        if (states.contains(WidgetState.selected)) {
          return style.copyWith(
              fontSize: (style.fontSize ?? 12) - 1,
              fontWeight: FontWeight.bold);
        }
        return style.copyWith(fontSize: (style.fontSize ?? 12) - 1);
      }),
    ),
    cardTheme: CardThemeData(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      elevation: 0,
      color: cs.surfaceContainerHighest.withValues(alpha: 0.3),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
    listTileTheme: ListTileThemeData(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
    dropdownMenuTheme: DropdownMenuThemeData(
      menuStyle: MenuStyle(
        shape: WidgetStateProperty.all(
          RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: popupBorder,
          ),
        ),
        elevation: WidgetStateProperty.all(6),
        backgroundColor: WidgetStateProperty.all(popupBg),
        surfaceTintColor: WidgetStateProperty.all(Colors.transparent),
      ),
    ),
    popupMenuTheme: PopupMenuThemeData(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: popupBorder,
      ),
      elevation: 6,
      color: popupBg,
      surfaceTintColor: Colors.transparent,
    ),
    dialogTheme: DialogThemeData(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: popupBorder,
      ),
      backgroundColor: popupBg,
      surfaceTintColor: Colors.transparent,
      elevation: 8,
      titleTextStyle: fontTextTheme.titleLarge?.copyWith(
        fontWeight: FontWeight.w800,
        letterSpacing: -0.3,
        color: cs.onSurface,
      ),
      contentTextStyle: fontTextTheme.bodyMedium?.copyWith(
        color: cs.onSurface.withValues(alpha: 0.75),
        height: 1.4,
      ),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: popupBg,
      modalBackgroundColor: popupBg,
      surfaceTintColor: Colors.transparent,
      elevation: 10,
      shape: RoundedRectangleBorder(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        side: popupBorder,
      ),
    ),
    datePickerTheme: DatePickerThemeData(
      backgroundColor: popupBg,
      surfaceTintColor: Colors.transparent,
      elevation: 8,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: popupBorder,
      ),
    ),
    timePickerTheme: TimePickerThemeData(
      backgroundColor: popupBg,
      elevation: 8,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: popupBorder,
      ),
    ),
    menuTheme: MenuThemeData(
      style: MenuStyle(
        shape: WidgetStateProperty.all(
          RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: popupBorder,
          ),
        ),
        elevation: WidgetStateProperty.all(6),
        backgroundColor: WidgetStateProperty.all(popupBg),
        surfaceTintColor: WidgetStateProperty.all(Colors.transparent),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
      enabledBorder:
          OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: cs.primary, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: cs.error),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: cs.error, width: 2),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        minimumSize: const Size(0, 48),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        minimumSize: const Size(0, 48),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    ),
    chipTheme: ChipThemeData(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
  );
}

/// Drop-in replacement for [MaterialPageRoute] that inherits default
/// system-aware transition durations (300ms) which respect the device's
/// Animator Duration Scale setting.
class ExpensyRoute<T> extends MaterialPageRoute<T> {
  ExpensyRoute({required super.builder, super.settings});
}

/// Slide-up + fade route specifically for add/edit forms.
/// Keeps the familiar bottom-to-top animation for full-screen forms.
/// Uses default system-aware durations (300ms) that respect the device's
/// Animator Duration Scale setting.
class ExpensySlideUpRoute<T> extends PageRouteBuilder<T> {
  ExpensySlideUpRoute({required WidgetBuilder builder, super.settings})
      : super(
          pageBuilder: (context, animation, secondaryAnimation) =>
              builder(context),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            final curved = CurvedAnimation(
              parent: animation,
              curve: Curves.easeOutCubic,
              reverseCurve: Curves.easeInCubic,
            );
            return FadeTransition(
              opacity: curved,
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0, 0.06),
                  end: Offset.zero,
                ).animate(curved),
                child: child,
              ),
            );
          },
        );
}

// ── Currency ─────────────────────────────────────────────────────────────────
class CurrencyInfo {
  final String code, symbol, name;
  const CurrencyInfo(this.code, this.symbol, this.name);

  /// Standard ISO 4217 decimal precision for this currency (0, 2, or 3).
  int get decimals => currencyDecimals(code);
}

/// Returns standard ISO 4217 minor-unit decimal digits for [code]:
/// `0` for zero-decimal currencies, `3` for 3-decimal dinars/rials, `2` otherwise.
int currencyDecimals(String code) {
  switch (code.toUpperCase()) {
    case 'JPY':
    case 'KRW':
    case 'VND':
    case 'BIF':
    case 'DJF':
    case 'GNF':
    case 'ISK':
    case 'KMF':
    case 'MGA':
    case 'PYG':
    case 'RWF':
    case 'UGX':
    case 'VUV':
    case 'XAF':
    case 'XOF':
    case 'XPF':
    case 'CLP':
      return 0;
    case 'BHD':
    case 'IQD':
    case 'JOD':
    case 'KWD':
    case 'LYD':
    case 'OMR':
    case 'TND':
      return 3;
    default:
      return 2;
  }
}

const List<CurrencyInfo> kCurrencies = [
  CurrencyInfo('USD', r'$', 'US Dollar'),
  CurrencyInfo('EUR', '€', 'Euro'),
  CurrencyInfo('GBP', '£', 'British Pound'),
  CurrencyInfo('BRL', r'R$', 'Brazilian Real'),
  CurrencyInfo('PEN', 'S/', 'Peruvian Sol'),
  CurrencyInfo('MXN', r'MX$', 'Mexican Peso'),
  CurrencyInfo('COP', r'COL$', 'Colombian Peso'),
  CurrencyInfo('CLP', r'CLP$', 'Chilean Peso'),
  CurrencyInfo('ARS', r'AR$', 'Argentine Peso'),
  CurrencyInfo('CAD', r'C$', 'Canadian Dollar'),
  CurrencyInfo('AUD', r'A$', 'Australian Dollar'),
  CurrencyInfo('EGP', 'EGP', 'Egyptian Pound'),
  CurrencyInfo('SAR', 'SR', 'Saudi Riyal'),
  CurrencyInfo('AED', 'د.إ', 'UAE Dirham'),
  CurrencyInfo('KWD', 'KD', 'Kuwaiti Dinar'),
  CurrencyInfo('QAR', 'QR', 'Qatari Riyal'),
  CurrencyInfo('BHD', 'BD', 'Bahraini Dinar'),
  CurrencyInfo('OMR', 'OMR', 'Omani Rial'),
  CurrencyInfo('JOD', 'JD', 'Jordanian Dinar'),
  CurrencyInfo('MAD', 'MAD', 'Moroccan Dirham'),
  CurrencyInfo('TND', 'DT', 'Tunisian Dinar'),
  CurrencyInfo('LYD', 'LD', 'Libyan Dinar'),
  CurrencyInfo('DZD', 'DA', 'Algerian Dinar'),
  CurrencyInfo('SDG', 'SDG', 'Sudanese Pound'),
  CurrencyInfo('NGN', '₦', 'Nigerian Naira'),
  CurrencyInfo('GHS', 'GH₵', 'Ghanaian Cedi'),
  CurrencyInfo('KES', 'KSh', 'Kenyan Shilling'),
  CurrencyInfo('ZAR', 'R', 'South African Rand'),
  CurrencyInfo('ETB', 'Br', 'Ethiopian Birr'),
  CurrencyInfo('TZS', 'TSh', 'Tanzanian Shilling'),
  CurrencyInfo('UGX', 'USh', 'Ugandan Shilling'),
  CurrencyInfo('RWF', 'RF', 'Rwandan Franc'),
  CurrencyInfo('XOF', 'CFA', 'West African CFA'),
  CurrencyInfo('XAF', 'FCFA', 'Central African CFA'),
  CurrencyInfo('MZN', 'MT', 'Mozambican Metical'),
  CurrencyInfo('ZMW', 'ZK', 'Zambian Kwacha'),
  CurrencyInfo('JPY', '¥', 'Japanese Yen'),
  CurrencyInfo('CNY', '¥', 'Chinese Yuan'),
  CurrencyInfo('INR', '₹', 'Indian Rupee'),
  CurrencyInfo('KRW', '₩', 'South Korean Won'),
  CurrencyInfo('IDR', 'Rp', 'Indonesian Rupiah'),
  CurrencyInfo('MYR', 'RM', 'Malaysian Ringgit'),
  CurrencyInfo('SGD', r'S$', 'Singapore Dollar'),
  CurrencyInfo('THB', '฿', 'Thai Baht'),
  CurrencyInfo('VND', '₫', 'Vietnamese Dong'),
  CurrencyInfo('PHP', '₱', 'Philippine Peso'),
  CurrencyInfo('PKR', 'Rs', 'Pakistani Rupee'),
  CurrencyInfo('BDT', '৳', 'Bangladeshi Taka'),
  CurrencyInfo('LKR', 'Rs', 'Sri Lankan Rupee'),
  CurrencyInfo('NPR', 'Rs', 'Nepali Rupee'),
  CurrencyInfo('MMK', 'K', 'Myanmar Kyat'),
  CurrencyInfo('TWD', r'NT$', 'Taiwan Dollar'),
  CurrencyInfo('HKD', r'HK$', 'Hong Kong Dollar'),
  CurrencyInfo('ILS', '₪', 'Israeli Shekel'),
  CurrencyInfo('TRY', '₺', 'Turkish Lira'),
  CurrencyInfo('CHF', 'Fr', 'Swiss Franc'),
  CurrencyInfo('SEK', 'kr', 'Swedish Krona'),
  CurrencyInfo('NOK', 'kr', 'Norwegian Krone'),
  CurrencyInfo('DKK', 'kr', 'Danish Krone'),
  CurrencyInfo('PLN', 'zł', 'Polish Zloty'),
  CurrencyInfo('CZK', 'Kč', 'Czech Koruna'),
  CurrencyInfo('HUF', 'Ft', 'Hungarian Forint'),
  CurrencyInfo('RON', 'lei', 'Romanian Leu'),
  CurrencyInfo('BGN', 'лв', 'Bulgarian Lev'),
  CurrencyInfo('RUB', '₽', 'Russian Ruble'),
  CurrencyInfo('UAH', '₴', 'Ukrainian Hryvnia'),
  CurrencyInfo('GEL', '₾', 'Georgian Lari'),
  CurrencyInfo('AFN', '؋', 'Afghan Afghani'),
  CurrencyInfo('ALL', 'L', 'Albanian Lek'),
  CurrencyInfo('AMD', '֏', 'Armenian Dram'),
  CurrencyInfo('AOA', 'Kz', 'Angolan Kwanza'),
  CurrencyInfo('AWG', 'ƒ', 'Aruban Florin'),
  CurrencyInfo('AZN', '₼', 'Azerbaijani Manat'),
  CurrencyInfo('BAM', 'KM', 'Bosnia-Herzegovina Convertible Mark'),
  CurrencyInfo('BBD', r'Bds$', 'Barbadian Dollar'),
  CurrencyInfo('BIF', 'FBu', 'Burundian Franc'),
  CurrencyInfo('BMD', r'BD$', 'Bermudian Dollar'),
  CurrencyInfo('BND', r'B$', 'Brunei Dollar'),
  CurrencyInfo('BOB', 'Bs', 'Bolivian Boliviano'),
  CurrencyInfo('BSD', r'B$', 'Bahamian Dollar'),
  CurrencyInfo('BTN', 'Nu.', 'Bhutanese Ngultrum'),
  CurrencyInfo('BWP', 'P', 'Botswana Pula'),
  CurrencyInfo('BYN', 'Br', 'Belarusian Ruble'),
  CurrencyInfo('BZD', r'BZ$', 'Belize Dollar'),
  CurrencyInfo('CDF', 'FC', 'Congolese Franc'),
  CurrencyInfo('CRC', '₡', 'Costa Rican Colón'),
  CurrencyInfo('CUP', 'CUP', 'Cuban Peso'),
  CurrencyInfo('CVE', 'Esc', 'Cape Verdean Escudo'),
  CurrencyInfo('DJF', 'Fdj', 'Djiboutian Franc'),
  CurrencyInfo('DOP', r'RD$', 'Dominican Peso'),
  CurrencyInfo('ERN', 'Nfk', 'Eritrean Nakfa'),
  CurrencyInfo('FJD', r'FJ$', 'Fijian Dollar'),
  CurrencyInfo('GIP', '£', 'Gibraltar Pound'),
  CurrencyInfo('GMD', 'D', 'Gambian Dalasi'),
  CurrencyInfo('GNF', 'FG', 'Guinean Franc'),
  CurrencyInfo('GTQ', 'Q', 'Guatemalan Quetzal'),
  CurrencyInfo('GYD', r'G$', 'Guyanese Dollar'),
  CurrencyInfo('HNL', 'L', 'Honduran Lempira'),
  CurrencyInfo('HTG', 'G', 'Haitian Gourde'),
  CurrencyInfo('IQD', 'IQD', 'Iraqi Dinar'),
  CurrencyInfo('IRR', 'IRR', 'Iranian Rial'),
  CurrencyInfo('ISK', 'kr', 'Icelandic Króna'),
  CurrencyInfo('JMD', r'J$', 'Jamaican Dollar'),
  CurrencyInfo('KGS', 'с', 'Kyrgyzstani Som'),
  CurrencyInfo('KHR', '៛', 'Cambodian Riel'),
  CurrencyInfo('KMF', 'CF', 'Comorian Franc'),
  CurrencyInfo('KYD', r'CI$', 'Cayman Islands Dollar'),
  CurrencyInfo('KZT', '₸', 'Kazakhstani Tenge'),
  CurrencyInfo('LAK', '₭', 'Lao Kip'),
  CurrencyInfo('LBP', 'L£', 'Lebanese Pound'),
  CurrencyInfo('LRD', r'L$', 'Liberian Dollar'),
  CurrencyInfo('LSL', 'L', 'Lesotho Loti'),
  CurrencyInfo('MDL', 'L', 'Moldovan Leu'),
  CurrencyInfo('MGA', 'Ar', 'Malagasy Ariary'),
  CurrencyInfo('MKD', 'ден', 'Macedonian Denar'),
  CurrencyInfo('MNT', '₮', 'Mongolian Tögrög'),
  CurrencyInfo('MOP', r'MOP$', 'Macanese Pataca'),
  CurrencyInfo('MRU', 'UM', 'Mauritanian Ouguiya'),
  CurrencyInfo('MUR', '₨', 'Mauritian Rupee'),
  CurrencyInfo('MVR', 'Rf', 'Maldivian Rufiyaa'),
  CurrencyInfo('MWK', 'MK', 'Malawian Kwacha'),
  CurrencyInfo('NAD', r'N$', 'Namibian Dollar'),
  CurrencyInfo('NIO', r'C$', 'Nicaraguan Córdoba'),
  CurrencyInfo('NZD', r'NZ$', 'New Zealand Dollar'),
  CurrencyInfo('PAB', 'B/.', 'Panamanian Balboa'),
  CurrencyInfo('PGK', 'K', 'Papua New Guinean Kina'),
  CurrencyInfo('PYG', '₲', 'Paraguayan Guaraní'),
  CurrencyInfo('RSD', 'din', 'Serbian Dinar'),
  CurrencyInfo('SBD', r'SI$', 'Solomon Islands Dollar'),
  CurrencyInfo('SCR', 'SR', 'Seychellois Rupee'),
  CurrencyInfo('SHP', '£', 'Saint Helena Pound'),
  CurrencyInfo('SLE', 'Le', 'Sierra Leonean Leone'),
  CurrencyInfo('SOS', 'Sh', 'Somali Shilling'),
  CurrencyInfo('SRD', r'SR$', 'Surinamese Dollar'),
  CurrencyInfo('SSP', 'SSP', 'South Sudanese Pound'),
  CurrencyInfo('STN', 'Db', 'São Tomé & Príncipe Dobra'),
  CurrencyInfo('SYP', 'S£', 'Syrian Pound'),
  CurrencyInfo('SZL', 'E', 'Swazi Lilangeni'),
  CurrencyInfo('TJS', 'SM', 'Tajikistani Somoni'),
  CurrencyInfo('TMT', 'm', 'Turkmenistani Manat'),
  CurrencyInfo('TOP', r'T$', 'Tongan Paʻanga'),
  CurrencyInfo('TTD', r'TT$', 'Trinidad & Tobago Dollar'),
  CurrencyInfo('UYU', r'$U', 'Uruguayan Peso'),
  CurrencyInfo('UZS', "so'm", 'Uzbekistani Som'),
  CurrencyInfo('VES', 'Bs.S', 'Venezuelan Bolívar'),
  CurrencyInfo('VUV', 'VT', 'Vanuatu Vatu'),
  CurrencyInfo('WST', r'WS$', 'Samoan Tālā'),
  CurrencyInfo('XCD', r'EC$', 'East Caribbean Dollar'),
  CurrencyInfo('XCG', 'Cg', 'Caribbean Guilder'),
  CurrencyInfo('XPF', 'CFP', 'CFP Franc'),
  CurrencyInfo('YER', 'YER', 'Yemeni Rial'),
  CurrencyInfo('ZWG', 'ZiG', 'Zimbabwe Gold'),
];

final Map<String, CurrencyInfo> _kCurrencyMap = {
  for (final c in kCurrencies) c.code: c,
};

CurrencyInfo currencyInfo(String code) =>
    _kCurrencyMap[code] ?? kCurrencies.first;

final Map<String, NumberFormat> _numberFormatCache = {};
final Map<String, DateFormat> _dateFormatCache = {};
String _activeNumberFormat = 'standard'; // 'standard' | 'whole' | 'compact'
String _activeDateFormat = 'system';     // 'system' | 'dd/MM/yyyy' | 'MM/dd/yyyy' | 'yyyy-MM-dd'

void setNumberFormatConfig(String format) {
  if (_activeNumberFormat == format) return;
  _activeNumberFormat = format;
  _numberFormatCache.clear();
}

void setDateFormatConfig(String format) {
  _activeDateFormat = format;
  _dateFormatCache.clear();
}

/// Formats a [DateTime] according to the user's configured date format preference.
String formatAppDate(DateTime date, {bool includeTime = false}) {
  final String pattern;
  switch (_activeDateFormat) {
    case 'dd/MM/yyyy':
      pattern = includeTime ? 'dd/MM/yyyy · HH:mm' : 'dd/MM/yyyy';
      break;
    case 'MM/dd/yyyy':
      pattern = includeTime ? 'MM/dd/yyyy · HH:mm' : 'MM/dd/yyyy';
      break;
    case 'yyyy-MM-dd':
      pattern = includeTime ? 'yyyy-MM-dd · HH:mm' : 'yyyy-MM-dd';
      break;
    default:
      pattern = includeTime ? 'MMM dd, yyyy · HH:mm' : 'd MMM yyyy';
      break;
  }
  final locale = _activeDateFormat == 'system' ? null : 'en_US';
  final cacheKey = '$pattern|${locale ?? 'sys'}';
  final fmt = _dateFormatCache.putIfAbsent(
    cacheKey,
    () => DateFormat(pattern, locale),
  );
  return fmt.format(date);
}

/// Standard masked balance placeholder string used across privacy-aware UI.
const String kMaskedBalance = '• • • • • •';

/// Formats [amount] in [code], or returns a consistent masked string when
/// [hideBalance] is enabled.
String formatAmountMasked(
  double amount,
  String currency,
  bool hideBalance, {
  bool showSign = false,
  String? overrideMask,
}) {
  if (hideBalance) return overrideMask ?? kMaskedBalance;
  final formatted = formatAmount(amount, currency);
  if (showSign && amount > 0) return '+$formatted';
  return formatted;
}

String formatAmount(double amount, String code) {
  final info = currencyInfo(code);
  final fmt = _numberFormatCache.putIfAbsent(code, () {
    switch (_activeNumberFormat) {
      case 'whole':
        return NumberFormat.currency(
          symbol: '${info.symbol} ',
          decimalDigits: 0,
        );
      case 'compact':
        return NumberFormat.compactCurrency(
          symbol: '${info.symbol} ',
          decimalDigits: 1,
        );
      default:
        return NumberFormat.currency(
          symbol: '${info.symbol} ',
          decimalDigits: 2,
        );
    }
  });
  return fmt.format(amount);
}

// ── Chart Category Color Resolution (#24) ────────────────────────────────────
const List<Color> kChartFallbackPalette = [
  Color(0xFF1565C0), // Cobalt
  Color(0xFFE65100), // Deep Orange
  Color(0xFF2E7D32), // Emerald
  Color(0xFF880E4F), // Magenta
  Color(0xFF00838F), // Cyan
  Color(0xFF6A1B9A), // Purple
  Color(0xFFF9A825), // Gold
  Color(0xFFAD1457), // Pink
  Color(0xFF00695C), // Mint
  Color(0xFFD84315), // Coral
  Color(0xFF283593), // Indigo
  Color(0xFF558B2F), // Lime
];

/// Returns each category's exact configured [colorValue] without hue substitution
/// or lightness clamping. Falls back to [kChartFallbackPalette] only when null.
List<Color> exactCategoryChartColors(List<int?> colorValues) {
  int fallbackIdx = 0;
  return colorValues.map((val) {
    if (val != null) return Color(val);
    return kChartFallbackPalette[fallbackIdx++ % kChartFallbackPalette.length];
  }).toList();
}

/// Resolves visually distinct, surface-contrast-safe colors for category charts,
/// prioritizing each category's configured [colorValue] so chart slices match
/// their category badges and legend dots.
List<Color> resolveCategoryChartColors(
  List<int?> colorValues,
  ColorScheme cs,
) {
  final isDark = cs.brightness == Brightness.dark;
  final resolved = <Color>[];
  final usedHsls = <HSLColor>[];

  Color adaptForSurface(Color base) {
    final hsl = HSLColor.fromColor(base);
    final minL = isDark ? 0.48 : 0.30;
    final maxL = isDark ? 0.72 : 0.54;
    final clampedL = hsl.lightness.clamp(minL, maxL);
    final minSat = hsl.saturation < 0.25 ? 0.35 : hsl.saturation;
    return hsl.withLightness(clampedL).withSaturation(minSat.clamp(0.0, 1.0)).toColor();
  }

  bool isTooClose(HSLColor a, HSLColor b) {
    final hueDiff = (a.hue - b.hue).abs();
    final wrappedHueDiff = hueDiff > 180 ? 360 - hueDiff : hueDiff;
    return wrappedHueDiff < 22 && (a.lightness - b.lightness).abs() < 0.16;
  }

  int fallbackIdx = 0;
  for (final val in colorValues) {
    Color candidate = val != null
        ? adaptForSurface(Color(val))
        : adaptForSurface(kChartFallbackPalette[fallbackIdx++ % kChartFallbackPalette.length]);
    var candHsl = HSLColor.fromColor(candidate);

    if (usedHsls.any((u) => isTooClose(u, candHsl))) {
      for (int attempt = 0; attempt < kChartFallbackPalette.length; attempt++) {
        final alt = adaptForSurface(
          kChartFallbackPalette[(fallbackIdx + attempt) % kChartFallbackPalette.length],
        );
        final altHsl = HSLColor.fromColor(alt);
        if (!usedHsls.any((u) => isTooClose(u, altHsl))) {
          candidate = alt;
          candHsl = altHsl;
          fallbackIdx = (fallbackIdx + attempt + 1) % kChartFallbackPalette.length;
          break;
        }
      }
    }
    usedHsls.add(candHsl);
    resolved.add(candidate);
  }
  return resolved;
}
