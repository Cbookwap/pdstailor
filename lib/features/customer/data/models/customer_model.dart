import 'package:hive/hive.dart';
import '../../domain/entities/customer.dart';
import 'measurement_model.dart';

part 'customer_model.g.dart';

@HiveType(typeId: 1)
class CustomerModel extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String name;

  @HiveField(2)
  final String phone;

  @HiveField(3)
  final String? email;

  @HiveField(4)
  final String gender;

  @HiveField(5)
  final String? notes;

  @HiveField(6)
  final double totalSpent;

  @HiveField(7)
  final double currentBalance;

  @HiveField(8)
  final DateTime createdAt;

  @HiveField(9)
  final List<MeasurementModel> measurements;

  // New fields
  @HiveField(10)
  final String? profilePicturePath;

  @HiveField(11)
  final String? whatsappNumber;

  @HiveField(12)
  final String? address;

  @HiveField(13)
  final String? state;

  @HiveField(14)
  final String? country;

  @HiveField(15)
  final String? relationshipType;

  @HiveField(16)
  final String? relatedCustomerId;

  CustomerModel({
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

  factory CustomerModel.fromEntity(Customer entity) {
    return CustomerModel(
      id: entity.id,
      name: entity.name,
      phone: entity.phone,
      email: entity.email,
      gender: entity.gender,
      notes: entity.notes,
      totalSpent: entity.totalSpent,
      currentBalance: entity.currentBalance,
      createdAt: entity.createdAt,
      measurements: entity.measurements.map((e) => MeasurementModel.fromEntity(e)).toList(),
      profilePicturePath: entity.profilePicturePath,
      whatsappNumber: entity.whatsappNumber,
      address: entity.address,
      state: entity.state,
      country: entity.country,
      relationshipType: entity.relationshipType,
      relatedCustomerId: entity.relatedCustomerId,
    );
  }

  Customer toEntity() {
    return Customer(
      id: id,
      name: name,
      phone: phone,
      email: email,
      gender: gender,
      notes: notes,
      totalSpent: totalSpent,
      currentBalance: currentBalance,
      createdAt: createdAt,
      measurements: measurements.map((e) => e.toEntity()).toList(),
      profilePicturePath: profilePicturePath,
      whatsappNumber: whatsappNumber,
      address: address,
      state: state,
      country: country,
      relationshipType: relationshipType,
      relatedCustomerId: relatedCustomerId,
    );
  }

  factory CustomerModel.fromJson(Map<String, dynamic> json) {
    return CustomerModel(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      phone: json['phone'] ?? '',
      email: json['email'],
      gender: json['gender'] ?? 'Female',
      notes: json['notes'],
      totalSpent: (json['total_spent'] as num?)?.toDouble() ?? 0.0,
      currentBalance: (json['current_balance'] as num?)?.toDouble() ?? 0.0,
      createdAt: json['created_at'] != null 
          ? DateTime.parse(json['created_at']) 
          : DateTime.now(),
      measurements: (json['measurements'] as List<dynamic>?)
              ?.map((e) => MeasurementModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      profilePicturePath: json['profile_picture_path'],
      whatsappNumber: json['whatsapp_number'],
      address: json['address'],
      state: json['state'],
      country: json['country'],
      relationshipType: json['relationship_type'],
      relatedCustomerId: json['related_customer_id'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'phone': phone,
      'email': email,
      'gender': gender,
      'notes': notes,
      'total_spent': totalSpent,
      'current_balance': currentBalance,
      'created_at': createdAt.toIso8601String(),
      'measurements': measurements.map((e) => e.toJson()).toList(),
      'profile_picture_path': profilePicturePath,
      'whatsapp_number': whatsappNumber,
      'address': address,
      'state': state,
      'country': country,
      'relationship_type': relationshipType,
      'related_customer_id': relatedCustomerId,
    };
  }
}
