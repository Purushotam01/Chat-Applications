import 'package:equatable/equatable.dart';

abstract class ChatEvent extends Equatable {
  const ChatEvent();

  @override
  List<Object?> get props => [];
}

class InitChatRequested extends ChatEvent {
  final String chatId;
  final String contactId;

  const InitChatRequested(this.chatId, this.contactId);

  @override
  List<Object?> get props => [chatId, contactId];
}

class SendMessageRequested extends ChatEvent {
  final String chatId;
  final String receiverId;
  final String text;

  const SendMessageRequested(this.chatId, this.receiverId, this.text);

  @override
  List<Object?> get props => [chatId, receiverId, text];
}

class UpdateTypingStatusRequested extends ChatEvent {
  final String chatId;
  final bool isTyping;

  const UpdateTypingStatusRequested(this.chatId, this.isTyping);

  @override
  List<Object?> get props => [chatId, isTyping];
}

class MarkMessagesAsReadRequested extends ChatEvent {
  final String chatId;
  final String receiverId;

  const MarkMessagesAsReadRequested(this.chatId, this.receiverId);

  @override
  List<Object?> get props => [chatId, receiverId];
}
