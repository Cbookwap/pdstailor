import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import 'package:tailor_assistant/features/jobs/domain/entities/job.dart';
import 'package:tailor_assistant/features/customer/presentation/providers/customer_provider.dart';
import 'package:tailor_assistant/features/jobs/presentation/providers/job_provider.dart';

class AddJobScreen extends ConsumerStatefulWidget {
  const AddJobScreen({super.key});

  @override
  ConsumerState<AddJobScreen> createState() => _AddJobScreenState();
}

class _AddJobScreenState extends ConsumerState<AddJobScreen> {
  final _formKey = GlobalKey<FormState>();
  final _descriptionController = TextEditingController();
  final _fabricTypeController = TextEditingController();
  final _priceController = TextEditingController();
  final _depositController = TextEditingController();
  final _notesController = TextEditingController();
  DateTime _deliveryDate = DateTime.now().add(const Duration(days: 7));
  String? _selectedCustomerId;

  @override
  void dispose() {
    _descriptionController.dispose();
    _fabricTypeController.dispose();
    _priceController.dispose();
    _depositController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _saveJob() {
    if (_formKey.currentState!.validate() && _selectedCustomerId != null) {
      final job = Job(
        id: const Uuid().v4(),
        customerId: _selectedCustomerId!,
        description: _descriptionController.text,
        fabricType: _fabricTypeController.text,
        price: double.tryParse(_priceController.text) ?? 0.0,
        deposit: double.tryParse(_depositController.text) ?? 0.0,
        createdAt: DateTime.now(),
        deliveryDate: _deliveryDate,
        status: JobStatus.pending,
        notes: _notesController.text,
      );

      ref.read(jobListProvider.notifier).addJob(job);
      context.pop();
    } else if (_selectedCustomerId == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Please select a customer')));
    }
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _deliveryDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) {
      setState(() => _deliveryDate = picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final customersAsync = ref.watch(customerListProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('New Job')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              customersAsync.when(
                data: (customers) => DropdownButtonFormField<String>(
                  initialValue: _selectedCustomerId,
                  decoration: const InputDecoration(
                    labelText: 'Customer',
                    prefixIcon: Icon(Icons.person),
                  ),
                  items: customers
                      .map(
                        (c) =>
                            DropdownMenuItem(value: c.id, child: Text(c.name)),
                      )
                      .toList(),
                  onChanged: (value) =>
                      setState(() => _selectedCustomerId = value),
                  validator: (value) =>
                      value == null ? 'Select a customer' : null,
                ),
                loading: () => const LinearProgressIndicator(),
                error: (_, __) => const Text('Error loading customers'),
              ),
              const SizedBox(height: 16),
              const SizedBox(height: 16),
              TextFormField(
                controller: _descriptionController,
                decoration: const InputDecoration(
                  labelText:
                      'Fabric Description (colour e.g blue senator material)',
                  prefixIcon: Icon(Icons.description),
                ),
                validator: (v) => v!.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _fabricTypeController,
                decoration: const InputDecoration(
                  labelText: 'Fabric Type',
                  prefixIcon: Icon(Icons.texture),
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _notesController,
                decoration: const InputDecoration(
                  labelText: 'Notes (Measurements, Style details, etc.)',
                  prefixIcon: Icon(Icons.note),
                  alignLabelWithHint: true,
                ),
                maxLines: 4,
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _priceController,
                      decoration: const InputDecoration(
                        labelText: 'Total Price (\u20a6)',
                        prefixIcon: Icon(Icons.payments),
                      ),
                      keyboardType: TextInputType.number,
                      validator: (v) => v!.isEmpty ? 'Required' : null,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: TextFormField(
                      controller: _depositController,
                      decoration: const InputDecoration(
                        labelText: 'Deposit (\u20a6)',
                        prefixIcon: Icon(Icons.account_balance_wallet),
                      ),
                      keyboardType: TextInputType.number,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              ListTile(
                title: const Text('Delivery Date'),
                subtitle: Text(DateFormat.yMMMd().format(_deliveryDate)),
                trailing: const Icon(Icons.calendar_today),
                onTap: _pickDate,
                shape: RoundedRectangleBorder(
                  side: BorderSide(color: Colors.grey.shade300),
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _saveJob,
                child: const Text('Create Job'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
