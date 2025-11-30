enum OrderStatus {
  pending,
  quoteSent,
  accepted,
  inProgress,
  cutting,
  sewing,
  readyForFitting,
  fittingScheduled,
  completed,
  readyForPickup,
  delivered,
  cancelled,
}

enum OrderPriority { low, normal, high, urgent }

class Order {
  final String id;
  final String? orderNumber;
  final String? tailorId;
  final String customerId;
  final String description;
  final String? styleCategory;
  final String? fabricType;
  final bool fabricSupplied;
  final double price;
  final double deposit;
  final OrderStatus status;
  final OrderPriority priority;
  final DateTime? expectedCompletionDate;
  final DateTime? actualCompletionDate;
  final DateTime? deliveryDate;
  final String? notes;
  final String? specialInstructions;
  final List<String> images;
  final DateTime createdAt;
  final DateTime updatedAt;

  Order({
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
    this.status = OrderStatus.pending,
    this.priority = OrderPriority.normal,
    this.expectedCompletionDate,
    this.actualCompletionDate,
    this.deliveryDate,
    this.notes,
    this.specialInstructions,
    this.images = const [],
    required this.createdAt,
    required this.updatedAt,
  });

  double get balance => price - deposit;

  bool get isOverdue {
    if (expectedCompletionDate == null) return false;
    if (status == OrderStatus.delivered || status == OrderStatus.cancelled) {
      return false;
    }
    return DateTime.now().isAfter(expectedCompletionDate!);
  }

  Order copyWith({
    String? id,
    String? orderNumber,
    String? tailorId,
    String? customerId,
    String? description,
    String? styleCategory,
    String? fabricType,
    bool? fabricSupplied,
    double? price,
    double? deposit,
    OrderStatus? status,
    OrderPriority? priority,
    DateTime? expectedCompletionDate,
    DateTime? actualCompletionDate,
    DateTime? deliveryDate,
    String? notes,
    String? specialInstructions,
    List<String>? images,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Order(
      id: id ?? this.id,
      orderNumber: orderNumber ?? this.orderNumber,
      tailorId: tailorId ?? this.tailorId,
      customerId: customerId ?? this.customerId,
      description: description ?? this.description,
      styleCategory: styleCategory ?? this.styleCategory,
      fabricType: fabricType ?? this.fabricType,
      fabricSupplied: fabricSupplied ?? this.fabricSupplied,
      price: price ?? this.price,
      deposit: deposit ?? this.deposit,
      status: status ?? this.status,
      priority: priority ?? this.priority,
      expectedCompletionDate:
          expectedCompletionDate ?? this.expectedCompletionDate,
      actualCompletionDate: actualCompletionDate ?? this.actualCompletionDate,
      deliveryDate: deliveryDate ?? this.deliveryDate,
      notes: notes ?? this.notes,
      specialInstructions: specialInstructions ?? this.specialInstructions,
      images: images ?? this.images,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
