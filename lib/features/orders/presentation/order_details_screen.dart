import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:tailor_assistant/features/orders/domain/entities/order.dart';
import 'package:tailor_assistant/features/orders/data/models/order_model.dart';
import 'package:tailor_assistant/features/orders/data/repositories/order_repository_impl.dart';

class OrderDetailsScreen extends ConsumerStatefulWidget {
  final String orderId;

  const OrderDetailsScreen({super.key, required this.orderId});

  @override
  ConsumerState<OrderDetailsScreen> createState() => _OrderDetailsScreenState();
}

class _OrderDetailsScreenState extends ConsumerState<OrderDetailsScreen> {
  Order? _order;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadOrder();
  }

  Future<void> _loadOrder() async {
    setState(() => _isLoading = true);

    try {
      final box = await Hive.openBox<OrderModel>('orders');
      final repository = OrderRepositoryImpl(box);
      final order = await repository.getOrder(widget.orderId);

      setState(() {
        _order = order;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _updateStatus(OrderStatus newStatus) async {
    if (_order == null) return;

    try {
      final box = await Hive.openBox<OrderModel>('orders');
      final repository = OrderRepositoryImpl(box);
      await repository.updateOrderStatus(widget.orderId, newStatus);

      await _loadOrder();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Status updated successfully')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error: ${e.toString()}')));
      }
    }
  }

  void _showStatusUpdateDialog() {
    if (_order == null) return;

    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Update Order Status',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            ...OrderStatus.values.map((status) {
              return ListTile(
                leading: Icon(
                  _order!.status == status
                      ? Icons.check_circle
                      : Icons.circle_outlined,
                  color: _order!.status == status ? Colors.green : null,
                ),
                title: Text(_getStatusLabel(status)),
                onTap: () {
                  Navigator.pop(context);
                  _updateStatus(status);
                },
              );
            }),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (_order == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Order Details')),
        body: const Center(child: Text('Order not found')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(_order!.orderNumber ?? 'Order Details'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () {
              // Navigate to edit order
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Edit order coming soon')),
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Status Card
            Card(
              color: _getStatusColor(_order!.status).withOpacity(0.1),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Current Status',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey.shade600,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _getStatusLabel(_order!.status),
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: _getStatusColor(_order!.status),
                          ),
                        ),
                      ],
                    ),
                    ElevatedButton.icon(
                      onPressed: _showStatusUpdateDialog,
                      icon: const Icon(Icons.update, size: 18),
                      label: const Text('Update'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _getStatusColor(_order!.status),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Description
            const Text(
              'Description',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(_order!.description, style: const TextStyle(fontSize: 16)),
            const SizedBox(height: 24),

            // Details Grid
            Row(
              children: [
                Expanded(
                  child: _DetailCard(
                    icon: Icons.category,
                    label: 'Category',
                    value: _order!.styleCategory ?? 'N/A',
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _DetailCard(
                    icon: Icons.flag,
                    label: 'Priority',
                    value: _order!.priority.name.toUpperCase(),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _DetailCard(
                    icon: Icons.attach_money,
                    label: 'Price',
                    value: '₦${_order!.price.toStringAsFixed(0)}',
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _DetailCard(
                    icon: Icons.account_balance_wallet,
                    label: 'Balance',
                    value: '₦${_order!.balance.toStringAsFixed(0)}',
                    valueColor: _order!.balance > 0 ? Colors.red : Colors.green,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Dates
            if (_order!.expectedCompletionDate != null) ...[
              _InfoRow(
                icon: Icons.calendar_today,
                label: 'Expected Completion',
                value:
                    '${_order!.expectedCompletionDate!.day}/${_order!.expectedCompletionDate!.month}/${_order!.expectedCompletionDate!.year}',
              ),
              const SizedBox(height: 12),
            ],

            // Fabric Info
            if (_order!.fabricType != null) ...[
              _InfoRow(
                icon: Icons.texture,
                label: 'Fabric Type',
                value: _order!.fabricType!,
              ),
              const SizedBox(height: 12),
            ],

            _InfoRow(
              icon: Icons.check_circle,
              label: 'Fabric Supplied',
              value: _order!.fabricSupplied ? 'Yes' : 'No',
            ),
            const SizedBox(height: 24),

            // Special Instructions
            if (_order!.specialInstructions != null &&
                _order!.specialInstructions!.isNotEmpty) ...[
              const Text(
                'Special Instructions',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.amber.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.amber.shade200),
                ),
                child: Text(_order!.specialInstructions!),
              ),
              const SizedBox(height: 24),
            ],

            // Notes
            if (_order!.notes != null && _order!.notes!.isNotEmpty) ...[
              const Text(
                'Notes',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(_order!.notes!),
              ),
              const SizedBox(height: 24),
            ],

            // Action Buttons
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      // Record payment
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Record payment coming soon'),
                        ),
                      );
                    },
                    icon: const Icon(Icons.payment),
                    label: const Text('Record Payment'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      // Schedule appointment
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Schedule appointment coming soon'),
                        ),
                      );
                    },
                    icon: const Icon(Icons.event),
                    label: const Text('Appointment'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _getStatusLabel(OrderStatus status) {
    switch (status) {
      case OrderStatus.pending:
        return 'Pending';
      case OrderStatus.quoteSent:
        return 'Quote Sent';
      case OrderStatus.accepted:
        return 'Accepted';
      case OrderStatus.inProgress:
        return 'In Progress';
      case OrderStatus.cutting:
        return 'Cutting';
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

  Color _getStatusColor(OrderStatus status) {
    switch (status) {
      case OrderStatus.pending:
      case OrderStatus.quoteSent:
        return Colors.orange;
      case OrderStatus.accepted:
      case OrderStatus.inProgress:
      case OrderStatus.cutting:
      case OrderStatus.sewing:
        return Colors.blue;
      case OrderStatus.readyForFitting:
      case OrderStatus.fittingScheduled:
        return Colors.purple;
      case OrderStatus.completed:
      case OrderStatus.readyForPickup:
        return Colors.green;
      case OrderStatus.delivered:
        return Colors.grey;
      case OrderStatus.cancelled:
        return Colors.red;
    }
  }
}

class _DetailCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color? valueColor;

  const _DetailCard({
    required this.icon,
    required this.label,
    required this.value,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: Colors.grey.shade600),
          const SizedBox(height: 8),
          Text(
            label,
            style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: valueColor,
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 20, color: Colors.grey.shade600),
        const SizedBox(width: 12),
        Text('$label:', style: TextStyle(color: Colors.grey.shade600)),
        const SizedBox(width: 8),
        Text(value, style: const TextStyle(fontWeight: FontWeight.w600)),
      ],
    );
  }
}
