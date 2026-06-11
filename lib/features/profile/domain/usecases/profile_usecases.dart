import 'package:chat_app/features/auth/domain/entities/user_entity.dart';
import 'package:chat_app/features/profile/domain/repositories/profile_repository.dart';

class LoadCurrentUserUseCase {
  final ProfileRepository repository;

  LoadCurrentUserUseCase(this.repository);

  Future<UserEntity?> call() {
    return repository.loadCurrentUser();
  }
}

class UpdateNameUseCase {
  final ProfileRepository repository;

  UpdateNameUseCase(this.repository);

  Future<UserEntity> call(String newName) {
    return repository.updateName(newName);
  }
}

class UpdateAvatarUseCase {
  final ProfileRepository repository;

  UpdateAvatarUseCase(this.repository);

  Future<UserEntity> call(String avatarPath) {
    return repository.updateAvatar(avatarPath);
  }
}
