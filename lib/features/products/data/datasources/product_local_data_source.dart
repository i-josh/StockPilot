import 'dart:convert';

import 'package:drift/drift.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/database/app_database.dart';
import '../../domain/entities/product.dart';

/// Read-only product cache. Only successful remote reads are written here;
/// there are no local mutations or pending changes.
abstract interface class ProductLocalDataSource {
  Future<void> replaceProducts(
    String businessId,
    List<Product> products,
    DateTime syncedAt,
  );

  Future<void> upsertProduct(Product product);

  Future<List<Product>> readProducts(String businessId);

  Future<Product?> readProduct(String id);

  Future<DateTime?> lastSyncedAt(String businessId);

  Future<void> saveOffline(Product product, {required bool isNew});

  Future<List<CachedProduct>> readPending(String businessId);

  Future<void> markFailed(String id, String error);
}

class DriftProductLocalDataSource implements ProductLocalDataSource {
  const DriftProductLocalDataSource(this._database);

  final AppDatabase _database;

  @override
  Future<void> replaceProducts(
    String businessId,
    List<Product> products,
    DateTime syncedAt,
  ) {
    return _database.transaction(() async {
      await (_database.delete(_database.cachedProducts)..where(
            (t) =>
                t.businessId.equals(businessId) & t.pendingSync.equals(false),
          ))
          .go();
      await _database.batch((batch) {
        batch.insertAll(
          _database.cachedProducts,
          products.map((product) => _toCompanion(product, syncedAt)),
          mode: InsertMode.insertOrIgnore,
        );
      });
      await _database
          .into(_database.cacheMetadata)
          .insertOnConflictUpdate(
            CacheMetadataCompanion.insert(
              cacheKey: CacheKeys.products,
              businessId: businessId,
              lastSyncedAt: syncedAt,
            ),
          );
    });
  }

  @override
  Future<void> upsertProduct(Product product) => _database
      .into(_database.cachedProducts)
      .insertOnConflictUpdate(_toCompanion(product, DateTime.now()));

  @override
  Future<List<Product>> readProducts(String businessId) async {
    final rows =
        await (_database.select(_database.cachedProducts)
              ..where((t) => t.businessId.equals(businessId))
              ..orderBy([(t) => OrderingTerm.asc(t.name)]))
            .get();
    return rows.map(_fromRow).toList();
  }

  @override
  Future<Product?> readProduct(String id) async {
    final row = await (_database.select(
      _database.cachedProducts,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
    return row == null ? null : _fromRow(row);
  }

  @override
  Future<DateTime?> lastSyncedAt(String businessId) async {
    final row =
        await (_database.select(_database.cacheMetadata)..where(
              (t) =>
                  t.cacheKey.equals(CacheKeys.products) &
                  t.businessId.equals(businessId),
            ))
            .getSingleOrNull();
    return row?.lastSyncedAt;
  }

  @override
  Future<void> saveOffline(Product product, {required bool isNew}) => _database
      .into(_database.cachedProducts)
      .insertOnConflictUpdate(
        _toCompanion(
          product,
          DateTime.now(),
        ).copyWith(pendingSync: const Value(true), isNew: Value(isNew)),
      );

  @override
  Future<List<CachedProduct>> readPending(String businessId) =>
      (_database.select(_database.cachedProducts)..where(
            (t) => t.businessId.equals(businessId) & t.pendingSync.equals(true),
          ))
          .get();

  @override
  Future<void> markFailed(String id, String error) =>
      (_database.update(_database.cachedProducts)
            ..where((t) => t.id.equals(id)))
          .write(CachedProductsCompanion(syncError: Value(error)));

  CachedProductsCompanion _toCompanion(Product product, DateTime cachedAt) =>
      CachedProductsCompanion.insert(
        id: product.id,
        businessId: product.businessId,
        name: product.name,
        sku: product.sku,
        payload: jsonEncode(product.toJson()),
        cachedAt: cachedAt,
        pendingSync: const Value(false),
        isNew: const Value(false),
        syncError: const Value(null),
      );

  Product _fromRow(CachedProduct row) =>
      Product.fromJson(jsonDecode(row.payload) as Map<String, dynamic>);
}
