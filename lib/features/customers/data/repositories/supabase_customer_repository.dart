import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/errors/app_exception.dart';
import '../../domain/entities/customer.dart';
import '../../domain/repositories/customer_repository.dart';

class SupabaseCustomerRepository implements CustomerRepository {
  const SupabaseCustomerRepository(this._client);

  final SupabaseClient _client;

  static const _columns =
      'id, full_name, phone, email, address, notes, created_at';

  @override
  Future<List<Customer>> getCustomers(String businessId) => _guard(() async {
    final rows = await _client
        .from('customers')
        .select(_columns)
        .eq('business_id', businessId)
        .isFilter('archived_at', null)
        .order('full_name');
    return rows.map(Customer.fromJson).toList();
  });

  @override
  Future<Customer> getCustomer(String id) => _guard(() async {
    final row = await _client
        .from('customers')
        .select(_columns)
        .eq('id', id)
        .single();
    return Customer.fromJson(row);
  });

  @override
  Future<Customer> createCustomer(String businessId, CustomerDraft draft) =>
      _guard(() async {
        final row = await _client
            .from('customers')
            .insert({..._toRow(draft), 'business_id': businessId})
            .select(_columns)
            .single();
        return Customer.fromJson(row);
      });

  @override
  Future<Customer> updateCustomer(String id, CustomerDraft draft) =>
      _guard(() async {
        final row = await _client
            .from('customers')
            .update(_toRow(draft))
            .eq('id', id)
            .select(_columns)
            .single();
        return Customer.fromJson(row);
      });

  Map<String, dynamic> _toRow(CustomerDraft draft) => {
    'full_name': draft.fullName.trim(),
    'phone': draft.phone,
    'email': draft.email,
    'address': draft.address,
    'notes': draft.notes,
  };

  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } catch (error) {
      throw ErrorMapper.map(error);
    }
  }
}
