import 'package:equatable/equatable.dart';

enum MessageStatus { sent, delivered, read }
enum MessageType { text, image, video }

class MessageEntity extends Equatable {
  final String id;
  final String senderId;
  final String receiverId;
  final String content;
  final DateTime timestamp;
  final MessageStatus status;
  final MessageType type;
  final String? mediaUrl;

  const MessageEntity({
    required this.id,
    required this.senderId,
    required this.receiverId,
    required this.content,
    required this.timestamp,
    required this.status,
    required this.type,
    this.mediaUrl,
  });

  @override
  List<Object?> get props => [id, senderId, receiverId, content, timestamp, status, type, mediaUrl];
}
