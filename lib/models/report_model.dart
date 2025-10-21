// lib/models/report_model.dart
import 'package:hive/hive.dart';
import '../constants/enum.dart';

part 'report_model.g.dart';

@HiveType(typeId: 3)
class ReportModel extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  double latitude;

  @HiveField(2)
  double longitude;

  @HiveField(3)
  String description;

  @HiveField(4)
  String userPhone;

  @HiveField(5)
  DateTime timestamp;

  @HiveField(6)
  UserType userType;

  @HiveField(7)
  ReportStatus status;

  @HiveField(8)
  HazardType hazardType;

  @HiveField(9)
  int severity; // 1 = low, 2 = medium, 3 = high

  @HiveField(10)
  String? mediaUrl; // URL/path of media (image/video)

  @HiveField(11)
  double confidenceScore; // 0.0 - 1.0

  ReportModel({
    required this.id,
    required this.latitude,
    required this.longitude,
    required this.description,
    required this.userPhone,
    required this.timestamp,
    required this.userType,
    this.status = ReportStatus.pending,
    this.hazardType = HazardType.others,
    this.severity = 1,
    this.mediaUrl = '',
    this.confidenceScore = 0.5,
  });

  /// Merge other reports into this one (update confidence, etc)
  void mergeWith(List<ReportModel> otherReports) {
    if (otherReports.isEmpty) return;

    double totalConfidence = confidenceScore;
    int count = 1;

    for (var r in otherReports) {
      totalConfidence += r.confidenceScore;
      count++;
    }

    confidenceScore = totalConfidence / count;

    // Append mediaUrls and descriptions safely
    for (var r in otherReports) {
      if (r.mediaUrl != null && r.mediaUrl!.isNotEmpty) {
        mediaUrl = (mediaUrl ?? '') + '|${r.mediaUrl}';
      }
      description += '\n${r.description}';
    }
  }

  /// Update confidence score based on nearby reports
  void calculateConfidence({List<ReportModel>? nearbyReports}) {
    if (nearbyReports == null || nearbyReports.isEmpty) {
      confidenceScore = 0.5;
    } else {
      double sum = nearbyReports.fold<double>(0, (prev, e) => prev + e.confidenceScore);
      confidenceScore = (sum + confidenceScore) / (nearbyReports.length + 1);
    }
  }
}
