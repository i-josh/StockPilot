import '../entities/cart.dart';
import '../entities/sale.dart';

abstract interface class SalesRepository {
  /// Creates the sale, its items and the stock deductions atomically on the
  /// server. Returns the new sale id.
  Future<String> createSale(CheckoutRequest request);

  Future<List<Sale>> getSales(
    String businessId, {
    String? customerId,
    int limit,
  });

  Future<Sale> getSale(String id);
}
