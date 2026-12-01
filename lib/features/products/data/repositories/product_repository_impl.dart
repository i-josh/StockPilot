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
    return CachedResult(
      data: products,
      isFromCache: false,
      lastSyncedAt: syncedAt,
    );
  }

  @override
  Future<CachedResult<Product>> getProduct(String businessId, String id) async {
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
  }) => _guard(() async {
    final product = await _remote.insertProduct(businessId, draft);
    if (image == null) return product;
    final path = await _remote.uploadImage(businessId, product.id, image);
    await _remote.setImagePath(product.id, path);
    return product.copyWith(imagePath: path);
  });

  @override
  Future<Product> updateProduct(
    String businessId,
    String id,
    ProductDraft draft, {
    ProductImageUpload? image,
  }) => _guard(() async {
    final product = await _remote.updateProduct(id, draft);
    if (image == null) return product;
    final path = await _remote.uploadImage(businessId, id, image);
    await _remote.setImagePath(id, path);
    return product.copyWith(imagePath: path);
  });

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
