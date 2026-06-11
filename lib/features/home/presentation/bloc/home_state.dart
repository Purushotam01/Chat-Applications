import 'package:equatable/equatable.dart';
import 'package:chat_app/features/auth/domain/entities/user_entity.dart';

abstract class HomeState extends Equatable {
  const HomeState();

  @override
  List<Object?> get props => [];
}

class HomeInitial extends HomeState {}

class HomeLoading extends HomeState {}

class HomeLoaded extends HomeState {
  final List<UserEntity> users;
  final String searchQuery;

  const HomeLoaded(this.users, this.searchQuery);

  List<UserEntity> get filteredUsers {
    if (searchQuery.isEmpty) return users;
    return users.where((user) {
      return user.name.toLowerCase().contains(searchQuery) ||
          user.email.toLowerCase().contains(searchQuery);
    }).toList();
  }

  HomeLoaded copyWith({
    List<UserEntity>? users,
    String? searchQuery,
  }) {
    return HomeLoaded(
      users ?? this.users,
      searchQuery ?? this.searchQuery,
    );
  }

  @override
  List<Object?> get props => [users, searchQuery];
}

class HomeError extends HomeState {
  final String message;

  const HomeError(this.message);

  @override
  List<Object?> get props => [message];
}
