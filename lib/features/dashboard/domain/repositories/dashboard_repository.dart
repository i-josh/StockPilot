import '../../../products/domain/entities/product.dart';
import '../entities/dashboard_summary.dart';

abstract interface class DashboardRepository {
  Future<DashboardSummary> getSummary(String businessId);

  /// Products at or below their low-stock threshold, lowest stock first.
  Future<List<Product>> getLowStockProducts(String businessId, {int limit});
}
