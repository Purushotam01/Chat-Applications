import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:chat_app/features/auth/data/models/user_model.dart';
import 'package:chat_app/features/chat/data/models/message_model.dart';
import 'package:chat_app/features/chat/domain/entities/message_entity.dart';
import 'package:chat_app/core/services/fcm_service.dart';

abstract class ChatRemoteDataSource {
  Stream<List<MessageModel>> getMessagesStream(String chatId);
  Stream<Map<String, dynamic>?> getChatStatusStream(String chatId);
  Stream<UserModel> getContactUserStream(String contactId);
  Future<void> sendMessage(String chatId, String receiverId, String text);
  Future<void> updateTypingStatus(String chatId, bool isTyping);
  Future<void> markMessagesAsRead(String chatId, String receiverId);
}

class ChatRemoteDataSourceImpl implements ChatRemoteDataSource {
  final FirebaseFirestore firestore;
  final FirebaseAuth firebaseAuth;

  ChatRemoteDataSourceImpl({
    required this.firestore,
    required this.firebaseAuth,
  });

  String get currentUid {
    final uid = firebaseAuth.currentUser?.uid;
    if (uid == null) throw Exception('No authenticated user found.');
    return uid;
  }

  @override
  Stream<List<MessageModel>> getMessagesStream(String chatId) {
    return firestore
        .collection('chats')
        .doc(chatId)
        .collection('messages')
        .orderBy('timestamp', descending: false)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data();
        DateTime time = DateTime.now();
        if (data['timestamp'] != null) {
          time = (data['timestamp'] as Timestamp).toDate();
        }

        return MessageModel(
          id: doc.id,
          senderId: data['senderId'] as String? ?? '',
          receiverId: data['receiverId'] as String? ?? '',
          content: data['message'] as String? ?? '',
          timestamp: time,
          status: (data['isRead'] as bool? ?? false)
              ? MessageStatus.read
              : MessageStatus.sent,
          type: data['mediaUrl'] != null ? MessageType.image : MessageType.text,
          mediaUrl: data['mediaUrl'] as String?,
        );
      }).toList();
    });
  }

  @override
  Stream<Map<String, dynamic>?> getChatStatusStream(String chatId) {
    return firestore.collection('chats').doc(chatId).snapshots().map((snapshot) {
      if (snapshot.exists) {
        return snapshot.data();
      }
      return null;
    });
  }

  @override
  Stream<UserModel> getContactUserStream(String contactId) {
    return firestore.collection('users').doc(contactId).snapshots().map((snapshot) {
      final data = snapshot.data();
      if (data == null) throw Exception('User not found');

      final name = data['name'] as String? ?? 'No Name';
      final email = data['email'] as String? ?? '';
      final avatarUrl = data['avatarUrl'] as String? ?? 'https://ui-avatars.com/api/?name=${Uri.encodeComponent(name)}&background=6366F1&color=fff&size=200';

      DateTime lastSeenTime = DateTime.now();
      if (data['lastSeen'] != null) {
        lastSeenTime = (data['lastSeen'] as Timestamp).toDate();
      } else if (data['createdAt'] != null) {
        lastSeenTime = (data['createdAt'] as Timestamp).toDate();
      }

      return UserModel(
        id: snapshot.id,
        name: name,
        email: email,
        avatarUrl: avatarUrl,
        isOnline: data['isOnline'] as bool? ?? false,
        lastSeen: lastSeenTime,
      );
    });
  }

  @override
  Future<void> sendMessage(String chatId, String receiverId, String text) async {
    final uid = currentUid;
    await firestore
        .collection('chats')
        .doc(chatId)
        .collection('messages')
        .add({
      'senderId': uid,
      'receiverId': receiverId,
      'message': text,
      'timestamp': FieldValue.serverTimestamp(),
      'isRead': false,
    });

    final senderName = firebaseAuth.currentUser?.displayName ?? 'Someone';
    FcmService.sendPushNotification(
      receiverId: receiverId,
      title: 'New message from $senderName',
      body: text,
      senderId: uid,
    );

    await updateTypingStatus(chatId, false);
  }

  @override
  Future<void> updateTypingStatus(String chatId, bool isTyping) async {
    final uid = currentUid;
    await firestore.collection('chats').doc(chatId).set({
      'typing': isTyping,
      'typingUserId': isTyping ? uid : '',
    }, SetOptions(merge: true));
  }

  @override
  Future<void> markMessagesAsRead(String chatId, String receiverId) async {
    final uid = currentUid;
    final snapshot = await firestore
        .collection('chats')
        .doc(chatId)
        .collection('messages')
        .where('receiverId', isEqualTo: uid)
        .where('isRead', isEqualTo: false)
        .get();

    if (snapshot.docs.isEmpty) return;

    final batch = firestore.batch();
    for (final doc in snapshot.docs) {
      batch.update(doc.reference, {'isRead': true});
    }
    await batch.commit();
  }
}
