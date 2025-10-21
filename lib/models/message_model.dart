import 'package:hive/hive.dart';

part 'message_model.g.dart';

@HiveType(typeId: 5) // make sure this ID is unique (different from report_model & user_model)
class MessageModel extends HiveObject {
  @HiveField(0)
  String senderId;

  @HiveField(1)
  String message;

  @HiveField(2)
  DateTime timestamp;

  @HiveField(3)
  bool isSentByMe;

  MessageModel({
    required this.senderId,
    required this.message,
    required this.timestamp,
    required this.isSentByMe,
  });
}
