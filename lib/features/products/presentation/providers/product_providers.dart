import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers.dart';
import '../../../authentication/presentation/providers/session_providers.dart';
import '../../../dashboard/presentation/providers/dashboard_providers.dart';
import '../../data/datasources/product_local_data_source.dart';
import '../../data/datasources/product_remote_data_source.dart';
import '../../data/repositories/product_repository_impl.dart';
import '../../domain/entities/product.dart';
import '../../domain/repositories/product_repository.dart';

final productRepositoryProvider = Provider<ProductRepository>(
  (ref) => ProductRepositoryImpl(
    remote: SupabaseProductRemoteDataSource(ref.watch(supabaseClientProvider)),
    local: DriftProductLocalDataSource(ref.watch(appDatabaseProvider)),
  ),
);

final productsProvider = FutureProvider<CachedResult<List<Product>>>(
  (ref) => ref
      .watch(productRepositoryProvider)
      .getProducts(ref.watch(businessIdProvider)),
);

final productDetailProvider = FutureProvider.autoDispose
    .family<CachedResult<Product>, String>(
      (ref, id) => ref
          .watch(productRepositoryProvider)
          .getProduct(ref.watch(businessIdProvider), id),
    );

final supplierProductsProvider = FutureProvider.autoDispose
    .family<List<Product>, String>(
      (ref, supplierId) => ref
          .watch(productRepositoryProvider)
          .getProductsBySupplier(supplierId),
    );

/// True while saved changes are being sent to the server.
class SyncingNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  void set(bool value) => state = value;
}

final isSyncingProvider = NotifierProvider<SyncingNotifier, bool>(
  SyncingNotifier.new,
);

class ProductsController {
  ProductsController(this._ref);

  final Ref _ref;

  ProductRepository get _repository => _ref.read(productRepositoryProvider);

  String get _businessId => _ref.read(businessIdProvider);

  Future<Product> create(
    ProductDraft draft, {
    ProductImageUpload? image,
  }) async {
    final product = await _repository.createProduct(
      _businessId,
      draft,
      image: image,
    );
    _refresh(product.id);
    return product;
  }

  Future<Product> update(
    String id,
    ProductDraft draft, {
    ProductImageUpload? image,
  }) async {
    final product = await _repository.updateProduct(
      _businessId,
      id,
      draft,
      image: image,
    );
    _refresh(id);
    return product;
  }

  Future<void> archive(String id) async {
    await _repository.archiveProduct(id);
    _refresh(id);
  }

  void _refresh(String id) {
    _ref
      ..invalidate(productsProvider)
      ..invalidate(productDetailProvider(id))
      ..invalidate(supplierProductsProvider)
      ..invalidate(dashboardSummaryProvider)
      ..invalidate(lowStockProductsProvider);
  }
}

final productsControllerProvider = Provider<ProductsController>(
  ProductsController.new,
);
