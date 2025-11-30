import 'measurement.dart';

class Customer {
  final String id;
  final String name;
  final String phone;
  final String? email;
  final String gender;
  final String? notes;
  final double totalSpent;
  final double currentBalance;
  final DateTime createdAt;
  final List<Measurement> measurements;
  
  // New fields
  final String? profilePicturePath;
  final String? whatsappNumber;
  final String? address;
  final String? state;
  final String? country;
  final String? relationshipType; // e.g., 'spouse', 'child', 'parent', 'sibling'
  final String? relatedCustomerId;

  Customer({
    required this.id,
    required this.name,
    required this.phone,
    this.email,
    required this.gender,
    this.notes,
    this.totalSpent = 0.0,
    this.currentBalance = 0.0,
    required this.createdAt,
    this.measurements = const [],
    this.profilePicturePath,
    this.whatsappNumber,
    this.address,
    this.state,
    this.country,
    this.relationshipType,
    this.relatedCustomerId,
  });
}
