// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'social_post_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class SocialPostModelAdapter extends TypeAdapter<SocialPostModel> {
  @override
  final int typeId = 4;

  @override
  SocialPostModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return SocialPostModel(
      id: fields[0] as String,
      platform: fields[1] as String,
      content: fields[2] as String,
      timestamp: fields[3] as DateTime,
      posted: fields[4] as bool,
      userType: fields[5] as UserType,
      mediaUrls: (fields[6] as List).cast<String>(),
    );
  }

  @override
  void write(BinaryWriter writer, SocialPostModel obj) {
    writer
      ..writeByte(7)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.platform)
      ..writeByte(2)
      ..write(obj.content)
      ..writeByte(3)
      ..write(obj.timestamp)
      ..writeByte(4)
      ..write(obj.posted)
      ..writeByte(5)
      ..write(obj.userType)
      ..writeByte(6)
      ..write(obj.mediaUrls);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SocialPostModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
