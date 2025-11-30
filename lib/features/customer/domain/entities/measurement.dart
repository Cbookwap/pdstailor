class Measurement {
  final String id;
  final String name; // e.g., "Native Wear", "Suit"
  final Map<String, double> values; // e.g., {"Chest": 40.0, "Waist": 32.0}
  final String? createdBy;
  final DateTime createdAt;
  final DateTime updatedAt;

  Measurement({
    required this.id,
    required this.name,
    required this.values,
    this.createdBy,
    required this.createdAt,
    required this.updatedAt,
  });

  Measurement copyWith({
    String? id,
    String? name,
    Map<String, double>? values,
    String? createdBy,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Measurement(
      id: id ?? this.id,
      name: name ?? this.name,
      values: values ?? this.values,
      createdBy: createdBy ?? this.createdBy,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
