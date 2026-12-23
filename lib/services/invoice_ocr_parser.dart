// lib/services/invoice_ocr_parser.dart
// note: Pure Dart heuristic parser extracting vendor, total amount, currency,
// and purchase date from offline ML Kit OCR receipt/invoice text.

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

class InvoiceOcrParser {
  InvoiceOcrParser._();

  static final _totalKeywords = RegExp(
    r'(grand\s*total|amount\s*due|net\s*total|total\s*due|balance\s*due|total|الإجمالي|الاجمالي|المجموع|الصافي)',
    caseSensitive: false,
  );

  static final _boilerplateVendor = RegExp(
    r'^(tax\s*invoice|invoice|receipt|welcome|thank\s*you|فاتورة|إيصال|ايصال|date|tel|phone|vat|tax\s*id|reg)',
    caseSensitive: false,
  );

  static final _amountRegex =
      RegExp(r'(\d{1,3}(?:,\d{3})+|\d+)(?:\.(\d{1,2}))?');

  static final _isoDateRegex =
      RegExp(r'\b(20\d{2})[-/\.](\d{1,2})[-/\.](\d{1,2})\b');
  static final _dmyDateRegex =
      RegExp(r'\b(\d{1,2})[-/\.](\d{1,2})[-/\.](20\d{2})\b');

  static const _currencyPatterns = <String, String>{
    'EGP': r'\bEGP\b|\bLE\b|\bL\.E\.?\b|ج\.م|جنيه',
    'PEN': r'\bPEN\b|\bS/\s*(?=\d)|\bS/\.(?=\s*\d|\s|$)|\bS/(?!\$)',
    'USD': r'\bUSD\b|\$',
    'EUR': r'\bEUR\b|€',
    'GBP': r'\bGBP\b|£',
    'SAR': r'\bSAR\b|ر\.س|ريال',
    'AED': r'\bAED\b|د\.إ|درهم',
  };

  static ParsedInvoiceOcr parse(String rawText) {
    if (rawText.trim().isEmpty) return const ParsedInvoiceOcr();

    final lines = rawText
        .split(RegExp(r'\r?\n'))
        .map((l) => l.trim())
        .where((l) => l.isNotEmpty)
        .toList();

    return ParsedInvoiceOcr(
      vendor: _extractVendor(lines),
      amount: _extractTotal(lines),
      currency: _extractCurrency(rawText),
      purchaseDate: _extractDate(rawText),
    );
  }

  static String? _extractVendor(List<String> lines) {
    for (final line in lines.take(6)) {
      if (line.length < 2 || line.length > 60) continue;
      if (_boilerplateVendor.hasMatch(line)) continue;
      // Skip lines that are mostly digits / punctuation (phone numbers, dates, invoice #)
      final letters = RegExp(r'[A-Za-z\u0600-\u06FF]').allMatches(line).length;
      if (letters < 2) continue;
      return line;
    }
    return null;
  }

  static double? _extractTotal(List<String> lines) {
    double? keywordBest;
    for (int i = 0; i < lines.length; i++) {
      final line = lines[i];
      if (_totalKeywords.hasMatch(line)) {
        final nums = _parseAmountsInLine(line);
        if (nums.isNotEmpty) {
          final v = nums.last;
          if (keywordBest == null || v >= keywordBest) keywordBest = v;
        } else if (i + 1 < lines.length) {
          final nextNums = _parseAmountsInLine(lines[i + 1]);
          if (nextNums.isNotEmpty) {
            final v = nextNums.last;
            if (keywordBest == null || v >= keywordBest) keywordBest = v;
          }
        }
      }
    }
    if (keywordBest != null && keywordBest > 0) return keywordBest;

    // Fallback: largest decimal amount in document (excluding years/long IDs)
    double? maxVal;
    for (final line in lines) {
      for (final m in _amountRegex.allMatches(line)) {
        if (m.group(2) == null) continue; // prefer decimal amounts for fallback
        final cleaned = m.group(0)!.replaceAll(',', '');
        final val = double.tryParse(cleaned);
        if (val != null && val > 0 && val < 10000000) {
          if (maxVal == null || val > maxVal) maxVal = val;
        }
      }
    }
    return maxVal;
  }

  static List<double> _parseAmountsInLine(String line) {
    final result = <double>[];
    for (final m in _amountRegex.allMatches(line)) {
      final cleaned = m.group(0)!.replaceAll(',', '');
      final val = double.tryParse(cleaned);
      if (val != null && val > 0 && val < 10000000) {
        result.add(val);
      }
    }
    return result;
  }

  static String? _extractCurrency(String text) {
    for (final entry in _currencyPatterns.entries) {
      if (RegExp(entry.value, caseSensitive: false).hasMatch(text)) {
        return entry.key;
      }
    }
    return null;
  }

  static DateTime? _extractDate(String text) {
    final iso = _isoDateRegex.firstMatch(text);
    if (iso != null) {
      final y = int.tryParse(iso.group(1)!);
      final mo = int.tryParse(iso.group(2)!);
      final d = int.tryParse(iso.group(3)!);
      if (y != null && mo != null && d != null && mo >= 1 && mo <= 12 && d >= 1 && d <= 31) {
        return DateTime(y, mo, d);
      }
    }
    final dmy = _dmyDateRegex.firstMatch(text);
    if (dmy != null) {
      final d = int.tryParse(dmy.group(1)!);
      final mo = int.tryParse(dmy.group(2)!);
      final y = int.tryParse(dmy.group(3)!);
      if (y != null && mo != null && d != null) {
        if (mo >= 1 && mo <= 12 && d >= 1 && d <= 31) {
          return DateTime(y, mo, d);
        } else if (d >= 1 && d <= 12 && mo >= 1 && mo <= 31) {
          return DateTime(y, d, mo);
        }
      }
    }
    return null;
  }
}
