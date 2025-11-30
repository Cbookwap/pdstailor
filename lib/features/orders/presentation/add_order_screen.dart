import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../domain/entities/order.dart';
import '../../data/models/order_model.dart';
import '../../data/repositories/order_repository_impl.dart';
import '../../../customer/domain/entities/customer.dart';

class AddOrderScreen extends ConsumerStatefulWidget {
  final Customer customer;

  const AddOrderScreen({super.key, required this.customer});

  @override
  ConsumerState<AddOrderScreen> createState() => _AddOrderScreenState();
}

class _AddOrderScreenState extends ConsumerState<AddOrderScreen> {
  final _formKey = GlobalKey<FormState>();
  final _descriptionController = TextEditingController();
  final _fabricTypeController = TextEditingController();
  final _priceController = TextEditingController();
  final _depositController = TextEditingController();
  final _notesController = TextEditingController();
  final _specialInstructionsController = TextEditingController();

  String? _selectedStyleCategory;
  OrderPriority _selectedPriority = OrderPriority.normal;
  bool _fabricSupplied = false;
  DateTime? _expectedCompletionDate;
  bool _isLoading = false;

  final List<String> _styleCategories = [
    'Ankara',
    'Lace',
    'Asoebi',
    'Senator',
    'Kaftan',
    'Gown',
    'Suit',
    'Native Wear',
    'Agbada',
    'Other',
  ];

  @override
  void dispose() {
    _descriptionController.dispose();
    _fabricTypeController.dispose();
    _priceController.dispose();
    _depositController.dispose();
    _notesController.dispose();
    _specialInstructionsController.dispose();
    super.dispose();
  }

  Future<void> _saveOrder() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final order = Order(
        id: const Uuid().v4(),
        customerId: widget.customer.id,
        description: _descriptionController.text.trim(),
        styleCategory: _selectedStyleCategory,
        fabricType: _fabricTypeController.text.trim(),
        fabricSupplied: _fabricSupplied,
        price: double.parse(_priceController.text),
        deposit: double.parse(
          _depositController.text.isEmpty ? '0' : _depositController.text,
        ),
        priority: _selectedPriority,
        expectedCompletionDate: _expectedCompletionDate,
        notes: _notesController.text.trim(),
        specialInstructions: _specialInstructionsController.text.trim(),
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      final box = await Hive.openBox<OrderModel>('orders');
      final repository = OrderRepositoryImpl(box);
      await repository.saveOrder(order);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Order created successfully!')),
        );
        context.pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error: ${e.toString()}')));
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('New Order')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Customer Info Card
            Card(
              child: ListTile(
                leading: CircleAvatar(
                  child: Text(widget.customer.name[0].toUpperCase()),
                ),
                title: Text(widget.customer.name),
                subtitle: Text(widget.customer.phone),
              ),
            ),
            const SizedBox(height: 24),

            // Description
            TextFormField(
              controller: _descriptionController,
              decoration: const InputDecoration(
                labelText: 'Description *',
                hintText: 'e.g., Blue Senator with gold embroidery',
                border: OutlineInputBorder(),
              ),
              maxLines: 2,
              validator: (value) =>
                  value?.trim().isEmpty ?? true ? 'Required' : null,
            ),
            const SizedBox(height: 16),

            // Style Category
            DropdownButtonFormField<String>(
              initialValue: _selectedStyleCategory,
              decoration: const InputDecoration(
                labelText: 'Style Category',
                border: OutlineInputBorder(),
              ),
              items: _styleCategories.map((category) {
                return DropdownMenuItem(value: category, child: Text(category));
              }).toList(),
              onChanged: (value) =>
                  setState(() => _selectedStyleCategory = value),
            ),
            const SizedBox(height: 16),

            // Fabric Type
            TextFormField(
              controller: _fabricTypeController,
              decoration: const InputDecoration(
                labelText: 'Fabric Type',
                hintText: 'e.g., Lace, Cotton, Silk',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),

            // Fabric Supplied Checkbox
            CheckboxListTile(
              title: const Text('Fabric Supplied by Customer'),
              value: _fabricSupplied,
              onChanged: (value) =>
                  setState(() => _fabricSupplied = value ?? false),
              contentPadding: EdgeInsets.zero,
            ),
            const SizedBox(height: 16),

            // Price and Deposit
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _priceController,
                    decoration: const InputDecoration(
                      labelText: 'Price *',
                      prefixText: '₦ ',
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: TextInputType.number,
                    validator: (value) {
                      if (value?.trim().isEmpty ?? true) return 'Required';
                      if (double.tryParse(value!) == null) return 'Invalid';
                      return null;
                    },
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: TextFormField(
                    controller: _depositController,
                    decoration: const InputDecoration(
                      labelText: 'Deposit',
                      prefixText: '₦ ',
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: TextInputType.number,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Priority
            DropdownButtonFormField<OrderPriority>(
              initialValue: _selectedPriority,
              decoration: const InputDecoration(
                labelText: 'Priority',
                border: OutlineInputBorder(),
              ),
              items: OrderPriority.values.map((priority) {
                return DropdownMenuItem(
                  value: priority,
                  child: Text(priority.name.toUpperCase()),
                );
              }).toList(),
              onChanged: (value) => setState(() => _selectedPriority = value!),
            ),
            const SizedBox(height: 16),

            // Expected Completion Date
            ListTile(
              title: const Text('Expected Completion Date'),
              subtitle: Text(
                _expectedCompletionDate != null
                    ? '${_expectedCompletionDate!.day}/${_expectedCompletionDate!.month}/${_expectedCompletionDate!.year}'
                    : 'Not set',
              ),
              trailing: const Icon(Icons.calendar_today),
              onTap: () async {
                final date = await showDatePicker(
                  context: context,
                  initialDate: DateTime.now().add(const Duration(days: 7)),
                  firstDate: DateTime.now(),
                  lastDate: DateTime.now().add(const Duration(days: 365)),
                );
                if (date != null) {
                  setState(() => _expectedCompletionDate = date);
                }
              },
              contentPadding: EdgeInsets.zero,
            ),
            const SizedBox(height: 16),

            // Special Instructions
            TextFormField(
              controller: _specialInstructionsController,
              decoration: const InputDecoration(
                labelText: 'Special Instructions',
                hintText: 'Any specific requirements...',
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
            ),
            const SizedBox(height: 16),

            // Notes
            TextFormField(
              controller: _notesController,
              decoration: const InputDecoration(
                labelText: 'Notes',
                hintText: 'Internal notes...',
                border: OutlineInputBorder(),
              ),
              maxLines: 2,
            ),
            const SizedBox(height: 32),

            // Save Button
            ElevatedButton(
              onPressed: _isLoading ? null : _saveOrder,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: _isLoading
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Create Order', style: TextStyle(fontSize: 16)),
            ),
          ],
        ),
      ),
    );
  }
}
