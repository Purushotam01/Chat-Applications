import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:chat_app/features/auth/data/models/user_model.dart';

abstract class HomeRemoteDataSource {
  Stream<List<UserModel>> getUsersStream();
}

class HomeRemoteDataSourceImpl implements HomeRemoteDataSource {
  final FirebaseFirestore firestore;
  final FirebaseAuth firebaseAuth;

  HomeRemoteDataSourceImpl({
    required this.firestore,
    required this.firebaseAuth,
  });

  @override
  Stream<List<UserModel>> getUsersStream() {
    final currentUid = firebaseAuth.currentUser?.uid;
    if (currentUid == null) {
      throw Exception("No authenticated user found.");
    }

    return firestore.collection('users').snapshots().map((snapshot) {
      return snapshot.docs
          .map((doc) {
            final data = doc.data();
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
              id: doc.id,
              name: name,
              email: email,
              avatarUrl: avatarUrl,
              isOnline: data['isOnline'] as bool? ?? false,
              lastSeen: lastSeenTime,
            );
          })
          .where((user) => user.id != currentUid)
          .toList();
    });
  }
}
