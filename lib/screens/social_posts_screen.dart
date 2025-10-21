// lib/screens/social_posts_screen.dart
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';
import '../models/social_post_model.dart';
import '../services/social_service.dart';

class SocialPostScreen extends StatelessWidget {
  const SocialPostScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final box = Hive.box<SocialPostModel>('social_posts');

    return Scaffold(
      appBar: AppBar(
        title: const Text('Social Feed'),
        centerTitle: true,
      ),
      body: ValueListenableBuilder<Box<SocialPostModel>>(
        valueListenable: box.listenable(),
        builder: (context, box, _) {
          if (box.isEmpty) {
            return const Center(
              child: Text(
                'No reports shared yet',
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
            );
          }

          final posts = box.values.toList().reversed.toList(); // latest first

          return ListView.builder(
            itemCount: posts.length,
            itemBuilder: (context, index) {
              final post = posts[index];
              final formattedTime = DateFormat('dd MMM yyyy, hh:mm a').format(post.timestamp);

              return Card(
                margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                elevation: 3,
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: post.posted ? Colors.green : Colors.orange,
                    child: Icon(
                      post.posted ? Icons.check : Icons.report,
                      color: Colors.white,
                    ),
                  ),
                  title: Text(
                    post.content,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text('${post.platform} • $formattedTime'),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: () async {
                      await SocialService.deletePost(post.id);
                    },
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
