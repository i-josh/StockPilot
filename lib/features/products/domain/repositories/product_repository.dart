import '../../../../core/providers.dart';
import '../entities/product.dart';

abstract interface class ProductRepository {
  /// Fetches every active product of the business. Falls back to the local
  /// cache when the remote request fails.
  Future<CachedResult<List<Product>>> getProducts(String businessId);

  Future<CachedResult<Product>> getProduct(String businessId, String id);

  Future<List<Product>> getProductsBySupplier(String supplierId);

  Future<Product> createProduct(
    String businessId,
    ProductDraft draft, {
    ProductImageUpload? image,
  });

  Future<Product> updateProduct(
    String businessId,
    String id,
    ProductDraft draft, {
    ProductImageUpload? image,
  });

  Future<void> archiveProduct(String id);

  /// Sends changes that were saved on this device while offline.
  Future<void> syncPending(String businessId);
}
