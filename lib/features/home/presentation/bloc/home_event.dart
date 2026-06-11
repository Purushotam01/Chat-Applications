import 'package:equatable/equatable.dart';

abstract class HomeEvent extends Equatable {
  const HomeEvent();

  @override
  List<Object?> get props => [];
}

class LoadUsersRequested extends HomeEvent {}

class UpdateSearchQueryRequested extends HomeEvent {
  final String query;

  const UpdateSearchQueryRequested(this.query);

  @override
  List<Object?> get props => [query];
}
