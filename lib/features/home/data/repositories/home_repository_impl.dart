import 'package:chat_app/features/auth/domain/entities/user_entity.dart';
import 'package:chat_app/features/home/data/datasources/home_remote_data_source.dart';
import 'package:chat_app/features/home/data/datasources/home_local_data_source.dart';
import 'package:chat_app/features/home/domain/repositories/home_repository.dart';

class HomeRepositoryImpl implements HomeRepository {
  final HomeRemoteDataSource remoteDataSource;
  final HomeLocalDataSource localDataSource;

  HomeRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
  });

  @override
  Stream<List<UserEntity>> getUsersStream() {
    return remoteDataSource.getUsersStream().map((users) {
      localDataSource.cacheUsers(users);
      return users;
    });
  }
}
