import 'package:chat_app/features/auth/domain/entities/user_entity.dart';
import 'package:chat_app/features/auth/data/models/user_model.dart';
import 'package:chat_app/features/profile/data/datasources/profile_remote_data_source.dart';
import 'package:chat_app/features/profile/domain/repositories/profile_repository.dart';
import 'package:chat_app/features/auth/data/datasources/auth_local_data_source.dart';

class ProfileRepositoryImpl implements ProfileRepository {
  final ProfileRemoteDataSource remoteDataSource;
  final AuthLocalDataSource localDataSource;

  ProfileRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
  });

  @override
  Future<UserEntity?> loadCurrentUser() async {
    try {
      final remoteUser = await remoteDataSource.loadCurrentUser();
      if (remoteUser != null) {
        await localDataSource.cacheUser(remoteUser);
        return remoteUser;
      }
    } catch (_) {}
    return await localDataSource.getCachedUser();
  }

  @override
  Future<UserEntity> updateName(String newName) async {
    final updatedUser = await remoteDataSource.updateName(newName);
    await localDataSource.cacheUser(updatedUser as UserModel);
    return updatedUser;
  }

  @override
  Future<UserEntity> updateAvatar(String avatarPath) async {
    final updatedUser = await remoteDataSource.updateAvatar(avatarPath);
    await localDataSource.cacheUser(updatedUser as UserModel);
    return updatedUser;
  }
}
