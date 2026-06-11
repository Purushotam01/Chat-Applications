import 'dart:io';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:chat_app/core/theme/app_theme.dart';
import 'package:chat_app/core/theme/app_text_styles.dart';
import 'package:chat_app/core/widgets/empty_state.dart';
import 'package:chat_app/core/widgets/loading_state.dart';
import 'package:chat_app/core/widgets/error_state.dart';
import 'package:chat_app/features/chat/presentation/pages/chat_screen.dart';
import 'package:chat_app/features/profile/presentation/pages/profile_screen.dart';
import 'package:chat_app/features/home/presentation/bloc/home_bloc.dart';
import 'package:chat_app/features/home/presentation/bloc/home_event.dart';
import 'package:chat_app/features/home/presentation/bloc/home_state.dart';
import 'package:chat_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:chat_app/features/auth/presentation/bloc/auth_event.dart';
import 'package:chat_app/features/auth/presentation/bloc/auth_state.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:chat_app/features/auth/data/models/user_model.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with WidgetsBindingObserver {
  late final String currentUid;
  final _searchController = TextEditingController();

  late final DateTime _listenerStartTime;
  StreamSubscription<QuerySnapshot>? _messagesSubscription;
  final Set<String> _processedMessageIds = {};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);

    currentUid = FirebaseAuth.instance.currentUser?.uid ?? '';

    context.read<HomeBloc>().add(LoadUsersRequested());

    _setOnlineStatus(true);

    _searchController.addListener(() {
      context.read<HomeBloc>().add(UpdateSearchQueryRequested(_searchController.text));
    });

    _listenerStartTime = DateTime.now();
    _setupFirestoreMessageListener();
  }

  void _setupFirestoreMessageListener() {
    if (currentUid.isEmpty) return;

    _messagesSubscription = FirebaseFirestore.instance
        .collectionGroup('messages')
        .where('receiverId', isEqualTo: currentUid)
        .snapshots()
        .listen((snapshot) async {
      for (var change in snapshot.docChanges) {
        if (change.type == DocumentChangeType.added ||
            change.type == DocumentChangeType.modified) {
          final docId = change.doc.id;
          if (_processedMessageIds.contains(docId)) continue;

          final data = change.doc.data();
          if (data == null) continue;

          final timestampField = data['timestamp'];
          final DateTime messageTime = timestampField is Timestamp
              ? timestampField.toDate()
              : DateTime.now();

          if (messageTime.isAfter(_listenerStartTime)) {
            _processedMessageIds.add(docId);

            final senderId = data['senderId'] as String?;
            if (senderId == null || senderId == currentUid) continue;

            final senderDoc = await FirebaseFirestore.instance
                .collection('users')
                .doc(senderId)
                .get();
            final senderName = senderDoc.data()?['name'] ?? 'Someone';

            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text("New message from $senderName"),
                  behavior: SnackBarBehavior.floating,
                ),
              );
            }
          }
        }
      }
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _messagesSubscription?.cancel();
    if (currentUid.isNotEmpty) {
      _setOnlineStatus(false);
    }
    _searchController.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    if (currentUid.isEmpty) return;

    if (state == AppLifecycleState.resumed) {
      _setOnlineStatus(true);
    } else if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.detached ||
        state == AppLifecycleState.inactive) {
      _setOnlineStatus(false);
    }
  }

  void _setOnlineStatus(bool isOnline) {
    FirebaseFirestore.instance
        .collection('users')
        .doc(currentUid)
        .set({
      'isOnline': isOnline,
      'lastSeen': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  ImageProvider? _getAvatarProvider(String avatarUrl) {
    if (avatarUrl.isEmpty) return null;
    if (avatarUrl.startsWith('http')) {
      return NetworkImage(avatarUrl);
    }
    return FileImage(File(avatarUrl));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: BlocBuilder<AuthBloc, AuthState>(
          builder: (context, state) {
            if (state is AuthAuthenticated) {
              return Text(
                state.user.name,
                style: AppTextStyles.titleLarge.copyWith(fontWeight: FontWeight.bold),
              );
            }
            return const Text("Loading...");
          },
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: BlocBuilder<AuthBloc, AuthState>(
              builder: (context, state) {
                if (state is AuthAuthenticated) {
                  return GestureDetector(
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const ProfileScreen(),
                        ),
                      ).then((_) {
                        if (!context.mounted) return;
                        context.read<HomeBloc>().add(LoadUsersRequested());
                        context.read<AuthBloc>().add(CheckSessionRequested());
                      });
                    },
                    child: CircleAvatar(
                      radius: 18,
                      backgroundColor: AppTheme.primary,
                      backgroundImage: _getAvatarProvider(state.user.avatarUrl),
                      child: state.user.avatarUrl.isEmpty
                          ? Text(
                              state.user.name.isNotEmpty ? state.user.name[0].toUpperCase() : 'U',
                              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                            )
                          : null,
                    ),
                  );
                }
                return const CircleAvatar(
                  radius: 18,
                  backgroundColor: AppTheme.primary,
                  child: Icon(Icons.person_outline_rounded, size: 20, color: Colors.white),
                );
              },
            ),
          ),
        ],
      ),
      body: BlocBuilder<HomeBloc, HomeState>(
        builder: (context, state) {
          if (state is HomeLoading || state is HomeInitial) {
            return const LoadingState(message: "Fetching users...");
          }

          if (state is HomeError) {
            return ErrorState(
              message: state.message,
              onRetry: () => context.read<HomeBloc>().add(LoadUsersRequested()),
            );
          }

          if (state is HomeLoaded) {
            final filteredUsers = state.filteredUsers;

            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16.0,
                    vertical: 12.0,
                  ),
                  child: TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      hintText: 'Search users...',
                      prefixIcon: const Icon(Icons.search_rounded),
                      filled: true,
                      fillColor: isDark ? AppTheme.darkSurface : Colors.white,
                      contentPadding: const EdgeInsets.symmetric(vertical: 12),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide.none,
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide(
                          color: isDark ? Colors.white10 : Colors.grey.shade200,
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: const BorderSide(
                          color: AppTheme.primary,
                          width: 2,
                        ),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: filteredUsers.isEmpty
                      ? const EmptyState(
                          icon: Icons.people_outline_rounded,
                          title: 'No users found',
                          description: 'There are no other registered users in the app yet',
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          itemCount: filteredUsers.length,
                          separatorBuilder: (context, index) => const SizedBox(height: 12),
                          itemBuilder: (context, index) {
                            final user = filteredUsers[index];

                            return Container(
                              decoration: BoxDecoration(
                                color: isDark ? AppTheme.darkSurface : Colors.white,
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: isDark ? Colors.white10 : Colors.grey.shade100,
                                ),
                              ),
                              child: ListTile(
                                contentPadding: const EdgeInsets.all(12),
                                onTap: () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (_) => ChatScreen(
                                        contact: UserModel(
                                          id: user.id,
                                          name: user.name,
                                          email: user.email,
                                          avatarUrl: user.avatarUrl,
                                          isOnline: user.isOnline,
                                          lastSeen: user.lastSeen,
                                        ),
                                      ),
                                    ),
                                  );
                                },
                                leading: Stack(
                                  children: [
                                    CircleAvatar(
                                      radius: 26,
                                      backgroundColor: AppTheme.primary,
                                      backgroundImage: _getAvatarProvider(user.avatarUrl),
                                      child: user.avatarUrl.isEmpty
                                          ? Text(
                                              user.name.isNotEmpty ? user.name[0].toUpperCase() : 'U',
                                              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 20),
                                            )
                                          : null,
                                    ),
                                    Positioned(
                                      bottom: 0,
                                      right: 0,
                                      child: Container(
                                        width: 14,
                                        height: 14,
                                        decoration: BoxDecoration(
                                          color: user.isOnline ? AppTheme.secondary : Colors.grey,
                                          shape: BoxShape.circle,
                                          border: Border.all(
                                            color: isDark ? AppTheme.darkBg : Colors.white,
                                            width: 2,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                title: Text(
                                  user.name,
                                  style: theme.textTheme.titleLarge?.copyWith(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ],
            );
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }
}
