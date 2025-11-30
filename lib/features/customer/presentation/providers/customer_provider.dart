import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tailor_assistant/core/services/storage_service.dart';
import 'package:tailor_assistant/features/customer/data/repositories/customer_repository_impl.dart';
import 'package:tailor_assistant/features/customer/domain/entities/customer.dart';
import 'package:tailor_assistant/features/customer/domain/repositories/customer_repository.dart';

final customerRepositoryProvider = Provider<CustomerRepository>((ref) {
  final box = ref.watch(customerBoxProvider);
  return CustomerRepositoryImpl(box);
});

final customerListProvider = StateNotifierProvider<CustomerListController, AsyncValue<List<Customer>>>((ref) {
  final repository = ref.watch(customerRepositoryProvider);
  return CustomerListController(repository);
});

class CustomerListController extends StateNotifier<AsyncValue<List<Customer>>> {
  final CustomerRepository _repository;

  CustomerListController(this._repository) : super(const AsyncValue.loading()) {
    loadCustomers();
  }

  Future<void> loadCustomers() async {
    try {
      final customers = await _repository.getCustomers();
      state = AsyncValue.data(customers);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> addCustomer(Customer customer) async {
    try {
      await _repository.saveCustomer(customer);
      await loadCustomers();
    } catch (e) {
      // Handle error
    }
  }

  Future<void> deleteCustomer(String id) async {
    try {
      await _repository.deleteCustomer(id);
      await loadCustomers();
    } catch (e) {
      // Handle error
    }
  }

  Future<void> updateCustomer(Customer customer) async {
    try {
      await _repository.saveCustomer(customer);
      await loadCustomers();
    } catch (e) {
      // Handle error
    }
  }
  
  Future<void> searchCustomers(String query) async {
    if (query.isEmpty) {
      await loadCustomers();
      return;
    }
    try {
      final customers = await _repository.searchCustomers(query);
      state = AsyncValue.data(customers);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
}
