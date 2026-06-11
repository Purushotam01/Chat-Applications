import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:chat_app/features/home/domain/usecases/home_usecases.dart';
import 'package:chat_app/features/home/presentation/bloc/home_event.dart';
import 'package:chat_app/features/home/presentation/bloc/home_state.dart';

class HomeBloc extends Bloc<HomeEvent, HomeState> {
  final GetUsersStreamUseCase getUsersStreamUseCase;
  StreamSubscription? _usersSubscription;

  HomeBloc({
    required this.getUsersStreamUseCase,
  }) : super(HomeInitial()) {
    on<LoadUsersRequested>(_onLoadUsersRequested);
    on<UpdateSearchQueryRequested>(_onUpdateSearchQueryRequested);
  }

  Future<void> _onLoadUsersRequested(LoadUsersRequested event, Emitter<HomeState> emit) async {
    emit(HomeLoading());
    try {
      await emit.forEach(
        getUsersStreamUseCase(),
        onData: (users) {
          final currentState = state;
          final currentSearchQuery = currentState is HomeLoaded ? currentState.searchQuery : '';
          return HomeLoaded(users, currentSearchQuery);
        },
        onError: (error, stackTrace) => HomeError(error.toString()),
      );
    } catch (e) {
      emit(HomeError(e.toString()));
    }
  }

  void _onUpdateSearchQueryRequested(UpdateSearchQueryRequested event, Emitter<HomeState> emit) {
    final currentState = state;
    if (currentState is HomeLoaded) {
      emit(currentState.copyWith(searchQuery: event.query));
    }
  }

  @override
  Future<void> close() {
    _usersSubscription?.cancel();
    return super.close();
  }
}
