import 'package:chat_app/features/chat/domain/entities/chat_entity.dart';
import 'package:chat_app/features/auth/data/models/user_model.dart';
import 'package:chat_app/features/chat/data/models/message_model.dart';

class ChatModel extends ChatEntity {
  const ChatModel({
    required super.id,
    required UserModel super.contact,
    MessageModel? super.lastMessage,
    required super.unreadCount,
    super.isTyping = false,
  });

  ChatModel copyWith({
    String? id,
    UserModel? contact,
    MessageModel? lastMessage,
    int? unreadCount,
    bool? isTyping,
  }) {
    return ChatModel(
      id: id ?? this.id,
      contact: contact ?? this.contact as UserModel,
      lastMessage: lastMessage ?? this.lastMessage as MessageModel?,
      unreadCount: unreadCount ?? this.unreadCount,
      isTyping: isTyping ?? this.isTyping,
    );
  }
}
