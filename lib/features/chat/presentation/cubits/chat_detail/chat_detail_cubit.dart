import 'dart:async';
import 'dart:developer';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:vignesh_project_01/core/exceptions/api_error_code.dart';
import 'package:vignesh_project_01/core/exceptions/failure.dart';
import 'package:vignesh_project_01/core/utils/enums.dart';
import 'package:vignesh_project_01/features/chat/domain/entities/message_entity.dart';
import 'package:vignesh_project_01/features/chat/domain/repositories/chat_repository.dart';
import 'package:vignesh_project_01/features/chat/presentation/cubits/chat_detail/chat_detail_states.dart';
import 'package:vignesh_project_01/shared/presentation/cubits/session_scoped.dart';

class ChatDetailCubit extends Cubit<ChatDetailState>
    with SessionScoped<ChatDetailState> {
  final ChatRepository chatRepository;

  ChatDetailCubit({required this.chatRepository})
    : super(const ChatDetailInitial()) {
    log('ChatDetailCubit created: $hashCode');
  }

  String? currentChatRoomId;

  /// Opens chat [id]: shows cached messages, then the server's, with the
  /// unread divider placed from the server's unread count. Marks the chat
  /// read once that's done, so the count isn't cleared before it's used.
  Future<void> getChatDetail({required String id}) async {
    final session = this.session;
    chatRepository.openChat(id);
    emit(const ChatDetailLoading());

    final localResult = chatRepository.getChatDetail(id: id);
    localResult.fold((failure) => null, (response) {
      emit(
        ChatDetailLoaded(
          messages: response.messages?.reversed.toList() ?? [],
          isTyping: false,
          isSyncing: true,
        ),
      );
    });

    final syncResult = await chatRepository.syncChatDetail(id: id);
    if (!isCurrentSession(session)) return;

    syncResult.fold(
      (failure) {
        if (_closeChatIfUnavailable(id, failure)) return;
        if (state is! ChatDetailLoaded) {
          emit(ChatDetailFailure(failure));
        }
      },
      (response) {
        // Keep messages the server doesn't have yet, so a sync that
        // finishes mid-send doesn't make them disappear.
        final messages = [
          ..._unsentMessages(),
          ...?response.messages?.reversed,
        ];
        emit(
          ChatDetailLoaded(
            messages: messages,
            isTyping: false,
            isSyncing: false,
            firstUnreadMessageId: _firstUnreadId(
              messages,
              response.unreadCount,
            ),
            unreadCount: response.unreadCount,
          ),
        );
        // Not if the user left while this loaded.
        if (currentChatRoomId == id) {
          unawaited(chatRepository.markChatRead(id));
        }
      },
    );
  }

  /// Emits [ChatDetailUnavailable] if [failure] means chat [chatId] is
  /// gone or not the user's, and that chat is the one on screen. Cached
  /// messages don't help here, so this applies even when they're shown.
  bool _closeChatIfUnavailable(String? chatId, Failure failure) {
    final isUnavailable = switch (failure.code) {
      ApiErrorCode.chatNotParticipant || ApiErrorCode.chatNotFound => true,
      _ => false,
    };
    if (!isUnavailable || chatId == null || chatId != currentChatRoomId) {
      return false;
    }
    emit(ChatDetailUnavailable(failure));
    return true;
  }

  /// Call when the chat screen closes.
  void leaveChat() {
    final id = currentChatRoomId;
    if (id != null) chatRepository.closeChat(id);
    currentChatRoomId = null;
  }

  /// The [unreadCount]th newest message from the other participant in
  /// [messages] (newest first), or their oldest loaded one if fewer are
  /// loaded.
  static String? _firstUnreadId(List<MessageEntity> messages, int unreadCount) {
    if (unreadCount <= 0) return null;
    String? id;
    var seen = 0;
    for (final message in messages) {
      if (message.isSentByMe) continue;
      id = message.id;
      if (++seen == unreadCount) break;
    }
    return id;
  }

  List<MessageEntity> _unsentMessages() {
    final current = state;
    if (current is! ChatDetailLoaded) return const [];
    return current.messages
        .where(
          (m) =>
              m.status == MessageStatus.pending ||
              m.status == MessageStatus.failed,
        )
        .toList();
  }

  void addIncomingMessage(MessageEntity data) {
    if (data.chatRoomId != currentChatRoomId) return;
    if (state is ChatDetailLoaded) {
      log('➕ Adding incoming message to list');
      final currentState = state as ChatDetailLoaded;
      emit(
        currentState.copyWith(
          messages: [data, ...currentState.messages],
          isTyping: false,
          isSyncing: false,
        ),
      );
    } else {
      log('⚠️ addIncomingMessage ignored: State is ${state.runtimeType}');
    }
  }

  void addOutgoingMessage(MessageEntity data) {
    final currentState = state;
    if (currentState is ChatDetailLoaded) {
      emit(currentState.copyWith(messages: [data, ...currentState.messages]));
    } else {
      log('⚠️ addOutgoingMessage ignored: State is ${state.runtimeType}');
    }
  }

  void typingStatus({required bool isTyping, required String chatRoomId}) {
    if (chatRoomId != currentChatRoomId) return;
    if (state is ChatDetailLoaded) {
      final currentState = state as ChatDetailLoaded;
      emit(currentState.copyWith(isTyping: isTyping, isSyncing: false));
    }
  }

  /// Whether a message can be sent right now. Messages are only shown and
  /// tracked once the chat has loaded.
  bool get canSend => state is ChatDetailLoaded;

  /// Sends [content] to [chatId] with an optimistic pending bubble.
  /// Blank content, or a chat that hasn't loaded, is ignored.
  Future<void> sendMessage({
    required String chatId,
    required String content,
  }) async {
    final text = content.trim();
    if (text.isEmpty || !canSend) return;

    final pendingMessage = MessageEntity(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      chatRoomId: chatId,
      content: text,
      createdAt: DateTime.now(),
      isSentByMe: true,
      status: MessageStatus.pending,
    );
    addOutgoingMessage(pendingMessage);
    await _deliver(pendingMessage);
  }

  /// Resends a failed message, keeping its place in the list.
  Future<void> retryMessage(MessageEntity message) async {
    if (message.status != MessageStatus.failed) return;
    updateMessageStatus(messageId: message.id!, status: MessageStatus.pending);
    await _deliver(message);
  }

  Future<void> _deliver(MessageEntity message) async {
    final session = this.session;
    final result = await chatRepository.sendMessage(
      userId: message.chatRoomId ?? currentChatRoomId ?? '',
      content: message.content ?? '',
    );
    if (!isCurrentSession(session)) return;
    final failure = result.getLeft().toNullable();
    if (failure != null &&
        _closeChatIfUnavailable(message.chatRoomId, failure)) {
      return;
    }
    updateMessageStatus(
      messageId: message.id!,
      status: failure == null ? MessageStatus.success : MessageStatus.failed,
    );
  }

  /// No-op if the chat isn't loaded (e.g. the user opened another chat
  /// while this message was in flight).
  void updateMessageStatus({
    required String messageId,
    required MessageStatus status,
    String? newServerId,
  }) {
    final currentState = state;
    if (currentState is! ChatDetailLoaded) return;

    emit(
      currentState.copyWith(
        messages: [
          for (final message in currentState.messages)
            message.id == messageId
                ? message.copyWith(
                    status: status,
                    id: newServerId ?? message.id,
                  )
                : message,
        ],
      ),
    );
  }

  @override
  ChatDetailState get initialSessionState => const ChatDetailInitial();

  @override
  void onReset() => currentChatRoomId = null;
}
