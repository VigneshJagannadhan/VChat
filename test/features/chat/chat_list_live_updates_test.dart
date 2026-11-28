import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:vignesh_project_01/core/exceptions/failure.dart';
import 'package:vignesh_project_01/core/services/storage_service.dart';
import 'package:vignesh_project_01/features/chat/data/data_sources/chat_data_sources/chat_data_source.dart';
import 'package:vignesh_project_01/features/chat/data/models/chat/chat_model.dart';
import 'package:vignesh_project_01/features/chat/data/models/chat_response/chat_response_model.dart';
import 'package:vignesh_project_01/features/chat/data/models/last_message/last_message_model.dart';
import 'package:vignesh_project_01/features/chat/data/models/message/message_model.dart';
import 'package:vignesh_project_01/features/chat/data/models/participant/participant_model.dart';
import 'package:vignesh_project_01/features/chat/data/repositories/chat_repository_impl.dart';
import 'package:vignesh_project_01/features/chat/domain/entities/chat_entity.dart';
import 'package:vignesh_project_01/features/chat/domain/entities/chat_response_entity.dart';
import 'package:vignesh_project_01/features/chat/domain/entities/last_message_entity.dart';
import 'package:vignesh_project_01/features/chat/domain/entities/participant_entity.dart';
import 'package:vignesh_project_01/features/chat/domain/repositories/chat_repository.dart';
import 'package:vignesh_project_01/features/chat/presentation/cubits/chat_list/chat_list_cubit.dart';
import 'package:vignesh_project_01/features/chat/presentation/cubits/chat_list/chat_list_states.dart';
import 'package:vignesh_project_01/features/user/data/models/user/user_model.dart';

/* ------------------------------ repository ------------------------------ */

ChatModel _chatModel(String id, String otherName, {String? last}) => ChatModel(
  id: id,
  participants: [
    ParticipantModel(id: 'me', username: 'me'),
    ParticipantModel(id: 'u-$id', username: otherName),
  ],
  lastMessage: last == null ? null : LastMessageModel(content: last),
);

/// A message in chat [chatId] whose populated chat still points at the
/// previous last message, as the server sends it.
MessageModel _message(
  String chatId,
  String content, {
  String senderId = 'other',
  String otherName = 'Zed',
}) => MessageModel(
  id: 'm-$content',
  sender: UserModel(id: senderId, username: senderId),
  content: content,
  chat: _chatModel(chatId, otherName, last: 'previous'),
  createdAt: DateTime(2026, 11, 28, 10),
);

class _FakeLocal extends Fake implements ChatLocalDataSource {
  _FakeLocal(this.cache);

  ChatResponseModel? cache;
  int saves = 0;

  @override
  Either<Failure, ChatResponseModel> getChatList() => cache == null
      ? const Left(Failure(debugMessage: 'No cache found'))
      : Right(cache!);

  @override
  Future<void> saveChatList(ChatResponseModel model) async {
    saves++;
    cache = model;
  }
}

class _FakeRemote extends Fake implements ChatRemoteDataSource {
  Either<Failure, MessageModel>? sendResult;
  final markedRead = <String>[];

  @override
  Future<Either<Failure, void>> markChatRead({required String chatId}) async {
    markedRead.add(chatId);
    return const Right(null);
  }

  @override
  Future<Either<Failure, MessageModel>> sendMessage({
    required String userId,
    required String content,
  }) async => sendResult!;
}

class _FakeSocket extends Fake implements ChatSocketDataSource {
  final messages = StreamController<MessageModel>.broadcast();
  final reads = StreamController<String>.broadcast();

  @override
  Stream<MessageModel> get incomingMessages => messages.stream;

  @override
  Stream<String> get chatsRead => reads.stream;
}

class _FakeStorage extends Fake implements StorageService {
  @override
  String? fetchUserId() => 'me';
}

/* -------------------------------- cubit --------------------------------- */

ChatEntity _entity(String id, String name, {String? last}) => ChatEntity(
  id: id,
  participant: ParticipantEntity(id: 'u-$id', username: name, email: null),
  lastMessage: last == null
      ? null
      : LastMessageEntity(id: null, content: last, createdAt: null, chat: id),
);

class _FakeRepo extends Fake implements ChatRepository {
  final updates = StreamController<ChatEntity>.broadcast();
  final reconnects = StreamController<void>.broadcast();
  final reads = StreamController<String>.broadcast();
  final syncs = <String?>[];
  Completer<Either<Failure, ChatResponseEntity>>? pendingSync;

  List<ChatEntity> list = [
    _entity('c1', 'Alice', last: 'a'),
    _entity('c2', 'Bob', last: 'b'),
    _entity('c3', 'Carl', last: 'c'),
  ];

  @override
  Stream<ChatEntity> watchChatUpdates() => updates.stream;

  @override
  Stream<void> watchReconnects() => reconnects.stream;

  @override
  Stream<String> watchChatReads() => reads.stream;

  @override
  Either<Failure, ChatResponseEntity> getChatList({String? search}) => Right(
    ChatResponseEntity(
      chats: list.where((c) => c.matchesSearch(search)).toList(),
    ),
  );

  @override
  Future<Either<Failure, ChatResponseEntity>> syncChatList({String? search}) {
    syncs.add(search);
    pendingSync = Completer();
    return pendingSync!.future;
  }

  /// Finishes the in-flight sync with the cached results.
  Future<void> finishSync([String? search]) async {
    pendingSync!.complete(getChatList(search: search));
    await Future<void>.delayed(Duration.zero);
  }
}

List<String?> _ids(ChatCubit c) =>
    (c.state as ChatListLoaded).chats.map((e) => e.id).toList();

Future<void> _flush() => Future<void>.delayed(Duration.zero);

void main() {
  group('ChatRepositoryImpl live updates', () {
    late _FakeLocal local;
    late _FakeRemote remote;
    late _FakeSocket socket;
    late ChatRepositoryImpl repo;
    late List<ChatEntity> emitted;

    ChatRepositoryImpl build(ChatResponseModel? cache) {
      local = _FakeLocal(cache);
      remote = _FakeRemote();
      socket = _FakeSocket();
      final r = ChatRepositoryImpl(
        chatRemoteDataSource: remote,
        chatLocalDataSource: local,
        chatSocketDataSource: socket,
        storageService: _FakeStorage(),
      );
      emitted = [];
      r.watchChatUpdates().listen(emitted.add);
      return r;
    }

    List<String?> cachedIds() => local.cache!.chats!.map((c) => c.id).toList();

    setUp(() {
      repo = build(
        ChatResponseModel(
          chats: [
            _chatModel('c1', 'Alice', last: 'a'),
            _chatModel('c2', 'Bob', last: 'b'),
          ],
          total: 2,
        ),
      );
    });

    tearDown(() => repo.dispose());

    test('incoming message moves its chat to the top of the cache', () async {
      socket.messages.add(_message('c2', 'hey', otherName: 'Bob'));
      await _flush();

      expect(cachedIds(), ['c2', 'c1']);
      expect(local.cache!.chats!.first.lastMessage?.content, 'hey');
      expect(local.cache!.total, 2);

      final chat = emitted.single;
      expect(chat.id, 'c2');
      expect(
        chat.lastMessageContent,
        'hey',
        reason: 'not the stale chat.lastMessage from the payload',
      );
      expect(chat.participant?.username, 'Bob');
    });

    test('message for a chat not in the cache adds it on top', () async {
      socket.messages.add(_message('c9', 'first!', otherName: 'Zed'));
      await _flush();

      expect(cachedIds(), ['c9', 'c1', 'c2']);
      expect(local.cache!.total, 3);
      expect(emitted.single.participant?.username, 'Zed');
    });

    test('with no cache yet, still emits but does not write one', () async {
      repo.dispose();
      repo = build(null);

      socket.messages.add(_message('c1', 'hi'));
      await _flush();

      expect(local.saves, 0);
      expect(emitted.single.lastMessageContent, 'hi');
    });

    test('message without a chat is ignored', () async {
      socket.messages.add(const MessageModel(id: 'x', content: 'orphan'));
      await _flush();

      expect(local.saves, 0);
      expect(emitted, isEmpty);
    });

    test('my sent message updates the list and returns my message', () async {
      remote.sendResult = Right(_message('c2', 'sent', senderId: 'me'));

      final result = await repo.sendMessage(userId: 'c2', content: 'sent');
      await _flush();

      final message = result.getOrElse((_) => throw 'failed');
      expect(message.isSentByMe, isTrue);
      expect(message.chatRoomId, 'c2');
      expect(cachedIds(), ['c2', 'c1']);
      expect(emitted.single.lastMessageContent, 'sent');
    });

    test('a failed send changes nothing', () async {
      remote.sendResult = const Left(Failure(debugMessage: 'offline'));

      final result = await repo.sendMessage(userId: 'c2', content: 'x');
      await _flush();

      expect(result.isLeft(), isTrue);
      expect(local.saves, 0);
      expect(emitted, isEmpty);
    });
  });

  group('ChatCubit live updates', () {
    late _FakeRepo repo;
    late ChatCubit cubit;

    Future<void> load([String? search]) async {
      final loading = cubit.getChatList(search: search);
      await repo.finishSync(search);
      await loading;
    }

    setUp(() {
      repo = _FakeRepo();
      cubit = ChatCubit(chatRepository: repo);
    });

    tearDown(() => cubit.close());

    test('an updated chat moves to the top with its new message', () async {
      await load();

      repo.updates.add(_entity('c3', 'Carl', last: 'new'));
      await _flush();

      expect(_ids(cubit), ['c3', 'c1', 'c2']);
      expect(
        (cubit.state as ChatListLoaded).chats.first.lastMessageContent,
        'new',
      );
    });

    test('a new chat is added on top', () async {
      await load();

      repo.updates.add(_entity('c9', 'Zed', last: 'hi'));
      await _flush();

      expect(_ids(cubit), ['c9', 'c1', 'c2', 'c3']);
    });

    test('while searching, only matching chats are added', () async {
      await load('bo');
      expect(_ids(cubit), ['c2']);

      repo.updates.add(_entity('c1', 'Alice', last: 'x'));
      await _flush();
      expect(_ids(cubit), ['c2'], reason: 'Alice does not match "bo"');

      repo.updates.add(_entity('c7', 'Bobby', last: 'y'));
      await _flush();
      expect(_ids(cubit), ['c7', 'c2']);
    });

    test('updates before the list is shown are ignored', () async {
      repo.updates.add(_entity('c1', 'Alice'));
      await _flush();

      expect(cubit.state, isA<ChatListInitial>());
    });

    test('reconnecting resyncs with the current search', () async {
      await load('bo');
      repo.syncs.clear();

      repo.reconnects.add(null);
      await _flush();

      expect(repo.syncs, ['bo']);
      expect(
        cubit.state,
        isA<ChatListLoaded>(),
        reason: 'no full-screen loader',
      );
    });

    test('reconnecting does not start a second sync', () async {
      unawaited(cubit.getChatList());
      repo.syncs.clear();

      repo.reconnects.add(null);
      await _flush();

      expect(repo.syncs, isEmpty);
    });

    test('stops listening once closed', () async {
      await load();
      await cubit.close();

      repo.updates.add(_entity('c1', 'Alice'));
      repo.reconnects.add(null);
      await _flush();

      expect(repo.syncs, [null], reason: 'only the initial load');
    });
  });
}
