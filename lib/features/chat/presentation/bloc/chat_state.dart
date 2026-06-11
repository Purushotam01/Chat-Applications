import 'package:equatable/equatable.dart';
import 'package:chat_app/features/auth/domain/entities/user_entity.dart';
import 'package:chat_app/features/chat/data/models/message_model.dart';

abstract class ChatState extends Equatable {
  const ChatState();

  @override
  List<Object?> get props => [];
}

class ChatInitial extends ChatState {}

class ChatLoading extends ChatState {}

class ChatLoaded extends ChatState {
  final List<MessageModel> messages;
  final UserEntity contactUser;
  final bool isContactTyping;
  final bool isLocalTyping;

  const ChatLoaded({
    required this.messages,
    required this.contactUser,
    required this.isContactTyping,
    required this.isLocalTyping,
  });

  ChatLoaded copyWith({
    List<MessageModel>? messages,
    UserEntity? contactUser,
    bool? isContactTyping,
    bool? isLocalTyping,
  }) {
    return ChatLoaded(
      messages: messages ?? this.messages,
      contactUser: contactUser ?? this.contactUser,
      isContactTyping: isContactTyping ?? this.isContactTyping,
      isLocalTyping: isLocalTyping ?? this.isLocalTyping,
    );
  }

  @override
  List<Object?> get props => [messages, contactUser, isContactTyping, isLocalTyping];
}

class ChatError extends ChatState {
  final String message;

  const ChatError(this.message);

  @override
  List<Object?> get props => [message];
}
