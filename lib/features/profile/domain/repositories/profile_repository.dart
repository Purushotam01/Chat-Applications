import 'package:chat_app/features/auth/domain/entities/user_entity.dart';

abstract class ProfileRepository {
  Future<UserEntity?> loadCurrentUser();
  Future<UserEntity> updateName(String newName);
  Future<UserEntity> updateAvatar(String avatarPath);
}
