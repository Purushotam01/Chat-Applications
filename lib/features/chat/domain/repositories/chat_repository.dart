import 'package:chat_app/features/auth/domain/entities/user_entity.dart';
import 'package:chat_app/features/chat/data/models/message_model.dart';

abstract class ChatRepository {
  Stream<List<MessageModel>> getMessagesStream(String chatId);
  Stream<Map<String, dynamic>?> getChatStatusStream(String chatId);
  Stream<UserEntity> getContactUserStream(String contactId);
  Future<void> sendMessage(String chatId, String receiverId, String text);
  Future<void> updateTypingStatus(String chatId, bool isTyping);
  Future<void> markMessagesAsRead(String chatId, String receiverId);
}
