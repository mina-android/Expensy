// test/latam_currencies_test.dart
import 'dart:ui';
import 'package:flutter_test/flutter_test.dart';
import 'package:expensy/l10n/app_localizations.dart';
import 'package:expensy/services/exchange_rate_service.dart';
import 'package:expensy/services/invoice_ocr_parser.dart';
import 'package:expensy/theme/app_theme.dart';

void main() {
  group('Latin American currencies (Issue #39)', () {
    test('kCurrencies contains PEN, MXN, COP, CLP, and ARS with expected symbols', () {
      const expected = {
        'PEN': ('S/', 'Peruvian Sol'),
        'MXN': (r'MX$', 'Mexican Peso'),
        'COP': (r'COL$', 'Colombian Peso'),
        'CLP': (r'CLP$', 'Chilean Peso'),
        'ARS': (r'AR$', 'Argentine Peso'),
      };

      for (final entry in expected.entries) {
        final info = currencyInfo(entry.key);
        expect(info.code, entry.key);
        expect(info.symbol, entry.value.$1);
        expect(info.name, entry.value.$2);
      }
    });

    test('formatAmount formats PEN with S/ symbol and 2 decimal places', () {
      setNumberFormatConfig('standard');
      expect(formatAmount(123.45, 'PEN'), 'S/ 123.45');
    });

    test('ExchangeRateService converts between EUR, USD, and PEN via USD pivot', () {
      final service = ExchangeRateService();
      const rates = {
        'USD': 1.0,
        'EUR': 0.90,
        'PEN': 3.75,
      };

      expect(service.convert(100, 'USD', 'PEN', rates), closeTo(375.0, 0.001));
      expect(service.convert(90, 'EUR', 'PEN', rates), closeTo(375.0, 0.001));
      expect(service.convert(375, 'PEN', 'EUR', rates), closeTo(90.0, 0.001));
    });

    test('InvoiceOcrParser detects PEN and S/ formats without matching S\$', () {
      expect(InvoiceOcrParser.parse('Bodega Lima\nTotal S/ 45.90').currency, 'PEN');
      expect(InvoiceOcrParser.parse('Tienda Peru\nTotal S/. 100.00').currency, 'PEN');
      expect(InvoiceOcrParser.parse('Receipt\nAmount: PEN 250.00').currency, 'PEN');
      expect(InvoiceOcrParser.parse('Singapore Shop\nTotal S\$ 50.00').currency, isNot('PEN'));
    });

    test('Spanish (es) locale is supported', () {
      expect(AppLocalizations.supportedLocales, contains(const Locale('es')));
    });
  });
}
