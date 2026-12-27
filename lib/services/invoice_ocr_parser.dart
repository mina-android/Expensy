// lib/services/invoice_ocr_parser.dart
// note: Pure Dart heuristic parser extracting vendor, total amount, currency,
// and purchase date from offline ML Kit / Tesseract OCR receipt & invoice text.
import '../theme/app_theme.dart';

class ParsedInvoiceOcr {
  final String? vendor;
  final double? amount;
  final String? currency;
  final DateTime? purchaseDate;

  const ParsedInvoiceOcr({
    this.vendor,
    this.amount,
    this.currency,
    this.purchaseDate,
  });

  bool get hasAnyField =>
      (vendor != null && vendor!.isNotEmpty) ||
      amount != null ||
      currency != null ||
      purchaseDate != null;
}

class _TotalCandidate {
  final double amount;
  final int lineIndex;
  final int tier; // 1 = strongest, 2 = standard, 3 = fallback
  final int subScore; // priority tie-breaker within a tier
  final bool hasDecimal;

  const _TotalCandidate({
    required this.amount,
    required this.lineIndex,
    required this.tier,
    required this.subScore,
    required this.hasDecimal,
  });
}

class _CurrencyMatch {
  final String code;
  final int lineIndex;
  final int start;
  final int end;
  final int specificity;

  const _CurrencyMatch({
    required this.code,
    required this.lineIndex,
    required this.start,
    required this.end,
    required this.specificity,
  });
}

class _SymbolRule {
  final String code;
  final RegExp pattern;
  final int specificity;

  const _SymbolRule(this.code, this.pattern, this.specificity);
}

class _DateCandidate {
  final DateTime date;
  final int lineIndex;
  final int score;

  const _DateCandidate({
    required this.date,
    required this.lineIndex,
    required this.score,
  });
}

class InvoiceOcrParser {
  InvoiceOcrParser._();

  // ── Digit / separator normalization ──────────────────────────────────────
  static String _normalizeDigitsAndSeparators(String input) {
    final buf = StringBuffer();
    for (int i = 0; i < input.length; i++) {
      final cu = input.codeUnitAt(i);
      if (cu >= 0x0660 && cu <= 0x0669) {
        // Arabic-Indic digits ٠-٩
        buf.writeCharCode(0x30 + (cu - 0x0660));
      } else if (cu >= 0x06F0 && cu <= 0x06F9) {
        // Extended Arabic-Indic / Persian digits ۰-۹
        buf.writeCharCode(0x30 + (cu - 0x06F0));
      } else if (cu == 0x066B) {
        // Arabic decimal separator ٫
        buf.write('.');
      } else if (cu == 0x066C) {
        // Arabic thousands separator ٬
        buf.write(',');
      } else {
        buf.writeCharCode(cu);
      }
    }
    return buf.toString();
  }

  // ── Total keywords & exclusions ──────────────────────────────────────────
  static final _tier1HighKeywords = RegExp(
    r'(?<![a-zA-Z\u0400-\u04FF])('
    r'grand\s*total|net\s*payable|total\s*payable|order\s*total|invoice\s*total|'
    r'total\s*ttc|net\s*[àa]\s*payer|gesamtbetrag|endbetrag|'
    r'importe\s*total|total\s*a\s*pagar|totale\s*complessivo|'
    r'итого\s*к\s*оплате|toplam\s*tutar|genel\s*toplam|net\s*total'
    r')(?![a-zA-Z\u0400-\u04FF])'
    r'|('
    r'الإجمالي\s*النهائي|الاجمالي\s*النهائي|المبلغ\s*المطلوب|'
    r'المجموع\s*الكلي|الصافي\s*للدفع|الإجمالي\s*المستحق|الاجمالي\s*المستحق'
    r')',
    caseSensitive: false,
  );

  static final _tier1DueKeywords = RegExp(
    r'(?<![a-zA-Z\u0400-\u04FF])('
    r'amount\s*due|total\s*due|balance\s*due|to\s*pay'
    r')(?![a-zA-Z\u0400-\u04FF])',
    caseSensitive: false,
  );

  static final _tier2TotalKeywords = RegExp(
    r'(?<![a-zA-Z\u0400-\u04FF])('
    r'total|summe|totale|итого|toplam'
    r')(?![a-zA-Z\u0400-\u04FF])'
    r'|(कुल|মোট|合计|总计|合計|الإجمالي|الاجمالي|المجموع|الصافي)',
    caseSensitive: false,
  );

  static final _tier2AmountKeywords = RegExp(
    r'(?<![a-zA-Z\u0400-\u04FF])amount(?![a-zA-Z\u0400-\u04FF])|(المبلغ)',
    caseSensitive: false,
  );

  // Neutral qualifiers stripped before exclusion check so "Total incl. VAT" isn't skipped.
  static final _inclTaxQualifier = RegExp(
    r'\(?\s*(?:incl\.?|including|inc\.?|with|w\/|ttc)\s*(?:of\s*)?(?:vat|tax|gst|mwst|tva)\s*\)?',
    caseSensitive: false,
  );

  static final _excludedTotalLine = RegExp(
    r'(?<![a-zA-Z])('
    r'sub[\s\-_]*total|subtotal|tax|vat|gst|discount|saving|saved|'
    r'qty|quantity|items?|pieces|pcs|cash|tendered|change|paid|'
    r'balance|points|card'
    r')(?![a-zA-Z])'
    r'|(المجموع\s*الفرعي|الضريبة|ضريبة|الخصم|خصم|المدفوع|الباقي|نقداً|نقدا|عدد\s*الأصناف|عدد\s*الاصناف|الكمية)',
    caseSensitive: false,
  );

  // Strips dates & times before scanning lines for monetary amounts.
  static final _dateTimeStripRegex = RegExp(
    r'\b(?:20\d{2}|19\d{2})[-/\.]\d{1,2}[-/\.]\d{1,2}\b'
    r'|\b\d{1,2}[-/\.]\d{1,2}[-/\.](?:20\d{2}|19\d{2}|\d{2})\b'
    r'|\b\d{1,2}:\d{2}(?::\d{2})?\b'
    r'|\b(?:20\d{2}|19\d{2})年\d{1,2}月\d{1,2}日',
  );

  // Matches phone-like or international numbers prefixed with '+' or containing 2+ hyphens.
  static final _phoneTokenRegex = RegExp(
    r'(?<!\w)(?:\+\d[\d\s\-().]{5,}\d|\(\d{2,4}\)\s*\d[\d\s\-]{4,}\d|\d{2,4}-\d{2,4}-\d{2,4}(?:-\d{1,4})?)(?!\w)',
  );

  // Matches currency/numeric amount tokens supporting US, EU, space-grouped, and 3-decimal formats.
  static final _amountTokenRegex = RegExp(
    r'(?<![\d.,])\d{1,3}(?:[.,]\d{3})+[.,]\d{1,3}(?![\d.,])' // 1,234.56 / 1.234,56 / 1,234.567
    r'|(?<![\d.,])\d{1,3}(?:[ \u00A0\u202F]\d{3})+[.,]\d{1,3}(?![\d.,])' // 1 250.50 / 1 250,50
    r'|(?<![\d.,])\d{1,3}(?:[.,]\d{3})+(?![\d.,])' // 1,250 / 1.250 / 12.345 / 12,345
    r'|(?<![\d.,])\d{1,3}(?:[ \u00A0\u202F]\d{3})+(?![\d.,\w])' // 1 250
    r'|(?<![\d.,])\d+[.,]\d{1,3}(?![\d.,])' // 450.00 / 12,50 / 12.345
    r'|(?<![\d.,])\d+(?![\d.,])', // 750
  );

  static final _threeDecimalCurrencyHint = RegExp(
    r'(?<![A-Za-z])(?:KWD|BHD|OMR|JOD|TND|LYD|IQD)(?![A-Za-z])|د\.ك|د\.ب|ر\.ع|د\.أ|د\.ت|د\.ل|د\.ع',
  );

  static final _dotThousandsCurrencyHint = RegExp(
    r'COL\$|CLP\$|(?<![A-Za-z])(?:COP|CLP|IDR|VND|PYG)(?![A-Za-z])|(?<![A-Za-z])Rp\.?(?=\s*\d)|₫|₲',
  );

  // ── Currency detection (all 152 kCurrencies + unambiguous symbols) ──────
  // ISO3 codes that collide with common English words require digit adjacency on the same line.
  static const _ambiguousIsoCodes = <String>{
    'ALL', 'AWG', 'BAM', 'BOB', 'BTN', 'CUP', 'ERN', 'GEL', 'GMD',
    'MAD', 'MOP', 'MRU', 'PEN', 'RON', 'SLE', 'SOS', 'STN', 'TMT',
    'TOP', 'TRY', 'VES', 'WST',
  };

  static final RegExp _iso3Regex = RegExp(
    '(?<![A-Za-z])(${kCurrencies.map((c) => RegExp.escape(c.code)).join('|')})(?![A-Za-z])',
  );

  // Ordered strictly from most specific (multi-char / prefixed) to least specific (bare $, £).
  static final List<_SymbolRule> _symbolRules = <_SymbolRule>[
    // Specific $-prefixed symbols BEFORE bare $
    _SymbolRule('COP', RegExp(r'(?<![A-Za-z])COL\$'), 62),
    _SymbolRule('CLP', RegExp(r'(?<![A-Za-z])CLP\$'), 62),
    _SymbolRule('MOP', RegExp(r'(?<![A-Za-z])MOP\$'), 62),
    _SymbolRule('BBD', RegExp(r'(?<![A-Za-z])Bds\$'), 62),
    _SymbolRule('MXN', RegExp(r'(?<![A-Za-z])MX\$'), 60),
    _SymbolRule('ARS', RegExp(r'(?<![A-Za-z])AR\$'), 60),
    _SymbolRule('NZD', RegExp(r'(?<![A-Za-z])NZ\$'), 60),
    _SymbolRule('HKD', RegExp(r'(?<![A-Za-z])HK\$'), 60),
    _SymbolRule('TWD', RegExp(r'(?<![A-Za-z])NT\$'), 60),
    _SymbolRule('BMD', RegExp(r'(?<![A-Za-z])BD\$'), 60),
    _SymbolRule('BZD', RegExp(r'(?<![A-Za-z])BZ\$'), 60),
    _SymbolRule('DOP', RegExp(r'(?<![A-Za-z])RD\$'), 60),
    _SymbolRule('FJD', RegExp(r'(?<![A-Za-z])FJ\$'), 60),
    _SymbolRule('KYD', RegExp(r'(?<![A-Za-z])CI\$'), 60),
    _SymbolRule('SBD', RegExp(r'(?<![A-Za-z])SI\$'), 60),
    _SymbolRule('SRD', RegExp(r'(?<![A-Za-z])SR\$'), 60),
    _SymbolRule('TTD', RegExp(r'(?<![A-Za-z])TT\$'), 60),
    _SymbolRule('WST', RegExp(r'(?<![A-Za-z])WS\$'), 60),
    _SymbolRule('XCD', RegExp(r'(?<![A-Za-z])EC\$'), 60),
    _SymbolRule('USD', RegExp(r'(?<![A-Za-z])US\$'), 60),
    _SymbolRule('BRL', RegExp(r'(?<![A-Za-z])R\$'), 58),
    _SymbolRule('CAD', RegExp(r'(?<![A-Za-z])C\$'), 58),
    _SymbolRule('AUD', RegExp(r'(?<![A-Za-z])A\$'), 58),
    _SymbolRule('SGD', RegExp(r'(?<![A-Za-z])S\$'), 58),
    _SymbolRule('GYD', RegExp(r'(?<![A-Za-z])G\$'), 58),
    _SymbolRule('JMD', RegExp(r'(?<![A-Za-z])J\$'), 58),
    _SymbolRule('LRD', RegExp(r'(?<![A-Za-z])L\$'), 58),
    _SymbolRule('NAD', RegExp(r'(?<![A-Za-z])N\$'), 58),
    _SymbolRule('TOP', RegExp(r'(?<![A-Za-z])T\$'), 58),
    _SymbolRule('BSD', RegExp(r'(?<![A-Za-z])B\$'), 58),
    _SymbolRule('UYU', RegExp(r'\$U(?![A-Za-z])'), 58),

    // £-prefixed & EGP symbols BEFORE bare £
    _SymbolRule(
      'EGP',
      RegExp(
        r'(?<![A-Za-z])E£|£E(?![A-Za-z])|(?<![A-Za-z])L\.E\.?(?=\s|$|\d)|ج\.م|جنيه|(?<=\d)\s*LE(?![A-Za-z])|(?<![A-Za-z])LE\s*(?=\d)',
        caseSensitive: false,
      ),
      60,
    ),
    _SymbolRule('LBP', RegExp(r'(?<![A-Za-z])L£|ل\.ل'), 60),
    _SymbolRule('SYP', RegExp(r'(?<![A-Za-z])S£|ل\.س'), 60),

    // Peruvian Sol: strict fix — NEVER match bare S/ ("S/N:", "S/A", "S/O")!
    _SymbolRule('PEN', RegExp(r'(?<![A-Za-z])S/\.\s*\d|(?<![A-Za-z])S/\s+\d'), 58),

    // Arabic / regional multi-char symbols & specific country words before generic words
    _SymbolRule('QAR', RegExp(r'ر\.ق|ريال\s*قطري'), 58),
    _SymbolRule('OMR', RegExp(r'ر\.ع|ريال\s*عماني'), 58),
    _SymbolRule('YER', RegExp(r'ر\.ي|ريال\s*يمني'), 58),
    _SymbolRule('SAR', RegExp(r'ر\.س|ريال\s*سعودي'), 58),
    _SymbolRule('SAR', RegExp(r'ريال'), 52),
    _SymbolRule('MAD', RegExp(r'د\.م|درهم\s*مغربي'), 58),
    _SymbolRule('AED', RegExp(r'د\.إ|درهم\s*[إا]ماراتي'), 58),
    _SymbolRule('AED', RegExp(r'درهم'), 52),
    _SymbolRule('KWD', RegExp(r'د\.ك|دينار\s*كويتي'), 58),
    _SymbolRule('BHD', RegExp(r'د\.ب|دينار\s*بحريني'), 58),
    _SymbolRule('JOD', RegExp(r'د\.أ|دينار\s*[أا]ردني'), 58),
    _SymbolRule('TND', RegExp(r'د\.ت|دينار\s*تونسي'), 58),
    _SymbolRule('LYD', RegExp(r'د\.ل|دينار\s*ليبي'), 58),
    _SymbolRule('DZD', RegExp(r'د\.ج|دينار\s*جزائري'), 58),
    _SymbolRule('IQD', RegExp(r'د\.ع|دينار\s*عراقي'), 58),

    // Unambiguous multi-char Latin symbols
    _SymbolRule('GHS', RegExp(r'GH₵'), 58),
    _SymbolRule('PLN', RegExp(r'(?<![A-Za-z])zł(?![A-Za-z])', caseSensitive: false), 54),
    _SymbolRule('CZK', RegExp(r'(?<![A-Za-z])Kč(?![A-Za-z])', caseSensitive: false), 54),
    _SymbolRule('MYR', RegExp(r'(?<![A-Za-z])RM(?=\s*\d)|(?<=\d)\s*RM(?![A-Za-z])'), 54),
    _SymbolRule('IDR', RegExp(r'(?<![A-Za-z])Rp\.?(?=\s*\d)|(?<=\d)\s*Rp\.?(?![A-Za-z])'), 54),
    _SymbolRule('CHF', RegExp(r'(?<![A-Za-z])CHF(?![A-Za-z])'), 56),

    // Unambiguous Unicode currency symbols
    _SymbolRule('TRY', RegExp(r'₺'), 54),
    _SymbolRule('ILS', RegExp(r'₪'), 54),
    _SymbolRule('KRW', RegExp(r'₩'), 54),
    _SymbolRule('RUB', RegExp(r'₽'), 54),
    _SymbolRule('UAH', RegExp(r'₴'), 54),
    _SymbolRule('NGN', RegExp(r'₦'), 54),
    _SymbolRule('PHP', RegExp(r'₱'), 54),
    _SymbolRule('THB', RegExp(r'฿'), 54),
    _SymbolRule('VND', RegExp(r'₫'), 54),
    _SymbolRule('BDT', RegExp(r'৳'), 54),
    _SymbolRule('INR', RegExp(r'₹'), 54),
    _SymbolRule('EUR', RegExp(r'€'), 54),
    _SymbolRule('GEL', RegExp(r'₾'), 54),
    _SymbolRule('KZT', RegExp(r'₸'), 54),
    _SymbolRule('AZN', RegExp(r'₼'), 54),
    _SymbolRule('AMD', RegExp(r'֏'), 54),
    _SymbolRule('KHR', RegExp(r'៛'), 54),
    _SymbolRule('LAK', RegExp(r'₭'), 54),
    _SymbolRule('MNT', RegExp(r'₮'), 54),
    _SymbolRule('CRC', RegExp(r'₡'), 54),
    _SymbolRule('PYG', RegExp(r'₲'), 54),
    _SymbolRule('AFN', RegExp(r'؋'), 54),
    _SymbolRule('CNY', RegExp(r'人民币'), 54),
    _SymbolRule('JPY', RegExp(r'¥'), 48),
    _SymbolRule('GBP', RegExp(r'£'), 48),

    // Bare $ LAST (lowest specificity; spans already claimed by R$, C$, etc. are ignored)
    _SymbolRule('USD', RegExp(r'\$'), 35),
  ];

  // ── Vendor extraction regexes ────────────────────────────────────────────
  static final _unicodeLetterRegex = RegExp(r'\p{L}', unicode: true);
  static final _asciiDigitRegex = RegExp(r'\d');

  static final _vendorUrlOrEmail = RegExp(
    r'https?://|www\.|\S+@\S+\.\S+|\b[a-z0-9\-]+\.(?:com|net|org|co|io|eg|sa|ae|uk|de|fr|es|it|br|mx|jp|cn|in|ru)\b',
    caseSensitive: false,
  );

  static final _vendorTaxId = RegExp(
    r'(?<![a-zA-Z])(?:trn|gstin|nif|cnpj|cpf|ein|tin|cr|siret|siren|rfc|iva|vat\s*no|vat\s*id|tax\s*id|tax\s*no)(?![a-zA-Z])'
    r'|الرقم\s*الضريبي|رقم\s*التسجيل|السجل\s*التجاري',
    caseSensitive: false,
  );

  static final _vendorBoilerplateStart = RegExp(
    r'^(?:'
    r'simplified\s*tax\s*invoice|tax\s*invoice|sales\s*invoice|invoice|receipt|'
    r'customer\s*copy|merchant\s*copy|duplicate|reprint|official\s*receipt|'
    r'welcome|thank\s*you|thanks|cashier|terminal|operator|server|pos|'
    r'order\s*(?:#|no|num)|check\s*(?:#|no)|ticket|'
    r'فاتورة\s*ضريبية|فاتورة\s*مبسطة|فاتورة|إيصال|ايصال|نسخة\s*العميل|'
    r'أهلا|اهلا|مرحبا|شكرا|الكاشير|نقطة\s*بيع|'
    r'(?:date|time|tel|phone|fax|vat|reg|branch|addr|address|zip|s/n|serial)\b|'
    r'التاريخ|تاريخ|الهاتف|هاتف|تليفون|العنوان|الفرع'
    r')',
    caseSensitive: false,
  );

  static final _vendorBoilerplateExact = RegExp(
    r'(?<![a-zA-Z])(?:'
    r'simplified\s*tax\s*invoice|tax\s*invoice|customer\s*copy|merchant\s*copy|'
    r'duplicate|receipt|cashier|terminal'
    r')(?![a-zA-Z])'
    r'|(?:فاتورة\s*ضريبية|فاتورة\s*مبسطة|نسخة\s*العميل)',
    caseSensitive: false,
  );

  static final _vendorLabelValue = RegExp(r'^[\p{L}\s]{2,20}:\s*\S', unicode: true);

  // ── Date extraction regexes & month maps ─────────────────────────────────
  static const _monthNameMap = <String, int>{
    // English
    'jan': 1, 'january': 1,
    'feb': 2, 'february': 2,
    'mar': 3, 'march': 3,
    'apr': 4, 'april': 4,
    'may': 5,
    'jun': 6, 'june': 6,
    'jul': 7, 'july': 7,
    'aug': 8, 'august': 8,
    'sep': 9, 'sept': 9, 'september': 9,
    'oct': 10, 'october': 10,
    'nov': 11, 'november': 11,
    'dec': 12, 'december': 12,
    // Arabic (Egyptian / Gulf / MSA)
    'يناير': 1,
    'فبراير': 2,
    'مارس': 3,
    'أبريل': 4, 'ابريل': 4,
    'مايو': 5,
    'يونيو': 6, 'يونيه': 6,
    'يوليو': 7, 'يوليه': 7,
    'أغسطس': 8, 'اغسطس': 8,
    'سبتمبر': 9,
    'أكتوبر': 10, 'اكتوبر': 10,
    'نوفمبر': 11,
    'ديسمبر': 12,
    // Arabic (Levantine / Iraqi)
    'كانون الثاني': 1,
    'شباط': 2,
    'آذار': 3, 'اذار': 3,
    'نيسان': 4,
    'أيار': 5, 'ايار': 5,
    'حزيران': 6,
    'تموز': 7,
    'آب': 8, 'اب': 8,
    'أيلول': 9, 'ايلول': 9,
    'تشرين الأول': 10, 'تشرين الاول': 10,
    'تشرين الثاني': 11,
    'كانون الأول': 12, 'كانون الاول': 12,
  };

  // Longer month names first so multi-word Arabic names match before single words.
  static final String _monthAlternation = (List<String>.from(_monthNameMap.keys)
        ..sort((a, b) => b.length.compareTo(a.length)))
      .map(RegExp.escape)
      .join('|');

  static final _isoDateRegex =
      RegExp(r'\b(20\d{2}|19\d{2})[-/\.](\d{1,2})[-/\.](\d{1,2})\b');
  static final _cjkDateRegex =
      RegExp(r'(20\d{2}|19\d{2})年(\d{1,2})月(\d{1,2})日');
  static final _dayMonthYearRegex = RegExp(
    r'(?<![\dA-Za-z])(\d{1,2})[\s\-/\.]+(' + _monthAlternation + r')[\s\-/\.,]+(20\d{2}|19\d{2}|\d{2})(?![\dA-Za-z])',
    caseSensitive: false,
  );
  static final _monthDayYearRegex = RegExp(
    r'(?<![\dA-Za-z])(' + _monthAlternation + r')[\s\-/\.]+(\d{1,2})(?:st|nd|rd|th)?[,\s\-/\.]+(20\d{2}|19\d{2}|\d{2})(?![\dA-Za-z])',
    caseSensitive: false,
  );
  static final _numDate4Regex =
      RegExp(r'(?<![\d/\-\.])(\d{1,2})[-/\.](\d{1,2})[-/\.](20\d{2}|19\d{2})(?![\d/\-\.])');
  static final _numDate2Regex =
      RegExp(r'(?<![\d/\-\.])(\d{1,2})[-/\.](\d{1,2})[-/\.](\d{2})(?![\d/\-\.])');

  static final _dateStrongLabel = RegExp(
    r'(?<![a-zA-Z])(?:invoice\s*date|issue\s*date|purchase\s*date|order\s*date|bill\s*date|trans(?:action)?\s*date)(?![a-zA-Z])'
    r'|تاريخ\s*الفاتورة|تاريخ\s*الإصدار|تاريخ\s*الاصدار',
    caseSensitive: false,
  );
  static final _dateWeakLabel = RegExp(
    r'(?<![a-zA-Z])(?:date|issued|dated)(?![a-zA-Z])|التاريخ|بتاريخ|تاريخ',
    caseSensitive: false,
  );
  static final _dateExcludedLabel = RegExp(
    r'(?<![a-zA-Z])(?:due|exp|expiry|expires|expiration|valid\s*until|valid\s*thru|best\s*before|use\s*by|warranty|dob|birth)(?![a-zA-Z])'
    r'|تاريخ\s*الانتهاء|انتهاء|صالح\s*حتى|تاريخ\s*الاستحقاق|الاستحقاق|الضمان',
    caseSensitive: false,
  );

  // ── Public API ───────────────────────────────────────────────────────────
  static ParsedInvoiceOcr parse(
    String rawText, {
    bool preferMonthFirst = false,
    DateTime? now,
  }) {
    if (rawText.trim().isEmpty) return const ParsedInvoiceOcr();

    final rawLines = rawText
        .split(RegExp(r'\r?\n'))
        .map((l) => l.trim())
        .where((l) => l.isNotEmpty)
        .toList();

    final normalizedLines = rawLines
        .map(_normalizeDigitsAndSeparators)
        .toList();

    final totalResult = _extractTotal(normalizedLines);

    return ParsedInvoiceOcr(
      vendor: _extractVendor(rawLines),
      amount: totalResult?.amount,
      currency: _extractCurrency(normalizedLines, totalResult?.lineIndex),
      purchaseDate: _extractDate(
        normalizedLines,
        preferMonthFirst: preferMonthFirst,
        now: now ?? DateTime.now(),
      ),
    );
  }

  // ── Vendor extraction ────────────────────────────────────────────────────
  static String? _extractVendor(List<String> lines) {
    String? bestVendor;
    double bestScore = -1e9;

    final limit = lines.length < 12 ? lines.length : 12;
    for (int i = 0; i < limit; i++) {
      final line = lines[i];
      if (line.length < 2 || line.length > 60) continue;
      if (_vendorUrlOrEmail.hasMatch(line)) continue;
      if (_vendorTaxId.hasMatch(line)) continue;
      if (_vendorBoilerplateStart.hasMatch(line)) continue;
      if (_vendorBoilerplateExact.hasMatch(line)) continue;

      final letters = _unicodeLetterRegex.allMatches(line).length;
      if (letters < 2) continue;
      final digits = _asciiDigitRegex.allMatches(line).length;
      if (digits > letters) continue;

      double score = (12 - i) * 3.0; // prefer top lines
      final ratio = letters / line.length;
      score += ratio * 20.0;
      if (line.length >= 3 && line.length <= 40) score += 8.0;
      if (RegExp(r'^\d').hasMatch(line)) score -= 12.0; // likely street address
      if (_vendorLabelValue.hasMatch(line)) score -= 15.0; // likely "Key: Value"
      if (digits >= 4) score -= 10.0; // likely phone/postal/id

      if (score > bestScore) {
        bestScore = score;
        bestVendor = line;
      }
    }
    return bestVendor;
  }

  // ── Total extraction ─────────────────────────────────────────────────────
  static _TotalCandidate? _extractTotal(List<String> lines) {
    final docHasThreeDec = lines.any(_threeDecimalCurrencyHint.hasMatch);
    final docHasDotThousands = lines.any(_dotThousandsCurrencyHint.hasMatch);

    bool isExcludedLine(String line) {
      final cleaned = line.replaceAll(_inclTaxQualifier, ' ');
      return _excludedTotalLine.hasMatch(cleaned);
    }

    final tier1 = <_TotalCandidate>[];
    final tier2 = <_TotalCandidate>[];

    for (int i = 0; i < lines.length; i++) {
      final line = lines[i];
      final lineThreeDec = _threeDecimalCurrencyHint.hasMatch(line);
      final lineDotThousands = _dotThousandsCurrencyHint.hasMatch(line);
      final useThreeDec = lineThreeDec || (!lineDotThousands && docHasThreeDec);
      final useDotThousands =
          lineDotThousands || (!lineThreeDec && !docHasThreeDec && docHasDotThousands);

      final t1High = _tier1HighKeywords.hasMatch(line);
      final t1Due = _tier1DueKeywords.hasMatch(line);
      if (t1High || t1Due) {
        final subScore = t1High ? 2 : 1;
        final nums = _parseAmountsInLine(
          line,
          allowLargeBareInt: true,
          preferThreeDecimal: useThreeDec,
          preferDotThousands: useDotThousands,
        );
        if (nums.isNotEmpty) {
          final pick = nums.last;
          tier1.add(_TotalCandidate(
            amount: pick.$1,
            lineIndex: i,
            tier: 1,
            subScore: subScore,
            hasDecimal: pick.$2,
          ));
        } else if (i + 1 < lines.length && !isExcludedLine(lines[i + 1])) {
          final nextLine = lines[i + 1];
          final nextThreeDec = _threeDecimalCurrencyHint.hasMatch(nextLine) || useThreeDec;
          final nextDotThousands = _dotThousandsCurrencyHint.hasMatch(nextLine) || useDotThousands;
          final nextNums = _parseAmountsInLine(
            nextLine,
            allowLargeBareInt: true,
            preferThreeDecimal: nextThreeDec,
            preferDotThousands: nextDotThousands,
          );
          if (nextNums.isNotEmpty) {
            final pick = nextNums.last;
            tier1.add(_TotalCandidate(
              amount: pick.$1,
              lineIndex: i + 1,
              tier: 1,
              subScore: subScore,
              hasDecimal: pick.$2,
            ));
          }
        }
        continue;
      }

      if (isExcludedLine(line)) continue;

      final t2Total = _tier2TotalKeywords.hasMatch(line);
      final t2Amount = _tier2AmountKeywords.hasMatch(line);
      if (t2Total || t2Amount) {
        final subScore = t2Total ? 2 : 1;
        final nums = _parseAmountsInLine(
          line,
          allowLargeBareInt: false,
          preferThreeDecimal: useThreeDec,
          preferDotThousands: useDotThousands,
        );
        if (nums.isNotEmpty) {
          final pick = nums.last;
          tier2.add(_TotalCandidate(
            amount: pick.$1,
            lineIndex: i,
            tier: 2,
            subScore: subScore,
            hasDecimal: pick.$2,
          ));
        } else if (i + 1 < lines.length && !isExcludedLine(lines[i + 1])) {
          final nextLine = lines[i + 1];
          final nextThreeDec = _threeDecimalCurrencyHint.hasMatch(nextLine) || useThreeDec;
          final nextDotThousands = _dotThousandsCurrencyHint.hasMatch(nextLine) || useDotThousands;
          final nextNums = _parseAmountsInLine(
            nextLine,
            allowLargeBareInt: false,
            preferThreeDecimal: nextThreeDec,
            preferDotThousands: nextDotThousands,
          );
          if (nextNums.isNotEmpty) {
            final pick = nextNums.last;
            tier2.add(_TotalCandidate(
              amount: pick.$1,
              lineIndex: i + 1,
              tier: 2,
              subScore: subScore,
              hasDecimal: pick.$2,
            ));
          }
        }
      }
    }

    _TotalCandidate? pickBest(List<_TotalCandidate> candidates) {
      if (candidates.isEmpty) return null;
      candidates.sort((a, b) {
        // Prefer decimal values over bare integers
        if (a.hasDecimal != b.hasDecimal) return a.hasDecimal ? -1 : 1;
        // Prefer stronger keyword within tier (e.g. Grand Total > Balance Due, Total > Amount)
        if (a.subScore != b.subScore) return b.subScore.compareTo(a.subScore);
        // Prefer bottom-most matching line (summary boxes live at the end)
        if (a.lineIndex != b.lineIndex) return b.lineIndex.compareTo(a.lineIndex);
        return b.amount.compareTo(a.amount);
      });
      return candidates.first;
    }

    final bestT1 = pickBest(tier1);
    if (bestT1 != null) return bestT1;

    final bestT2 = pickBest(tier2);
    if (bestT2 != null) return bestT2;

    // Tier 3 fallback: largest decimal amount on non-excluded lines
    _TotalCandidate? bestFallback;
    for (int i = 0; i < lines.length; i++) {
      final line = lines[i];
      if (isExcludedLine(line)) continue;
      final useThreeDec = _threeDecimalCurrencyHint.hasMatch(line) || docHasThreeDec;
      final useDotThousands = _dotThousandsCurrencyHint.hasMatch(line) ||
          (!useThreeDec && docHasDotThousands);
      final nums = _parseAmountsInLine(
        line,
        allowLargeBareInt: false,
        preferThreeDecimal: useThreeDec,
        preferDotThousands: useDotThousands,
      );
      for (final (val, hasDec) in nums) {
        if (!hasDec) continue;
        if (bestFallback == null || val > bestFallback.amount) {
          bestFallback = _TotalCandidate(
            amount: val,
            lineIndex: i,
            tier: 3,
            subScore: 0,
            hasDecimal: true,
          );
        }
      }
    }
    return bestFallback;
  }

  /// Parses valid `(value, hasDecimal)` pairs from a normalized line.
  static List<(double, bool)> _parseAmountsInLine(
    String line, {
    required bool allowLargeBareInt,
    required bool preferThreeDecimal,
    required bool preferDotThousands,
  }) {
    final sanitized = line
        .replaceAll(_dateTimeStripRegex, ' ')
        .replaceAll(_phoneTokenRegex, ' ');

    final result = <(double, bool)>[];
    for (final m in _amountTokenRegex.allMatches(sanitized)) {
      final raw = m.group(0)!;
      final parsed = _parseAmountToken(
        raw,
        preferThreeDecimal: preferThreeDecimal,
        preferDotThousands: preferDotThousands,
      );
      if (parsed == null) continue;
      final (val, hasDecimal) = parsed;

      if (val <= 0 || val >= 100000000) continue;

      // Reject bare years (2020..2035)
      if (!hasDecimal && val >= 2020 && val <= 2035 && val == val.roundToDouble()) {
        continue;
      }

      // Reject phone/zip-like bare integers (>= 6 digits without decimal) on non-Tier-1 lines
      if (!hasDecimal && !allowLargeBareInt) {
        final digitsOnly = raw.replaceAll(RegExp(r'\D'), '');
        if (digitsOnly.length >= 6) continue;
      }

      result.add((val, hasDecimal));
    }
    return result;
  }

  static (double, bool)? _parseAmountToken(
    String token, {
    required bool preferThreeDecimal,
    required bool preferDotThousands,
  }) {
    // Remove space thousands separators (regular, NBSP, narrow NBSP)
    String s = token.replaceAll(RegExp(r'[ \u00A0\u202F]'), '');
    if (s.isEmpty) return null;

    final hasDot = s.contains('.');
    final hasComma = s.contains(',');

    if (hasDot && hasComma) {
      // Last separator is the decimal separator (handles US 1,250.50 & EU 1.250,50 & 1.234,567)
      final lastDot = s.lastIndexOf('.');
      final lastComma = s.lastIndexOf(',');
      if (lastComma > lastDot) {
        s = s.replaceAll('.', '').replaceAll(',', '.');
      } else {
        s = s.replaceAll(',', '');
      }
      final v = double.tryParse(s);
      return v == null ? null : (v, true);
    }

    if (hasComma) {
      final parts = s.split(',');
      if (parts.length == 2) {
        final fracLen = parts[1].length;
        if (fracLen == 1 || fracLen == 2) {
          // EU decimal: 12,50 or 12,5
          final v = double.tryParse('${parts[0]}.${parts[1]}');
          return v == null ? null : (v, true);
        }
        if (fracLen == 3 && preferThreeDecimal) {
          // 3-decimal dinar/rial using comma decimal: 12,345 KWD
          final v = double.tryParse('${parts[0]}.${parts[1]}');
          return v == null ? null : (v, true);
        }
        // Thousands separator: 1,250
        final v = double.tryParse(s.replaceAll(',', ''));
        return v == null ? null : (v, false);
      }
      // Multiple commas: thousands separators (1,234,567)
      final v = double.tryParse(s.replaceAll(',', ''));
      return v == null ? null : (v, false);
    }

    if (hasDot) {
      final parts = s.split('.');
      if (parts.length == 2) {
        final fracLen = parts[1].length;
        if (fracLen == 3 && preferDotThousands && !preferThreeDecimal) {
          // Dot-thousands currency (e.g. COL$ 45.000, Rp 25.000)
          final v = double.tryParse(s.replaceAll('.', ''));
          return v == null ? null : (v, false);
        }
        // Decimal (including 3-decimal dinar/rial amounts like 12.345)
        final v = double.tryParse(s);
        return v == null ? null : (v, true);
      }
      // Multiple dots: thousands separators (1.234.567)
      final v = double.tryParse(s.replaceAll('.', ''));
      return v == null ? null : (v, false);
    }

    final v = double.tryParse(s);
    return v == null ? null : (v, false);
  }

  // ── Currency extraction (152 ISO3 + symbols, proximity-scored) ───────────
  static String? _extractCurrency(List<String> lines, int? totalLineIndex) {
    final matches = <_CurrencyMatch>[];

    for (int i = 0; i < lines.length; i++) {
      final line = lines[i];
      final claimedSpans = <(int, int)>[];

      bool overlaps(int start, int end) {
        for (final (cs, ce) in claimedSpans) {
          if (start < ce && end > cs) return true;
        }
        return false;
      }

      // 1. Symbol rules (ordered from most specific to bare $)
      for (final rule in _symbolRules) {
        for (final m in rule.pattern.allMatches(line)) {
          if (overlaps(m.start, m.end)) continue;
          claimedSpans.add((m.start, m.end));
          matches.add(_CurrencyMatch(
            code: rule.code,
            lineIndex: i,
            start: m.start,
            end: m.end,
            specificity: rule.specificity,
          ));
        }
      }

      // 2. All 152 ISO3 codes from kCurrencies
      for (final m in _iso3Regex.allMatches(line)) {
        if (overlaps(m.start, m.end)) continue;
        final code = m.group(1)!;
        final isDigitAdjacent = _isDigitAdjacent(line, m.start, m.end);
        // Prevent common English words (ALL, TRY, PEN, TOP, CUP, MAD, ...) from false-matching
        if (_ambiguousIsoCodes.contains(code) && !isDigitAdjacent) {
          continue;
        }
        claimedSpans.add((m.start, m.end));
        matches.add(_CurrencyMatch(
          code: code,
          lineIndex: i,
          start: m.start,
          end: m.end,
          specificity: isDigitAdjacent ? 65 : 50,
        ));
      }
    }

    if (matches.isEmpty) return null;

    _CurrencyMatch? best;
    int bestScore = -1;
    for (final cm in matches) {
      int score = cm.specificity;
      if (totalLineIndex != null) {
        final dist = (cm.lineIndex - totalLineIndex).abs();
        if (dist == 0) {
          score += 100;
        } else if (dist == 1) {
          score += 60;
        } else if (dist == 2) {
          score += 35;
        } else if (dist <= 4) {
          score += 15;
        } else {
          score += (10 - dist).clamp(0, 10);
        }
      }
      if (score > bestScore) {
        bestScore = score;
        best = cm;
      }
    }
    return best?.code;
  }

  static bool _isDigitAdjacent(String line, int start, int end) {
    final beforeStart = (start - 10).clamp(0, start);
    final afterEnd = (end + 10).clamp(end, line.length);
    final before = line.substring(beforeStart, start);
    final after = line.substring(end, afterEnd);
    return RegExp(r'\d\s*$').hasMatch(before) ||
        RegExp(r'^\s*[:\-]?\s*\d').hasMatch(after);
  }

  // ── Date extraction ──────────────────────────────────────────────────────
  static DateTime? _validatedDate(
    int year,
    int month,
    int day, {
    required DateTime minDate,
    required DateTime maxDate,
  }) {
    if (month < 1 || month > 12 || day < 1 || day > 31) return null;
    final dt = DateTime(year, month, day);
    if (dt.year != year || dt.month != month || dt.day != day) return null;
    if (dt.isBefore(minDate) || dt.isAfter(maxDate)) return null;
    return dt;
  }

  static int _expandYear(int rawYear) {
    if (rawYear >= 100) return rawYear;
    return rawYear <= 69 ? 2000 + rawYear : 1900 + rawYear;
  }

  static DateTime? _extractDate(
    List<String> lines, {
    required bool preferMonthFirst,
    required DateTime now,
  }) {
    final minDate = DateTime(2000, 1, 1);
    final maxDate = DateTime(now.year, now.month, now.day).add(const Duration(days: 1));
    final candidates = <_DateCandidate>[];

    bool shouldExclude(String line, int matchStart, int prevEnd) {
      final windowStart = prevEnd > (matchStart - 28) ? prevEnd : (matchStart - 28);
      final prefix = line.substring(windowStart.clamp(0, matchStart), matchStart);
      if (_dateExcludedLabel.hasMatch(prefix)) return true;
      return false;
    }

    int labelBonus(String line, int matchStart, int prevEnd) {
      final windowStart = prevEnd > (matchStart - 28) ? prevEnd : (matchStart - 28);
      final prefix = line.substring(windowStart.clamp(0, matchStart), matchStart);
      if (_dateStrongLabel.hasMatch(prefix)) return 50;
      if (_dateWeakLabel.hasMatch(prefix)) return 30;
      if (_dateStrongLabel.hasMatch(line)) return 25;
      if (_dateWeakLabel.hasMatch(line)) return 15;
      return 0;
    }

    for (int i = 0; i < lines.length; i++) {
      final line = lines[i];
      final linePosBonus = (10 - i).clamp(0, 10);
      final claimed = <(int, int)>[];

      bool overlaps(int s, int e) {
        for (final (cs, ce) in claimed) {
          if (s < ce && e > cs) return true;
        }
        return false;
      }

      int prevEndFor(int start) {
        int pe = 0;
        for (final (_, ce) in claimed) {
          if (ce <= start && ce > pe) pe = ce;
        }
        return pe;
      }

      void addIfValid(
        DateTime? dt,
        int start,
        int end,
        int formatBonus,
        int yearBonus,
      ) {
        if (dt == null || overlaps(start, end)) return;
        final prevEnd = prevEndFor(start);
        if (shouldExclude(line, start, prevEnd)) return;
        claimed.add((start, end));
        candidates.add(_DateCandidate(
          date: dt,
          lineIndex: i,
          score: labelBonus(line, start, prevEnd) +
              formatBonus +
              yearBonus +
              linePosBonus,
        ));
      }

      // 1. ISO: YYYY-MM-DD
      for (final m in _isoDateRegex.allMatches(line)) {
        final y = int.tryParse(m.group(1)!);
        final mo = int.tryParse(m.group(2)!);
        final d = int.tryParse(m.group(3)!);
        if (y != null && mo != null && d != null) {
          addIfValid(
            _validatedDate(y, mo, d, minDate: minDate, maxDate: maxDate),
            m.start,
            m.end,
            15,
            10,
          );
        }
      }

      // 2. CJK: YYYY年MM月DD日
      for (final m in _cjkDateRegex.allMatches(line)) {
        final y = int.tryParse(m.group(1)!);
        final mo = int.tryParse(m.group(2)!);
        final d = int.tryParse(m.group(3)!);
        if (y != null && mo != null && d != null) {
          addIfValid(
            _validatedDate(y, mo, d, minDate: minDate, maxDate: maxDate),
            m.start,
            m.end,
            15,
            10,
          );
        }
      }

      // 3. Named month: 15 Nov 2026 / ١٥ نوفمبر ٢٠٢٦
      for (final m in _dayMonthYearRegex.allMatches(line)) {
        final d = int.tryParse(m.group(1)!);
        final mo = _monthNameMap[m.group(2)!.toLowerCase()];
        final rawY = int.tryParse(m.group(3)!);
        if (d != null && mo != null && rawY != null) {
          final y = _expandYear(rawY);
          addIfValid(
            _validatedDate(y, mo, d, minDate: minDate, maxDate: maxDate),
            m.start,
            m.end,
            15,
            rawY >= 100 ? 10 : 0,
          );
        }
      }

      // 4. Named month: Nov 15, 2026
      for (final m in _monthDayYearRegex.allMatches(line)) {
        final mo = _monthNameMap[m.group(1)!.toLowerCase()];
        final d = int.tryParse(m.group(2)!);
        final rawY = int.tryParse(m.group(3)!);
        if (d != null && mo != null && rawY != null) {
          final y = _expandYear(rawY);
          addIfValid(
            _validatedDate(y, mo, d, minDate: minDate, maxDate: maxDate),
            m.start,
            m.end,
            15,
            rawY >= 100 ? 10 : 0,
          );
        }
      }

      // 5. Numeric 4-digit year: DD/MM/YYYY or MM/DD/YYYY
      for (final m in _numDate4Regex.allMatches(line)) {
        final a = int.tryParse(m.group(1)!);
        final b = int.tryParse(m.group(2)!);
        final y = int.tryParse(m.group(3)!);
        if (a != null && b != null && y != null) {
          final dt = preferMonthFirst
              ? (_validatedDate(y, a, b, minDate: minDate, maxDate: maxDate) ??
                  _validatedDate(y, b, a, minDate: minDate, maxDate: maxDate))
              : (_validatedDate(y, b, a, minDate: minDate, maxDate: maxDate) ??
                  _validatedDate(y, a, b, minDate: minDate, maxDate: maxDate));
          addIfValid(dt, m.start, m.end, 5, 10);
        }
      }

      // 6. Numeric 2-digit year: DD/MM/YY or MM/DD/YY
      for (final m in _numDate2Regex.allMatches(line)) {
        final a = int.tryParse(m.group(1)!);
        final b = int.tryParse(m.group(2)!);
        final rawY = int.tryParse(m.group(3)!);
        if (a != null && b != null && rawY != null) {
          final y = _expandYear(rawY);
          final dt = preferMonthFirst
              ? (_validatedDate(y, a, b, minDate: minDate, maxDate: maxDate) ??
                  _validatedDate(y, b, a, minDate: minDate, maxDate: maxDate))
              : (_validatedDate(y, b, a, minDate: minDate, maxDate: maxDate) ??
                  _validatedDate(y, a, b, minDate: minDate, maxDate: maxDate));
          addIfValid(dt, m.start, m.end, 5, 0);
        }
      }
    }

    if (candidates.isEmpty) return null;
    candidates.sort((a, b) {
      if (a.score != b.score) return b.score.compareTo(a.score);
      if (a.lineIndex != b.lineIndex) return a.lineIndex.compareTo(b.lineIndex);
      return b.date.compareTo(a.date);
    });
    return candidates.first.date;
  }
}
