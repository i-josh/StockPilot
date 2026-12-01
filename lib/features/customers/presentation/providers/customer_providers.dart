import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers.dart';
import '../../../authentication/presentation/providers/session_providers.dart';
import '../../data/repositories/supabase_customer_repository.dart';
import '../../domain/entities/customer.dart';
import '../../domain/repositories/customer_repository.dart';

final customerRepositoryProvider = Provider<CustomerRepository>(
  (ref) => SupabaseCustomerRepository(ref.watch(supabaseClientProvider)),
);

final customersProvider = FutureProvider<List<Customer>>(
  (ref) => ref
      .watch(customerRepositoryProvider)
      .getCustomers(ref.watch(businessIdProvider)),
);

final customerDetailProvider = FutureProvider.autoDispose
    .family<Customer, String>(
      (ref, id) => ref.watch(customerRepositoryProvider).getCustomer(id),
    );

class CustomersController {
  CustomersController(this._ref);

  final Ref _ref;

  CustomerRepository get _repository => _ref.read(customerRepositoryProvider);

  Future<Customer> create(CustomerDraft draft) async {
    final customer = await _repository.createCustomer(
      _ref.read(businessIdProvider),
      draft,
    );
    _ref.invalidate(customersProvider);
    return customer;
  }

  Future<Customer> update(String id, CustomerDraft draft) async {
    final customer = await _repository.updateCustomer(id, draft);
    _ref
      ..invalidate(customersProvider)
      ..invalidate(customerDetailProvider(id));
    return customer;
  }
}

final customersControllerProvider = Provider<CustomersController>(
  CustomersController.new,
);
