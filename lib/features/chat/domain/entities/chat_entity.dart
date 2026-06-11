import 'package:equatable/equatable.dart';
import 'package:chat_app/features/auth/domain/entities/user_entity.dart';
import 'package:chat_app/features/chat/domain/entities/message_entity.dart';

class ChatEntity extends Equatable {
  final String id;
  final UserEntity contact;
  final MessageEntity? lastMessage;
  final int unreadCount;
  final bool isTyping;

  const ChatEntity({
    required this.id,
    required this.contact,
    this.lastMessage,
    required this.unreadCount,
    this.isTyping = false,
  });

  @override
  List<Object?> get props => [id, contact, lastMessage, unreadCount, isTyping];
}
