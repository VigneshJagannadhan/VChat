import 'dart:async';
import 'dart:developer';

import 'package:fpdart/fpdart.dart';
import 'package:vignesh_project_01/core/exceptions/failure.dart';
import 'package:vignesh_project_01/core/services/storage_service.dart';
import 'package:vignesh_project_01/features/chat/data/data_sources/chat_data_sources/chat_data_source.dart';
import 'package:vignesh_project_01/features/chat/data/models/chat/chat_model.dart';
import 'package:vignesh_project_01/features/chat/data/models/chat_response/chat_response_model.dart';
import 'package:vignesh_project_01/features/chat/data/models/last_message/last_message_model.dart';
import 'package:vignesh_project_01/features/chat/data/models/message/message_model.dart';
import 'package:vignesh_project_01/features/chat/data/models/sender/sender_model.dart';
import 'package:vignesh_project_01/features/chat/domain/entities/chat_detail_entity.dart';
import 'package:vignesh_project_01/features/chat/domain/entities/chat_entity.dart';
import 'package:vignesh_project_01/features/chat/domain/entities/chat_response_entity.dart';
import 'package:vignesh_project_01/features/chat/domain/entities/message_entity.dart';
import 'package:vignesh_project_01/features/chat/domain/repositories/chat_repository.dart';

class ChatRepositoryImpl extends ChatRepository {
  ChatRemoteDataSource chatRemoteDataSource;
  ChatLocalDataSource chatLocalDataSource;
  ChatSocketDataSource chatSocketDataSource;
  StorageService storageService;

  /// Listens to incoming messages for its whole lifetime, so the cache
  /// stays current even while no screen is watching. Register as a
  /// singleton: every instance would apply each message again.
  ChatRepositoryImpl({
    required this.chatRemoteDataSource,
    required this.chatLocalDataSource,
    required this.chatSocketDataSource,
    required this.storageService,
  }) {
    _subscriptions = [
      chatSocketDataSource.incomingMessages.listen(_applyMessage),
      chatSocketDataSource.chatsRead.listen(_clearUnread),
    ];
  }

  late final List<StreamSubscription<Object?>> _subscriptions;
  final _chatUpdates = StreamController<ChatEntity>.broadcast();
  final _chatReads = StreamController<String>.broadcast();

  /// The chat on screen. Its incoming messages are never counted unread.
  String? _openChatId;

  /// Whether [_openChatId] has been marked read since it opened. Until
  /// then, arriving messages are left unread on the server so the first
  /// load can still tell where the unread messages start.
  bool _readOnArrival = false;

  String get _currentUserId => storageService.fetchUserId() ?? '';

  /// ---------------------- CHAT LIST ----------------------
  @override
  Either<Failure, ChatResponseEntity> getChatList({String? search}) {
    var result = chatLocalDataSource.getChatList();
    return result.fold((failure) => Left(failure), (response) {
      final entity = response.toEntity(userId: _currentUserId);
      entity.chats = entity.chats
          ?.where((chat) => chat.matchesSearch(search))
          .toList();
      return Right(entity);
    });
  }

  @override
  Future<Either<Failure, ChatResponseEntity>> syncChatList({
    String? search,
  }) async {
    final query = search?.trim() ?? '';
    var result = await chatRemoteDataSource.getChatList(
      search: query.isEmpty ? null : query,
    );
    return result.fold((failure) => Left(failure), (response) async {
      // Only the unfiltered list is cached; search results would replace it.
      if (query.isEmpty) await chatLocalDataSource.saveChatList(response);
      return Right(response.toEntity(userId: _currentUserId));
    });
  }

  /// ---------------------- LIVE UPDATES ----------------------
  @override
  Stream<ChatEntity> watchChatUpdates() => _chatUpdates.stream;

  @override
  Stream<String> watchChatReads() => _chatReads.stream;

  @override
  Stream<void> watchReconnects() => chatSocketDataSource.connected;

  /// Makes [message] its chat's last message in the cached list, moving
  /// the chat to the top (adding it if it's new), then emits the chat.
  /// A message from someone else adds to the unread count, unless its chat
  /// is open.
  Future<void> _applyMessage(MessageModel message) async {
    final chatId = message.chat?.id;
    if (chatId == null) return;

    final isOpen = chatId == _openChatId;
    final countsAsUnread = message.sender?.id != _currentUserId && !isOpen;
    if (isOpen && _readOnArrival && message.sender?.id != _currentUserId) {
      unawaited(_markReadOnServer(chatId));
    }

    // Built from the message itself: the payload's chat.lastMessage is
    // read before the server updates it, so it's the previous message.
    final lastMessage = LastMessageModel(
      id: message.id,
      sender: SenderModel(
        id: message.sender?.id,
        username: message.sender?.username,
        email: message.sender?.email,
      ),
      content: message.content,
      chat: chatId,
      createdAt: message.createdAt,
      updatedAt: message.updatedAt,
    );

    final cached = chatLocalDataSource.getChatList().toNullable();
    final others = [...?cached?.chats];
    final index = others.indexWhere((chat) => chat.id == chatId);
    final existing = index == -1 ? message.chat! : others.removeAt(index);

    final updated = ChatModel(
      id: chatId,
      participants: existing.participants,
      createdAt: existing.createdAt,
      updatedAt: message.createdAt ?? existing.updatedAt,
      v: existing.v,
      lastMessage: lastMessage,
      unreadCount: (existing.unreadCount ?? 0) + (countsAsUnread ? 1 : 0),
    );

    // With no cache yet, the next sync fills it.
    if (cached != null) {
      try {
        await chatLocalDataSource.saveChatList(
          ChatResponseModel(
            chats: [updated, ...others],
            page: cached.page,
            pages: cached.pages,
            total: index == -1 && cached.total != null
                ? cached.total! + 1
                : cached.total,
          ),
        );
      } catch (e) {
        log('❌ Failed to cache chat update: $e');
      }
    }

    if (_chatUpdates.isClosed) return;
    _chatUpdates.add(updated.toEntity(userId: _currentUserId));
  }

  /// ---------------------- UNREAD ----------------------
  @override
  void openChat(String chatId) {
    _openChatId = chatId;
    _readOnArrival = false;
  }

  @override
  void closeChat(String chatId) {
    if (_openChatId != chatId) return;
    _openChatId = null;
    _readOnArrival = false;
  }

  @override
  Future<void> markChatRead(String chatId) async {
    if (chatId == _openChatId) _readOnArrival = true;
    await _clearUnread(chatId);
    await _markReadOnServer(chatId);
  }

  /// A failure only logs: the server keeps the messages unread, so the
  /// next chat list sync shows the count again.
  Future<void> _markReadOnServer(String chatId) async {
    final result = await chatRemoteDataSource.markChatRead(chatId: chatId);
    result.mapLeft((failure) => log('❌ Mark read failed: ${failure.message}'));
  }

  /// Sets [chatId]'s cached unread count to 0, then emits it. Emits even
  /// when it isn't cached, since search results on screen aren't.
  Future<void> _clearUnread(String chatId) async {
    final cached = chatLocalDataSource.getChatList().toNullable();
    final chat = cached?.chats?.where((c) => c.id == chatId).firstOrNull;
    if (cached != null && chat != null && (chat.unreadCount ?? 0) > 0) {
      chat.unreadCount = 0;
      try {
        await chatLocalDataSource.saveChatList(cached);
      } catch (e) {
        log('❌ Failed to cache chat read: $e');
      }
    }
    if (!_chatReads.isClosed) _chatReads.add(chatId);
  }

  Future<void> dispose() async {
    for (final subscription in _subscriptions) {
      await subscription.cancel();
    }
    await _chatUpdates.close();
    await _chatReads.close();
  }

  /// ---------------------- CHAT DETAIL ----------------------

  @override
  Either<Failure, ChatDetailEntity> getChatDetail({required String id}) {
    var result = chatLocalDataSource.getChatDetail(id: id);
    return result.fold(
      (failure) => Left(failure),
      (response) => Right(response.toEntity(isFromApi: true)),
    );
  }

  @override
  Future<Either<Failure, ChatDetailEntity>> syncChatDetail({
    required String id,
  }) async {
    var result = await chatRemoteDataSource.getChatDetail(id: id);
    return result.fold((failure) async => Left(failure), (response) async {
      await chatLocalDataSource.saveChatDetail(
        id: id,
        chatDetailResponseModel: response,
      );
      return Right(response.toEntity(isFromApi: true));
    });
  }

  /// ---------------------- CHAT ROOM ID ----------------------
  @override
  Future<Either<Failure, ChatEntity>> getChatRoomId({
    required String id,
  }) async {
    var result = await chatRemoteDataSource.getChatRoomId(id: id);
    return result.map((response) {
      return response.toEntity(userId: _currentUserId);
    });
  }

  ///  ---------------------- SEND A MESSAGE ----------------------

  @override
  Future<Either<Failure, MessageEntity>> sendMessage({
    required String userId,
    required String content,
  }) async {
    var result = await chatRemoteDataSource.sendMessage(
      userId: userId,
      content: content,
    );
    return result.fold((failure) async => Left(failure), (message) async {
      // The server only notifies the other participants, so my own chat
      // list is updated here.
      await _applyMessage(message);
      return Right(message.toEntity(isFromApi: true, myId: _currentUserId));
    });
  }
}
