import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:chat_app/features/profile/domain/usecases/profile_usecases.dart';
import 'package:chat_app/features/profile/presentation/bloc/profile_event.dart';
import 'package:chat_app/features/profile/presentation/bloc/profile_state.dart';

class ProfileBloc extends Bloc<ProfileEvent, ProfileState> {
  final LoadCurrentUserUseCase loadCurrentUserUseCase;
  final UpdateNameUseCase updateNameUseCase;
  final UpdateAvatarUseCase updateAvatarUseCase;
  final ImagePicker imagePicker;

  ProfileBloc({
    required this.loadCurrentUserUseCase,
    required this.updateNameUseCase,
    required this.updateAvatarUseCase,
    required this.imagePicker,
  }) : super(ProfileInitial()) {
    on<LoadProfileRequested>(_onLoadProfileRequested);
    on<UpdateNameRequested>(_onUpdateNameRequested);
    on<PickAvatarRequested>(_onPickAvatarRequested);
  }

  Future<void> _onLoadProfileRequested(LoadProfileRequested event, Emitter<ProfileState> emit) async {
    emit(ProfileLoading());
    try {
      final user = await loadCurrentUserUseCase();
      if (user != null) {
        emit(ProfileLoaded(user));
      } else {
        emit(const ProfileError('User not found in session'));
      }
    } catch (e) {
      emit(ProfileError(e.toString()));
    }
  }

  Future<void> _onUpdateNameRequested(UpdateNameRequested event, Emitter<ProfileState> emit) async {
    final currentState = state;
    if (currentState is ProfileLoaded) {
      try {
        final updatedUser = await updateNameUseCase(event.newName);
        emit(ProfileLoaded(updatedUser));
      } catch (e) {
        emit(ProfileError(e.toString()));
      }
    }
  }

  Future<void> _onPickAvatarRequested(PickAvatarRequested event, Emitter<ProfileState> emit) async {
    final currentState = state;
    if (currentState is ProfileLoaded) {
      try {
        final file = await imagePicker.pickImage(source: ImageSource.gallery, imageQuality: 60);
        if (file != null) {
          emit(ProfileLoading());
          final updatedUser = await updateAvatarUseCase(file.path);
          emit(ProfileLoaded(updatedUser));
        }
      } catch (e) {
        emit(ProfileError(e.toString()));
      }
    }
  }
}
