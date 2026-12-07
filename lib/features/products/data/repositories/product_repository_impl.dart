import 'dart:convert';
import 'dart:math';

import '../../../../core/errors/app_exception.dart';
import '../../../../core/providers.dart';
import '../../domain/entities/product.dart';
import '../../domain/repositories/product_repository.dart';
import '../datasources/product_local_data_source.dart';
import '../datasources/product_remote_data_source.dart';

class ProductRepositoryImpl implements ProductRepository {
  ProductRepositoryImpl({
    required this._remote,
    required this._local,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  final ProductRemoteDataSource _remote;
  final ProductLocalDataSource _local;
  final DateTime Function() _clock;

  @override
  Future<CachedResult<List<Product>>> getProducts(String businessId) async {
    final List<Product> products;
    try {
      products = await _remote.fetchProducts(businessId);
    } catch (error) {
      final cached = await _safeRead(() => _local.readProducts(businessId));
      if (cached == null || cached.isEmpty) throw ErrorMapper.map(error);
      return CachedResult(
        data: cached,
        isFromCache: true,
        lastSyncedAt: await _safeRead<DateTime?>(
          () => _local.lastSyncedAt(businessId),
        ),
      );
    }

    final syncedAt = _clock();
    await _safeRead(
      () => _local.replaceProducts(businessId, products, syncedAt),
    );
    final pending = await _pending(businessId);
    return CachedResult(
      data: [
        ...pending.values,
        ...products.where((p) => !pending.containsKey(p.id)),
      ],
      isFromCache: false,
      lastSyncedAt: syncedAt,
    );
  }

  @override
  Future<CachedResult<Product>> getProduct(String businessId, String id) async {
    final pending = (await _pending(businessId))[id];
    if (pending != null) return CachedResult(data: pending, isFromCache: true);
    final Product product;
    try {
      product = await _remote.fetchProduct(id);
    } catch (error) {
      final cached = await _safeRead(() => _local.readProduct(id));
      if (cached == null) throw ErrorMapper.map(error);
      return CachedResult(
        data: cached,
        isFromCache: true,
        lastSyncedAt: await _safeRead<DateTime?>(
          () => _local.lastSyncedAt(businessId),
        ),
      );
    }
    await _safeRead(() => _local.upsertProduct(product));
    return CachedResult(
      data: product,
      isFromCache: false,
      lastSyncedAt: _clock(),
    );
  }

  @override
  Future<List<Product>> getProductsBySupplier(String supplierId) =>
      _guard(() => _remote.fetchProductsBySupplier(supplierId));

  @override
  Future<Product> createProduct(
    String businessId,
    ProductDraft draft, {
    ProductImageUpload? image,
  }) {
    final product = Product(
      id: _uuid(),
      businessId: businessId,
      name: draft.name,
      sku: draft.sku,
      costPrice: draft.costPrice,
      sellingPrice: draft.sellingPrice,
      stockQuantity: draft.openingStock,
      lowStockThreshold: draft.lowStockThreshold,
      createdAt: _clock(),
      updatedAt: _clock(),
    );
    return _save(_withDraft(product, draft), isNew: true, image: image);
  }

  @override
  Future<Product> updateProduct(
    String businessId,
    String id,
    ProductDraft draft, {
    ProductImageUpload? image,
  }) => _guard(() async {
    final rows = await _safeRead(() => _local.readPending(businessId)) ?? [];
    final isNew = rows.any((row) => row.id == id && row.isNew);
    final product =
        await _safeRead(() => _local.readProduct(id)) ??
        await _remote.fetchProduct(id);
    return _save(_withDraft(product, draft), isNew: isNew, image: image);
  });

  /// Saves online, or on this device when there is no connection.
  Future<Product> _save(
    Product product, {
    required bool isNew,
    ProductImageUpload? image,
  }) => _guard(() async {
    final Product saved;
    try {
      saved = await _push(product, isNew: isNew);
    } catch (error) {
      if (!ErrorMapper.isNetworkError(error)) rethrow;
      await _local.saveOffline(product, isNew: isNew);
      return product;
    }
    if (image == null) return saved;
    final path = await _remote.uploadImage(saved.businessId, saved.id, image);
    await _remote.setImagePath(saved.id, path);
    return saved.copyWith(imagePath: path);
  });

  Future<Product> _push(Product product, {required bool isNew}) async {
    final saved = isNew
        ? await _remote.insertProduct(product)
        : await _remote.updateProduct(product);
    await _safeRead(() => _local.upsertProduct(saved));
    return saved;
  }

  @override
  Future<void> syncPending(String businessId) async {
    // TODO: send the saved changes to the server.
  }

  Future<Map<String, Product>> _pending(String businessId) async {
    final rows = await _safeRead(() => _local.readPending(businessId)) ?? [];
    return {for (final row in rows) row.id: _decode(row.payload)};
  }

  Product _decode(String payload) =>
      Product.fromJson(jsonDecode(payload) as Map<String, dynamic>);

  Product _withDraft(Product product, ProductDraft draft) => product.copyWith(
    name: draft.name,
    sku: draft.sku,
    barcode: draft.barcode,
    description: draft.description,
    categoryId: draft.categoryId,
    supplierId: draft.supplierId,
    unit: draft.unit,
    costPrice: draft.costPrice,
    sellingPrice: draft.sellingPrice,
    lowStockThreshold: draft.lowStockThreshold,
    status: draft.status,
  );

  @override
  Future<void> archiveProduct(String id) =>
      _guard(() => _remote.archiveProduct(id));

  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } catch (error) {
      throw ErrorMapper.map(error);
    }
  }

  /// Cache access is best-effort and must never mask the primary result.
  Future<T?> _safeRead<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on Object {
      return null;
    }
  }
}

String _uuid() {
  final random = Random.secure();
  String hex(int length) =>
      List.generate(length, (_) => random.nextInt(16).toRadixString(16)).join();
  return '${hex(8)}-${hex(4)}-4${hex(3)}-a${hex(3)}-${hex(12)}';
}
