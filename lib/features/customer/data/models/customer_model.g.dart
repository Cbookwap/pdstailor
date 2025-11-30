// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'customer_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class CustomerModelAdapter extends TypeAdapter<CustomerModel> {
  @override
  final int typeId = 1;

  @override
  CustomerModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return CustomerModel(
      id: fields[0] as String,
      name: fields[1] as String,
      phone: fields[2] as String,
      email: fields[3] as String?,
      gender: fields[4] as String,
      notes: fields[5] as String?,
      totalSpent: fields[6] as double,
      currentBalance: fields[7] as double,
      createdAt: fields[8] as DateTime,
      measurements: (fields[9] as List).cast<MeasurementModel>(),
      profilePicturePath: fields[10] as String?,
      whatsappNumber: fields[11] as String?,
      address: fields[12] as String?,
      state: fields[13] as String?,
      country: fields[14] as String?,
      relationshipType: fields[15] as String?,
      relatedCustomerId: fields[16] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, CustomerModel obj) {
    writer
      ..writeByte(17)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.phone)
      ..writeByte(3)
      ..write(obj.email)
      ..writeByte(4)
      ..write(obj.gender)
      ..writeByte(5)
      ..write(obj.notes)
      ..writeByte(6)
      ..write(obj.totalSpent)
      ..writeByte(7)
      ..write(obj.currentBalance)
      ..writeByte(8)
      ..write(obj.createdAt)
      ..writeByte(9)
      ..write(obj.measurements)
      ..writeByte(10)
      ..write(obj.profilePicturePath)
      ..writeByte(11)
      ..write(obj.whatsappNumber)
      ..writeByte(12)
      ..write(obj.address)
      ..writeByte(13)
      ..write(obj.state)
      ..writeByte(14)
      ..write(obj.country)
      ..writeByte(15)
      ..write(obj.relationshipType)
      ..writeByte(16)
      ..write(obj.relatedCustomerId);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CustomerModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
