import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../orders/presentation/providers/order_provider.dart';

class CustomerOrdersTab extends ConsumerWidget {
  final String customerId;

  const CustomerOrdersTab({super.key, required this.customerId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ordersAsync = ref.watch(orderListProvider);

    return ordersAsync.when(
      data: (orders) {
        final customerOrders =
            orders.where((o) => o.customerId == customerId).toList()
              ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

        if (customerOrders.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.shopping_bag_outlined,
                  size: 64,
                  color: Colors.grey[400],
                ),
                const SizedBox(height: 16),
                Text(
                  'No orders yet',
                  style: TextStyle(color: Colors.grey[600]),
                ),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: customerOrders.length,
          itemBuilder: (context, index) {
            final order = customerOrders[index];
            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: _getStatusColor(
                    order.status.name,
                  ).withValues(alpha: 0.2),
                  child: Icon(
                    _getStatusIcon(order.status.name),
                    color: _getStatusColor(order.status.name),
                  ),
                ),
                title: Text(order.description),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(order.orderNumber ?? 'N/A'),
                    Text(DateFormat('MMM dd, yyyy').format(order.createdAt)),
                  ],
                ),
                trailing: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '₦${order.price.toStringAsFixed(0)}',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    if (order.balance > 0)
                      Text(
                        'Bal: ₦${order.balance.toStringAsFixed(0)}',
                        style: const TextStyle(color: Colors.red, fontSize: 12),
                      ),
                  ],
                ),
                onTap: () => context.push('/order/${order.id}'),
              ),
            );
          },
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('Error: $e')),
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'completed':
      case 'delivered':
        return Colors.green;
      case 'in_progress':
      case 'sewing':
        return Colors.blue;
      case 'cancelled':
        return Colors.red;
      default:
        return Colors.orange;
    }
  }

  IconData _getStatusIcon(String status) {
    switch (status) {
      case 'completed':
      case 'delivered':
        return Icons.check_circle;
      case 'in_progress':
        return Icons.construction;
      case 'cancelled':
        return Icons.cancel;
      default:
        return Icons.pending;
    }
  }
}
