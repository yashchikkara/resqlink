import 'package:hive_flutter/hive_flutter.dart';
import '../constants/enum.dart';
import '../models/user_model.dart';
import '../models/report_model.dart';
import '../models/social_post_model.dart';

class StorageService {
  static const String _userBox = 'user';
  static const String _reportBox = 'reports';
  static const String _socialBox = 'social_posts';
  static bool _initialized = false;

  /// Initialize Hive boxes and adapters
  static Future<void> init() async {
    if (_initialized) return;

    try {
      if (!Hive.isAdapterRegistered(0)) Hive.registerAdapter(UserTypeAdapter());
      if (!Hive.isAdapterRegistered(1)) Hive.registerAdapter(ReportStatusAdapter());
      if (!Hive.isAdapterRegistered(2)) Hive.registerAdapter(UserModelAdapter());
      if (!Hive.isAdapterRegistered(3)) Hive.registerAdapter(ReportModelAdapter());
      if (!Hive.isAdapterRegistered(4)) Hive.registerAdapter(SocialPostModelAdapter());
      if (!Hive.isAdapterRegistered(5)) Hive.registerAdapter(HazardTypeAdapter());

      await Future.wait([
        if (!Hive.isBoxOpen(_userBox)) Hive.openBox<UserModel>(_userBox),
        if (!Hive.isBoxOpen(_reportBox)) Hive.openBox<ReportModel>(_reportBox),
        if (!Hive.isBoxOpen(_socialBox)) Hive.openBox<SocialPostModel>(_socialBox),
      ]);

      _initialized = true;
      print("✅ StorageService initialized successfully");
    } catch (e, st) {
      print("❌ Error initializing StorageService: $e");
      print(st);
      rethrow;
    }
  }

  // ===== User methods =====
  static UserModel? getCurrentUser() {
    try {
      return Hive.box<UserModel>(_userBox).get('current');
    } catch (e) {
      print("❌ Error getting current user: $e");
      return null;
    }
  }

  static Future<void> saveCurrentUser(UserModel user) async {
    try {
      await Hive.box<UserModel>(_userBox).put('current', user);
      print("👤 User saved: ${user.name}");
    } catch (e) {
      print("❌ Error saving user: $e");
      rethrow;
    }
  }

  static Future<void> clearAllUsers() async {
    try {
      await Hive.box<UserModel>(_userBox).clear();
      print("🧹 All users cleared");
    } catch (e) {
      print("❌ Error clearing users: $e");
      rethrow;
    }
  }

  // ===== Reports methods =====
  static Future<void> saveReport(ReportModel report) async {
    try {
      final box = Hive.box<ReportModel>(_reportBox);

      // Find similar nearby reports (same hazard, nearby location)
      final nearby = box.values.where((r) {
        final dLat = (r.latitude - report.latitude).abs();
        final dLng = (r.longitude - report.longitude).abs();
        return dLat < 0.01 && dLng < 0.01 && r.hazardType == report.hazardType;
      }).toList();

      if (nearby.isNotEmpty) {
        final mainReport = nearby.first;
        mainReport.mergeWith([report, ...nearby.skip(1)]);
        await mainReport.save();

        for (var r in nearby) {
          if (r.key != mainReport.key) await r.delete();
        }

        print("📌 Reports merged. Confidence: ${(mainReport.confidenceScore*100).toStringAsFixed(0)}%");
      } else {
        report.calculateConfidence(nearbyReports: nearby);
        await box.put(report.id, report);
        print("📌 Report saved: ${report.id} with confidence ${(report.confidenceScore * 100).toStringAsFixed(0)}%");
      }
    } catch (e) {
      print("❌ Error saving report: $e");
      rethrow;
    }
  }

  static List<ReportModel> getAllReports() {
    try {
      return Hive.box<ReportModel>(_reportBox).values.toList();
    } catch (e) {
      print("❌ Error getting reports: $e");
      return [];
    }
  }

  static Stream<List<ReportModel>> watchReports() {
    try {
      return Hive.box<ReportModel>(_reportBox)
          .watch()
          .map((_) => Hive.box<ReportModel>(_reportBox).values.toList());
    } catch (e) {
      print("❌ Error watching reports: $e");
      return Stream.value([]);
    }
  }

  static Future<void> clearAllReports() async {
    try {
      await Hive.box<ReportModel>(_reportBox).clear();
      print("🧹 All reports cleared");
    } catch (e) {
      print("❌ Error clearing reports: $e");
      rethrow;
    }
  }

  // ===== Social posts methods =====
  static Future<void> savePost(SocialPostModel post) async {
    try {
      await Hive.box<SocialPostModel>(_socialBox).put(post.id, post);
      print("📤 Social post saved: ${post.id}");
    } catch (e) {
      print("❌ Error saving social post: $e");
      rethrow;
    }
  }

  static List<SocialPostModel> getAllPosts() {
    try {
      return Hive.box<SocialPostModel>(_socialBox).values.toList();
    } catch (e) {
      print("❌ Error getting social posts: $e");
      return [];
    }
  }

  static Stream<List<SocialPostModel>> watchPosts() {
    try {
      return Hive.box<SocialPostModel>(_socialBox)
          .watch()
          .map((_) => Hive.box<SocialPostModel>(_socialBox).values.toList());
    } catch (e) {
      print("❌ Error watching social posts: $e");
      return Stream.value([]);
    }
  }

  static Future<void> clearAllPosts() async {
    try {
      await Hive.box<SocialPostModel>(_socialBox).clear();
      print("🧹 All social posts cleared");
    } catch (e) {
      print("❌ Error clearing social posts: $e");
      rethrow;
    }
  }

  // ===== Clear all data =====
  static Future<void> clearAll() async {
    try {
      await clearAllUsers();
      await clearAllReports();
      await clearAllPosts();
      print("🧹 All data cleared successfully");
    } catch (e) {
      print("❌ Error clearing all data: $e");
      rethrow;
    }
  }
}

// ===== Safe Hive Adapters =====
class HazardTypeAdapter extends TypeAdapter<HazardType> {
  @override
  final int typeId = 5;

  @override
  HazardType read(BinaryReader reader) {
    final int index = reader.readInt();
    return (index >= 0 && index < HazardType.values.length) ? HazardType.values[index] : HazardType.others;
  }

  @override
  void write(BinaryWriter writer, HazardType obj) {
    writer.writeInt(obj.index);
  }
}

class UserTypeAdapter extends TypeAdapter<UserType> {
  @override
  final int typeId = 0;

  @override
  UserType read(BinaryReader reader) {
    final int index = reader.readInt();
    return (index >= 0 && index < UserType.values.length) ? UserType.values[index] : UserType.victim;
  }

  @override
  void write(BinaryWriter writer, UserType obj) {
    writer.writeInt(obj.index);
  }
}

class ReportStatusAdapter extends TypeAdapter<ReportStatus> {
  @override
  final int typeId = 1;

  @override
  ReportStatus read(BinaryReader reader) {
    final int index = reader.readInt();
    return (index >= 0 && index < ReportStatus.values.length) ? ReportStatus.values[index] : ReportStatus.pending;
  }

  @override
  void write(BinaryWriter writer, ReportStatus obj) {
    writer.writeInt(obj.index);
  }
}
