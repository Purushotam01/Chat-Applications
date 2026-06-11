import 'dart:io';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:chat_app/features/auth/data/models/user_model.dart';
import 'package:chat_app/core/services/notification_service.dart';

abstract class AuthRemoteDataSource {
  Future<UserModel> login(String email, String password);
  Future<UserModel> signUp(String name, String email, String password, File? profileImage);
  Future<void> logout();
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final FirebaseAuth firebaseAuth;
  final FirebaseFirestore firestore;

  AuthRemoteDataSourceImpl({
    required this.firebaseAuth,
    required this.firestore,
  });

  String _handleAuthException(FirebaseAuthException e) {
    switch (e.code) {
      case 'invalid-credential':
        return 'Incorrect email or password. Please try again.';
      case 'user-not-found':
        return 'No user found with this email. Please sign up first.';
      case 'wrong-password':
        return 'Incorrect password. Please try again.';
      case 'email-already-in-use':
        return 'This email is already in use by another account.';
      case 'invalid-email':
        return 'Please enter a valid email address.';
      case 'weak-password':
        return 'The password is too weak. Please use at least 6 characters.';
      case 'user-disabled':
        return 'This user account has been disabled.';
      case 'network-request-failed':
        return 'A network error occurred. Please check your internet connection.';
      default:
        return e.message ?? 'An unexpected authentication error occurred.';
    }
  }

  @override
  Future<UserModel> login(String email, String password) async {
    try {
      final credential = await firebaseAuth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      final uid = credential.user!.uid;
      final nameStr = email.split('@')[0];

      await firestore.collection('users').doc(uid).set({
        'uid': uid,
        'isOnline': true,
        'lastSeen': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      final userMap = {
        'id': uid,
        'name': credential.user?.displayName ?? (nameStr.isNotEmpty ? nameStr[0].toUpperCase() + nameStr.substring(1) : 'User'),
        'email': email,
        'avatarUrl': credential.user?.photoURL ?? 'https://ui-avatars.com/api/?name=${Uri.encodeComponent(nameStr)}&background=6366F1&color=fff&size=200',
        'isOnline': true,
        'lastSeen': DateTime.now().toIso8601String(),
      };

      await NotificationService.saveTokenToDatabase(uid);

      return UserModel.fromMap(userMap);
    } on FirebaseAuthException catch (e) {
      throw Exception(_handleAuthException(e));
    } catch (e) {
      throw Exception('An unexpected error occurred: $e');
    }
  }

  @override
  Future<UserModel> signUp(String name, String email, String password, File? profileImage) async {
    try {
      final credential = await firebaseAuth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      if (credential.user != null) {
        await credential.user!.updateDisplayName(name);
      }

      final avatarUrl = profileImage != null
          ? profileImage.path
          : 'https://ui-avatars.com/api/?name=${Uri.encodeComponent(name)}&background=6366F1&color=fff&size=200';

      if (profileImage == null && credential.user != null) {
        await credential.user!.updatePhotoURL(avatarUrl);
      }

      String uid = credential.user!.uid;

      await firestore.collection('users').doc(uid).set({
        'uid': uid,
        'name': name,
        'email': email,
        'isOnline': true,
        'createdAt': FieldValue.serverTimestamp(),
        'avatarUrl': avatarUrl,
      }, SetOptions(merge: true));

      final userMap = {
        'id': uid,
        'name': name,
        'email': email,
        'avatarUrl': avatarUrl,
        'isOnline': true,
        'lastSeen': DateTime.now().toIso8601String(),
      };

      await NotificationService.saveTokenToDatabase(uid);

      return UserModel.fromMap(userMap);
    } on FirebaseAuthException catch (e) {
      throw Exception(_handleAuthException(e));
    } catch (e) {
      throw Exception('An unexpected error occurred: $e');
    }
  }

  @override
  Future<void> logout() async {
    final uid = firebaseAuth.currentUser?.uid;
    if (uid != null) {
      await firestore.collection('users').doc(uid).set({
        'isOnline': false,
        'lastSeen': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    }
    await firebaseAuth.signOut();
  }
}
