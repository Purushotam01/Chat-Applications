import 'package:chat_app/features/auth/domain/entities/user_entity.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel extends UserEntity {
  const UserModel({
    required super.id,
    required super.name,
    required super.email,
    required super.avatarUrl,
    required super.isOnline,
    required super.lastSeen,
  });

  UserModel copyWith({
    String? id,
    String? name,
    String? email,
    String? avatarUrl,
    bool? isOnline,
    DateTime? lastSeen,
  }) {
    return UserModel(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      isOnline: isOnline ?? this.isOnline,
      lastSeen: lastSeen ?? this.lastSeen,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'avatarUrl': avatarUrl,
      'isOnline': isOnline,
      'lastSeen': lastSeen.toIso8601String(),
    };
  }

  factory UserModel.fromMap(Map<String, dynamic> map) {
    DateTime parsedLastSeen = DateTime.now();
    if (map['lastSeen'] != null) {
      if (map['lastSeen'] is String) {
        parsedLastSeen = DateTime.parse(map['lastSeen'] as String);
      } else if (map['lastSeen'] is Timestamp) {
        parsedLastSeen = (map['lastSeen'] as Timestamp).toDate();
      }
    }

    return UserModel(
      id: (map['id'] ?? map['uid'] ?? '') as String,
      name: (map['name'] ?? 'User') as String,
      email: (map['email'] ?? '') as String,
      avatarUrl: (map['avatarUrl'] ?? '') as String,
      isOnline: map['isOnline'] as bool? ?? false,
      lastSeen: parsedLastSeen,
    );
  }
}
