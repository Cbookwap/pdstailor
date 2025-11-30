class GalleryItem {
  final String id;
  final String imagePath;
  final String category; // Ankara, Lace, Senator, etc.
  final String? description;
  final List<String> tags;
  final DateTime createdAt;

  final String? imageUrl; // For cloud sync

  GalleryItem({
    required this.id,
    required this.imagePath,
    required this.category,
    this.description,
    this.tags = const [],
    required this.createdAt,
    this.imageUrl,
  });
}
