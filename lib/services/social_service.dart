// lib/services/social_service.dart
import 'package:hive_flutter/hive_flutter.dart';
import '../models/social_post_model.dart';

class SocialService {
  static const String _boxName = 'social_posts';

  static Future<void> init() async {
    // Box should already have been registered by StorageService.init()
    if (!Hive.isBoxOpen(_boxName)) {
      await Hive.openBox<SocialPostModel>(_boxName);
    }
  }

  static Box<SocialPostModel> _box() => Hive.box<SocialPostModel>(_boxName);

  static Future<void> savePost(SocialPostModel post) async {
    await _box().put(post.id, post);
  }

  static List<SocialPostModel> getSavedPosts() {
    return _box().values.toList();
  }

  static Future<void> deletePost(String id) async {
    await _box().delete(id);
  }
}
