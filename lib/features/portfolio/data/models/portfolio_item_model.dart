import 'package:hive/hive.dart';
import '../../domain/entities/portfolio_item.dart';

part 'portfolio_item_model.g.dart';

@HiveType(typeId: 15)
class PortfolioItemModel extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String? tailorId;

  @HiveField(2)
  final String? title;

  @HiveField(3)
  final String? description;

  @HiveField(4)
  final String? styleCategory;

  @HiveField(5)
  final String imageUrl;

  @HiveField(6)
  final bool isPublic;

  @HiveField(7)
  final int likesCount;

  @HiveField(8)
  final int viewsCount;

  @HiveField(9)
  final String? orderId;

  @HiveField(10)
  final DateTime createdAt;

  @HiveField(11)
  final DateTime updatedAt;

  PortfolioItemModel({
    required this.id,
    this.tailorId,
    this.title,
    this.description,
    this.styleCategory,
    required this.imageUrl,
    this.isPublic = true,
    this.likesCount = 0,
    this.viewsCount = 0,
    this.orderId,
    required this.createdAt,
    required this.updatedAt,
  });

  PortfolioItem toEntity() {
    return PortfolioItem(
      id: id,
      tailorId: tailorId,
      title: title,
      description: description,
      styleCategory: styleCategory,
      imageUrl: imageUrl,
      isPublic: isPublic,
      likesCount: likesCount,
      viewsCount: viewsCount,
      orderId: orderId,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }

  factory PortfolioItemModel.fromEntity(PortfolioItem item) {
    return PortfolioItemModel(
      id: item.id,
      tailorId: item.tailorId,
      title: item.title,
      description: item.description,
      styleCategory: item.styleCategory,
      imageUrl: item.imageUrl,
      isPublic: item.isPublic,
      likesCount: item.likesCount,
      viewsCount: item.viewsCount,
      orderId: item.orderId,
      createdAt: item.createdAt,
      updatedAt: item.updatedAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'tailor_id': tailorId,
      'title': title,
      'description': description,
      'style_category': styleCategory,
      'image_url': imageUrl,
      'is_public': isPublic,
      'likes_count': likesCount,
      'views_count': viewsCount,
      'order_id': orderId,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  factory PortfolioItemModel.fromJson(Map<String, dynamic> json) {
    return PortfolioItemModel(
      id: json['id'],
      tailorId: json['tailor_id'],
      title: json['title'],
      description: json['description'],
      styleCategory: json['style_category'],
      imageUrl: json['image_url'],
      isPublic: json['is_public'] ?? true,
      likesCount: json['likes_count'] ?? 0,
      viewsCount: json['views_count'] ?? 0,
      orderId: json['order_id'],
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
    );
  }
}
