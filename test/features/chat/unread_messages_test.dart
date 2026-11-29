import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:vignesh_project_01/core/exceptions/failure.dart';
import 'package:vignesh_project_01/core/services/storage_service.dart';
import 'package:vignesh_project_01/core/themes/chat_colors.dart';
import 'package:vignesh_project_01/core/utils/enums.dart';
import 'package:vignesh_project_01/features/chat/data/data_sources/chat_data_sources/chat_data_source.dart';
import 'package:vignesh_project_01/features/chat/data/models/chat/chat_model.dart';
import 'package:vignesh_project_01/features/chat/data/models/chat_response/chat_response_model.dart';
import 'package:vignesh_project_01/features/chat/data/models/message/message_model.dart';
import 'package:vignesh_project_01/features/chat/data/models/participant/participant_model.dart';
import 'package:vignesh_project_01/features/chat/data/repositories/chat_repository_impl.dart';
import 'package:vignesh_project_01/features/chat/domain/entities/chat_detail_entity.dart';
import 'package:vignesh_project_01/features/chat/domain/entities/chat_entity.dart';
import 'package:vignesh_project_01/features/chat/domain/entities/chat_response_entity.dart';
import 'package:vignesh_project_01/features/chat/domain/entities/message_entity.dart';
import 'package:vignesh_project_01/features/chat/domain/entities/participant_entity.dart';
import 'package:vignesh_project_01/features/chat/domain/repositories/chat_repository.dart';
import 'package:vignesh_project_01/features/chat/presentation/cubits/chat_detail/chat_detail_cubit.dart';
import 'package:vignesh_project_01/features/chat/presentation/cubits/chat_detail/chat_detail_states.dart';
import 'package:vignesh_project_01/features/chat/presentation/cubits/chat_list/chat_list_cubit.dart';
import 'package:vignesh_project_01/features/chat/presentation/cubits/chat_list/chat_list_states.dart';
import 'package:vignesh_project_01/features/chat/presentation/widgets/chat_list_item.dart';
import 'package:vignesh_project_01/features/chat/presentation/widgets/message_list.dart';
import 'package:vignesh_project_01/features/chat/presentation/widgets/unread_messages_divider.dart';
import 'package:vignesh_project_01/features/user/data/models/user/user_model.dart';
import 'package:vignesh_project_01/l10n/app_localizations.dart';

Future<void> _flush() => Future<void>.delayed(Duration.zero);

/* ------------------------------ repository ------------------------------ */

ChatModel _chatModel(String id, {int? unread}) => ChatModel(
  id: id,
  participants: [
    ParticipantModel(id: 'me', username: 'me'),
    ParticipantModel(id: 'u-$id', username: 'user $id'),
  ],
  unreadCount: unread,
);

MessageModel _message(String chatId, {String senderId = 'other'}) =>
    MessageModel(
      id: 'm-$chatId',
      sender: UserModel(id: senderId, username: senderId),
      content: 'hello',
      chat: _chatModel(chatId),
    );

class _FakeLocal extends Fake implements ChatLocalDataSource {
  _FakeLocal(this.cache);
  ChatResponseModel? cache;

  @override
  Either<Failure, ChatResponseModel> getChatList() => cache == null
      ? const Left(Failure(debugMessage: 'No cache found'))
      : Right(cache!);

  @override
  Future<void> saveChatList(ChatResponseModel model) async => cache = model;
}

class _FakeRemote extends Fake implements ChatRemoteDataSource {
  final markedRead = <String>[];
  Either<Failure, MessageModel>? sendResult;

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

/* ---------------------------- chat detail repo --------------------------- */

class _FakeDetailRepo extends Fake implements ChatRepository {
  final calls = <String>[];
  Completer<Either<Failure, ChatDetailEntity>>? sync;

  @override
  void openChat(String chatId) => calls.add('open $chatId');

  @override
  void closeChat(String chatId) => calls.add('close $chatId');

  @override
  Future<void> markChatRead(String chatId) async => calls.add('read $chatId');

  @override
  Either<Failure, ChatDetailEntity> getChatDetail({required String id}) =>
      const Left(Failure(debugMessage: 'No cache found'));

  @override
  Future<Either<Failure, ChatDetailEntity>> syncChatDetail({
    required String id,
  }) => (sync = Completer()).future;
}

/// Oldest first, as the server sends them.
ChatDetailEntity _detail(List<MessageEntity> messages, {int unread = 0}) =>
    ChatDetailEntity(messages: messages, unreadCount: unread);

MessageEntity _msg(String id, {bool mine = false}) => MessageEntity(
  id: id,
  content: id,
  createdAt: DateTime(2026, 11, 28, 10),
  isSentByMe: mine,
  status: MessageStatus.success,
);

/* ------------------------------ list cubit ------------------------------- */

class _FakeListRepo extends Fake implements ChatRepository {
  final reads = StreamController<String>.broadcast();

  @override
  Stream<ChatEntity> watchChatUpdates() => const Stream.empty();

  @override
  Stream<void> watchReconnects() => const Stream.empty();

  @override
  Stream<String> watchChatReads() => reads.stream;

  @override
  Either<Failure, ChatResponseEntity> getChatList({String? search}) => Right(
    ChatResponseEntity(
      chats: [
        _entity('c1', unread: 0),
        _entity('c2', unread: 3),
        _entity('c3', unread: 1),
      ],
    ),
  );

  @override
  Future<Either<Failure, ChatResponseEntity>> syncChatList({
    String? search,
  }) async => getChatList(search: search);
}

ChatEntity _entity(String id, {int unread = 0}) => ChatEntity(
  id: id,
  participant: ParticipantEntity(id: 'u-$id', username: id, email: null),
  unreadCount: unread,
);

Widget _app(Widget child) => MaterialApp(
  theme: ThemeData(extensions: const [ChatColors.dark]),
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: Scaffold(body: child),
);

void main() {
  group('ChatRepositoryImpl unread counts', () {
    late _FakeLocal local;
    late _FakeRemote remote;
    late _FakeSocket socket;
    late ChatRepositoryImpl repo;
    late List<ChatEntity> updates;
    late List<String> reads;

    int? cachedUnread(String id) =>
        local.cache!.chats!.firstWhere((c) => c.id == id).unreadCount;

    setUp(() {
      local = _FakeLocal(
        ChatResponseModel(
          chats: [_chatModel('c1', unread: 2), _chatModel('c2')],
        ),
      );
      remote = _FakeRemote();
      socket = _FakeSocket();
      repo = ChatRepositoryImpl(
        chatRemoteDataSource: remote,
        chatLocalDataSource: local,
        chatSocketDataSource: socket,
        storageService: _FakeStorage(),
      );
      updates = [];
      reads = [];
      repo.watchChatUpdates().listen(updates.add);
      repo.watchChatReads().listen(reads.add);
    });

    tearDown(() => repo.dispose());

    test('a message from someone else adds one to the count', () async {
      socket.messages.add(_message('c1'));
      await _flush();

      expect(cachedUnread('c1'), 3);
      expect(updates.single.unreadCount, 3);
    });

    test('a message in a chat not cached yet starts at 1', () async {
      socket.messages.add(_message('c9'));
      await _flush();

      expect(cachedUnread('c9'), 1);
    });

    test('my own sent message does not change the count', () async {
      remote.sendResult = Right(_message('c1', senderId: 'me'));
      await repo.sendMessage(userId: 'c1', content: 'hi');
      await _flush();

      expect(cachedUnread('c1'), 2);
    });

    test('messages in the open chat are not counted', () async {
      repo.openChat('c2');
      socket.messages.add(_message('c2'));
      await _flush();

      expect(cachedUnread('c2'), 0);
      expect(
        remote.markedRead,
        isEmpty,
        reason: 'not marked read before the first load used the count',
      );
    });

    test(
      'after the open chat is marked read, arrivals are marked too',
      () async {
        repo.openChat('c1');
        await repo.markChatRead('c1');
        socket.messages.add(_message('c1'));
        await _flush();

        expect(remote.markedRead, ['c1', 'c1']);
        expect(cachedUnread('c1'), 0);
      },
    );

    test('after closing, messages count again', () async {
      repo.openChat('c2');
      repo.closeChat('c2');
      socket.messages.add(_message('c2'));
      await _flush();

      expect(cachedUnread('c2'), 1);
    });

    test('marking read clears the cache, emits and tells the server', () async {
      await repo.markChatRead('c1');

      expect(cachedUnread('c1'), 0);
      expect(reads, ['c1']);
      expect(remote.markedRead, ['c1']);
    });

    test('a read from another device clears the count', () async {
      socket.reads.add('c1');
      await _flush();

      expect(cachedUnread('c1'), 0);
      expect(reads, ['c1']);
      expect(remote.markedRead, isEmpty, reason: 'the server already knows');
    });
  });

  group('ChatCubit unread badges', () {
    test('a read clears the badge without moving the chat', () async {
      final repo = _FakeListRepo();
      final cubit = ChatCubit(chatRepository: repo);
      await cubit.getChatList();

      repo.reads.add('c2');
      await _flush();

      final chats = (cubit.state as ChatListLoaded).chats;
      expect(chats.map((c) => c.id), ['c1', 'c2', 'c3']);
      expect(chats.map((c) => c.unreadCount), [0, 0, 1]);
      await cubit.close();
    });
  });

  group('ChatDetailCubit unread divider', () {
    late _FakeDetailRepo repo;
    late ChatDetailCubit cubit;

    Future<void> open(ChatDetailEntity detail) async {
      cubit.currentChatRoomId = 'c1';
      final load = cubit.getChatDetail(id: 'c1');
      repo.sync!.complete(Right(detail));
      await load;
    }

    ChatDetailLoaded loaded() => cubit.state as ChatDetailLoaded;

    setUp(() {
      repo = _FakeDetailRepo();
      cubit = ChatDetailCubit(chatRepository: repo);
    });

    tearDown(() => cubit.close());

    test('sits above the oldest unread message, skipping mine', () async {
      // Oldest first: o1, o2, me1, o3. Two unread: o2 and o3.
      await open(
        _detail([
          _msg('o1'),
          _msg('o2'),
          _msg('me1', mine: true),
          _msg('o3'),
        ], unread: 2),
      );

      expect(loaded().firstUnreadMessageId, 'o2');
      expect(loaded().unreadCount, 2);
    });

    test('no divider when nothing is unread', () async {
      await open(_detail([_msg('o1')]));
      expect(loaded().firstUnreadMessageId, isNull);
    });

    test('more unread than loaded uses the oldest loaded one', () async {
      await open(_detail([_msg('o1'), _msg('o2')], unread: 150));
      expect(loaded().firstUnreadMessageId, 'o1');
      expect(loaded().unreadCount, 150);
    });

    test('opens the chat, then marks it read only after loading', () async {
      cubit.currentChatRoomId = 'c1';
      final load = cubit.getChatDetail(id: 'c1');
      expect(repo.calls, ['open c1']);

      repo.sync!.complete(Right(_detail([_msg('o1')], unread: 1)));
      await load;
      expect(repo.calls, ['open c1', 'read c1']);
    });

    test('not marked read if the user left while it loaded', () async {
      cubit.currentChatRoomId = 'c1';
      final load = cubit.getChatDetail(id: 'c1');
      cubit.leaveChat();

      repo.sync!.complete(Right(_detail([_msg('o1')], unread: 1)));
      await load;
      expect(repo.calls, ['open c1', 'close c1']);
    });

    test('stays put when new messages arrive', () async {
      await open(_detail([_msg('o1'), _msg('o2')], unread: 1));

      cubit.addIncomingMessage(_msg('o3').copyWith(chatRoomId: 'c1'));
      cubit.typingStatus(isTyping: true, chatRoomId: 'c1');

      expect(loaded().messages.first.id, 'o3');
      expect(loaded().firstUnreadMessageId, 'o2');
      expect(loaded().unreadCount, 1);
    });
  });

  group('MessageList unread divider', () {
    ChatDetailLoaded state(int total, {required int unread}) {
      // Newest first, as the list shows them.
      final messages = [for (var i = total - 1; i >= 0; i--) _msg('m$i')];
      return ChatDetailLoaded(
        messages: messages,
        isTyping: false,
        isSyncing: false,
        firstUnreadMessageId: unread == 0 ? null : 'm${total - unread}',
        unreadCount: unread,
      );
    }

    testWidgets('shows the count above the first unread message', (
      tester,
    ) async {
      await tester.pumpWidget(_app(MessageList(state: state(5, unread: 2))));
      await tester.pumpAndSettle();

      expect(find.text('2 unread messages'), findsOneWidget);
      final divider = tester.getRect(find.byType(UnreadMessagesDivider));
      expect(
        divider.bottom,
        lessThanOrEqualTo(tester.getRect(find.text('m3')).top),
      );
      expect(
        divider.top,
        greaterThanOrEqualTo(tester.getRect(find.text('m2')).bottom),
      );
    });

    testWidgets('a few unread: stays at the bottom', (tester) async {
      await tester.pumpWidget(_app(MessageList(state: state(60, unread: 2))));
      await tester.pumpAndSettle();

      final list = tester.widget<ListView>(find.byType(ListView));
      expect(list.controller!.offset, 0);
      expect(find.text('m59'), findsOneWidget, reason: 'newest visible');
    });

    testWidgets('many unread: scrolls the divider near the top', (
      tester,
    ) async {
      await tester.pumpWidget(_app(MessageList(state: state(80, unread: 50))));
      await tester.pumpAndSettle();

      final screen = tester.getRect(find.byType(ListView));
      final divider = tester.getRect(find.byType(UnreadMessagesDivider));
      expect(screen.contains(divider.center), isTrue);
      expect(
        divider.center.dy,
        lessThan(screen.top + screen.height * 0.3),
        reason: 'near the top, unread messages below it',
      );
    });
  });

  group('ChatListItem badge', () {
    testWidgets('shows the unread count', (tester) async {
      await tester.pumpWidget(
        _app(ChatListItem(chat: _entity('c', unread: 4))),
      );

      expect(find.text('4'), findsOneWidget);
      expect(find.bySemanticsLabel(RegExp('4 unread messages')), findsOneWidget);
    });

    testWidgets('no badge when everything is read', (tester) async {
      await tester.pumpWidget(_app(ChatListItem(chat: _entity('c'))));
      expect(find.byType(Badge), findsNothing);
    });
  });
}
