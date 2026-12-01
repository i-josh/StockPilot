import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/utils/money.dart';
import '../../domain/entities/cart.dart';
import '../../domain/entities/sale.dart';
import '../../domain/repositories/sales_repository.dart';

class SupabaseSalesRepository implements SalesRepository {
  const SupabaseSalesRepository(this._client);

  final SupabaseClient _client;

  @override
  Future<String> createSale(CheckoutRequest request) async {
    try {
      final saleId = await _client.rpc<String>(
        'create_sale',
        params: {
          'p_business_id': request.businessId,
          'p_items': [
            for (final entry in request.lines.entries)
              {'product_id': entry.key, 'quantity': entry.value},
          ],
          'p_payment_method': request.paymentMethod.apiValue,
          'p_customer_id': request.customerId,
          'p_discount': Money.toDecimalString(request.discount),
          'p_amount_received': request.amountReceived == null
              ? null
              : Money.toDecimalString(request.amountReceived!),
          'p_notes': request.notes,
        },
      );
      return saleId;
    } catch (error) {
      throw ErrorMapper.map(error);
    }
  }

  @override
  Future<List<Sale>> getSales(
    String businessId, {
    String? customerId,
    int limit = AppConstants.historyLimit,
  }) async {
    try {
      var query = _client
          .from('sales')
          .select(
            '*, customer:customers(full_name), item_count:sale_items(count)',
          )
          .eq('business_id', businessId);
      if (customerId != null) query = query.eq('customer_id', customerId);
      final rows = await query
          .order('created_at', ascending: false)
          .limit(limit);
      return rows.map(Sale.fromJson).toList();
    } catch (error) {
      throw ErrorMapper.map(error);
    }
  }

  @override
  Future<Sale> getSale(String id) async {
    try {
      final row = await _client
          .from('sales')
          .select('*, customer:customers(full_name), items:sale_items(*)')
          .eq('id', id)
          .single();
      return Sale.fromJson(row);
    } catch (error) {
      throw ErrorMapper.map(error);
    }
  }
}
