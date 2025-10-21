// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'report_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class ReportModelAdapter extends TypeAdapter<ReportModel> {
  @override
  final int typeId = 3;

  @override
  ReportModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return ReportModel(
      id: fields[0] as String,
      latitude: fields[1] as double,
      longitude: fields[2] as double,
      description: fields[3] as String,
      userPhone: fields[4] as String,
      timestamp: fields[5] as DateTime,
      userType: fields[6] as UserType,
      status: fields[7] as ReportStatus,
      hazardType: fields[8] as HazardType,
      severity: fields[9] as int,
      mediaUrl: fields[10] as String?,
      confidenceScore: fields[11] as double,
    );
  }

  @override
  void write(BinaryWriter writer, ReportModel obj) {
    writer
      ..writeByte(12)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.latitude)
      ..writeByte(2)
      ..write(obj.longitude)
      ..writeByte(3)
      ..write(obj.description)
      ..writeByte(4)
      ..write(obj.userPhone)
      ..writeByte(5)
      ..write(obj.timestamp)
      ..writeByte(6)
      ..write(obj.userType)
      ..writeByte(7)
      ..write(obj.status)
      ..writeByte(8)
      ..write(obj.hazardType)
      ..writeByte(9)
      ..write(obj.severity)
      ..writeByte(10)
      ..write(obj.mediaUrl)
      ..writeByte(11)
      ..write(obj.confidenceScore);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ReportModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
