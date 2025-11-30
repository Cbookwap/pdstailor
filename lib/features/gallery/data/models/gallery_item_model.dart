import 'package:hive/hive.dart';
import '../../domain/entities/gallery_item.dart';

part 'gallery_item_model.g.dart';

@HiveType(typeId: 3)
class GalleryItemModel extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String imagePath;

  @HiveField(2)
  final String category;

  @HiveField(3)
  final String? description;

  @HiveField(4)
  final List<String> tags;

  @HiveField(5)
  final DateTime createdAt;

  @HiveField(6)
  final String? imageUrl;

  GalleryItemModel({
    required this.id,
    required this.imagePath,
    required this.category,
    this.description,
    this.tags = const [],
    required this.createdAt,
    this.imageUrl,
  });

  factory GalleryItemModel.fromEntity(GalleryItem entity) {
    return GalleryItemModel(
      id: entity.id,
      imagePath: entity.imagePath,
      category: entity.category,
      description: entity.description,
      tags: entity.tags,
      createdAt: entity.createdAt,
      imageUrl: entity.imageUrl,
    );
  }

  GalleryItem toEntity() {
    return GalleryItem(
      id: id,
      imagePath: imagePath,
      category: category,
      description: description,
      tags: tags,
      createdAt: createdAt,
      imageUrl: imageUrl,
    );
  }

  factory GalleryItemModel.fromJson(Map<String, dynamic> json) {
    return GalleryItemModel(
      id: json['id'] ?? '',
      imagePath: '', // Local path is empty when coming from cloud
      imageUrl: json['image_url'], // Map cloud URL
      category: json['category'] ?? '',
      description: json['description'],
      tags: (json['tags'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
      createdAt: json['created_at'] != null 
          ? DateTime.parse(json['created_at']) 
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'image_url': imageUrl, // Send URL if available, otherwise we need to upload first
      'category': category,
      'description': description,
      'tags': tags,
      'created_at': createdAt.toIso8601String(),
    };
  }
}
