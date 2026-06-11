import 'package:equatable/equatable.dart';

abstract class ProfileEvent extends Equatable {
  const ProfileEvent();

  @override
  List<Object?> get props => [];
}

class LoadProfileRequested extends ProfileEvent {}

class UpdateNameRequested extends ProfileEvent {
  final String newName;

  const UpdateNameRequested(this.newName);

  @override
  List<Object?> get props => [newName];
}

class PickAvatarRequested extends ProfileEvent {}
