import 'package:intl/intl.dart';

class CurrencyConfig {
  const CurrencyConfig({
    required this.code,
    required this.name,
    required this.symbol,
    required this.locale,
  });

  final String code;
  final String name;
  final String symbol;
  final String locale;
}

/// Central place for currency formatting. New currencies are added to
/// [supported]; every amount in the UI is rendered through [format].
abstract final class CurrencyFormatter {
  static const defaultCurrencyCode = 'NGN';

  static const supported = <String, CurrencyConfig>{
    'NGN': CurrencyConfig(
      code: 'NGN',
      name: 'Nigerian Naira',
      symbol: '₦',
      locale: 'en_NG',
    ),
  };

  static CurrencyConfig configFor(String? code) =>
      supported[code] ?? supported[defaultCurrencyCode]!;

  /// Formats [minorUnits] (e.g. kobo). Whole amounts are shown without
  /// decimals; fractional amounts always show two decimals.
  static String format(
    int minorUnits, {
    String? currencyCode,
    bool forceDecimals = false,
  }) {
    final config = configFor(currencyCode);
    final hasFraction = minorUnits % 100 != 0;
    final formatter = NumberFormat.currency(
      locale: config.locale,
      symbol: config.symbol,
      decimalDigits: hasFraction || forceDecimals ? 2 : 0,
    );
    return formatter.format(minorUnits / 100);
  }

  /// Compact representation for charts and tight spaces, e.g. `₦1.2M`.
  static String compact(int minorUnits, {String? currencyCode}) {
    final config = configFor(currencyCode);
    final formatter = NumberFormat.compactCurrency(
      locale: config.locale,
      symbol: config.symbol,
      decimalDigits: minorUnits.abs() >= 100000 ? 1 : 0,
    );
    return formatter.format(minorUnits / 100);
  }
}
