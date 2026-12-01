import 'package:json_annotation/json_annotation.dart';

/// Monetary values are handled as integer minor units (kobo for NGN) to avoid
/// floating point rounding errors. The database stores `numeric(14, 2)`.
abstract final class Money {
  static int parseMinor(Object? value) {
    if (value == null) return 0;
    if (value is int) return value * 100;
    if (value is num) return (value * 100).round();
    if (value is String) return _parseDecimalString(value);
    throw FormatException('Unsupported monetary value: $value');
  }

  static int? tryParseMinor(Object? value) {
    if (value == null) return null;
    try {
      return parseMinor(value);
    } on FormatException {
      return null;
    }
  }

  /// Converts minor units into the decimal string sent to PostgreSQL.
  static String toDecimalString(int minor) {
    final negative = minor < 0;
    final absolute = minor.abs();
    final major = absolute ~/ 100;
    final fraction = (absolute % 100).toString().padLeft(2, '0');
    return '${negative ? '-' : ''}$major.$fraction';
  }

  /// Parses user input such as `1,250.5` into minor units.
  static int? parseInput(String input) {
    final cleaned = input.replaceAll(',', '').trim();
    if (cleaned.isEmpty) return null;
    if (!RegExp(r'^\d+(\.\d{0,2})?$').hasMatch(cleaned)) return null;
    return _parseDecimalString(cleaned);
  }

  static String toInput(int minor) {
    if (minor % 100 == 0) return (minor ~/ 100).toString();
    return toDecimalString(minor);
  }

  static int _parseDecimalString(String raw) {
    final value = raw.trim();
    final match = RegExp(r'^(-)?(\d+)(?:\.(\d+))?$').firstMatch(value);
    if (match == null) throw FormatException('Invalid monetary value: $raw');
    final negative = match.group(1) != null;
    final major = int.parse(match.group(2)!);
    final fractionDigits = (match.group(3) ?? '').padRight(2, '0');
    var minor = major * 100 + int.parse(fractionDigits.substring(0, 2));
    if (fractionDigits.length > 2 && int.parse(fractionDigits[2]) >= 5) {
      minor += 1;
    }
    return negative ? -minor : minor;
  }
}

class MoneyConverter implements JsonConverter<int, Object?> {
  const MoneyConverter();

  @override
  int fromJson(Object? json) => Money.parseMinor(json);

  @override
  Object? toJson(int object) => Money.toDecimalString(object);
}

class NullableMoneyConverter implements JsonConverter<int?, Object?> {
  const NullableMoneyConverter();

  @override
  int? fromJson(Object? json) => json == null ? null : Money.parseMinor(json);

  @override
  Object? toJson(int? object) =>
      object == null ? null : Money.toDecimalString(object);
}
