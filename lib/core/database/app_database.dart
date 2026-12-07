import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'app_database.g.dart';

/// Read-only cache of products, stored as the JSON payload returned by the
/// API plus a few columns used for lookups.
class CachedProducts extends Table {
  TextColumn get id => text()();
  TextColumn get businessId => text()();
  TextColumn get name => text()();
  TextColumn get sku => text()();
  TextColumn get payload => text()();
  DateTimeColumn get cachedAt => dateTime()();
  BoolColumn get pendingSync => boolean().withDefault(const Constant(false))();
  BoolColumn get isNew => boolean().withDefault(const Constant(false))();
  TextColumn get syncError => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class CachedCategories extends Table {
  TextColumn get id => text()();
  TextColumn get businessId => text()();
  TextColumn get name => text()();
  TextColumn get payload => text()();
  DateTimeColumn get cachedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class CacheMetadata extends Table {
  TextColumn get cacheKey => text()();
  TextColumn get businessId => text()();
  DateTimeColumn get lastSyncedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {cacheKey, businessId};
}

@DriftDatabase(tables: [CachedProducts, CachedCategories, CacheMetadata])
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor])
    : super(executor ?? driftDatabase(name: 'stockpilot'));

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: (m, from, to) async {
      await m.addColumn(cachedProducts, cachedProducts.pendingSync);
      await m.addColumn(cachedProducts, cachedProducts.isNew);
      await m.addColumn(cachedProducts, cachedProducts.syncError);
    },
  );

  Future<void> clearAll() => transaction(() async {
    await delete(cachedProducts).go();
    await delete(cachedCategories).go();
    await delete(cacheMetadata).go();
  });
}
