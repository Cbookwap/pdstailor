// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'gallery_item_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class GalleryItemModelAdapter extends TypeAdapter<GalleryItemModel> {
  @override
  final int typeId = 3;

  @override
  GalleryItemModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return GalleryItemModel(
      id: fields[0] as String,
      imagePath: fields[1] as String,
      category: fields[2] as String,
      description: fields[3] as String?,
      tags: (fields[4] as List).cast<String>(),
      createdAt: fields[5] as DateTime,
      imageUrl: fields[6] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, GalleryItemModel obj) {
    writer
      ..writeByte(7)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.imagePath)
      ..writeByte(2)
      ..write(obj.category)
      ..writeByte(3)
      ..write(obj.description)
      ..writeByte(4)
      ..write(obj.tags)
      ..writeByte(5)
      ..write(obj.createdAt)
      ..writeByte(6)
      ..write(obj.imageUrl);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is GalleryItemModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
