import 'dart:convert';
import 'package:hive/hive.dart';
import 'package:chat_app/features/auth/data/models/user_model.dart';

abstract class AuthLocalDataSource {
  Future<UserModel?> getCachedUser();
  Future<void> cacheUser(UserModel userToCache);
  Future<void> clearCache();
}

class AuthLocalDataSourceImpl implements AuthLocalDataSource {
  final Box authBox;
  static const String cachedUserKey = 'CACHED_USER';

  AuthLocalDataSourceImpl({required this.authBox});

  @override
  Future<UserModel?> getCachedUser() async {
    final jsonString = authBox.get(cachedUserKey);
    if (jsonString != null) {
      try {
        final map = jsonDecode(jsonString) as Map<String, dynamic>;
        return UserModel.fromMap(map);
      } catch (_) {
        return null;
      }
    }
    return null;
  }

  @override
  Future<void> cacheUser(UserModel userToCache) async {
    final jsonString = jsonEncode(userToCache.toMap());
    await authBox.put(cachedUserKey, jsonString);
  }

  @override
  Future<void> clearCache() async {
    await authBox.delete(cachedUserKey);
  }
}
