// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'order_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class OrderModelAdapter extends TypeAdapter<OrderModel> {
  @override
  final int typeId = 10;

  @override
  OrderModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return OrderModel(
      id: fields[0] as String,
      orderNumber: fields[1] as String?,
      tailorId: fields[2] as String?,
      customerId: fields[3] as String,
      description: fields[4] as String,
      styleCategory: fields[5] as String?,
      fabricType: fields[6] as String?,
      fabricSupplied: fields[7] as bool,
      price: fields[8] as double,
      deposit: fields[9] as double,
      status: fields[10] as String,
      priority: fields[11] as String,
      expectedCompletionDate: fields[12] as DateTime?,
      actualCompletionDate: fields[13] as DateTime?,
      deliveryDate: fields[14] as DateTime?,
      notes: fields[15] as String?,
      specialInstructions: fields[16] as String?,
      images: (fields[17] as List).cast<String>(),
      createdAt: fields[18] as DateTime,
      updatedAt: fields[19] as DateTime,
    );
  }

  @override
  void write(BinaryWriter writer, OrderModel obj) {
    writer
      ..writeByte(20)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.orderNumber)
      ..writeByte(2)
      ..write(obj.tailorId)
      ..writeByte(3)
      ..write(obj.customerId)
      ..writeByte(4)
      ..write(obj.description)
      ..writeByte(5)
      ..write(obj.styleCategory)
      ..writeByte(6)
      ..write(obj.fabricType)
      ..writeByte(7)
      ..write(obj.fabricSupplied)
      ..writeByte(8)
      ..write(obj.price)
      ..writeByte(9)
      ..write(obj.deposit)
      ..writeByte(10)
      ..write(obj.status)
      ..writeByte(11)
      ..write(obj.priority)
      ..writeByte(12)
      ..write(obj.expectedCompletionDate)
      ..writeByte(13)
      ..write(obj.actualCompletionDate)
      ..writeByte(14)
      ..write(obj.deliveryDate)
      ..writeByte(15)
      ..write(obj.notes)
      ..writeByte(16)
      ..write(obj.specialInstructions)
      ..writeByte(17)
      ..write(obj.images)
      ..writeByte(18)
      ..write(obj.createdAt)
      ..writeByte(19)
      ..write(obj.updatedAt);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is OrderModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
