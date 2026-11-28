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
    _incomingSubscription = chatSocketDataSource.incomingMessages.listen(
      _applyMessage,
    );
  }

  late final StreamSubscription<MessageModel> _incomingSubscription;
  final _chatUpdates = StreamController<ChatEntity>.broadcast();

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
  Stream<void> watchReconnects() => chatSocketDataSource.connected;

  /// Makes [message] its chat's last message in the cached list, moving
  /// the chat to the top (adding it if it's new), then emits the chat.
  Future<void> _applyMessage(MessageModel message) async {
    final chatId = message.chat?.id;
    if (chatId == null) return;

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

  Future<void> dispose() async {
    await _incomingSubscription.cancel();
    await _chatUpdates.close();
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
