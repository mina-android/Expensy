// lib/theme/app_theme.dart
import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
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

/// Standard subtle hairline border color across cards and containers.
Color hairlineBorderColor(ColorScheme cs) =>
    cs.outlineVariant.withValues(alpha: 0.4);

/// Whether the given ColorScheme is rendered on a pitch-black AMOLED surface.
bool isAmoledSurface(ColorScheme cs) =>
    cs.brightness == Brightness.dark && cs.surface == Colors.black;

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

TextTheme _applyFont(String font, TextTheme base) {
  switch (font) {
    case 'plus_jakarta_sans':
      return GoogleFonts.plusJakartaSansTextTheme(base);
    case 'dm_sans':
      return GoogleFonts.dmSansTextTheme(base);
    case 'inter':
      return GoogleFonts.interTextTheme(base);
    case 'nunito_sans':
      return GoogleFonts.nunitoSansTextTheme(base);
    case 'space_grotesk':
      return GoogleFonts.spaceGroteskTextTheme(base);
    case 'outfit':
      return GoogleFonts.outfitTextTheme(base);
    case 'sora':
      return GoogleFonts.soraTextTheme(base);
    case 'poppins':
      return GoogleFonts.poppinsTextTheme(base);
    case 'nunito':
      return GoogleFonts.nunitoTextTheme(base);
    default:
      return base; // Flutter/Roboto default
  }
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
  final fontTextTheme = _applyFont(appFont, baseTextTheme);

  return ThemeData(
    colorScheme: cs,
    scaffoldBackgroundColor: cs.surface,
    useMaterial3: true,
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
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      enabledBorder:
          OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: cs.primary, width: 2)),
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
}

const List<CurrencyInfo> kCurrencies = [
  CurrencyInfo('USD', r'$', 'US Dollar'),
  CurrencyInfo('EUR', '€', 'Euro'),
  CurrencyInfo('GBP', '£', 'British Pound'),
  CurrencyInfo('BRL', r'R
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
];

CurrencyInfo currencyInfo(String code) => kCurrencies
    .firstWhere((c) => c.code == code, orElse: () => kCurrencies.first);

final Map<String, NumberFormat> _numberFormatCache = {};

String formatAmount(double amount, String code) {
  final info = currencyInfo(code);
  final fmt = _numberFormatCache.putIfAbsent(
    code,
    () => NumberFormat.currency(
      symbol: '${info.symbol} ',
      decimalDigits: 2,
    ),
  );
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
, 'Brazilian Real'),
  CurrencyInfo('DOP', r'RD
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
];

CurrencyInfo currencyInfo(String code) => kCurrencies
    .firstWhere((c) => c.code == code, orElse: () => kCurrencies.first);

final Map<String, NumberFormat> _numberFormatCache = {};

String formatAmount(double amount, String code) {
  final info = currencyInfo(code);
  final fmt = _numberFormatCache.putIfAbsent(
    code,
    () => NumberFormat.currency(
      symbol: '${info.symbol} ',
      decimalDigits: 2,
    ),
  );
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
, 'Dominican Peso'),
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
];

CurrencyInfo currencyInfo(String code) => kCurrencies
    .firstWhere((c) => c.code == code, orElse: () => kCurrencies.first);

final Map<String, NumberFormat> _numberFormatCache = {};

String formatAmount(double amount, String code) {
  final info = currencyInfo(code);
  final fmt = _numberFormatCache.putIfAbsent(
    code,
    () => NumberFormat.currency(
      symbol: '${info.symbol} ',
      decimalDigits: 2,
    ),
  );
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
