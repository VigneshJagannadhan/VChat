import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:vignesh_project_01/core/exceptions/api_error_code.dart';
import 'package:vignesh_project_01/core/exceptions/failure.dart';
import 'package:vignesh_project_01/features/chat/domain/entities/chat_entity.dart';
import 'package:vignesh_project_01/features/chat/domain/repositories/chat_repository.dart';
import 'package:vignesh_project_01/features/chat/presentation/cubits/start_chat/start_chat_cubit.dart';
import 'package:vignesh_project_01/features/chat/presentation/cubits/start_chat/start_chat_states.dart';
import 'package:vignesh_project_01/features/user/domain/entities/user_entity.dart';

const _bob = UserEntity(id: 'u2', name: 'Bob', email: 'bob@example.com');

class _FakeChatRepository extends Fake implements ChatRepository {
  final requests = <String>[];
  Completer<Either<Failure, ChatEntity>>? pending;

  @override
  Future<Either<Failure, ChatEntity>> getChatRoomId({required String id}) {
    requests.add(id);
    return (pending = Completer()).future;
  }
}

void main() {
  late _FakeChatRepository repo;
  late StartChatCubit cubit;
  setUp(() {
    repo = _FakeChatRepository();
    cubit = StartChatCubit(chatRepository: repo);
  });

  test('success carries the chat id and user', () async {
    final start = cubit.startChat(_bob);
    expect(cubit.state, isA<StartChatInProgress>());

    repo.pending!.complete(const Right(ChatEntity(id: 'c1')));
    await start;
    final state = cubit.state as StartChatSuccess;
    expect(state.chatId, 'c1');
    expect(state.user, _bob);
  });

  test(
    'server failure is reported, not turned into an empty chat id',
    () async {
      final start = cubit.startChat(_bob);
      repo.pending!.complete(
        const Left(Failure(code: ApiErrorCode.userNotFound)),
      );
      await start;
      expect(
        (cubit.state as StartChatFailure).failure.code,
        ApiErrorCode.userNotFound,
      );
    },
  );

  test('a chat without an id is an invalid response', () async {
    final start = cubit.startChat(_bob);
    repo.pending!.complete(const Right(ChatEntity()));
    await start;
    expect(
      (cubit.state as StartChatFailure).failure.code,
      ApiErrorCode.invalidResponse,
    );
  });

  test('ignores taps while a chat is being opened', () async {
    unawaited(cubit.startChat(_bob));
    unawaited(cubit.startChat(const UserEntity(id: 'u3')));
    expect(repo.requests, ['u2']);
  });
}
