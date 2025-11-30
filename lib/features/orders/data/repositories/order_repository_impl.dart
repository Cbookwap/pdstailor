import 'package:hive_flutter/hive_flutter.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:tailor_assistant/core/services/supabase_service.dart';
import '../../domain/entities/order.dart';
import '../../domain/repositories/order_repository.dart';
import '../models/order_model.dart';

class OrderRepositoryImpl implements OrderRepository {
  final Box<OrderModel> _box;
  final SupabaseClient? _supabase;

  OrderRepositoryImpl(this._box) : _supabase = SupabaseService().client;

  @override
  Future<List<Order>> getOrders() async {
    final localData = _box.values.map((e) => e.toEntity()).toList();
    _syncFromSupabase();
    return localData;
  }

  Future<void> _syncFromSupabase() async {
    if (_supabase == null) return;

    try {
      final response = await _supabase.from('orders').select();
      final List<dynamic> data = response as List<dynamic>;

      for (var item in data) {
        final model = OrderModel.fromJson(item);
        await _box.put(model.id, model);
      }
    } catch (e) {
      // Silent fail for offline support
    }
  }

  @override
  Future<Order?> getOrder(String id) async {
    final model = _box.get(id);
    return model?.toEntity();
  }

  @override
  Future<void> saveOrder(Order order) async {
    final model = OrderModel.fromEntity(order);

    await _box.put(order.id, model);

    if (_supabase != null) {
      try {
        await _supabase.from('orders').upsert(model.toJson());
      } catch (e) {
        // Queue for later sync
      }
    }
  }

  @override
  Future<void> deleteOrder(String id) async {
    await _box.delete(id);

    if (_supabase != null) {
      try {
        await _supabase.from('orders').delete().eq('id', id);
      } catch (e) {
        // Queue for later sync
      }
    }
  }

  @override
  Future<List<Order>> getOrdersByCustomer(String customerId) async {
    return _box.values
        .where((e) => e.customerId == customerId)
        .map((e) => e.toEntity())
        .toList();
  }

  @override
  Future<List<Order>> getOrdersByStatus(OrderStatus status) async {
    final statusString = status.name;
    return _box.values
        .where((e) => e.status == statusString)
        .map((e) => e.toEntity())
        .toList();
  }

  @override
  Future<List<Order>> getUpcomingOrders() async {
    final now = DateTime.now();
    return _box.values
        .where(
          (e) =>
              e.expectedCompletionDate != null &&
              e.expectedCompletionDate!.isAfter(now) &&
              e.status != 'delivered' &&
              e.status != 'cancelled',
        )
        .map((e) => e.toEntity())
        .toList();
  }

  @override
  Future<List<Order>> getOverdueOrders() async {
    final now = DateTime.now();
    return _box.values
        .where(
          (e) =>
              e.expectedCompletionDate != null &&
              e.expectedCompletionDate!.isBefore(now) &&
              e.status != 'delivered' &&
              e.status != 'cancelled',
        )
        .map((e) => e.toEntity())
        .toList();
  }

  @override
  Future<void> updateOrderStatus(String orderId, OrderStatus newStatus) async {
    final order = await getOrder(orderId);
    if (order == null) return;

    final updatedOrder = order.copyWith(
      status: newStatus,
      updatedAt: DateTime.now(),
    );

    await saveOrder(updatedOrder);
  }

  @override
  Future<Order?> getOrderById(String id) async {
    // Try local first
    final model = _box.get(id);
    if (model != null) {
      return model.toEntity();
    }

    // Try Supabase
    if (_supabase != null) {
      try {
        final response = await _supabase
            .from('orders')
            .select()
            .eq('id', id)
            .single();
        final model = OrderModel.fromJson(response);
        await _box.put(model.id, model);
        return model.toEntity();
      } catch (e) {
        return null;
      }
    }

    return null;
  }

  @override
  Future<List<Order>> getCustomerOrders(String userId) async {
    // First sync from Supabase
    if (_supabase != null) {
      try {
        // Get customer record for this user
        final customerResponse = await _supabase
            .from('customers')
            .select('id')
            .eq('user_id', userId);

        if (customerResponse.isNotEmpty) {
          final customerId = customerResponse[0]['id'];

          // Get orders for this customer
          final ordersResponse = await _supabase
              .from('orders')
              .select()
              .eq('customer_id', customerId)
              .order('created_at', ascending: false);

          final List<dynamic> data = ordersResponse as List<dynamic>;

          for (var item in data) {
            final model = OrderModel.fromJson(item);
            await _box.put(model.id, model);
          }
        }
      } catch (e) {
        // Silent fail for offline support
      }
    }

    // Return from local storage
    return _box.values.map((e) => e.toEntity()).toList();
  }
}
