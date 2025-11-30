import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../orders/presentation/providers/order_provider.dart';
import '../../../payments/presentation/providers/payment_provider.dart';
import '../../../appointments/presentation/providers/appointment_provider.dart';
import '../../../customer/presentation/providers/customer_provider.dart';

class DashboardStats {
  final int activeOrders;
  final int totalCustomers;
  final int completedToday;
  final double totalRevenue;
  final double pendingPayments;
  final int upcomingAppointments;

  DashboardStats({
    required this.activeOrders,
    required this.totalCustomers,
    required this.completedToday,
    required this.totalRevenue,
    required this.pendingPayments,
    required this.upcomingAppointments,
  });
}

final dashboardStatsProvider = FutureProvider<DashboardStats>((ref) async {
  final ordersAsync = ref.watch(orderListProvider);
  final customersAsync = ref.watch(customerListProvider);
  final paymentsAsync = ref.watch(paymentListProvider);
  final appointmentsAsync = ref.watch(appointmentListProvider);

  return await ordersAsync.when(
    data: (orders) async {
      final today = DateTime.now();
      final todayStart = DateTime(today.year, today.month, today.day);
      final todayEnd = todayStart.add(const Duration(days: 1));

      // Active orders (not completed or delivered)
      final activeOrders = orders
          .where(
            (o) =>
                o.status != 'completed' &&
                o.status != 'delivered' &&
                o.status != 'cancelled',
          )
          .length;

      // Completed today
      final completedToday = orders
          .where(
            (o) =>
                (o.status == 'completed' || o.status == 'delivered') &&
                o.actualCompletionDate != null &&
                o.actualCompletionDate!.isAfter(todayStart) &&
                o.actualCompletionDate!.isBefore(todayEnd),
          )
          .length;

      // Total revenue from completed orders
      final totalRevenue = orders
          .where((o) => o.status == 'completed' || o.status == 'delivered')
          .fold<double>(0, (sum, order) => sum + order.price);

      // Pending payments (balance remaining)
      final pendingPayments = orders
          .where((o) => o.status != 'cancelled')
          .fold<double>(0, (sum, order) => sum + order.balance);

      // Total customers
      final totalCustomers = customersAsync.when(
        data: (customers) => customers.length,
        loading: () => 0,
        error: (_, __) => 0,
      );

      // Upcoming appointments (next 7 days)
      final upcomingAppointments = appointmentsAsync.when(
        data: (appointments) {
          final nextWeek = today.add(const Duration(days: 7));
          return appointments
              .where(
                (a) =>
                    a.appointmentDate.isAfter(today) &&
                    a.appointmentDate.isBefore(nextWeek) &&
                    a.status != 'cancelled' &&
                    a.status != 'completed',
              )
              .length;
        },
        loading: () => 0,
        error: (_, __) => 0,
      );

      return DashboardStats(
        activeOrders: activeOrders,
        totalCustomers: totalCustomers,
        completedToday: completedToday,
        totalRevenue: totalRevenue,
        pendingPayments: pendingPayments,
        upcomingAppointments: upcomingAppointments,
      );
    },
    loading: () => DashboardStats(
      activeOrders: 0,
      totalCustomers: 0,
      completedToday: 0,
      totalRevenue: 0,
      pendingPayments: 0,
      upcomingAppointments: 0,
    ),
    error: (_, __) => DashboardStats(
      activeOrders: 0,
      totalCustomers: 0,
      completedToday: 0,
      totalRevenue: 0,
      pendingPayments: 0,
      upcomingAppointments: 0,
    ),
  );
});
