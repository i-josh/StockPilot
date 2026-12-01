import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:stockpilot/core/utils/currency_formatter.dart';
import 'package:stockpilot/core/utils/money.dart';

void main() {
  setUpAll(initializeDateFormatting);

  group('Money', () {
    test('parses PostgreSQL numeric values without floating point drift', () {
      expect(Money.parseMinor('1234.50'), 123450);
      expect(Money.parseMinor('0.10'), 10);
      expect(Money.parseMinor('19.999'), 2000);
      expect(Money.parseMinor(350), 35000);
      expect(Money.parseMinor(0.1 + 0.2), 30);
      expect(Money.parseMinor(null), 0);
    });

    test('serialises minor units as exact decimal strings', () {
      expect(Money.toDecimalString(123450), '1234.50');
      expect(Money.toDecimalString(5), '0.05');
      expect(Money.toDecimalString(-250), '-2.50');
    });

    test('parses user input and rejects invalid amounts', () {
      expect(Money.parseInput('1,250.5'), 125050);
      expect(Money.parseInput(' 800 '), 80000);
      expect(Money.parseInput(''), isNull);
      expect(Money.parseInput('12.345'), isNull);
      expect(Money.parseInput('-5'), isNull);
      expect(Money.parseInput('abc'), isNull);
    });

    test('round-trips through the JSON converter', () {
      const converter = MoneyConverter();
      expect(converter.fromJson(converter.toJson(987654)), 987654);
    });
  });

  group('CurrencyFormatter', () {
    test('formats NGN with the naira symbol and grouping', () {
      final formatted = CurrencyFormatter.format(85500000000);
      expect(formatted, contains('₦'));
      expect(formatted, contains('855,000,000'));
      expect(formatted, isNot(contains('.')));
    });

    test('shows kobo only when the amount is fractional', () {
      expect(CurrencyFormatter.format(125050), contains('1,250.50'));
      expect(CurrencyFormatter.format(125000), isNot(contains('.')));
    });

    test('falls back to the default currency for unknown codes', () {
      expect(CurrencyFormatter.configFor('XYZ').code, 'NGN');
    });
  });
}
