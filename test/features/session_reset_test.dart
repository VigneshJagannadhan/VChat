import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:vignesh_project_01/core/exceptions/api_error_code.dart';
import 'package:vignesh_project_01/core/exceptions/failure.dart';
import 'package:vignesh_project_01/core/routes/app_keys.dart';
import 'package:vignesh_project_01/core/services/hive_service.dart';
import 'package:vignesh_project_01/core/services/session_events.dart';
import 'package:vignesh_project_01/core/services/socket_service.dart';
import 'package:vignesh_project_01/core/services/storage_service.dart';
import 'package:vignesh_project_01/features/auth/domain/repositories/auth_repository.dart';
import 'package:vignesh_project_01/features/auth/presentation/cubits/auth/auth_cubit.dart';
import 'package:vignesh_project_01/features/auth/presentation/cubits/auth/auth_states.dart';
import 'package:vignesh_project_01/features/auth/presentation/views/auth_view.dart';
import 'package:vignesh_project_01/features/chat/domain/entities/chat_detail_entity.dart';
import 'package:vignesh_project_01/features/chat/domain/entities/chat_entity.dart';
import 'package:vignesh_project_01/features/chat/domain/entities/chat_response_entity.dart';
import 'package:vignesh_project_01/features/chat/domain/entities/message_entity.dart';
import 'package:vignesh_project_01/features/chat/domain/repositories/chat_repository.dart';
import 'package:vignesh_project_01/features/chat/presentation/cubits/chat_detail/chat_detail_cubit.dart';
import 'package:vignesh_project_01/features/chat/presentation/cubits/chat_detail/chat_detail_states.dart';
import 'package:vignesh_project_01/features/chat/presentation/cubits/chat_list/chat_list_cubit.dart';
import 'package:vignesh_project_01/features/chat/presentation/cubits/chat_list/chat_list_states.dart';
import 'package:vignesh_project_01/features/user/domain/entities/user_entity.dart';
import 'package:vignesh_project_01/features/user/domain/entities/user_list_response_enitity.dart';
import 'package:vignesh_project_01/features/user/domain/repositories/user_repository.dart';
import 'package:vignesh_project_01/features/user/presentation/cubits/user/user_cubit.dart';
import 'package:vignesh_project_01/features/user/presentation/cubits/user/user_states.dart';
import 'package:vignesh_project_01/features/user/presentation/cubits/user_list/user_list_cubit.dart';
import 'package:vignesh_project_01/features/user/presentation/cubits/user_list/user_list_states.dart';
import 'package:vignesh_project_01/shared/domain/repositories/fcm_repository.dart';
import 'package:vignesh_project_01/shared/others/listeners/session_end_listener.dart';
import 'package:vignesh_project_01/shared/others/providers/token_provider.dart';

const _noCache = Left<Failure, Never>(Failure(debugMessage: 'No cache found'));
const _aliceChat = ChatEntity(id: 'alice-chat');
const _aliceMessage = MessageEntity(id: 'm1', content: 'hi', isSentByMe: false);
const _alice = UserEntity(id: 'alice', name: 'Alice');

/// Every server call waits on a completer the test resolves.
class _FakeChatRepository extends Fake implements ChatRepository {
  final chatListSync = Completer<Either<Failure, ChatResponseEntity>>();
  final chatDetailSync = Completer<Either<Failure, ChatDetailEntity>>();

  @override
  Either<Failure, ChatResponseEntity> getChatList({String? search}) => _noCache;

  @override
  Future<Either<Failure, ChatResponseEntity>> syncChatList({String? search}) =>
      chatListSync.future;

  @override
  Either<Failure, ChatDetailEntity> getChatDetail({required String id}) =>
      _noCache;

  @override
  Future<Either<Failure, ChatDetailEntity>> syncChatDetail({
    required String id,
  }) => chatDetailSync.future;

  @override
  void openChat(String chatId) {}

  @override
  Future<void> markChatRead(String chatId) async {}

  @override
  Stream<ChatEntity> watchChatUpdates() => const Stream.empty();

  @override
  Stream<String> watchChatReads() => const Stream.empty();

  @override
  Stream<void> watchReconnects() => const Stream.empty();
}

class _FakeUserRepository extends Fake implements UserRepository {
  final userListSync = Completer<Either<Failure, UserListResponseEntity>>();
  final profileSync = Completer<Either<Failure, UserEntity>>();

  @override
  Either<Failure, UserListResponseEntity> fetchUserList({String? search}) =>
      _noCache;

  @override
  Future<Either<Failure, UserListResponseEntity>> syncUserList({
    String? search,
  }) => userListSync.future;

  @override
  Either<Failure, UserEntity> getProfileDetail() => _noCache;

  @override
  Future<Either<Failure, UserEntity>> syncProfileDetail() => profileSync.future;
}

/// Records logout steps in order.
class _FakeSocketService extends Fake implements SocketService {
  _FakeSocketService(this.calls);
  final List<String> calls;

  @override
  void endSession() => calls.add('socket.endSession');
}

class _FakeStorageService extends Fake implements StorageService {
  _FakeStorageService(this.calls);
  final List<String> calls;

  @override
  Future<void> clearAll() async => calls.add('storage.clearAll');
}

class _FakeHiveService extends Fake implements HiveService {
  _FakeHiveService(this.calls);
  final List<String> calls;

  @override
  Future<void> clearAll() async => calls.add('hive.clearAll');
}

class _FakeFcmRepository extends Fake implements FcmRepository {
  @override
  Future<Either<Failure, void>> removeToken() async => const Right(null);
}

class _FakeTokenProvider extends Fake implements TokenProvider {
  @override
  void clear() {}
}

AuthCubit _authCubit(List<String> calls) => AuthCubit(
  fcmRepository: _FakeFcmRepository(),
  authRepository: _FakeAuthRepository(),
  storageService: _FakeStorageService(calls),
  hiveService: _FakeHiveService(calls),
  socketService: _FakeSocketService(calls),
  tokenProvider: _FakeTokenProvider(),
  sessionEvents: SessionEvents(),
);

class _FakeAuthRepository extends Fake implements AuthRepository {}

void main() {
  group('SocketService.endSession', () {
    test('forgets joined chat rooms so the next user does not rejoin them', () {
      final socket = SocketService()..joinChat('alice-chat');

      socket.endSession();

      expect(socket.joinedChats, isEmpty);
    });

    test('disconnect alone keeps them for a reconnect', () {
      final socket = SocketService()..joinChat('alice-chat');

      socket.disconnect();

      expect(socket.joinedChats, {'alice-chat'});
    });
  });

  group('AuthCubit.logout', () {
    test('ends the socket session before clearing storage', () async {
      final calls = <String>[];
      final cubit = _authCubit(calls);

      await cubit.logout();

      expect(calls, ['socket.endSession', 'storage.clearAll', 'hive.clearAll']);
      expect(cubit.state, isA<LoggedOut>());
    });

    test('does the same when the session expired', () async {
      final calls = <String>[];
      final cubit = _authCubit(calls);

      await cubit.logout(reason: ApiErrorCode.authTokenExpired);

      expect(calls.first, 'socket.endSession');
      expect((cubit.state as LoggedOut).reason, ApiErrorCode.authTokenExpired);
    });
  });

  group('a request from before logout is dropped after reset', () {
    test('chat list', () async {
      final repo = _FakeChatRepository();
      final cubit = ChatCubit(chatRepository: repo);
      final load = cubit.getChatList();

      cubit.reset();
      repo.chatListSync.complete(
        Right(ChatResponseEntity(chats: [_aliceChat])),
      );
      await load;

      expect(cubit.state, isA<ChatListInitial>());
    });

    test('chat detail', () async {
      final repo = _FakeChatRepository();
      final cubit = ChatDetailCubit(chatRepository: repo)
        ..currentChatRoomId = 'alice-chat';
      final load = cubit.getChatDetail(id: 'alice-chat');

      cubit.reset();
      repo.chatDetailSync.complete(
        Right(ChatDetailEntity(messages: [_aliceMessage])),
      );
      await load;

      expect(cubit.state, isA<ChatDetailInitial>());
      expect(cubit.currentChatRoomId, isNull);
    });

    test('user list', () async {
      final repo = _FakeUserRepository();
      final cubit = UserListCubit(userRepository: repo);
      final load = cubit.fetchUsers();

      cubit.reset();
      repo.userListSync.complete(
        const Right(UserListResponseEntity(users: [_alice])),
      );
      await load;

      expect(cubit.state, isA<UserListInitial>());
    });

    test('profile', () async {
      final repo = _FakeUserRepository();
      final cubit = UserCubit(userRepository: repo)..getUserDetail();

      cubit.reset();
      repo.profileSync.complete(const Right(_alice));
      await pumpEventQueue();

      expect(cubit.state, isA<UserIntial>());
    });
  });

  testWidgets(
    'SessionEndListener resets user-scoped cubits and goes to login with '
    'the back stack cleared',
    (tester) async {
      final chatRepo = _FakeChatRepository();
      final userRepo = _FakeUserRepository();
      final auth = _authCubit([]);
      final chatList = ChatCubit(chatRepository: chatRepo);
      final chatDetail = ChatDetailCubit(chatRepository: chatRepo);
      final userList = UserListCubit(userRepository: userRepo);
      final user = UserCubit(userRepository: userRepo);

      await tester.pumpWidget(
        MultiBlocProvider(
          providers: [
            BlocProvider.value(value: auth),
            BlocProvider.value(value: chatList),
            BlocProvider.value(value: chatDetail),
            BlocProvider.value(value: userList),
            BlocProvider.value(value: user),
          ],
          child: SessionEndListener(
            child: MaterialApp(
              navigatorKey: navigatorKey,
              routes: {
                '/': (_) => const Text('home'),
                '/profile': (_) => const Text('profile'),
                AuthView.route: (context) =>
                    Text('login ${ModalRoute.of(context)!.settings.arguments}'),
              },
            ),
          ),
        ),
      );
      navigatorKey.currentState!.pushNamed('/profile');
      await tester.pumpAndSettle();

      // Alice's data is on screen.
      unawaited(chatList.getChatList());
      chatRepo.chatListSync.complete(
        Right(ChatResponseEntity(chats: [_aliceChat])),
      );
      unawaited(userList.fetchUsers());
      userRepo.userListSync.complete(
        const Right(UserListResponseEntity(users: [_alice])),
      );
      await tester.pump();
      expect(chatList.state, isA<ChatListLoaded>());
      expect(userList.state, isA<UserListLoaded>());

      await auth.logout(reason: ApiErrorCode.authTokenExpired);
      await tester.pumpAndSettle();

      expect(chatList.state, isA<ChatListInitial>());
      expect(chatDetail.state, isA<ChatDetailInitial>());
      expect(userList.state, isA<UserListInitial>());
      expect(user.state, isA<UserIntial>());
      expect(
        find.text('login ${ApiErrorCode.authTokenExpired}'),
        findsOneWidget,
      );
      expect(navigatorKey.currentState!.canPop(), isFalse);
    },
  );
}
