enum PaymentType { deposit, balance, full, partial }

enum PaymentMethod { cash, transfer, pos, card, mobileMoney }

enum PaymentStatus { pending, completed, failed, refunded }

class Payment {
  final String id;
  final String? orderId;
  final String customerId;
  final String? tailorId;
  final double amount;
  final PaymentType paymentType;
  final PaymentMethod? paymentMethod;
  final String? transactionReference;
  final String? receiptNumber;
  final PaymentStatus status;
  final String? notes;
  final DateTime paidAt;
  final DateTime createdAt;

  Payment({
    required this.id,
    this.orderId,
    required this.customerId,
    this.tailorId,
    required this.amount,
    required this.paymentType,
    this.paymentMethod,
    this.transactionReference,
    this.receiptNumber,
    this.status = PaymentStatus.completed,
    this.notes,
    required this.paidAt,
    required this.createdAt,
  });

  Payment copyWith({
    String? id,
    String? orderId,
    String? customerId,
    String? tailorId,
    double? amount,
    PaymentType? paymentType,
    PaymentMethod? paymentMethod,
    String? transactionReference,
    String? receiptNumber,
    PaymentStatus? status,
    String? notes,
    DateTime? paidAt,
    DateTime? createdAt,
  }) {
    return Payment(
      id: id ?? this.id,
      orderId: orderId ?? this.orderId,
      customerId: customerId ?? this.customerId,
      tailorId: tailorId ?? this.tailorId,
      amount: amount ?? this.amount,
      paymentType: paymentType ?? this.paymentType,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      transactionReference: transactionReference ?? this.transactionReference,
      receiptNumber: receiptNumber ?? this.receiptNumber,
      status: status ?? this.status,
      notes: notes ?? this.notes,
      paidAt: paidAt ?? this.paidAt,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
