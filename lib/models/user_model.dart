import 'package:hive/hive.dart';
import 'package:resqlink2/constants/enum.dart';

part 'user_model.g.dart';

@HiveType(typeId: 2)
class UserModel extends HiveObject {
  @HiveField(0)
  final String name;

  @HiveField(1)
  final String phone;

  @HiveField(2)
  final UserType role;

  UserModel({
    required this.name,
    required this.phone,
    required this.role,
  });
}
