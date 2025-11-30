import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tailor_assistant/features/orders/domain/entities/order.dart';
import 'package:tailor_assistant/features/orders/presentation/providers/order_provider.dart';
import 'package:tailor_assistant/core/theme/app_colors.dart';

class OrderTrackingScreen extends ConsumerWidget {
  final String orderId;

  const OrderTrackingScreen({super.key, required this.orderId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('Order Tracking'), elevation: 0),
      body: FutureBuilder<Order?>(
        future: ref.read(orderRepositoryProvider).getOrderById(orderId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError || !snapshot.hasData) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 64, color: Colors.red),
                  const SizedBox(height: 16),
                  Text('Error loading order: ${snapshot.error}'),
                ],
              ),
            );
          }

          final order = snapshot.data!;
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildOrderHeader(order),
                const SizedBox(height: 24),
                _buildTimeline(order),
                const SizedBox(height: 24),
                _buildOrderDetails(order),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildOrderHeader(Order order) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  order.orderNumber ?? 'N/A',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                _buildCurrentStatusBadge(order.status),
              ],
            ),
            const SizedBox(height: 8),
            Text(order.description, style: const TextStyle(fontSize: 16)),
            if (order.styleCategory != null) ...[
              const SizedBox(height: 4),
              Text(
                order.styleCategory!,
                style: TextStyle(fontSize: 14, color: Colors.grey[600]),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildCurrentStatusBadge(OrderStatus status) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: _getStatusColor(status).withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _getStatusColor(status).withOpacity(0.3)),
      ),
      child: Text(
        _getStatusLabel(status),
        style: TextStyle(
          color: _getStatusColor(status),
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildTimeline(Order order) {
    final statuses = _getOrderStatuses();
    final currentIndex = statuses.indexOf(order.status);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Order Progress',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            ...List.generate(statuses.length, (index) {
              final status = statuses[index];
              final isCompleted = index <= currentIndex;
              final isCurrent = index == currentIndex;

              return _buildTimelineItem(
                status: status,
                isCompleted: isCompleted,
                isCurrent: isCurrent,
                isLast: index == statuses.length - 1,
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildTimelineItem({
    required OrderStatus status,
    required bool isCompleted,
    required bool isCurrent,
    required bool isLast,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isCompleted ? AppColors.primary : Colors.grey[300],
                border: Border.all(
                  color: isCurrent ? AppColors.primary : Colors.grey[400]!,
                  width: isCurrent ? 3 : 1,
                ),
              ),
              child: isCompleted
                  ? const Icon(Icons.check, color: Colors.white, size: 18)
                  : null,
            ),
            if (!isLast)
              Container(
                width: 2,
                height: 40,
                color: isCompleted ? AppColors.primary : Colors.grey[300],
              ),
          ],
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(bottom: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _getStatusLabel(status),
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: isCurrent ? FontWeight.bold : FontWeight.normal,
                    color: isCompleted ? Colors.black : Colors.grey[600],
                  ),
                ),
                Text(
                  _getStatusDescription(status),
                  style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildOrderDetails(Order order) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Order Details',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            _buildDetailRow(
              'Total Amount',
              '₦${order.price.toStringAsFixed(2)}',
            ),
            _buildDetailRow(
              'Deposit Paid',
              '₦${order.deposit.toStringAsFixed(2)}',
            ),
            _buildDetailRow(
              'Balance',
              '₦${order.balance.toStringAsFixed(2)}',
              valueColor: order.balance > 0 ? Colors.orange : Colors.green,
            ),
            if (order.expectedCompletionDate != null)
              _buildDetailRow(
                'Expected Completion',
                _formatDate(order.expectedCompletionDate!),
                valueColor: order.isOverdue ? Colors.red : null,
              ),
            if (order.fabricType != null)
              _buildDetailRow('Fabric Type', order.fabricType!),
            if (order.specialInstructions != null) ...[
              const Divider(height: 24),
              const Text(
                'Special Instructions',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              Text(
                order.specialInstructions!,
                style: TextStyle(fontSize: 14, color: Colors.grey[700]),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, {Color? valueColor}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(fontSize: 14, color: Colors.grey[600])),
          Text(
            value,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: valueColor,
            ),
          ),
        ],
      ),
    );
  }

  List<OrderStatus> _getOrderStatuses() {
    return [
      OrderStatus.pending,
      OrderStatus.accepted,
      OrderStatus.inProgress,
      OrderStatus.cutting,
      OrderStatus.sewing,
      OrderStatus.readyForFitting,
      OrderStatus.completed,
      OrderStatus.readyForPickup,
      OrderStatus.delivered,
    ];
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
      case OrderStatus.cancelled:
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  String _getStatusLabel(OrderStatus status) {
    switch (status) {
      case OrderStatus.pending:
        return 'Order Received';
      case OrderStatus.quoteSent:
        return 'Quote Sent';
      case OrderStatus.accepted:
        return 'Order Accepted';
      case OrderStatus.inProgress:
        return 'In Progress';
      case OrderStatus.cutting:
        return 'Cutting Fabric';
      case OrderStatus.sewing:
        return 'Sewing';
      case OrderStatus.readyForFitting:
        return 'Ready for Fitting';
      case OrderStatus.fittingScheduled:
        return 'Fitting Scheduled';
      case OrderStatus.completed:
        return 'Completed';
      case OrderStatus.readyForPickup:
        return 'Ready for Pickup';
      case OrderStatus.delivered:
        return 'Delivered';
      case OrderStatus.cancelled:
        return 'Cancelled';
    }
  }

  String _getStatusDescription(OrderStatus status) {
    switch (status) {
      case OrderStatus.pending:
        return 'Your order has been received';
      case OrderStatus.accepted:
        return 'Tailor has accepted your order';
      case OrderStatus.inProgress:
        return 'Work has started on your order';
      case OrderStatus.cutting:
        return 'Fabric is being cut';
      case OrderStatus.sewing:
        return 'Your garment is being sewn';
      case OrderStatus.readyForFitting:
        return 'Ready for fitting appointment';
      case OrderStatus.completed:
        return 'Your order is complete';
      case OrderStatus.readyForPickup:
        return 'Ready to be picked up';
      case OrderStatus.delivered:
        return 'Order has been delivered';
      default:
        return '';
    }
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}
