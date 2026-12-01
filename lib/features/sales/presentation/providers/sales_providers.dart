import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/providers.dart';
import '../../../authentication/presentation/providers/session_providers.dart';
import '../../../dashboard/presentation/providers/dashboard_providers.dart';
import '../../../inventory/presentation/providers/inventory_providers.dart';
import '../../../products/domain/entities/product.dart';
import '../../../products/presentation/providers/product_providers.dart';
import '../../data/repositories/supabase_sales_repository.dart';
import '../../domain/entities/cart.dart';
import '../../domain/entities/sale.dart';
import '../../domain/repositories/sales_repository.dart';

final salesRepositoryProvider = Provider<SalesRepository>(
  (ref) => SupabaseSalesRepository(ref.watch(supabaseClientProvider)),
);

final salesHistoryProvider = FutureProvider.autoDispose<List<Sale>>(
  (ref) => ref
      .watch(salesRepositoryProvider)
      .getSales(ref.watch(businessIdProvider)),
);

final recentSalesProvider = FutureProvider.autoDispose<List<Sale>>(
  (ref) => ref
      .watch(salesRepositoryProvider)
      .getSales(
        ref.watch(businessIdProvider),
        limit: AppConstants.recentItemsLimit,
      ),
);

final customerSalesProvider = FutureProvider.autoDispose
    .family<List<Sale>, String>(
      (ref, customerId) => ref
          .watch(salesRepositoryProvider)
          .getSales(ref.watch(businessIdProvider), customerId: customerId),
    );

final saleDetailProvider = FutureProvider.autoDispose.family<Sale, String>(
  (ref, id) => ref.watch(salesRepositoryProvider).getSale(id),
);

/// In-memory cart. It is reset when the signed-in user changes and is not
/// persisted across app restarts.
class CartNotifier extends Notifier<Cart> {
  @override
  Cart build() {
    ref.watch(currentUserIdProvider);
    return const Cart();
  }

  void add(Product product) => state = state.add(product);

  void setQuantity(String productId, int quantity) =>
      state = state.updateQuantity(productId, quantity);

  void increment(String productId) =>
      setQuantity(productId, state.quantityOf(productId) + 1);

  void decrement(String productId) =>
      setQuantity(productId, state.quantityOf(productId) - 1);

  void remove(String productId) => state = state.remove(productId);

  void setDiscount(int value) => state = state.withDiscount(value);

  void clear() => state = const Cart();
}

final cartProvider = NotifierProvider<CartNotifier, Cart>(CartNotifier.new);

class CheckoutController {
  CheckoutController(this._ref);

  final Ref _ref;

  Future<String> checkout({
    required PaymentMethod paymentMethod,
    String? customerId,
    int? amountReceived,
    String? notes,
  }) async {
    final request = _ref
        .read(cartProvider)
        .toCheckoutRequest(
          businessId: _ref.read(businessIdProvider),
          paymentMethod: paymentMethod,
          customerId: customerId,
          amountReceived: amountReceived,
          notes: notes,
        );
    final saleId = await _ref.read(salesRepositoryProvider).createSale(request);
    _ref.read(cartProvider.notifier).clear();
    _ref
      ..invalidate(productsProvider)
      ..invalidate(productDetailProvider)
      ..invalidate(productMovementsProvider)
      ..invalidate(recentMovementsProvider)
      ..invalidate(salesHistoryProvider)
      ..invalidate(recentSalesProvider)
      ..invalidate(customerSalesProvider)
      ..invalidate(dashboardSummaryProvider)
      ..invalidate(lowStockProductsProvider);
    return saleId;
  }
}

final checkoutControllerProvider = Provider<CheckoutController>(
  CheckoutController.new,
);
