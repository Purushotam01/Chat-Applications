import 'package:chat_app/features/auth/domain/entities/user_entity.dart';
import 'package:chat_app/features/home/domain/repositories/home_repository.dart';

class GetUsersStreamUseCase {
  final HomeRepository repository;

  GetUsersStreamUseCase(this.repository);

  Stream<List<UserEntity>> call() {
    return repository.getUsersStream();
  }
}
