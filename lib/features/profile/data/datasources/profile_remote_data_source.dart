import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:chat_app/features/auth/data/models/user_model.dart';

abstract class ProfileRemoteDataSource {
  Future<UserModel?> loadCurrentUser();
  Future<UserModel> updateName(String newName);
  Future<UserModel> updateAvatar(String avatarPath);
}

class ProfileRemoteDataSourceImpl implements ProfileRemoteDataSource {
  final FirebaseAuth firebaseAuth;
  final FirebaseFirestore firestore;

  ProfileRemoteDataSourceImpl({
    required this.firebaseAuth,
    required this.firestore,
  });

  @override
  Future<UserModel?> loadCurrentUser() async {
    final uid = firebaseAuth.currentUser?.uid;
    if (uid == null) return null;
    final doc = await firestore.collection('users').doc(uid).get();
    if (doc.exists && doc.data() != null) {
      return UserModel.fromMap(doc.data()!);
    }
    return null;
  }

  @override
  Future<UserModel> updateName(String newName) async {
    final uid = firebaseAuth.currentUser?.uid;
    if (uid == null) throw Exception('No user found');

    await firestore.collection('users').doc(uid).set({
      'name': newName,
    }, SetOptions(merge: true));
    
    final doc = await firestore.collection('users').doc(uid).get();
    return UserModel.fromMap(doc.data()!);
  }

  @override
  Future<UserModel> updateAvatar(String avatarPath) async {
    final uid = firebaseAuth.currentUser?.uid;
    if (uid == null) throw Exception('No user found');

    await firestore.collection('users').doc(uid).set({
      'avatarUrl': avatarPath,
    }, SetOptions(merge: true));
    
    final doc = await firestore.collection('users').doc(uid).get();
    return UserModel.fromMap(doc.data()!);
  }
}
