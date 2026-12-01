import 'package:flutter_test/flutter_test.dart';
import 'package:stockpilot/core/errors/app_exception.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  group('ErrorMapper', () {
    test('extracts domain errors raised by database functions', () {
      final mapped = ErrorMapper.map(
        const PostgrestException(
          message:
              'INSUFFICIENT_STOCK: Milo Refill 400g has only 2 pack in stock.',
          code: 'P0001',
        ),
      );
      expect(mapped.code, 'INSUFFICIENT_STOCK');
      expect(mapped.message, 'Milo Refill 400g has only 2 pack in stock.');
    });

    test('reads code and message from a JSON error body', () {
      final mapped = ErrorMapper.map(
        const PostgrestException(
          message:
              '{"code":"42501","details":null,"hint":"Grant the required '
              'privileges","message":"permission denied for table business_members"}',
        ),
      );
      expect(mapped.code, '42501');
      expect(mapped.message, isNot(contains('{')));
    });
  });
}
