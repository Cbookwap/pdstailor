// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'portfolio_item_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class PortfolioItemModelAdapter extends TypeAdapter<PortfolioItemModel> {
  @override
  final int typeId = 15;

  @override
  PortfolioItemModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return PortfolioItemModel(
      id: fields[0] as String,
      tailorId: fields[1] as String?,
      title: fields[2] as String?,
      description: fields[3] as String?,
      styleCategory: fields[4] as String?,
      imageUrl: fields[5] as String,
      isPublic: fields[6] as bool,
      likesCount: fields[7] as int,
      viewsCount: fields[8] as int,
      orderId: fields[9] as String?,
      createdAt: fields[10] as DateTime,
      updatedAt: fields[11] as DateTime,
    );
  }

  @override
  void write(BinaryWriter writer, PortfolioItemModel obj) {
    writer
      ..writeByte(12)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.tailorId)
      ..writeByte(2)
      ..write(obj.title)
      ..writeByte(3)
      ..write(obj.description)
      ..writeByte(4)
      ..write(obj.styleCategory)
      ..writeByte(5)
      ..write(obj.imageUrl)
      ..writeByte(6)
      ..write(obj.isPublic)
      ..writeByte(7)
      ..write(obj.likesCount)
      ..writeByte(8)
      ..write(obj.viewsCount)
      ..writeByte(9)
      ..write(obj.orderId)
      ..writeByte(10)
      ..write(obj.createdAt)
      ..writeByte(11)
      ..write(obj.updatedAt);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PortfolioItemModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
