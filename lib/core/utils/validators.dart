import 'money.dart';

abstract final class Validators {
  static final _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
  static final _phonePattern = RegExp(r'^\+?[0-9 ()-]{7,20}$');

  static String? required(String? value, {String field = 'This field'}) {
    if (value == null || value.trim().isEmpty) return '$field is required';
    return null;
  }

  static String? email(String? value) {
    final requiredError = required(value, field: 'Email');
    if (requiredError != null) return requiredError;
    if (!_emailPattern.hasMatch(value!.trim())) return 'Enter a valid email';
    return null;
  }

  static String? optionalEmail(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    return email(value);
  }

  static String? optionalPhone(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    if (!_phonePattern.hasMatch(value.trim())) return 'Enter a valid phone';
    return null;
  }

  static String? password(String? value) {
    if (value == null || value.isEmpty) return 'Password is required';
    if (value.length < 8) return 'Use at least 8 characters';
    return null;
  }

  static String? money(String? value, {String field = 'Amount'}) {
    final requiredError = required(value, field: field);
    if (requiredError != null) return requiredError;
    if (Money.parseInput(value!) == null) return 'Enter a valid amount';
    return null;
  }

  static String? wholeNumber(
    String? value, {
    String field = 'Quantity',
    int min = 0,
  }) {
    final requiredError = required(value, field: field);
    if (requiredError != null) return requiredError;
    final parsed = int.tryParse(value!.trim());
    if (parsed == null) return 'Enter a whole number';
    if (parsed < min) return '$field must be at least $min';
    return null;
  }
}
