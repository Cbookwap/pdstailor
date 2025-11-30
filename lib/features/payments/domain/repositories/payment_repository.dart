import '../entities/payment.dart';

abstract class PaymentRepository {
  Future<List<Payment>> getPayments();
  Future<Payment?> getPayment(String id);
  Future<void> savePayment(Payment payment);
  Future<void> deletePayment(String id);
  Future<List<Payment>> getPaymentsByOrder(String orderId);
  Future<List<Payment>> getPaymentsByCustomer(String customerId);
  Future<double> getTotalRevenue();
  Future<double> getRevenueByDateRange(DateTime start, DateTime end);
}
