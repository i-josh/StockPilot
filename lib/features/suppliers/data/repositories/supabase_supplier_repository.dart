import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/errors/app_exception.dart';
import '../../domain/entities/supplier.dart';
import '../../domain/repositories/supplier_repository.dart';

class SupabaseSupplierRepository implements SupplierRepository {
  const SupabaseSupplierRepository(this._client);

  final SupabaseClient _client;

  static const _columns =
      'id, name, contact_person, phone, email, address, notes, created_at';

  @override
  Future<List<Supplier>> getSuppliers(String businessId) => _guard(() async {
    final rows = await _client
        .from('suppliers')
        .select(_columns)
        .eq('business_id', businessId)
        .isFilter('archived_at', null)
        .order('name');
    return rows.map(Supplier.fromJson).toList();
  });

  @override
  Future<Supplier> getSupplier(String id) => _guard(() async {
    final row = await _client
        .from('suppliers')
        .select(_columns)
        .eq('id', id)
        .single();
    return Supplier.fromJson(row);
  });

  @override
  Future<Supplier> createSupplier(String businessId, SupplierDraft draft) =>
      _guard(() async {
        final row = await _client
            .from('suppliers')
            .insert({..._toRow(draft), 'business_id': businessId})
            .select(_columns)
            .single();
        return Supplier.fromJson(row);
      });

  @override
  Future<Supplier> updateSupplier(String id, SupplierDraft draft) =>
      _guard(() async {
        final row = await _client
            .from('suppliers')
            .update(_toRow(draft))
            .eq('id', id)
            .select(_columns)
            .single();
        return Supplier.fromJson(row);
      });

  @override
  Future<void> archiveSupplier(String id) => _guard(
    () => _client
        .from('suppliers')
        .update({'archived_at': DateTime.now().toUtc().toIso8601String()})
        .eq('id', id),
  );

  Map<String, dynamic> _toRow(SupplierDraft draft) => {
    'name': draft.name.trim(),
    'contact_person': draft.contactPerson,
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
