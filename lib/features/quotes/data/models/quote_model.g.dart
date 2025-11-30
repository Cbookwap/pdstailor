// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'quote_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class QuoteModelAdapter extends TypeAdapter<QuoteModel> {
  @override
  final int typeId = 13;

  @override
  QuoteModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return QuoteModel(
      id: fields[0] as String,
      quoteNumber: fields[1] as String?,
      tailorId: fields[2] as String?,
      customerId: fields[3] as String,
      items: (fields[4] as List)
          .map((dynamic e) => (e as Map).cast<String, dynamic>())
          .toList(),
      subtotal: fields[5] as double,
      discount: fields[6] as double,
      tax: fields[7] as double,
      total: fields[8] as double,
      status: fields[9] as String,
      validUntil: fields[10] as DateTime?,
      notes: fields[11] as String?,
      termsAndConditions: fields[12] as String?,
      acceptedAt: fields[13] as DateTime?,
      orderId: fields[14] as String?,
      createdAt: fields[15] as DateTime,
      updatedAt: fields[16] as DateTime,
    );
  }

  @override
  void write(BinaryWriter writer, QuoteModel obj) {
    writer
      ..writeByte(17)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.quoteNumber)
      ..writeByte(2)
      ..write(obj.tailorId)
      ..writeByte(3)
      ..write(obj.customerId)
      ..writeByte(4)
      ..write(obj.items)
      ..writeByte(5)
      ..write(obj.subtotal)
      ..writeByte(6)
      ..write(obj.discount)
      ..writeByte(7)
      ..write(obj.tax)
      ..writeByte(8)
      ..write(obj.total)
      ..writeByte(9)
      ..write(obj.status)
      ..writeByte(10)
      ..write(obj.validUntil)
      ..writeByte(11)
      ..write(obj.notes)
      ..writeByte(12)
      ..write(obj.termsAndConditions)
      ..writeByte(13)
      ..write(obj.acceptedAt)
      ..writeByte(14)
      ..write(obj.orderId)
      ..writeByte(15)
      ..write(obj.createdAt)
      ..writeByte(16)
      ..write(obj.updatedAt);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is QuoteModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
