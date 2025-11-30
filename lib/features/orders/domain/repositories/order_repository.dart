import '../entities/order.dart';

abstract class OrderRepository {
  Future<List<Order>> getOrders();
  Future<Order?> getOrder(String id);
  Future<Order?> getOrderById(String id);
  Future<void> saveOrder(Order order);
  Future<void> deleteOrder(String id);
  Future<List<Order>> getOrdersByCustomer(String customerId);
  Future<List<Order>> getCustomerOrders(String userId);
  Future<List<Order>> getOrdersByStatus(OrderStatus status);
  Future<List<Order>> getUpcomingOrders();
  Future<List<Order>> getOverdueOrders();
  Future<void> updateOrderStatus(String orderId, OrderStatus newStatus);
}
