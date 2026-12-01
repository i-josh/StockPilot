import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/errors/app_exception.dart';
import '../../domain/entities/inventory_movement.dart';
import '../../domain/repositories/inventory_repository.dart';

class SupabaseInventoryRepository implements InventoryRepository {
  const SupabaseInventoryRepository(this._client);

  final SupabaseClient _client;

  @override
  Future<List<InventoryMovement>> getMovements(
    String businessId, {
    String? productId,
    int limit = AppConstants.historyLimit,
  }) async {
    try {
      var query = _client
          .from('inventory_movements')
          .select('*, product:products(name, unit)')
          .eq('business_id', businessId);
      if (productId != null) query = query.eq('product_id', productId);
      final rows = await query
          .order('created_at', ascending: false)
          .limit(limit);
      return rows.map(InventoryMovement.fromJson).toList();
    } catch (error) {
      throw ErrorMapper.map(error);
    }
  }

  @override
  Future<InventoryMovement> adjustStock({
    required String productId,
    required MovementType type,
    required int quantity,
    required String reason,
    String? notes,
  }) async {
    if (type == MovementType.sale) {
      throw const AppException('Sales are recorded through checkout.');
    }
    if (quantity == 0) {
      throw const AppException('Quantity must not be zero.');
    }
    try {
      final row = await _client.rpc<Map<String, dynamic>>(
        'adjust_stock',
        params: {
          'p_product_id': productId,
          'p_movement_type': type.apiValue,
          'p_quantity': quantity,
          'p_reason': reason,
          'p_notes': notes,
        },
      );
      return InventoryMovement.fromJson(row);
    } catch (error) {
      throw ErrorMapper.map(error);
    }
  }
}
