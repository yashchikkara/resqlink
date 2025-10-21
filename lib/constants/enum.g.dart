// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'enum.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class UserTypeAdapter extends TypeAdapter<UserType> {
  @override
  final int typeId = 0;

  @override
  UserType read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0:
        return UserType.victim;
      case 1:
        return UserType.admin;
      case 2:
        return UserType.rescuer;
      default:
        return UserType.victim;
    }
  }

  @override
  void write(BinaryWriter writer, UserType obj) {
    switch (obj) {
      case UserType.victim:
        writer.writeByte(0);
        break;
      case UserType.admin:
        writer.writeByte(1);
        break;
      case UserType.rescuer:
        writer.writeByte(2);
        break;
    }
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UserTypeAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class ReportStatusAdapter extends TypeAdapter<ReportStatus> {
  @override
  final int typeId = 1;

  @override
  ReportStatus read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0:
        return ReportStatus.pending;
      case 1:
        return ReportStatus.accepted;
      case 2:
        return ReportStatus.rejected;
      default:
        return ReportStatus.pending;
    }
  }

  @override
  void write(BinaryWriter writer, ReportStatus obj) {
    switch (obj) {
      case ReportStatus.pending:
        writer.writeByte(0);
        break;
      case ReportStatus.accepted:
        writer.writeByte(1);
        break;
      case ReportStatus.rejected:
        writer.writeByte(2);
        break;
    }
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ReportStatusAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class HazardTypeAdapter extends TypeAdapter<HazardType> {
  @override
  final int typeId = 2;

  @override
  HazardType read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0:
        return HazardType.stormsurge;
      case 1:
        return HazardType.flood;
      case 2:
        return HazardType.tsunami;
      case 3:
        return HazardType.cyclone;
      case 4:
        return HazardType.tidalwave;
      case 5:
        return HazardType.others;
      default:
        return HazardType.stormsurge;
    }
  }

  @override
  void write(BinaryWriter writer, HazardType obj) {
    switch (obj) {
      case HazardType.stormsurge:
        writer.writeByte(0);
        break;
      case HazardType.flood:
        writer.writeByte(1);
        break;
      case HazardType.tsunami:
        writer.writeByte(2);
        break;
      case HazardType.cyclone:
        writer.writeByte(3);
        break;
      case HazardType.tidalwave:
        writer.writeByte(4);
        break;
      case HazardType.others:
        writer.writeByte(5);
        break;
    }
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is HazardTypeAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
