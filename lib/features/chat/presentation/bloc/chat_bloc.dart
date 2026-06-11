import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rxdart/rxdart.dart';
import 'package:chat_app/features/chat/domain/usecases/chat_usecases.dart';
import 'package:chat_app/features/chat/presentation/bloc/chat_event.dart';
import 'package:chat_app/features/chat/presentation/bloc/chat_state.dart';

class ChatBloc extends Bloc<ChatEvent, ChatState> {
  final GetMessagesStreamUseCase getMessagesStreamUseCase;
  final GetChatStatusStreamUseCase getChatStatusStreamUseCase;
  final GetContactUserStreamUseCase getContactUserStreamUseCase;
  final SendMessageUseCase sendMessageUseCase;
  final UpdateTypingStatusUseCase updateTypingStatusUseCase;
  final MarkMessagesAsReadUseCase markMessagesAsReadUseCase;

  StreamSubscription? _chatSubscription;

  ChatBloc({
    required this.getMessagesStreamUseCase,
    required this.getChatStatusStreamUseCase,
    required this.getContactUserStreamUseCase,
    required this.sendMessageUseCase,
    required this.updateTypingStatusUseCase,
    required this.markMessagesAsReadUseCase,
  }) : super(ChatInitial()) {
    on<InitChatRequested>(_onInitChatRequested);
    on<SendMessageRequested>(_onSendMessageRequested);
    on<UpdateTypingStatusRequested>(_onUpdateTypingStatusRequested);
    on<MarkMessagesAsReadRequested>(_onMarkMessagesAsReadRequested);
  }

  Future<void> _onInitChatRequested(InitChatRequested event, Emitter<ChatState> emit) async {
    emit(ChatLoading());

    final stream = Rx.combineLatest3(
      getMessagesStreamUseCase(event.chatId),
      getChatStatusStreamUseCase(event.chatId),
      getContactUserStreamUseCase(event.contactId),
      (messages, chatStatus, contactUser) {
        final isContactTyping = chatStatus?['typing'] == true &&
            chatStatus?['typingUserId'] == event.contactId;

        return ChatLoaded(
          messages: messages,
          contactUser: contactUser,
          isContactTyping: isContactTyping,
          isLocalTyping: state is ChatLoaded ? (state as ChatLoaded).isLocalTyping : false,
        );
      },
    );

    await emit.forEach(
      stream,
      onData: (data) => data,
      onError: (error, stackTrace) => ChatError(error.toString()),
    );
  }

  Future<void> _onSendMessageRequested(SendMessageRequested event, Emitter<ChatState> emit) async {
    try {
      if (state is ChatLoaded) {
        emit((state as ChatLoaded).copyWith(isLocalTyping: false));
      }
      await sendMessageUseCase(event.chatId, event.receiverId, event.text);
    } catch (e) {
      emit(ChatError(e.toString()));
    }
  }

  Future<void> _onUpdateTypingStatusRequested(UpdateTypingStatusRequested event, Emitter<ChatState> emit) async {
    try {
      if (state is ChatLoaded) {
        emit((state as ChatLoaded).copyWith(isLocalTyping: event.isTyping));
      }
      await updateTypingStatusUseCase(event.chatId, event.isTyping);
    } catch (e) {

    }
  }

  Future<void> _onMarkMessagesAsReadRequested(MarkMessagesAsReadRequested event, Emitter<ChatState> emit) async {
    try {
      await markMessagesAsReadUseCase(event.chatId, event.receiverId);
    } catch (e) {

    }
  }

  @override
  Future<void> close() {
    _chatSubscription?.cancel();
    return super.close();
  }
}
