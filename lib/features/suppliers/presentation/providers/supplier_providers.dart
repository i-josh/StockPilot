import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers.dart';
import '../../../authentication/presentation/providers/session_providers.dart';
import '../../../products/presentation/providers/product_providers.dart';
import '../../data/repositories/supabase_supplier_repository.dart';
import '../../domain/entities/supplier.dart';
import '../../domain/repositories/supplier_repository.dart';

final supplierRepositoryProvider = Provider<SupplierRepository>(
  (ref) => SupabaseSupplierRepository(ref.watch(supabaseClientProvider)),
);

final suppliersProvider = FutureProvider<List<Supplier>>(
  (ref) => ref
      .watch(supplierRepositoryProvider)
      .getSuppliers(ref.watch(businessIdProvider)),
);

final supplierDetailProvider = FutureProvider.autoDispose
    .family<Supplier, String>(
      (ref, id) => ref.watch(supplierRepositoryProvider).getSupplier(id),
    );

class SuppliersController {
  SuppliersController(this._ref);

  final Ref _ref;

  SupplierRepository get _repository => _ref.read(supplierRepositoryProvider);

  Future<Supplier> create(SupplierDraft draft) async {
    final supplier = await _repository.createSupplier(
      _ref.read(businessIdProvider),
      draft,
    );
    _ref.invalidate(suppliersProvider);
    return supplier;
  }

  Future<Supplier> update(String id, SupplierDraft draft) async {
    final supplier = await _repository.updateSupplier(id, draft);
    _ref
      ..invalidate(suppliersProvider)
      ..invalidate(supplierDetailProvider(id))
      ..invalidate(productsProvider);
    return supplier;
  }

  Future<void> archive(String id) async {
    await _repository.archiveSupplier(id);
    _ref
      ..invalidate(suppliersProvider)
      ..invalidate(supplierDetailProvider(id));
  }
}

final suppliersControllerProvider = Provider<SuppliersController>(
  SuppliersController.new,
);
