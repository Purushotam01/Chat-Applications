import 'package:chat_app/features/auth/domain/entities/user_entity.dart';

abstract class HomeRepository {
  Stream<List<UserEntity>> getUsersStream();
}
