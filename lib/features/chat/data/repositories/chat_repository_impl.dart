import 'package:chat_app/features/auth/domain/entities/user_entity.dart';
import 'package:chat_app/features/chat/data/models/message_model.dart';
import 'package:chat_app/features/chat/data/datasources/chat_remote_data_source.dart';
import 'package:chat_app/features/chat/data/datasources/chat_local_data_source.dart';
import 'package:chat_app/features/chat/domain/repositories/chat_repository.dart';

class ChatRepositoryImpl implements ChatRepository {
  final ChatRemoteDataSource remoteDataSource;
  final ChatLocalDataSource localDataSource;

  ChatRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
  });

  @override
  Stream<List<MessageModel>> getMessagesStream(String chatId) {
    return remoteDataSource.getMessagesStream(chatId).map((messages) {
      localDataSource.cacheMessages(chatId, messages);
      return messages;
    });
  }

  @override
  Stream<Map<String, dynamic>?> getChatStatusStream(String chatId) {
    return remoteDataSource.getChatStatusStream(chatId);
  }

  @override
  Stream<UserEntity> getContactUserStream(String contactId) {
    return remoteDataSource.getContactUserStream(contactId);
  }

  @override
  Future<void> sendMessage(String chatId, String receiverId, String text) async {
    return remoteDataSource.sendMessage(chatId, receiverId, text);
  }

  @override
  Future<void> updateTypingStatus(String chatId, bool isTyping) async {
    return remoteDataSource.updateTypingStatus(chatId, isTyping);
  }

  @override
  Future<void> markMessagesAsRead(String chatId, String receiverId) async {
    return remoteDataSource.markMessagesAsRead(chatId, receiverId);
  }
}
