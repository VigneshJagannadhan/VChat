import 'package:fpdart/fpdart.dart';
import 'package:vignesh_project_01/core/exceptions/failure.dart';
import 'package:vignesh_project_01/features/chat/domain/entities/chat_detail_entity.dart';
import 'package:vignesh_project_01/features/chat/domain/entities/chat_entity.dart';
import 'package:vignesh_project_01/features/chat/domain/entities/chat_response_entity.dart';
import 'package:vignesh_project_01/features/chat/domain/entities/message_entity.dart';

abstract class ChatRepository {
  /// CHAT LIST
  Either<Failure, ChatResponseEntity> getChatList({String? search});
  Future<Either<Failure, ChatResponseEntity>> syncChatList({String? search});

  /// Emits a chat whenever its last message changes: a message from
  /// another user arrives, or one of mine is sent. The cached chat list is
  /// already updated when this fires.
  Stream<ChatEntity> watchChatUpdates();

  /// Emits a chat id whose unread count was just cleared, here or on
  /// another of my devices. The cached chat list is already updated.
  Stream<String> watchChatReads();

  /// Fires when the live connection is (re)established. Messages sent
  /// while disconnected are not replayed, so listeners should resync.
  Stream<void> watchReconnects();

  /// CHAT ROOM ID
  Future<Either<Failure, ChatEntity>> getChatRoomId({required String id});

  /// CHAT DETAIL
  Either<Failure, ChatDetailEntity> getChatDetail({required String id});
  Future<Either<Failure, ChatDetailEntity>> syncChatDetail({
    required String id,
  });

  /// SEND MESSAGE
  /// [userId] is the chat room id.
  Future<Either<Failure, MessageEntity>> sendMessage({
    required String userId,
    required String content,
  });

  /// UNREAD
  /// Marks [chatId] as the chat on screen: its incoming messages stop
  /// adding to its unread count.
  void openChat(String chatId);

  /// Undoes [openChat], if [chatId] is still the open chat.
  void closeChat(String chatId);

  /// Clears [chatId]'s unread count here and on the server. While it's the
  /// open chat, messages arriving after this are marked read too.
  Future<void> markChatRead(String chatId);
}
