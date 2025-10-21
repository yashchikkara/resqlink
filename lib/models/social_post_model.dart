import 'package:hive/hive.dart';
import '../constants/enum.dart';

part 'social_post_model.g.dart';

@HiveType(typeId: 4)
class SocialPostModel extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String platform; // "offline" or "online"

  @HiveField(2)
  String content;

  @HiveField(3)
  DateTime timestamp;

  @HiveField(4)
  bool posted;

  @HiveField(5)
  UserType userType;

  @HiveField(6)
  List<String> mediaUrls;

  SocialPostModel({
    required this.id,
    required this.platform,
    required this.content,
    required this.timestamp,
    this.posted = false,
    required this.userType,
    this.mediaUrls = const [],
  });
}
