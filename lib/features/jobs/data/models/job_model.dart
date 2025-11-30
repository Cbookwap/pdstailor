import 'package:hive/hive.dart';
import '../../domain/entities/job.dart';

part 'job_model.g.dart';

@HiveType(typeId: 2)
class JobModel extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String customerId;

  @HiveField(2)
  final String description;

  @HiveField(3)
  final String fabricType;

  @HiveField(4)
  final double price;

  @HiveField(5)
  final double deposit;

  @HiveField(6)
  final DateTime createdAt;

  @HiveField(7)
  final DateTime deliveryDate;

  @HiveField(8)
  final String status; // Store as string for simplicity or use HiveType for enum

  @HiveField(9)
  final List<String> images;

  @HiveField(10)
  final String? notes;

  JobModel({
    required this.id,
    required this.customerId,
    required this.description,
    required this.fabricType,
    required this.price,
    required this.deposit,
    required this.createdAt,
    required this.deliveryDate,
    required this.status,
    this.images = const [],
    this.notes,
  });

  factory JobModel.fromEntity(Job entity) {
    return JobModel(
      id: entity.id,
      customerId: entity.customerId,
      description: entity.description,
      fabricType: entity.fabricType,
      price: entity.price,
      deposit: entity.deposit,
      createdAt: entity.createdAt,
      deliveryDate: entity.deliveryDate,
      status: entity.status.name,
      images: entity.images,
      notes: entity.notes,
    );
  }

  Job toEntity() {
    return Job(
      id: id,
      customerId: customerId,
      description: description,
      fabricType: fabricType,
      price: price,
      deposit: deposit,
      createdAt: createdAt,
      deliveryDate: deliveryDate,
      status: JobStatus.values.firstWhere((e) => e.name == status, orElse: () => JobStatus.pending),
      images: images,
      notes: notes,
    );
  }

  factory JobModel.fromJson(Map<String, dynamic> json) {
    return JobModel(
      id: json['id'] ?? '',
      customerId: json['customer_id'] ?? '',
      description: json['description'] ?? '',
      fabricType: json['fabric_type'] ?? '',
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
      deposit: (json['deposit'] as num?)?.toDouble() ?? 0.0,
      createdAt: json['created_at'] != null 
          ? DateTime.parse(json['created_at']) 
          : DateTime.now(),
      deliveryDate: json['delivery_date'] != null 
          ? DateTime.parse(json['delivery_date']) 
          : DateTime.now(),
      status: json['status'] ?? 'pending',
      images: (json['images'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
      notes: json['notes'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'customer_id': customerId,
      'description': description,
      'fabric_type': fabricType,
      'price': price,
      'deposit': deposit,
      'created_at': createdAt.toIso8601String(),
      'delivery_date': deliveryDate.toIso8601String(),
      'status': status,
      'images': images,
      'notes': notes,
    };
  }
}
