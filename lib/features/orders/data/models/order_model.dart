import 'package:hive/hive.dart';
import '../../domain/entities/order.dart';

part 'order_model.g.dart';

@HiveType(typeId: 10)
class OrderModel extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String? orderNumber;

  @HiveField(2)
  final String? tailorId;

  @HiveField(3)
  final String customerId;

  @HiveField(4)
  final String description;

  @HiveField(5)
  final String? styleCategory;

  @HiveField(6)
  final String? fabricType;

  @HiveField(7)
  final bool fabricSupplied;

  @HiveField(8)
  final double price;

  @HiveField(9)
  final double deposit;

  @HiveField(10)
  final String status;

  @HiveField(11)
  final String priority;

  @HiveField(12)
  final DateTime? expectedCompletionDate;

  @HiveField(13)
  final DateTime? actualCompletionDate;

  @HiveField(14)
  final DateTime? deliveryDate;

  @HiveField(15)
  final String? notes;

  @HiveField(16)
  final String? specialInstructions;

  @HiveField(17)
  final List<String> images;

  @HiveField(18)
  final DateTime createdAt;

  @HiveField(19)
  final DateTime updatedAt;

  OrderModel({
    required this.id,
    this.orderNumber,
    this.tailorId,
    required this.customerId,
    required this.description,
    this.styleCategory,
    this.fabricType,
    this.fabricSupplied = false,
    required this.price,
    this.deposit = 0.0,
    this.status = 'pending',
    this.priority = 'normal',
    this.expectedCompletionDate,
    this.actualCompletionDate,
    this.deliveryDate,
    this.notes,
    this.specialInstructions,
    this.images = const [],
    required this.createdAt,
    required this.updatedAt,
  });

  Order toEntity() {
    return Order(
      id: id,
      orderNumber: orderNumber,
      tailorId: tailorId,
      customerId: customerId,
      description: description,
      styleCategory: styleCategory,
      fabricType: fabricType,
      fabricSupplied: fabricSupplied,
      price: price,
      deposit: deposit,
      status: _parseOrderStatus(status),
      priority: _parseOrderPriority(priority),
      expectedCompletionDate: expectedCompletionDate,
      actualCompletionDate: actualCompletionDate,
      deliveryDate: deliveryDate,
      notes: notes,
      specialInstructions: specialInstructions,
      images: images,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }

  factory OrderModel.fromEntity(Order order) {
    return OrderModel(
      id: order.id,
      orderNumber: order.orderNumber,
      tailorId: order.tailorId,
      customerId: order.customerId,
      description: order.description,
      styleCategory: order.styleCategory,
      fabricType: order.fabricType,
      fabricSupplied: order.fabricSupplied,
      price: order.price,
      deposit: order.deposit,
      status: _orderStatusToString(order.status),
      priority: _orderPriorityToString(order.priority),
      expectedCompletionDate: order.expectedCompletionDate,
      actualCompletionDate: order.actualCompletionDate,
      deliveryDate: order.deliveryDate,
      notes: order.notes,
      specialInstructions: order.specialInstructions,
      images: order.images,
      createdAt: order.createdAt,
      updatedAt: order.updatedAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'order_number': orderNumber,
      'tailor_id': tailorId,
      'customer_id': customerId,
      'description': description,
      'style_category': styleCategory,
      'fabric_type': fabricType,
      'fabric_supplied': fabricSupplied,
      'price': price,
      'deposit': deposit,
      'status': status,
      'priority': priority,
      'expected_completion_date': expectedCompletionDate?.toIso8601String(),
      'actual_completion_date': actualCompletionDate?.toIso8601String(),
      'delivery_date': deliveryDate?.toIso8601String(),
      'notes': notes,
      'special_instructions': specialInstructions,
      'images': images,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    return OrderModel(
      id: json['id'],
      orderNumber: json['order_number'],
      tailorId: json['tailor_id'],
      customerId: json['customer_id'],
      description: json['description'],
      styleCategory: json['style_category'],
      fabricType: json['fabric_type'],
      fabricSupplied: json['fabric_supplied'] ?? false,
      price: (json['price'] as num).toDouble(),
      deposit: (json['deposit'] as num?)?.toDouble() ?? 0.0,
      status: json['status'] ?? 'pending',
      priority: json['priority'] ?? 'normal',
      expectedCompletionDate: json['expected_completion_date'] != null
          ? DateTime.parse(json['expected_completion_date'])
          : null,
      actualCompletionDate: json['actual_completion_date'] != null
          ? DateTime.parse(json['actual_completion_date'])
          : null,
      deliveryDate: json['delivery_date'] != null
          ? DateTime.parse(json['delivery_date'])
          : null,
      notes: json['notes'],
      specialInstructions: json['special_instructions'],
      images: json['images'] != null ? List<String>.from(json['images']) : [],
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
    );
  }

  static OrderStatus _parseOrderStatus(String status) {
    switch (status) {
      case 'pending':
        return OrderStatus.pending;
      case 'quote_sent':
        return OrderStatus.quoteSent;
      case 'accepted':
        return OrderStatus.accepted;
      case 'in_progress':
        return OrderStatus.inProgress;
      case 'cutting':
        return OrderStatus.cutting;
      case 'sewing':
        return OrderStatus.sewing;
      case 'ready_for_fitting':
        return OrderStatus.readyForFitting;
      case 'fitting_scheduled':
        return OrderStatus.fittingScheduled;
      case 'completed':
        return OrderStatus.completed;
      case 'ready_for_pickup':
        return OrderStatus.readyForPickup;
      case 'delivered':
        return OrderStatus.delivered;
      case 'cancelled':
        return OrderStatus.cancelled;
      default:
        return OrderStatus.pending;
    }
  }

  static String _orderStatusToString(OrderStatus status) {
    switch (status) {
      case OrderStatus.pending:
        return 'pending';
      case OrderStatus.quoteSent:
        return 'quote_sent';
      case OrderStatus.accepted:
        return 'accepted';
      case OrderStatus.inProgress:
        return 'in_progress';
      case OrderStatus.cutting:
        return 'cutting';
      case OrderStatus.sewing:
        return 'sewing';
      case OrderStatus.readyForFitting:
        return 'ready_for_fitting';
      case OrderStatus.fittingScheduled:
        return 'fitting_scheduled';
      case OrderStatus.completed:
        return 'completed';
      case OrderStatus.readyForPickup:
        return 'ready_for_pickup';
      case OrderStatus.delivered:
        return 'delivered';
      case OrderStatus.cancelled:
        return 'cancelled';
    }
  }

  static OrderPriority _parseOrderPriority(String priority) {
    switch (priority) {
      case 'low':
        return OrderPriority.low;
      case 'normal':
        return OrderPriority.normal;
      case 'high':
        return OrderPriority.high;
      case 'urgent':
        return OrderPriority.urgent;
      default:
        return OrderPriority.normal;
    }
  }

  static String _orderPriorityToString(OrderPriority priority) {
    switch (priority) {
      case OrderPriority.low:
        return 'low';
      case OrderPriority.normal:
        return 'normal';
      case OrderPriority.high:
        return 'high';
      case OrderPriority.urgent:
        return 'urgent';
    }
  }
}
