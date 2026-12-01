import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart';

class AppException implements Exception {
  const AppException(this.message, {this.code});

  final String message;
  final String? code;

  bool get isNetwork => code == AppException.networkCode;

  static const networkCode = 'NETWORK';

  @override
  String toString() => message;
}

/// Converts infrastructure errors into user-presentable [AppException]s.
abstract final class ErrorMapper {
  static final _domainError = RegExp(r'^([A-Z_]+): (.+)$', dotAll: true);

  static const _networkMessage =
      'You appear to be offline. Check your connection and try again.';

  static AppException map(Object error) {
    if (error is AppException) return error;
    if (error is String) return AppException(error);
    if (isNetworkError(error)) {
      return const AppException(
        _networkMessage,
        code: AppException.networkCode,
      );
    }
    if (error is PostgrestException) return _fromPostgrest(error);
    if (error is AuthException) {
      return AppException(error.message, code: error.code);
    }
    if (error is StorageException) {
      return AppException(
        'Image upload failed: ${error.message}',
        code: error.statusCode,
      );
    }
    return const AppException('Something went wrong. Please try again.');
  }

  static bool isNetworkError(Object error) =>
      error is SocketException ||
      error is TimeoutException ||
      error is HandshakeException ||
      error is http.ClientException ||
      error is AuthRetryableFetchException;

  static AppException _fromPostgrest(PostgrestException raw) {
    final error = _normalise(raw);
    final match = _domainError.firstMatch(error.message);
    if (match != null) {
      return AppException(match.group(2)!.trim(), code: match.group(1));
    }
    switch (error.code) {
      case '23505':
        if (error.message.contains('sku')) {
          return const AppException(
            'Another product already uses this SKU.',
            code: 'DUPLICATE_SKU',
          );
        }
        if (error.message.contains('categories_business_id_name_key')) {
          return const AppException(
            'A category with this name already exists.',
            code: 'DUPLICATE_CATEGORY',
          );
        }
        return const AppException('This record already exists.', code: '23505');
      case '23503':
        return const AppException(
          'This record is linked to other data and cannot be changed.',
          code: '23503',
        );
      case '23514':
        return const AppException(
          'Some values are invalid. Check the form and try again.',
          code: '23514',
        );
      case '42501':
        return const AppException(
          'You do not have permission to perform this action.',
          code: '42501',
        );
      case 'PGRST116':
        return const AppException(
          'The record was not found.',
          code: 'NOT_FOUND',
        );
    }
    return AppException(error.message, code: error.code);
  }

  /// Some PostgREST errors arrive with the whole JSON body as the message
  /// and no code. Extract the real code and message from it.
  static PostgrestException _normalise(PostgrestException error) {
    final message = error.message.trim();
    if (!message.startsWith('{')) return error;
    try {
      final body = jsonDecode(message);
      if (body is! Map<String, dynamic>) return error;
      return PostgrestException(
        message: body['message'] as String? ?? message,
        code: body['code'] as String? ?? error.code,
        details: body['details'],
        hint: body['hint'] as String?,
      );
    } on FormatException {
      return error;
    }
  }
}
