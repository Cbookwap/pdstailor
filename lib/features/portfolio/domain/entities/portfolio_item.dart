class PortfolioItem {
  final String id;
  final String? tailorId;
  final String? title;
  final String? description;
  final String? styleCategory;
  final String imageUrl;
  final bool isPublic;
  final int likesCount;
  final int viewsCount;
  final String? orderId;
  final DateTime createdAt;
  final DateTime updatedAt;

  PortfolioItem({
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

  PortfolioItem copyWith({
    String? id,
    String? tailorId,
    String? title,
    String? description,
    String? styleCategory,
    String? imageUrl,
    bool? isPublic,
    int? likesCount,
    int? viewsCount,
    String? orderId,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return PortfolioItem(
      id: id ?? this.id,
      tailorId: tailorId ?? this.tailorId,
      title: title ?? this.title,
      description: description ?? this.description,
      styleCategory: styleCategory ?? this.styleCategory,
      imageUrl: imageUrl ?? this.imageUrl,
      isPublic: isPublic ?? this.isPublic,
      likesCount: likesCount ?? this.likesCount,
      viewsCount: viewsCount ?? this.viewsCount,
      orderId: orderId ?? this.orderId,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
