import 'package:equatable/equatable.dart';

class UserEntity extends Equatable {
  final String id;
  final String name;
  final String email;
  final String avatarUrl;
  final bool isOnline;
  final DateTime lastSeen;

  const UserEntity({
    required this.id,
    required this.name,
    required this.email,
    required this.avatarUrl,
    required this.isOnline,
    required this.lastSeen,
  });

  @override
  List<Object?> get props => [id, name, email, avatarUrl, isOnline, lastSeen];
}
