// lib/services/sos_service.dart
import 'package:hive/hive.dart';
import 'package:latlong2/latlong.dart';
import '../constants/enum.dart';
import '../models/report_model.dart';

class SOSService {
  static final SOSService _instance = SOSService._internal();
  factory SOSService() => _instance;
  SOSService._internal();

  /// Ensure Hive box is open
  static Future<Box<ReportModel>> getBox() async {
    if (!Hive.isBoxOpen('reports')) await Hive.openBox<ReportModel>('reports');
    return Hive.box<ReportModel>('reports');
  }

  /// Send an emergency alert
  Future<void> sendEmergencyAlert({
    required LatLng location,
    required UserType userType,
    String? description,
    String? userPhone,
    ReportStatus status = ReportStatus.pending,
    HazardType? hazardType,
    int severity = 1, // Default severity 1 (low)
    String? mediaUrl,
  }) async {
    final box = await getBox();

    final report = ReportModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      latitude: location.latitude,
      longitude: location.longitude,
      description: description ?? 'Emergency Alert',
      userPhone: userPhone ?? 'User-${userType.name}',
      timestamp: DateTime.now(),
      userType: userType,
      status: status,
      hazardType: hazardType ?? HazardType.others,
      severity: severity,
      mediaUrl: mediaUrl ?? '',
    );

    // Save locally (offline)
    await box.put(report.id, report);
  }

  /// Get all active alerts
  static Future<List<ReportModel>> getActiveAlerts() async {
    final box = await getBox();
    return box.values.toList();
  }

  /// Filter alerts by status
  static Future<List<ReportModel>> getAlertsByStatus(ReportStatus status) async {
    final box = await getBox();
    return box.values.where((report) => report.status == status).toList();
  }

  /// Filter alerts by hazard type
  static Future<List<ReportModel>> getAlertsByHazard(HazardType hazard) async {
    final box = await getBox();
    return box.values.where((report) => report.hazardType == hazard).toList();
  }
}
