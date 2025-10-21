// lib/models/report_model.dart
import  'package:hive/hive.dart';
import 'package:resqlink2/constants/enum.dart';


@HiveType(typeId: 2)
class ReportModel extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final double latitude;

  @HiveField(2)
  final double longitude;

  @HiveField(3)
  final String description;

  @HiveField(4)
  final String userPhone;

  @HiveField(5)
  final DateTime timestamp;

  @HiveField(6)
  final UserType userType;

  @HiveField(7)
  final ReportStatus status;

  // NEW: sync flag (mutable so we can set it and call save())
  @HiveField(8)
  bool synced;

  ReportModel({
    required this.id,
    required this.latitude,
    required this.longitude,
    required this.description,
    required this.userPhone,
    required this.timestamp,
    required this.userType,
    required this.status,
    this.synced = false,
  });

  ReportModel copyWith({
    String? id,
    double? latitude,
    double? longitude,
    String? description,
    String? userPhone,
    DateTime? timestamp,
    UserType? userType,
    ReportStatus? status,
    bool? synced,
  }) {
    return ReportModel(
      id: id ?? this.id,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      description: description ?? this.description,
      userPhone: userPhone ?? this.userPhone,
      timestamp: timestamp ?? this.timestamp,
      userType: userType ?? this.userType,
      status: status ?? this.status,
      synced: synced ?? this.synced,
    );
  }
}
