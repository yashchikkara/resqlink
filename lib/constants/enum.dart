// lib/constants/enum.dart
import 'package:hive/hive.dart';

part 'enum.g.dart';

@HiveType(typeId: 0)
enum UserType {
  @HiveField(0)
  victim,

  @HiveField(1)
  admin,

  @HiveField(2)
  rescuer,
}

@HiveType(typeId: 1)
enum ReportStatus {
  @HiveField(0)
  pending,

  @HiveField(1)
  accepted,

  @HiveField(2)
  rejected,
}

@HiveType(typeId: 2)
enum HazardType {
  @HiveField(0)
  stormsurge,

  @HiveField(1)
  flood,

  @HiveField(2)
  tsunami,

  @HiveField(3)
  cyclone,

  @HiveField(4)
  tidalwave,

  @HiveField(5)
  others,

}
