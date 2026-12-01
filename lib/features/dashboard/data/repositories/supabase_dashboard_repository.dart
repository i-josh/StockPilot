import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../products/domain/entities/product.dart';
import '../../domain/entities/dashboard_summary.dart';
import '../../domain/repositories/dashboard_repository.dart';

class SupabaseDashboardRepository implements DashboardRepository {
  const SupabaseDashboardRepository(this._client);

  final SupabaseClient _client;

  @override
  Future<DashboardSummary> getSummary(String businessId) async {
    try {
      final json = await _client.rpc<Map<String, dynamic>>(
        'dashboard_summary',
        params: {'p_business_id': businessId},
      );
      return DashboardSummary.fromJson(json);
    } catch (error) {
      throw ErrorMapper.map(error);
    }
  }

  @override
  Future<List<Product>> getLowStockProducts(
    String businessId, {
    int limit = AppConstants.recentItemsLimit,
  }) async {
    try {
      final rows = await _client
          .from('products')
          .select('*, category:categories(name)')
          .eq('business_id', businessId)
          .eq('is_low_stock', true)
          .isFilter('archived_at', null)
          .order('stock_quantity')
          .limit(limit);
      return rows.map(Product.fromJson).toList();
    } catch (error) {
      throw ErrorMapper.map(error);
    }
  }
}
