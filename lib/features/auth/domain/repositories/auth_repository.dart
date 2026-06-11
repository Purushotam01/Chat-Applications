import 'dart:io';
import 'package:chat_app/features/auth/domain/entities/user_entity.dart';

abstract class AuthRepository {
  Future<UserEntity> login(String email, String password);
  Future<UserEntity> signUp(String name, String email, String password, File? profileImage);
  Future<void> logout();
}
