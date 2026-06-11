import 'dart:convert';
import 'package:hive/hive.dart';
import 'package:chat_app/features/auth/data/models/user_model.dart';

abstract class HomeLocalDataSource {
  Future<List<UserModel>> getCachedUsers();
  Future<void> cacheUsers(List<UserModel> users);
}

class HomeLocalDataSourceImpl implements HomeLocalDataSource {
  final Box homeBox;
  static const String cachedUsersKey = 'CACHED_USERS';

  HomeLocalDataSourceImpl({required this.homeBox});

  @override
  Future<List<UserModel>> getCachedUsers() async {
    final cachedData = homeBox.get(cachedUsersKey);
    if (cachedData != null) {
      try {
        final list = jsonDecode(cachedData) as List;
        return list.map((e) => UserModel.fromMap(e as Map<String, dynamic>)).toList();
      } catch (_) {
        return [];
      }
    }
    return [];
  }

  @override
  Future<void> cacheUsers(List<UserModel> users) async {
    final listMap = users.map((e) => e.toMap()).toList();
    await homeBox.put(cachedUsersKey, jsonEncode(listMap));
  }
}
