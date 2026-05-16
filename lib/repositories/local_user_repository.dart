import 'dart:io';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import '../core/constants/app_constants.dart';
import '../models/user_model.dart';
import '../services/local_storage_service.dart';

class LocalUserRepository {
  final LocalStorageService _storage;
  static const _userIdKey = 'device_user_id';

  LocalUserRepository(this._storage);

  Future<String> getOrCreateUserId() async {
    final prefs = await SharedPreferences.getInstance();
    var id = prefs.getString(_userIdKey);
    if (id == null) {
      id = const Uuid().v4();
      await prefs.setString(_userIdKey, id);
    }
    return id;
  }

  Future<bool> hasCompletedSetup() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(AppConstants.onboardingKey) ?? false;
  }

  Future<void> markSetupComplete() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(AppConstants.onboardingKey, true);
  }

  Future<UserModel?> getUser() async {
    final userId = await getOrCreateUserId();
    return _storage.getUser(userId);
  }

  Future<void> saveUser(UserModel user) => _storage.saveUser(user);

  Future<String?> saveAvatarLocally(File file, String userId) async {
    const filename = 'avatar.jpg';
    return _storage.saveImageLocally(file, 'avatars/$userId', filename);
  }
}
