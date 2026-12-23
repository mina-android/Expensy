import 'package:expensy/models/models.dart';
import 'package:expensy/services/invoice_ocr_parser.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('InvoiceOcrParser & Invoice model', () {
    test('Extracts vendor, total, currency, and ISO date from English receipt', () {
      const sample = '''
TAX INVOICE
TechStore Egypt
Date: 2026-11-15
Item 1  Wireless Mouse    450.00
Item 2  USB-C Hub         300.00
Grand Total: 750.00 EGP
Thank you for shopping!
''';
      final parsed = InvoiceOcrParser.parse(sample);
      expect(parsed.vendor, equals('TechStore Egypt'));
      expect(parsed.amount, equals(750.0));
      expect(parsed.currency, equals('EGP'));
      expect(parsed.purchaseDate, equals(DateTime(2026, 11, 15)));
    });

    test('Extracts total and currency from Arabic receipt text', () {
      const sample = '''
فاتورة ضريبية
هايبر وان
12/08/2026
الإجمالي: 1,250.50 ج.م
''';
      final parsed = InvoiceOcrParser.parse(sample);
      expect(parsed.vendor, equals('هايبر وان'));
      expect(parsed.amount, equals(1250.5));
      expect(parsed.currency, equals('EGP'));
      expect(parsed.purchaseDate, equals(DateTime(2026, 8, 12)));
    });

    test('Invoice toMap / fromMap round-trip preserves filePaths list', () {
      final inv = Invoice(
        id: 'inv_1',
        title: 'LG Washing Machine',
        vendor: 'B.Tech',
        amount: 18500,
        currency: 'EGP',
        purchaseDate: DateTime(2026, 1, 10),
        warrantyMonths: 24,
        warrantyEndDate: DateTime(2028, 1, 10),
        warrantyReminderEnabled: true,
        categoryTag: 'Appliance',
        notes: 'SN: ABC-123',
        filePaths: const ['inv_1/page_0.jpg', 'inv_1/page_1.jpg'],
        mimeType: 'image/jpeg',
        createdAt: DateTime(2026, 1, 10),
      );
      final restored = Invoice.fromMap(inv.toMap());
      expect(restored.id, equals(inv.id));
      expect(restored.title, equals(inv.title));
      expect(restored.filePaths, equals(inv.filePaths));
      expect(restored.warrantyMonths, equals(24));
      expect(restored.warrantyReminderEnabled, isTrue);
    });
  });
}
