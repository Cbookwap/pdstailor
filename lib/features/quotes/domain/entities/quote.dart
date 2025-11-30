enum QuoteStatus { draft, sent, accepted, rejected, expired }

class QuoteItem {
  final String description;
  final double price;
  final int quantity;

  QuoteItem({
    required this.description,
    required this.price,
    this.quantity = 1,
  });

  double get total => price * quantity;

  Map<String, dynamic> toJson() => {
    'description': description,
    'price': price,
    'quantity': quantity,
  };

  factory QuoteItem.fromJson(Map<String, dynamic> json) => QuoteItem(
    description: json['description'],
    price: (json['price'] as num).toDouble(),
    quantity: json['quantity'] ?? 1,
  );
}

class Quote {
  final String id;
  final String? quoteNumber;
  final String? tailorId;
  final String customerId;
  final List<QuoteItem> items;
  final double subtotal;
  final double discount;
  final double tax;
  final double total;
  final QuoteStatus status;
  final DateTime? validUntil;
  final String? notes;
  final String? termsAndConditions;
  final DateTime? acceptedAt;
  final String? orderId;
  final DateTime createdAt;
  final DateTime updatedAt;

  Quote({
    required this.id,
    this.quoteNumber,
    this.tailorId,
    required this.customerId,
    required this.items,
    required this.subtotal,
    this.discount = 0.0,
    this.tax = 0.0,
    required this.total,
    this.status = QuoteStatus.draft,
    this.validUntil,
    this.notes,
    this.termsAndConditions,
    this.acceptedAt,
    this.orderId,
    required this.createdAt,
    required this.updatedAt,
  });

  bool get isExpired {
    if (validUntil == null) return false;
    return DateTime.now().isAfter(validUntil!);
  }

  Quote copyWith({
    String? id,
    String? quoteNumber,
    String? tailorId,
    String? customerId,
    List<QuoteItem>? items,
    double? subtotal,
    double? discount,
    double? tax,
    double? total,
    QuoteStatus? status,
    DateTime? validUntil,
    String? notes,
    String? termsAndConditions,
    DateTime? acceptedAt,
    String? orderId,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Quote(
      id: id ?? this.id,
      quoteNumber: quoteNumber ?? this.quoteNumber,
      tailorId: tailorId ?? this.tailorId,
      customerId: customerId ?? this.customerId,
      items: items ?? this.items,
      subtotal: subtotal ?? this.subtotal,
      discount: discount ?? this.discount,
      tax: tax ?? this.tax,
      total: total ?? this.total,
      status: status ?? this.status,
      validUntil: validUntil ?? this.validUntil,
      notes: notes ?? this.notes,
      termsAndConditions: termsAndConditions ?? this.termsAndConditions,
      acceptedAt: acceptedAt ?? this.acceptedAt,
      orderId: orderId ?? this.orderId,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
