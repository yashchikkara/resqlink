// lib/services/auth_service.dart
import 'package:resqlink2/models/user_model.dart';
import 'package:resqlink2/constants/enum.dart';
import 'package:resqlink2/services/storage_service.dart';

class AuthService {
  static final AuthService _instance = AuthService._internal();
  factory AuthService() => _instance;
  AuthService._internal();

  UserModel? _currentUser;

  Future<UserModel?> getLoggedInUser() async {
    _currentUser ??= StorageService.getCurrentUser();
    return _currentUser;
  }

  Future<void> login(UserModel user) async {
    await StorageService.saveCurrentUser(user);
    _currentUser = user;
  }

  Future<void> logout() async {
    await StorageService.clearAll();
    _currentUser = null;
  }

  bool get isLoggedIn => _currentUser != null;
  UserType? get currentUserType => _currentUser?.role;
}