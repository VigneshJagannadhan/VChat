import 'package:equatable/equatable.dart';
import 'package:vignesh_project_01/core/exceptions/failure.dart';
import 'package:vignesh_project_01/features/chat/domain/entities/message_entity.dart';

sealed class ChatDetailState extends Equatable {
  const ChatDetailState();

  @override
  List<Object?> get props => [];
}

class ChatDetailInitial extends ChatDetailState {
  const ChatDetailInitial();
}

class ChatDetailLoading extends ChatDetailState {
  const ChatDetailLoading();
}

class ChatDetailLoaded extends ChatDetailState {
  final List<MessageEntity> messages;
  final bool isTyping;
  final bool isSyncing;

  /// The oldest unread message when the chat was opened. The unread
  /// divider sits above it and stays put while the chat is open.
  final String? firstUnreadMessageId;

  /// Unread messages when the chat was opened, shown on the divider.
  final int unreadCount;

  const ChatDetailLoaded({
    required this.messages,
    required this.isTyping,
    required this.isSyncing,
    this.firstUnreadMessageId,
    this.unreadCount = 0,
  });

  ChatDetailLoaded copyWith({
    List<MessageEntity>? messages,
    bool? isTyping,
    bool? isSyncing,
  }) => ChatDetailLoaded(
    messages: messages ?? this.messages,
    isTyping: isTyping ?? this.isTyping,
    isSyncing: isSyncing ?? this.isSyncing,
    firstUnreadMessageId: firstUnreadMessageId,
    unreadCount: unreadCount,
  );

  @override
  List<Object?> get props => [
    messages,
    isTyping,
    isSyncing,
    firstUnreadMessageId,
    unreadCount,
  ];
}

class ChatDetailFailure extends ChatDetailState {
  final Failure failure;

  const ChatDetailFailure(this.failure);

  @override
  List<Object?> get props => [failure];
}

/// The chat no longer exists or the user isn't in it. The screen should
/// close with [failure]'s message instead of showing the chat.
class ChatDetailUnavailable extends ChatDetailState {
  final Failure failure;

  const ChatDetailUnavailable(this.failure);

  @override
  List<Object?> get props => [failure];
}
