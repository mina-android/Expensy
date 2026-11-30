import 'package:expensy/services/exchange_rate_service.dart';
import 'package:expensy/theme/app_theme.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Dominican peso is available and uses the RD dollar symbol', () {
    final currency = currencyInfo('DOP');
    expect(currency.code, 'DOP');
    expect(currency.symbol, r'RD$');
    expect(currency.name, 'Dominican Peso');
    expect(kCurrencies.where((c) => c.code == 'DOP'), hasLength(1));
    expect(formatAmount(125, 'DOP'), contains(r'RD$'));
  });

  test('Dominican peso converts to and from USD using pivot rates', () {
    final service = ExchangeRateService();
    final rates = {'USD': 1.0, 'DOP': 60.0};
    expect(service.convert(2, 'USD', 'DOP', rates), 120.0);
    expect(service.convert(120, 'DOP', 'USD', rates), 2.0);
  });
}
