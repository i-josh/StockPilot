import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:stockpilot/core/errors/app_exception.dart';
import 'package:stockpilot/features/products/data/datasources/product_local_data_source.dart';
import 'package:stockpilot/features/products/data/datasources/product_remote_data_source.dart';
import 'package:stockpilot/features/products/data/repositories/product_repository_impl.dart';
import 'package:stockpilot/features/products/domain/entities/product.dart';

import '../../helpers/fixtures.dart';

class MockRemote extends Mock implements ProductRemoteDataSource {}

class MockLocal extends Mock implements ProductLocalDataSource {}

void main() {
  const businessId = 'business-1';
  final now = DateTime.utc(2026, 12, 1, 10);
  final lastSync = DateTime.utc(2026, 11, 30, 18);
  final products = [
    buildProduct(),
    buildProduct(id: 'product-2', sku: 'DRY-002'),
  ];

  late MockRemote remote;
  late MockLocal local;
  late ProductRepositoryImpl repository;

  setUpAll(() {
    registerFallbackValue(<Product>[]);
    registerFallbackValue(buildProduct());
  });

  setUp(() {
    remote = MockRemote();
    local = MockLocal();
    repository = ProductRepositoryImpl(
      remote: remote,
      local: local,
      clock: () => now,
    );
    when(() => local.replaceProducts(any(), any(), any()))
        .thenAnswer((_) async {});
    when(() => local.lastSyncedAt(businessId))
        .thenAnswer((_) async => lastSync);
  });

  group('getProducts', () {
    test('returns remote data and refreshes the cache', () async {
      when(() => remote.fetchProducts(businessId))
          .thenAnswer((_) async => products);

      final result = await repository.getProducts(businessId);

      expect(result.isFromCache, isFalse);
      expect(result.data, products);
      expect(result.lastSyncedAt, now);
      verify(() => local.replaceProducts(businessId, products, now)).called(1);
    });

    test('falls back to cached products when the request fails', () async {
      when(() => remote.fetchProducts(businessId))
          .thenThrow(const SocketException('offline'));
      when(() => local.readProducts(businessId))
          .thenAnswer((_) async => products);

      final result = await repository.getProducts(businessId);

      expect(result.isFromCache, isTrue);
      expect(result.data, products);
      expect(result.lastSyncedAt, lastSync);
      verifyNever(() => local.replaceProducts(any(), any(), any()));
    });

    test('surfaces a network error when nothing is cached', () async {
      when(() => remote.fetchProducts(businessId))
          .thenThrow(const SocketException('offline'));
      when(() => local.readProducts(businessId)).thenAnswer((_) async => []);

      expect(
        repository.getProducts(businessId),
        throwsA(
          isA<AppException>().having((e) => e.isNetwork, 'isNetwork', isTrue),
        ),
      );
    });

    test('still returns fresh data if writing the cache fails', () async {
      when(() => remote.fetchProducts(businessId))
          .thenAnswer((_) async => products);
      when(() => local.replaceProducts(any(), any(), any()))
          .thenThrow(StateError('disk full'));

      final result = await repository.getProducts(businessId);

      expect(result.isFromCache, isFalse);
      expect(result.data, products);
    });
  });

  group('getProduct', () {
    test('serves a cached product offline', () async {
      final product = products.first;
      when(() => remote.fetchProduct(product.id))
          .thenThrow(const SocketException('offline'));
      when(() => local.readProduct(product.id))
          .thenAnswer((_) async => product);

      final result = await repository.getProduct(businessId, product.id);

      expect(result.isFromCache, isTrue);
      expect(result.data, product);
    });
  });

  group('createProduct', () {
    test('does not write to the cache', () async {
      const draft = ProductDraft(
        name: 'Milo Refill 400g',
        sku: 'DRY-005',
        costPrice: 330000,
        sellingPrice: 400000,
        lowStockThreshold: 10,
      );
      when(() => remote.insertProduct(businessId, draft))
          .thenAnswer((_) async => products.first);

      await repository.createProduct(businessId, draft);

      verifyNever(() => local.replaceProducts(any(), any(), any()));
      verifyNever(() => local.upsertProduct(any()));
    });
  });
}
