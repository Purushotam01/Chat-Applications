import 'dart:convert';
import 'package:hive/hive.dart';
import 'package:chat_app/features/chat/data/models/message_model.dart';

abstract class ChatLocalDataSource {
  Future<List<MessageModel>> getCachedMessages(String chatId);
  Future<void> cacheMessages(String chatId, List<MessageModel> messages);
}

class ChatLocalDataSourceImpl implements ChatLocalDataSource {
  final Box chatBox;

  ChatLocalDataSourceImpl({required this.chatBox});

  @override
  Future<List<MessageModel>> getCachedMessages(String chatId) async {
    final cachedData = chatBox.get('messages_$chatId');
    if (cachedData != null) {
      try {
        final list = jsonDecode(cachedData) as List;
        return list.map((e) => MessageModel.fromMap(e as Map<String, dynamic>)).toList();
      } catch (_) {
        return [];
      }
    }
    return [];
  }

  @override
  Future<void> cacheMessages(String chatId, List<MessageModel> messages) async {
    final listMap = messages.map((e) => e.toMap()).toList();
    await chatBox.put('messages_$chatId', jsonEncode(listMap));
  }
}
