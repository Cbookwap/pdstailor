import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';
import 'package:tailor_assistant/features/customer/domain/entities/customer.dart';
import 'package:tailor_assistant/features/customer/domain/entities/measurement.dart';
import 'package:tailor_assistant/features/customer/presentation/providers/customer_provider.dart';
import 'package:tailor_assistant/features/customer/presentation/widgets/measurement_form.dart';
import 'package:tailor_assistant/features/customer/presentation/widgets/profile_picture_widget.dart';
import 'package:tailor_assistant/features/customer/presentation/widgets/relationship_picker.dart';

class AddCustomerScreen extends ConsumerStatefulWidget {
  const AddCustomerScreen({super.key});

  @override
  ConsumerState<AddCustomerScreen> createState() => _AddCustomerScreenState();
}

class _AddCustomerScreenState extends ConsumerState<AddCustomerScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _whatsappController = TextEditingController();
  final _emailController = TextEditingController();
  final _addressController = TextEditingController();
  final _notesController = TextEditingController();

  String _gender = 'Female';
  String? _profilePicture;
  String? _state;
  final String _country = 'Nigeria';
  String? _relationshipType;

  Map<String, double> _currentMeasurements = {};

  final List<String> _nigerianStates = [
    'Abia',
    'Adamawa',
    'Akwa Ibom',
    'Anambra',
    'Bauchi',
    'Bayelsa',
    'Benue',
    'Borno',
    'Cross River',
    'Delta',
    'Ebonyi',
    'Edo',
    'Ekiti',
    'Enugu',
    'Gombe',
    'Imo',
    'Jigawa',
    'Kaduna',
    'Kano',
    'Katsina',
    'Kebbi',
    'Kogi',
    'Kwara',
    'Lagos',
    'Nasarawa',
    'Niger',
    'Ogun',
    'Ondo',
    'Osun',
    'Oyo',
    'Plateau',
    'Rivers',
    'Sokoto',
    'Taraba',
    'Yobe',
    'Zamfara',
    'FCT',
  ];

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _whatsappController.dispose();
    _emailController.dispose();
    _addressController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _saveCustomer() {
    if (_formKey.currentState!.validate()) {
      final now = DateTime.now();
      final measurement = Measurement(
        id: const Uuid().v4(),
        name: 'Initial Measurement',
        values: _currentMeasurements,
        createdAt: now,
        updatedAt: now,
      );

      final customer = Customer(
        id: const Uuid().v4(),
        name: _nameController.text,
        phone: _phoneController.text,
        whatsappNumber: _whatsappController.text.isEmpty
            ? null
            : _whatsappController.text,
        email: _emailController.text.isEmpty ? null : _emailController.text,
        gender: _gender,
        address: _addressController.text.isEmpty
            ? null
            : _addressController.text,
        state: _state,
        country: _country,
        notes: _notesController.text.isEmpty ? null : _notesController.text,
        createdAt: DateTime.now(),
        measurements: _currentMeasurements.isNotEmpty ? [measurement] : [],
        profilePicturePath: _profilePicture,
        relationshipType: _relationshipType,
      );

      ref.read(customerListProvider.notifier).addCustomer(customer);
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add Customer')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Profile Picture
              ProfilePictureWidget(
                initialImagePath: _profilePicture,
                onImageSelected: (path) =>
                    setState(() => _profilePicture = path),
              ),
              const SizedBox(height: 24),

              // Basic Info Section
              const Text(
                'Basic Information',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Full Name',
                  prefixIcon: Icon(Icons.person),
                ),
                validator: (value) => value == null || value.isEmpty
                    ? 'Please enter a name'
                    : null,
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _phoneController,
                decoration: const InputDecoration(
                  labelText: 'Phone Number',
                  prefixIcon: Icon(Icons.phone),
                ),
                keyboardType: TextInputType.phone,
                validator: (value) => value == null || value.isEmpty
                    ? 'Please enter a phone number'
                    : null,
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _whatsappController,
                decoration: const InputDecoration(
                  labelText: 'WhatsApp Number (Optional)',
                  prefixIcon: Icon(Icons.chat, color: Colors.green),
                ),
                keyboardType: TextInputType.phone,
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _emailController,
                decoration: const InputDecoration(
                  labelText: 'Email (Optional)',
                  prefixIcon: Icon(Icons.email),
                ),
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: 16),

              DropdownButtonFormField<String>(
                initialValue: _gender,
                decoration: const InputDecoration(
                  labelText: 'Gender',
                  prefixIcon: Icon(Icons.people),
                ),
                items: ['Female', 'Male', 'Child']
                    .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                    .toList(),
                onChanged: (value) => setState(() => _gender = value!),
              ),

              const SizedBox(height: 24),

              // Address Section
              const Text(
                'Address Information',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _addressController,
                decoration: const InputDecoration(
                  labelText: 'Street Address (Optional)',
                  prefixIcon: Icon(Icons.home),
                ),
                maxLines: 2,
              ),
              const SizedBox(height: 16),

              DropdownButtonFormField<String>(
                initialValue: _state,
                decoration: const InputDecoration(
                  labelText: 'State (Optional)',
                  prefixIcon: Icon(Icons.location_city),
                ),
                items: _nigerianStates
                    .map(
                      (state) =>
                          DropdownMenuItem(value: state, child: Text(state)),
                    )
                    .toList(),
                onChanged: (value) => setState(() => _state = value),
              ),
              const SizedBox(height: 16),

              TextFormField(
                initialValue: _country,
                decoration: const InputDecoration(
                  labelText: 'Country',
                  prefixIcon: Icon(Icons.public),
                ),
                enabled: false,
              ),

              const SizedBox(height: 24),

              // Relationship Section
              RelationshipPicker(
                selectedType: _relationshipType,
                onChanged: (type) => setState(() => _relationshipType = type),
              ),

              const SizedBox(height: 24),

              // Notes
              TextFormField(
                controller: _notesController,
                decoration: const InputDecoration(
                  labelText: 'Notes (Optional)',
                  prefixIcon: Icon(Icons.note),
                ),
                maxLines: 3,
              ),

              const SizedBox(height: 24),
              const Divider(),
              const SizedBox(height: 16),

              // Measurements Section
              const Text(
                'Measurements',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),

              MeasurementForm(
                gender: _gender,
                onChanged: (values) {
                  _currentMeasurements = values;
                },
              ),

              const SizedBox(height: 24),

              ElevatedButton(
                onPressed: _saveCustomer,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: const Text(
                  'Save Customer',
                  style: TextStyle(fontSize: 16),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
