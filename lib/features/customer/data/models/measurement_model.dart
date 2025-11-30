import 'package:hive/hive.dart';
import '../../domain/entities/measurement.dart';

part 'measurement_model.g.dart';

@HiveType(typeId: 0)
class MeasurementModel extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String name;

  @HiveField(2)
  final Map<String, double> values;

  @HiveField(3)
  final DateTime createdAt;

  MeasurementModel({
    required this.id,
    required this.name,
    required this.values,
    required this.createdAt,
  });

  factory MeasurementModel.fromEntity(Measurement entity) {
    return MeasurementModel(
      id: entity.id,
      name: entity.name,
      values: entity.values,
      createdAt: entity.createdAt,
    );
  }

  Measurement toEntity() {
    return Measurement(
      id: id,
      name: name,
      values: Map<String, double>.from(values),
      createdAt: createdAt,
      updatedAt: createdAt, // Use createdAt as default for updatedAt
    );
  }

  factory MeasurementModel.fromJson(Map<String, dynamic> json) {
    return MeasurementModel(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      values:
          (json['values'] as Map<String, dynamic>?)?.map(
            (key, value) => MapEntry(key, (value as num).toDouble()),
          ) ??
          {},
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'values': values,
      'created_at': createdAt.toIso8601String(),
    };
  }
}
