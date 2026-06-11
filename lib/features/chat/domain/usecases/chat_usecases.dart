import 'package:chat_app/features/auth/domain/entities/user_entity.dart';
import 'package:chat_app/features/chat/data/models/message_model.dart';
import 'package:chat_app/features/chat/domain/repositories/chat_repository.dart';

class GetMessagesStreamUseCase {
  final ChatRepository repository;

  GetMessagesStreamUseCase(this.repository);

  Stream<List<MessageModel>> call(String chatId) {
    return repository.getMessagesStream(chatId);
  }
}

class GetChatStatusStreamUseCase {
  final ChatRepository repository;

  GetChatStatusStreamUseCase(this.repository);

  Stream<Map<String, dynamic>?> call(String chatId) {
    return repository.getChatStatusStream(chatId);
  }
}

class GetContactUserStreamUseCase {
  final ChatRepository repository;

  GetContactUserStreamUseCase(this.repository);

  Stream<UserEntity> call(String contactId) {
    return repository.getContactUserStream(contactId);
  }
}

class SendMessageUseCase {
  final ChatRepository repository;

  SendMessageUseCase(this.repository);

  Future<void> call(String chatId, String receiverId, String text) {
    return repository.sendMessage(chatId, receiverId, text);
  }
}

class UpdateTypingStatusUseCase {
  final ChatRepository repository;

  UpdateTypingStatusUseCase(this.repository);

  Future<void> call(String chatId, bool isTyping) {
    return repository.updateTypingStatus(chatId, isTyping);
  }
}

class MarkMessagesAsReadUseCase {
  final ChatRepository repository;

  MarkMessagesAsReadUseCase(this.repository);

  Future<void> call(String chatId, String receiverId) {
    return repository.markMessagesAsRead(chatId, receiverId);
  }
}
