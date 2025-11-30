import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:tailor_assistant/features/auth/presentation/providers/auth_provider.dart';
import 'package:tailor_assistant/features/orders/presentation/providers/order_provider.dart';
import 'package:tailor_assistant/features/orders/domain/entities/order.dart';
import 'package:tailor_assistant/features/appointments/presentation/providers/appointment_provider.dart';
import 'package:tailor_assistant/features/appointments/domain/entities/appointment.dart';
import 'package:tailor_assistant/core/theme/app_colors.dart';

class CustomerDashboardScreen extends ConsumerWidget {
  const CustomerDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authProvider);
    final userId = authState.user?.id;

    if (userId == null) {
      return const Scaffold(body: Center(child: Text('Please log in')));
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Dashboard'),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            onPressed: () => context.push('/notifications'),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          // Trigger rebuild
        },
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildWelcomeCard(context, authState.user?.email ?? 'Customer'),
              const SizedBox(height: 16),
              _buildStatsCards(context, ref, userId),
              const SizedBox(height: 24),
              _buildActiveOrders(context, ref, userId),
              const SizedBox(height: 24),
              _buildUpcomingAppointments(context, ref, userId),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildWelcomeCard(BuildContext context, String name) {
    return Card(
      color: AppColors.primary,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Welcome back!',
              style: TextStyle(color: Colors.white70, fontSize: 14),
            ),
            const SizedBox(height: 4),
            Text(
              name,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => context.push('/my-orders'),
                    icon: const Icon(Icons.shopping_bag),
                    label: const Text('My Orders'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: AppColors.primary,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatsCards(BuildContext context, WidgetRef ref, String userId) {
    return FutureBuilder<List<Order>>(
      future: ref.read(orderRepositoryProvider).getCustomerOrders(userId),
      builder: (context, snapshot) {
        final orders = snapshot.data ?? [];
        final activeOrders = orders
            .where(
              (o) =>
                  o.status != OrderStatus.delivered &&
                  o.status != OrderStatus.cancelled,
            )
            .length;
        final completedOrders = orders
            .where(
              (o) =>
                  o.status == OrderStatus.delivered ||
                  o.status == OrderStatus.completed,
            )
            .length;
        final pendingPayment = orders.fold<double>(
          0,
          (sum, order) => sum + order.balance,
        );

        return Row(
          children: [
            Expanded(
              child: _buildStatCard(
                'Active Orders',
                activeOrders.toString(),
                Icons.work_outline,
                Colors.blue,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildStatCard(
                'Completed',
                completedOrders.toString(),
                Icons.check_circle_outline,
                Colors.green,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildStatCard(
                'Balance',
                '₦${pendingPayment.toStringAsFixed(0)}',
                Icons.account_balance_wallet_outlined,
                Colors.orange,
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildStatCard(
    String label,
    String value,
    IconData icon,
    Color color,
  ) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Icon(icon, color: color, size: 32),
            const SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(fontSize: 12, color: Colors.grey[600]),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActiveOrders(
    BuildContext context,
    WidgetRef ref,
    String userId,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Active Orders',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            TextButton(
              onPressed: () => context.push('/my-orders'),
              child: const Text('View All'),
            ),
          ],
        ),
        const SizedBox(height: 8),
        FutureBuilder<List<Order>>(
          future: ref.read(orderRepositoryProvider).getCustomerOrders(userId),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            final orders = snapshot.data ?? [];
            final activeOrders = orders
                .where(
                  (o) =>
                      o.status != OrderStatus.delivered &&
                      o.status != OrderStatus.cancelled,
                )
                .take(3)
                .toList();

            if (activeOrders.isEmpty) {
              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Center(
                    child: Column(
                      children: [
                        Icon(
                          Icons.shopping_bag_outlined,
                          size: 48,
                          color: Colors.grey[400],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'No active orders',
                          style: TextStyle(color: Colors.grey[600]),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }

            return Column(
              children: activeOrders.map((order) {
                return Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: _getStatusColor(
                        order.status,
                      ).withOpacity(0.1),
                      child: Icon(
                        Icons.checkroom,
                        color: _getStatusColor(order.status),
                      ),
                    ),
                    title: Text(order.orderNumber ?? 'N/A'),
                    subtitle: Text(order.description),
                    trailing: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: _getStatusColor(
                              order.status,
                            ).withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            _getStatusLabel(order.status),
                            style: TextStyle(
                              fontSize: 10,
                              color: _getStatusColor(order.status),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    onTap: () => context.push('/order-tracking/${order.id}'),
                  ),
                );
              }).toList(),
            );
          },
        ),
      ],
    );
  }

  Widget _buildUpcomingAppointments(
    BuildContext context,
    WidgetRef ref,
    String userId,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Upcoming Appointments',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        FutureBuilder<List<Appointment>>(
          future: ref
              .read(appointmentRepositoryProvider)
              .getCustomerAppointments(userId),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            final appointments = snapshot.data ?? [];
            final upcoming = appointments
                .where(
                  (a) =>
                      a.appointmentDate.isAfter(DateTime.now()) &&
                      a.status != AppointmentStatus.cancelled,
                )
                .take(3)
                .toList();

            if (upcoming.isEmpty) {
              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Center(
                    child: Column(
                      children: [
                        Icon(
                          Icons.calendar_today_outlined,
                          size: 48,
                          color: Colors.grey[400],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'No upcoming appointments',
                          style: TextStyle(color: Colors.grey[600]),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }

            return Column(
              children: upcoming.map((appointment) {
                return Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: AppColors.primary.withOpacity(0.1),
                      child: const Icon(Icons.event, color: AppColors.primary),
                    ),
                    title: Text(
                      _getAppointmentTypeLabel(appointment.appointmentType),
                    ),
                    subtitle: Text(
                      '${_formatDate(appointment.appointmentDate)} at ${appointment.appointmentTime}',
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {
                      // Navigate to appointment details
                    },
                  ),
                );
              }).toList(),
            );
          },
        ),
      ],
    );
  }

  Color _getStatusColor(OrderStatus status) {
    switch (status) {
      case OrderStatus.pending:
        return Colors.orange;
      case OrderStatus.inProgress:
      case OrderStatus.cutting:
      case OrderStatus.sewing:
        return Colors.blue;
      case OrderStatus.readyForFitting:
        return Colors.purple;
      case OrderStatus.readyForPickup:
        return Colors.green;
      case OrderStatus.completed:
      case OrderStatus.delivered:
        return Colors.teal;
      default:
        return Colors.grey;
    }
  }

  String _getStatusLabel(OrderStatus status) {
    switch (status) {
      case OrderStatus.inProgress:
      case OrderStatus.cutting:
      case OrderStatus.sewing:
        return 'In Progress';
      case OrderStatus.readyForFitting:
        return 'Ready for Fitting';
      case OrderStatus.readyForPickup:
        return 'Ready';
      default:
        return status.toString().split('.').last;
    }
  }

  String _getAppointmentTypeLabel(AppointmentType type) {
    switch (type) {
      case AppointmentType.measurement:
        return 'Measurement';
      case AppointmentType.fitting:
        return 'Fitting';
      case AppointmentType.pickup:
        return 'Pickup';
      case AppointmentType.consultation:
        return 'Consultation';
      case AppointmentType.delivery:
        return 'Delivery';
    }
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}
