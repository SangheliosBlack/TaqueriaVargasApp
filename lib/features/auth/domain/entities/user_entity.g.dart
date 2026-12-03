// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_entity.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class UserEntityAdapter extends TypeAdapter<UserEntity> {
  @override
  final int typeId = 0;

  @override
  UserEntity read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return UserEntity(
      id: fields[0].toString(),
      email: fields[1] as String,
      fullName: fields[2] as String,
      phone: fields[3] as String,
      imgProfile: fields[4] as String?,
      roles: (fields[5] as List).cast<RoleEntity>(),
      company: fields[6] as CompanyEntity?,
      posInfo: fields[7] as PosInfoEntity?,
      isOpenToday: fields[8] as bool?,
      role: fields[9] as String? ?? '',
      permissions: (fields[10] as List? ?? const []).cast<String>(),
      online: fields[11] as bool? ?? false,
      fcmToken: fields[12] as String?,
      createdAt: fields[13] as DateTime?,
      updatedAt: fields[14] as DateTime?,
      lastLoginDate: fields[15] as DateTime?,
    );
  }

  @override
  void write(BinaryWriter writer, UserEntity obj) {
    writer
      ..writeByte(16)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.email)
      ..writeByte(2)
      ..write(obj.fullName)
      ..writeByte(3)
      ..write(obj.phone)
      ..writeByte(4)
      ..write(obj.imgProfile)
      ..writeByte(5)
      ..write(obj.roles)
      ..writeByte(6)
      ..write(obj.company)
      ..writeByte(7)
      ..write(obj.posInfo)
      ..writeByte(8)
      ..write(obj.isOpenToday)
      ..writeByte(9)
      ..write(obj.role)
      ..writeByte(10)
      ..write(obj.permissions)
      ..writeByte(11)
      ..write(obj.online)
      ..writeByte(12)
      ..write(obj.fcmToken)
      ..writeByte(13)
      ..write(obj.createdAt)
      ..writeByte(14)
      ..write(obj.updatedAt)
      ..writeByte(15)
      ..write(obj.lastLoginDate);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UserEntityAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
