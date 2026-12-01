import '../entities/supplier.dart';

abstract interface class SupplierRepository {
  Future<List<Supplier>> getSuppliers(String businessId);

  Future<Supplier> getSupplier(String id);

  Future<Supplier> createSupplier(String businessId, SupplierDraft draft);

  Future<Supplier> updateSupplier(String id, SupplierDraft draft);

  Future<void> archiveSupplier(String id);
}
