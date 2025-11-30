import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tailor_assistant/core/services/storage_service.dart';
import '../../data/repositories/order_repository_impl.dart';
import '../../domain/entities/order.dart';
import '../../domain/repositories/order_repository.dart';

final orderRepositoryProvider = Provider<OrderRepository>((ref) {
  final box = ref.watch(orderBoxProvider);
  return OrderRepositoryImpl(box);
});

final orderListProvider =
    StateNotifierProvider<OrderListController, AsyncValue<List<Order>>>((ref) {
      final repository = ref.watch(orderRepositoryProvider);
      return OrderListController(repository);
    });

class OrderListController extends StateNotifier<AsyncValue<List<Order>>> {
  final OrderRepository _repository;

  OrderListController(this._repository) : super(const AsyncValue.loading()) {
    loadOrders();
  }

  Future<void> loadOrders() async {
    try {
      final orders = await _repository.getOrders();
      state = AsyncValue.data(orders);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> addOrder(Order order) async {
    try {
      await _repository.saveOrder(order);
      await loadOrders();
    } catch (e) {
      rethrow;
    }
  }

  Future<void> updateOrder(Order order) async {
    try {
      await _repository.saveOrder(order);
      await loadOrders();
    } catch (e) {
      rethrow;
    }
  }

  Future<void> deleteOrder(String id) async {
    try {
      await _repository.deleteOrder(id);
      await loadOrders();
    } catch (e) {
      rethrow;
    }
  }
}
