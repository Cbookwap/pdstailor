import 'package:hive_flutter/hive_flutter.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:tailor_assistant/core/services/supabase_service.dart';
import '../../domain/entities/customer.dart';
import '../../domain/repositories/customer_repository.dart';
import '../models/customer_model.dart';

class CustomerRepositoryImpl implements CustomerRepository {
  final Box<CustomerModel> _box;
  final SupabaseClient? _supabase;

  CustomerRepositoryImpl(this._box) : _supabase = SupabaseService().client;

  @override
  Future<List<Customer>> getCustomers() async {
    // 1. Return local data first (Offline First)
    final localData = _box.values.map((e) => e.toEntity()).toList();

    // 2. Sync in background if online
    _syncFromSupabase();

    return localData;
  }

  Future<void> _syncFromSupabase() async {
    if (_supabase == null) return;

    try {
      final response = await _supabase.from('customers').select();
      final List<dynamic> data = response as List<dynamic>;

      for (var item in data) {
        final model = CustomerModel.fromJson(item);
        await _box.put(model.id, model);
      }
    } catch (e) {
      print('Sync error: $e');
    }
  }

  @override
  Future<Customer?> getCustomer(String id) async {
    final model = _box.values.firstWhere(
      (e) => e.id == id,
      orElse: () => throw Exception('Customer not found'),
    );
    return model.toEntity();
  }

  @override
  Future<void> saveCustomer(Customer customer) async {
    final model = CustomerModel.fromEntity(customer);

    // 1. Save locally
    await _box.put(customer.id, model);

    // 2. Sync to cloud
    if (_supabase != null) {
      try {
        await _supabase.from('customers').upsert(model.toJson());
      } catch (e) {
        print('Save sync error: $e');
        // TODO: Add to offline queue
      }
    }
  }

  @override
  Future<void> deleteCustomer(String id) async {
    // 1. Delete locally
    await _box.delete(id);

    // 2. Sync to cloud
    if (_supabase != null) {
      try {
        await _supabase.from('customers').delete().eq('id', id);
      } catch (e) {
        print('Delete sync error: $e');
        // TODO: Add to offline queue
      }
    }
  }

  @override
  Future<List<Customer>> searchCustomers(String query) async {
    final lowerQuery = query.toLowerCase();
    return _box.values
        .where(
          (e) =>
              e.name.toLowerCase().contains(lowerQuery) ||
              e.phone.contains(query),
        )
        .map((e) => e.toEntity())
        .toList();
  }
}
