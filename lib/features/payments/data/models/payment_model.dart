import 'package:hive/hive.dart';
import '../../domain/entities/payment.dart';

part 'payment_model.g.dart';

@HiveType(typeId: 12)
class PaymentModel extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String? orderId;

  @HiveField(2)
  final String customerId;

  @HiveField(3)
  final String? tailorId;

  @HiveField(4)
  final double amount;

  @HiveField(5)
  final String paymentType;

  @HiveField(6)
  final String? paymentMethod;

  @HiveField(7)
  final String? transactionReference;

  @HiveField(8)
  final String? receiptNumber;

  @HiveField(9)
  final String status;

  @HiveField(10)
  final String? notes;

  @HiveField(11)
  final DateTime paidAt;

  @HiveField(12)
  final DateTime createdAt;

  PaymentModel({
    required this.id,
    this.orderId,
    required this.customerId,
    this.tailorId,
    required this.amount,
    required this.paymentType,
    this.paymentMethod,
    this.transactionReference,
    this.receiptNumber,
    this.status = 'completed',
    this.notes,
    required this.paidAt,
    required this.createdAt,
  });

  Payment toEntity() {
    return Payment(
      id: id,
      orderId: orderId,
      customerId: customerId,
      tailorId: tailorId,
      amount: amount,
      paymentType: _parsePaymentType(paymentType),
      paymentMethod: paymentMethod != null
          ? _parsePaymentMethod(paymentMethod!)
          : null,
      transactionReference: transactionReference,
      receiptNumber: receiptNumber,
      status: _parsePaymentStatus(status),
      notes: notes,
      paidAt: paidAt,
      createdAt: createdAt,
    );
  }

  factory PaymentModel.fromEntity(Payment payment) {
    return PaymentModel(
      id: payment.id,
      orderId: payment.orderId,
      customerId: payment.customerId,
      tailorId: payment.tailorId,
      amount: payment.amount,
      paymentType: _paymentTypeToString(payment.paymentType),
      paymentMethod: payment.paymentMethod != null
          ? _paymentMethodToString(payment.paymentMethod!)
          : null,
      transactionReference: payment.transactionReference,
      receiptNumber: payment.receiptNumber,
      status: _paymentStatusToString(payment.status),
      notes: payment.notes,
      paidAt: payment.paidAt,
      createdAt: payment.createdAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'order_id': orderId,
      'customer_id': customerId,
      'tailor_id': tailorId,
      'amount': amount,
      'payment_type': paymentType,
      'payment_method': paymentMethod,
      'transaction_reference': transactionReference,
      'receipt_number': receiptNumber,
      'status': status,
      'notes': notes,
      'paid_at': paidAt.toIso8601String(),
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory PaymentModel.fromJson(Map<String, dynamic> json) {
    return PaymentModel(
      id: json['id'],
      orderId: json['order_id'],
      customerId: json['customer_id'],
      tailorId: json['tailor_id'],
      amount: (json['amount'] as num).toDouble(),
      paymentType: json['payment_type'],
      paymentMethod: json['payment_method'],
      transactionReference: json['transaction_reference'],
      receiptNumber: json['receipt_number'],
      status: json['status'] ?? 'completed',
      notes: json['notes'],
      paidAt: DateTime.parse(json['paid_at']),
      createdAt: DateTime.parse(json['created_at']),
    );
  }

  static PaymentType _parsePaymentType(String type) {
    switch (type) {
      case 'deposit':
        return PaymentType.deposit;
      case 'balance':
        return PaymentType.balance;
      case 'full':
        return PaymentType.full;
      case 'partial':
        return PaymentType.partial;
      default:
        return PaymentType.full;
    }
  }

  static String _paymentTypeToString(PaymentType type) {
    switch (type) {
      case PaymentType.deposit:
        return 'deposit';
      case PaymentType.balance:
        return 'balance';
      case PaymentType.full:
        return 'full';
      case PaymentType.partial:
        return 'partial';
    }
  }

  static PaymentMethod _parsePaymentMethod(String method) {
    switch (method) {
      case 'cash':
        return PaymentMethod.cash;
      case 'transfer':
        return PaymentMethod.transfer;
      case 'pos':
        return PaymentMethod.pos;
      case 'card':
        return PaymentMethod.card;
      case 'mobile_money':
        return PaymentMethod.mobileMoney;
      default:
        return PaymentMethod.cash;
    }
  }

  static String _paymentMethodToString(PaymentMethod method) {
    switch (method) {
      case PaymentMethod.cash:
        return 'cash';
      case PaymentMethod.transfer:
        return 'transfer';
      case PaymentMethod.pos:
        return 'pos';
      case PaymentMethod.card:
        return 'card';
      case PaymentMethod.mobileMoney:
        return 'mobile_money';
    }
  }

  static PaymentStatus _parsePaymentStatus(String status) {
    switch (status) {
      case 'pending':
        return PaymentStatus.pending;
      case 'completed':
        return PaymentStatus.completed;
      case 'failed':
        return PaymentStatus.failed;
      case 'refunded':
        return PaymentStatus.refunded;
      default:
        return PaymentStatus.completed;
    }
  }

  static String _paymentStatusToString(PaymentStatus status) {
    switch (status) {
      case PaymentStatus.pending:
        return 'pending';
      case PaymentStatus.completed:
        return 'completed';
      case PaymentStatus.failed:
        return 'failed';
      case PaymentStatus.refunded:
        return 'refunded';
    }
  }
}
