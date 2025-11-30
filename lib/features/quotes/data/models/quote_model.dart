import 'package:hive/hive.dart';
import '../../domain/entities/quote.dart';

part 'quote_model.g.dart';

@HiveType(typeId: 13)
class QuoteModel extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String? quoteNumber;

  @HiveField(2)
  final String? tailorId;

  @HiveField(3)
  final String customerId;

  @HiveField(4)
  final List<Map<String, dynamic>> items;

  @HiveField(5)
  final double subtotal;

  @HiveField(6)
  final double discount;

  @HiveField(7)
  final double tax;

  @HiveField(8)
  final double total;

  @HiveField(9)
  final String status;

  @HiveField(10)
  final DateTime? validUntil;

  @HiveField(11)
  final String? notes;

  @HiveField(12)
  final String? termsAndConditions;

  @HiveField(13)
  final DateTime? acceptedAt;

  @HiveField(14)
  final String? orderId;

  @HiveField(15)
  final DateTime createdAt;

  @HiveField(16)
  final DateTime updatedAt;

  QuoteModel({
    required this.id,
    this.quoteNumber,
    this.tailorId,
    required this.customerId,
    required this.items,
    required this.subtotal,
    this.discount = 0.0,
    this.tax = 0.0,
    required this.total,
    this.status = 'draft',
    this.validUntil,
    this.notes,
    this.termsAndConditions,
    this.acceptedAt,
    this.orderId,
    required this.createdAt,
    required this.updatedAt,
  });

  Quote toEntity() {
    return Quote(
      id: id,
      quoteNumber: quoteNumber,
      tailorId: tailorId,
      customerId: customerId,
      items: items.map((e) => QuoteItem.fromJson(e)).toList(),
      subtotal: subtotal,
      discount: discount,
      tax: tax,
      total: total,
      status: _parseQuoteStatus(status),
      validUntil: validUntil,
      notes: notes,
      termsAndConditions: termsAndConditions,
      acceptedAt: acceptedAt,
      orderId: orderId,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }

  factory QuoteModel.fromEntity(Quote quote) {
    return QuoteModel(
      id: quote.id,
      quoteNumber: quote.quoteNumber,
      tailorId: quote.tailorId,
      customerId: quote.customerId,
      items: quote.items.map((e) => e.toJson()).toList(),
      subtotal: quote.subtotal,
      discount: quote.discount,
      tax: quote.tax,
      total: quote.total,
      status: _quoteStatusToString(quote.status),
      validUntil: quote.validUntil,
      notes: quote.notes,
      termsAndConditions: quote.termsAndConditions,
      acceptedAt: quote.acceptedAt,
      orderId: quote.orderId,
      createdAt: quote.createdAt,
      updatedAt: quote.updatedAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'quote_number': quoteNumber,
      'tailor_id': tailorId,
      'customer_id': customerId,
      'items': items,
      'subtotal': subtotal,
      'discount': discount,
      'tax': tax,
      'total': total,
      'status': status,
      'valid_until': validUntil?.toIso8601String().split('T')[0],
      'notes': notes,
      'terms_and_conditions': termsAndConditions,
      'accepted_at': acceptedAt?.toIso8601String(),
      'order_id': orderId,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  factory QuoteModel.fromJson(Map<String, dynamic> json) {
    return QuoteModel(
      id: json['id'],
      quoteNumber: json['quote_number'],
      tailorId: json['tailor_id'],
      customerId: json['customer_id'],
      items: List<Map<String, dynamic>>.from(json['items']),
      subtotal: (json['subtotal'] as num).toDouble(),
      discount: (json['discount'] as num?)?.toDouble() ?? 0.0,
      tax: (json['tax'] as num?)?.toDouble() ?? 0.0,
      total: (json['total'] as num).toDouble(),
      status: json['status'] ?? 'draft',
      validUntil: json['valid_until'] != null
          ? DateTime.parse(json['valid_until'])
          : null,
      notes: json['notes'],
      termsAndConditions: json['terms_and_conditions'],
      acceptedAt: json['accepted_at'] != null
          ? DateTime.parse(json['accepted_at'])
          : null,
      orderId: json['order_id'],
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
    );
  }

  static QuoteStatus _parseQuoteStatus(String status) {
    switch (status) {
      case 'draft':
        return QuoteStatus.draft;
      case 'sent':
        return QuoteStatus.sent;
      case 'accepted':
        return QuoteStatus.accepted;
      case 'rejected':
        return QuoteStatus.rejected;
      case 'expired':
        return QuoteStatus.expired;
      default:
        return QuoteStatus.draft;
    }
  }

  static String _quoteStatusToString(QuoteStatus status) {
    switch (status) {
      case QuoteStatus.draft:
        return 'draft';
      case QuoteStatus.sent:
        return 'sent';
      case QuoteStatus.accepted:
        return 'accepted';
      case QuoteStatus.rejected:
        return 'rejected';
      case QuoteStatus.expired:
        return 'expired';
    }
  }
}
