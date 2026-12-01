import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/database/app_database.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/providers.dart';
import '../../domain/entities/category.dart';
import '../../domain/repositories/category_repository.dart';

class SupabaseCategoryRepository implements CategoryRepository {
  const SupabaseCategoryRepository(this._client, this._database);

  final SupabaseClient _client;
  final AppDatabase _database;

  static const _columns = 'id, business_id, name, description, created_at';

  @override
  Future<CachedResult<List<Category>>> getCategories(String businessId) async {
    try {
      final rows = await _client
          .from('categories')
          .select(_columns)
          .eq('business_id', businessId)
          .isFilter('archived_at', null)
          .order('name');
      final categories = rows.map(Category.fromJson).toList();
      final syncedAt = DateTime.now();
      await _cache(businessId, categories, syncedAt);
      return CachedResult(
        data: categories,
        isFromCache: false,
        lastSyncedAt: syncedAt,
      );
    } catch (error) {
      final cached = await _readCache(businessId);
      if (cached == null) throw ErrorMapper.map(error);
      return cached;
    }
  }

  @override
  Future<Category> createCategory(
    String businessId, {
    required String name,
    String? description,
  }) async {
    try {
      final row = await _client
          .from('categories')
          .insert({
            'business_id': businessId,
            'name': name.trim(),
            'description': description,
          })
          .select(_columns)
          .single();
      return Category.fromJson(row);
    } catch (error) {
      throw ErrorMapper.map(error);
    }
  }

  @override
  Future<Category> updateCategory(Category category) async {
    try {
      final row = await _client
          .from('categories')
          .update({
            'name': category.name.trim(),
            'description': category.description,
          })
          .eq('id', category.id)
          .select(_columns)
          .single();
      return Category.fromJson(row);
    } catch (error) {
      throw ErrorMapper.map(error);
    }
  }

  @override
  Future<void> deleteCategory(String id) async {
    try {
      await _client.from('categories').delete().eq('id', id);
    } catch (error) {
      throw ErrorMapper.map(error);
    }
  }

  Future<void> _cache(
    String businessId,
    List<Category> categories,
    DateTime syncedAt,
  ) async {
    try {
      await _database.transaction(() async {
        await (_database.delete(
          _database.cachedCategories,
        )..where((t) => t.businessId.equals(businessId))).go();
        await _database.batch((batch) {
          batch.insertAll(
            _database.cachedCategories,
            categories.map(
              (category) => CachedCategoriesCompanion.insert(
                id: category.id,
                businessId: businessId,
                name: category.name,
                payload: jsonEncode(category.toJson()),
                cachedAt: syncedAt,
              ),
            ),
          );
        });
        await _database
            .into(_database.cacheMetadata)
            .insertOnConflictUpdate(
              CacheMetadataCompanion.insert(
                cacheKey: CacheKeys.categories,
                businessId: businessId,
                lastSyncedAt: syncedAt,
              ),
            );
      });
    } on Object {
      // The cache is best-effort; a failed write must not hide fresh data.
    }
  }

  Future<CachedResult<List<Category>>?> _readCache(String businessId) async {
    final rows =
        await (_database.select(_database.cachedCategories)
              ..where((t) => t.businessId.equals(businessId))
              ..orderBy([(t) => OrderingTerm.asc(t.name)]))
            .get();
    if (rows.isEmpty) return null;
    final metadata =
        await (_database.select(_database.cacheMetadata)..where(
              (t) =>
                  t.cacheKey.equals(CacheKeys.categories) &
                  t.businessId.equals(businessId),
            ))
            .getSingleOrNull();
    return CachedResult(
      data: rows
          .map(
            (row) => Category.fromJson(
              jsonDecode(row.payload) as Map<String, dynamic>,
            ),
          )
          .toList(),
      isFromCache: true,
      lastSyncedAt: metadata?.lastSyncedAt,
    );
  }
}
