import 'dart:io';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:chat_app/core/theme/app_theme.dart';
import 'package:chat_app/core/theme/app_text_styles.dart';
import 'package:chat_app/features/auth/data/models/user_model.dart';
import 'package:chat_app/features/chat/domain/entities/message_entity.dart';
import 'package:chat_app/core/widgets/chat_bubble.dart';
import 'package:chat_app/features/chat/presentation/bloc/chat_bloc.dart';
import 'package:chat_app/features/chat/presentation/bloc/chat_event.dart';
import 'package:chat_app/features/chat/presentation/bloc/chat_state.dart';
import 'package:chat_app/injection_container.dart' as di;

class ChatScreen extends StatelessWidget {
  final UserModel contact;

  const ChatScreen({super.key, required this.contact});

  @override
  Widget build(BuildContext context) {
    final currentUid = FirebaseAuth.instance.currentUser?.uid ?? '';
    final chatId = currentUid.compareTo(contact.id) < 0
        ? '${currentUid}_${contact.id}'
        : '${contact.id}_$currentUid';

    return BlocProvider(
      create: (_) => di.sl<ChatBloc>()
        ..add(InitChatRequested(chatId, contact.id)),
      child: ChatScreenView(contact: contact, chatId: chatId, currentUid: currentUid),
    );
  }
}

class ChatScreenView extends StatefulWidget {
  final UserModel contact;
  final String chatId;
  final String currentUid;

  const ChatScreenView({
    super.key,
    required this.contact,
    required this.chatId,
    required this.currentUid,
  });

  @override
  State<ChatScreenView> createState() => _ChatScreenViewState();
}

class _ChatScreenViewState extends State<ChatScreenView> {
  final _messageController = TextEditingController();
  final _scrollController = ScrollController();
  Timer? _typingTimer;

  @override
  void dispose() {
    _typingTimer?.cancel();
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _sendTextMessage() {
    final text = _messageController.text.trim();
    if (text.isNotEmpty) {
      _messageController.clear();
      _typingTimer?.cancel();
      
      context.read<ChatBloc>().add(SendMessageRequested(widget.chatId, widget.contact.id, text));
      _scrollToBottom();
    }
  }

  void _triggerVoicePlaceholder() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Voice message feature placeholder (Ready to integrate)'),
        behavior: SnackBarBehavior.floating,
      ),
    );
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

    return Scaffold(
      appBar: AppBar(
        leadingWidth: 32,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: BlocBuilder<ChatBloc, ChatState>(
          builder: (context, state) {
            if (state is ChatLoaded) {
              final isOnline = state.contactUser.isOnline;
              final name = state.contactUser.name;
              final avatarUrl = state.contactUser.avatarUrl;
              final isTyping = state.isContactTyping;

              return Row(
                children: [
                  CircleAvatar(
                    radius: 18,
                    backgroundColor: AppTheme.primary,
                    backgroundImage: _getAvatarProvider(avatarUrl),
                    child: avatarUrl.isEmpty
                        ? Text(
                            name.isNotEmpty ? name[0].toUpperCase() : 'U',
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                          )
                        : null,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name,
                          style: AppTextStyles.bodyLarge.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          isTyping
                              ? 'Typing...'
                              : (isOnline ? 'Online' : 'Offline'),
                          style: AppTextStyles.caption.copyWith(
                            color: isTyping || isOnline
                                ? AppTheme.secondary
                                : Colors.grey,
                            fontWeight: isTyping
                                ? FontWeight.bold
                                : FontWeight.normal,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            }

            return Row(
              children: [
                CircleAvatar(
                  radius: 18,
                  backgroundColor: AppTheme.primary,
                  backgroundImage: _getAvatarProvider(widget.contact.avatarUrl),
                  child: widget.contact.avatarUrl.isEmpty
                      ? Text(
                          widget.contact.name.isNotEmpty ? widget.contact.name[0].toUpperCase() : 'U',
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                        )
                      : null,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.contact.name,
                        style: AppTextStyles.bodyLarge.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        'Loading...',
                        style: AppTextStyles.caption.copyWith(
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: BlocConsumer<ChatBloc, ChatState>(
                listener: (context, state) {
                  if (state is ChatLoaded) {
                    final hasUnread = state.messages.any(
                      (msg) => msg.receiverId == widget.currentUid && msg.status != MessageStatus.read,
                    );
                    if (hasUnread) {
                      context.read<ChatBloc>().add(MarkMessagesAsReadRequested(widget.chatId, widget.currentUid));
                    }
                    _scrollToBottom();
                  }
                },
                builder: (context, state) {
                  if (state is ChatLoading || state is ChatInitial) {
                    return const Center(
                      child: CircularProgressIndicator(color: AppTheme.primary),
                    );
                  }

                  if (state is ChatError) {
                    return Center(
                      child: Text("Error loading messages: ${state.message}"),
                    );
                  }

                  if (state is ChatLoaded) {
                    final messages = state.messages;

                    if (messages.isEmpty) {
                      return Center(
                        child: Text(
                          'Say hi to ${state.contactUser.name}!',
                          style: theme.textTheme.bodyLarge,
                        ),
                      );
                    }

                    return ListView.builder(
                      controller: _scrollController,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      itemCount: messages.length,
                      itemBuilder: (context, index) {
                        final msg = messages[index];
                        final isMe = msg.senderId == widget.currentUid;

                        return ChatBubble(
                          message: msg,
                          isMe: isMe,
                          onTapMedia: msg.mediaUrl != null
                              ? () {
                                  showDialog(
                                    context: context,
                                    builder: (_) => Dialog(
                                      child: msg.mediaUrl!.startsWith('http')
                                          ? Image.network(msg.mediaUrl!)
                                          : Image.file(File(msg.mediaUrl!)),
                                    ),
                                  );
                                }
                              : null,
                        );
                      },
                    );
                  }
                  return const SizedBox.shrink();
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12.0),
              child: Row(
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        const SizedBox(width: 16),
                        Expanded(
                            child: BlocBuilder<ChatBloc, ChatState>(
                              builder: (context, state) {
                                final isLocalTyping = state is ChatLoaded ? state.isLocalTyping : false;

                                return TextField(
                                  controller: _messageController,
                                  textInputAction: TextInputAction.send,
                                  onChanged: (value) {
                                    final text = value.trim();
                                    final bloc = context.read<ChatBloc>();

                                    if (text.isEmpty) {
                                      if (isLocalTyping) {
                                        _typingTimer?.cancel();
                                        bloc.add(UpdateTypingStatusRequested(widget.chatId, false));
                                      }
                                      return;
                                    }

                                    if (!isLocalTyping) {
                                      bloc.add(UpdateTypingStatusRequested(widget.chatId, true));
                                    }

                                    _typingTimer?.cancel();
                                    _typingTimer = Timer(
                                      const Duration(seconds: 2),
                                      () {
                                        if (mounted && isLocalTyping) {
                                          bloc.add(UpdateTypingStatusRequested(widget.chatId, false));
                                        }
                                      },
                                    );
                                  },
                                  onSubmitted: (_) => _sendTextMessage(),
                                  decoration: const InputDecoration(
                                    hintText: 'Message...',
                                    border: InputBorder.none,
                                    isDense: true,
                                    contentPadding: EdgeInsets.symmetric(
                                      vertical: 8,
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                          IconButton(
                            icon: const Icon(
                              Icons.mic_none_rounded,
                              color: AppTheme.primary,
                            ),
                            onPressed: _triggerVoicePlaceholder,
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppTheme.primary,
                    ),
                    child: IconButton(
                      icon: const Icon(
                        Icons.send_rounded,
                        color: Colors.white,
                        size: 20,
                      ),
                      onPressed: _sendTextMessage,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
