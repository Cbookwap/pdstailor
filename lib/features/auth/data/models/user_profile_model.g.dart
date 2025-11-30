// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_profile_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class UserProfileModelAdapter extends TypeAdapter<UserProfileModel> {
  @override
  final int typeId = 16;

  @override
  UserProfileModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return UserProfileModel(
      id: fields[0] as String,
      userType: fields[1] as String,
      fullName: fields[2] as String,
      phone: fields[3] as String?,
      whatsappNumber: fields[4] as String?,
      email: fields[5] as String?,
      address: fields[6] as String?,
      state: fields[7] as String?,
      country: fields[8] as String,
      profilePictureUrl: fields[9] as String?,
      shopName: fields[10] as String?,
      shopLogoUrl: fields[11] as String?,
      businessHours: (fields[12] as Map?)?.cast<String, dynamic>(),
      createdAt: fields[13] as DateTime,
      updatedAt: fields[14] as DateTime,
    );
  }

  @override
  void write(BinaryWriter writer, UserProfileModel obj) {
    writer
      ..writeByte(15)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.userType)
      ..writeByte(2)
      ..write(obj.fullName)
      ..writeByte(3)
      ..write(obj.phone)
      ..writeByte(4)
      ..write(obj.whatsappNumber)
      ..writeByte(5)
      ..write(obj.email)
      ..writeByte(6)
      ..write(obj.address)
      ..writeByte(7)
      ..write(obj.state)
      ..writeByte(8)
      ..write(obj.country)
      ..writeByte(9)
      ..write(obj.profilePictureUrl)
      ..writeByte(10)
      ..write(obj.shopName)
      ..writeByte(11)
      ..write(obj.shopLogoUrl)
      ..writeByte(12)
      ..write(obj.businessHours)
      ..writeByte(13)
      ..write(obj.createdAt)
      ..writeByte(14)
      ..write(obj.updatedAt);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UserProfileModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
