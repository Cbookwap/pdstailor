class FashionImage {
  final String imageUrl;
  final String thumbnailUrl;
  final String source; // 'Pixabay', 'Pexels', 'Unsplash', 'Google'
  final String? title;
  final int width;
  final int height;

  FashionImage({
    required this.imageUrl,
    required this.thumbnailUrl,
    required this.source,
    this.title,
    this.width = 0,
    this.height = 0,
  });

  factory FashionImage.fromJson(Map<String, dynamic> json, String source) {
    return FashionImage(
      imageUrl: json['imageUrl'],
      thumbnailUrl: json['thumbnailUrl'],
      source: source,
      title: json['title'],
      width: json['width'] ?? 0,
      height: json['height'] ?? 0,
    );
  }
}
