import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:chat_app/firebase_options.dart';
import 'package:chat_app/core/theme/app_theme.dart';
import 'package:chat_app/features/splash/presentation/pages/splash_screen.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:chat_app/core/services/notification_service.dart';
import 'package:chat_app/injection_container.dart' as di;
import 'package:chat_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:chat_app/features/profile/presentation/bloc/profile_bloc.dart';
import 'package:chat_app/features/home/presentation/bloc/home_bloc.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Hive.initFlutter();
  await Hive.openBox('auth_box');
  await Hive.openBox('chat_box');
  await Hive.openBox('home_box');

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  await di.init();
  await NotificationService.initialize();
  FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  ThemeMode _themeMode = ThemeMode.dark;

  void toggleTheme() {
    setState(() {
      _themeMode = _themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => di.sl<AuthBloc>()),
        BlocProvider(create: (_) => di.sl<ProfileBloc>()),
        BlocProvider(create: (_) => di.sl<HomeBloc>()),
      ],
      child: ThemeModeToggle(
        toggleTheme: toggleTheme,
        child: MaterialApp(
          title: 'Nova Chat',
          navigatorKey: navigatorKey,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: _themeMode,
          home: const SplashScreen(),
        ),
      ),
    );
  }
}

class ThemeModeToggle extends InheritedWidget {
  final VoidCallback toggleTheme;

  const ThemeModeToggle({
    super.key,
    required this.toggleTheme,
    required super.child,
  });

  static ThemeModeToggle? of(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<ThemeModeToggle>();
  }

  @override
  bool updateShouldNotify(ThemeModeToggle oldWidget) => false;
}
