import 'package:chat_app/features/auth/domain/entities/user_entity.dart';
import 'package:chat_app/features/auth/data/datasources/auth_local_data_source.dart';

class CheckSessionUseCase {
  final AuthLocalDataSource localDataSource;

  CheckSessionUseCase(this.localDataSource);

  Future<UserEntity?> call() async {
    return await localDataSource.getCachedUser();
  }
}
