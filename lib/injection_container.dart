import 'package:get_it/get_it.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:chat_app/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:chat_app/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:chat_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:chat_app/features/auth/domain/usecases/auth_usecases.dart';
import 'package:chat_app/features/auth/domain/usecases/check_session_usecase.dart';
import 'package:chat_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:chat_app/features/profile/data/datasources/profile_remote_data_source.dart';
import 'package:chat_app/features/profile/data/repositories/profile_repository_impl.dart';
import 'package:chat_app/features/profile/domain/repositories/profile_repository.dart';
import 'package:chat_app/features/profile/domain/usecases/profile_usecases.dart';
import 'package:chat_app/features/profile/presentation/bloc/profile_bloc.dart';
import 'package:chat_app/features/home/data/datasources/home_remote_data_source.dart';
import 'package:chat_app/features/home/data/repositories/home_repository_impl.dart';
import 'package:chat_app/features/home/domain/repositories/home_repository.dart';
import 'package:chat_app/features/home/domain/usecases/home_usecases.dart';
import 'package:chat_app/features/home/presentation/bloc/home_bloc.dart';
import 'package:chat_app/features/chat/data/datasources/chat_remote_data_source.dart';
import 'package:chat_app/features/chat/data/repositories/chat_repository_impl.dart';
import 'package:chat_app/features/chat/domain/repositories/chat_repository.dart';
import 'package:chat_app/features/chat/domain/usecases/chat_usecases.dart';
import 'package:chat_app/features/chat/presentation/bloc/chat_bloc.dart';

import 'package:hive/hive.dart';
import 'package:chat_app/features/auth/data/datasources/auth_local_data_source.dart';
import 'package:chat_app/features/chat/data/datasources/chat_local_data_source.dart';
import 'package:chat_app/features/home/data/datasources/home_local_data_source.dart';

final sl = GetIt.instance;

Future<void> init() async {
  sl.registerLazySingleton(() => FirebaseAuth.instance);
  sl.registerLazySingleton(() => FirebaseFirestore.instance);
  sl.registerLazySingleton<Box>(() => Hive.box('auth_box'), instanceName: 'auth_box');
  sl.registerLazySingleton<Box>(() => Hive.box('chat_box'), instanceName: 'chat_box');
  sl.registerLazySingleton<Box>(() => Hive.box('home_box'), instanceName: 'home_box');

  sl.registerLazySingleton<AuthLocalDataSource>(
    () => AuthLocalDataSourceImpl(authBox: sl(instanceName: 'auth_box')),
  );

  sl.registerLazySingleton<AuthRemoteDataSource>(
    () => AuthRemoteDataSourceImpl(
      firebaseAuth: sl(),
      firestore: sl(),
    ),
  );

  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(
      remoteDataSource: sl(),
      localDataSource: sl(),
    ),
  );

  sl.registerLazySingleton(() => LoginUseCase(sl()));
  sl.registerLazySingleton(() => SignUpUseCase(sl()));
  sl.registerLazySingleton(() => LogoutUseCase(sl()));
  sl.registerLazySingleton(() => CheckSessionUseCase(sl()));

  sl.registerFactory(
    () => AuthBloc(
      loginUseCase: sl(),
      signUpUseCase: sl(),
      logoutUseCase: sl(),
      checkSessionUseCase: sl(),
    ),
  );

  sl.registerLazySingleton(() => ImagePicker());

  sl.registerLazySingleton<ProfileRemoteDataSource>(
    () => ProfileRemoteDataSourceImpl(
      firebaseAuth: sl(),
      firestore: sl(),
    ),
  );

  sl.registerLazySingleton<ProfileRepository>(
    () => ProfileRepositoryImpl(
      remoteDataSource: sl(),
      localDataSource: sl(),
    ),
  );

  sl.registerLazySingleton(() => LoadCurrentUserUseCase(sl()));
  sl.registerLazySingleton(() => UpdateNameUseCase(sl()));
  sl.registerLazySingleton(() => UpdateAvatarUseCase(sl()));

  sl.registerFactory(
    () => ProfileBloc(
      loadCurrentUserUseCase: sl(),
      updateNameUseCase: sl(),
      updateAvatarUseCase: sl(),
      imagePicker: sl(),
    ),
  );

  sl.registerLazySingleton<HomeLocalDataSource>(
    () => HomeLocalDataSourceImpl(homeBox: sl(instanceName: 'home_box')),
  );

  sl.registerLazySingleton<HomeRemoteDataSource>(
    () => HomeRemoteDataSourceImpl(
      firestore: sl(),
      firebaseAuth: sl(),
    ),
  );

  sl.registerLazySingleton<HomeRepository>(
    () => HomeRepositoryImpl(
      remoteDataSource: sl(),
      localDataSource: sl(),
    ),
  );

  sl.registerLazySingleton(() => GetUsersStreamUseCase(sl()));

  sl.registerFactory(
    () => HomeBloc(
      getUsersStreamUseCase: sl(),
    ),
  );


  sl.registerLazySingleton<ChatLocalDataSource>(
    () => ChatLocalDataSourceImpl(chatBox: sl(instanceName: 'chat_box')),
  );

  sl.registerLazySingleton<ChatRemoteDataSource>(
    () => ChatRemoteDataSourceImpl(
      firestore: sl(),
      firebaseAuth: sl(),
    ),
  );

  sl.registerLazySingleton<ChatRepository>(
    () => ChatRepositoryImpl(
      remoteDataSource: sl(),
      localDataSource: sl(),
    ),
  );

  sl.registerLazySingleton(() => GetMessagesStreamUseCase(sl()));
  sl.registerLazySingleton(() => GetChatStatusStreamUseCase(sl()));
  sl.registerLazySingleton(() => GetContactUserStreamUseCase(sl()));
  sl.registerLazySingleton(() => SendMessageUseCase(sl()));
  sl.registerLazySingleton(() => UpdateTypingStatusUseCase(sl()));
  sl.registerLazySingleton(() => MarkMessagesAsReadUseCase(sl()));

  sl.registerFactory(
    () => ChatBloc(
      getMessagesStreamUseCase: sl(),
      getChatStatusStreamUseCase: sl(),
      getContactUserStreamUseCase: sl(),
      sendMessageUseCase: sl(),
      updateTypingStatusUseCase: sl(),
      markMessagesAsReadUseCase: sl(),
    ),
  );
}
