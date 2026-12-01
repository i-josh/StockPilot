import '../entities/customer.dart';

abstract interface class CustomerRepository {
  Future<List<Customer>> getCustomers(String businessId);

  Future<Customer> getCustomer(String id);

  Future<Customer> createCustomer(String businessId, CustomerDraft draft);

  Future<Customer> updateCustomer(String id, CustomerDraft draft);
}
