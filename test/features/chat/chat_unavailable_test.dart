import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:vignesh_project_01/core/exceptions/api_error_code.dart';
import 'package:vignesh_project_01/core/exceptions/failure.dart';
import 'package:vignesh_project_01/core/utils/enums.dart';
import 'package:vignesh_project_01/features/chat/domain/entities/chat_detail_entity.dart';
import 'package:vignesh_project_01/features/chat/domain/entities/message_entity.dart';
import 'package:vignesh_project_01/features/chat/domain/repositories/chat_repository.dart';
import 'package:vignesh_project_01/features/chat/presentation/cubits/chat_detail/chat_detail_cubit.dart';
import 'package:vignesh_project_01/features/chat/presentation/cubits/chat_detail/chat_detail_states.dart';

const _notParticipant = Failure(code: ApiErrorCode.chatNotParticipant);

/// Has one cached message for every chat; sync and send fail with [failure].
class _FakeChatRepository extends Fake implements ChatRepository {
  _FakeChatRepository(this.failure);

  final Failure failure;

  @override
  Either<Failure, ChatDetailEntity> getChatDetail({required String id}) =>
      Right(
        ChatDetailEntity(
          messages: [
            MessageEntity(id: 'm1', chatRoomId: id, isSentByMe: false),
          ],
        ),
      );

  @override
  Future<Either<Failure, ChatDetailEntity>> syncChatDetail({
    required String id,
  }) async => Left(failure);

  @override
  Future<Either<Failure, MessageEntity>> sendMessage({
    required String userId,
    required String content,
  }) async => Left(failure);

  @override
  void openChat(String chatId) {}
}

ChatDetailCubit _cubit(Failure failure, {String? openChatId = 'c1'}) =>
    ChatDetailCubit(chatRepository: _FakeChatRepository(failure))
      ..currentChatRoomId = openChatId;

void main() {
  group('ChatDetailCubit unavailable chat', () {
    for (final code in [
      ApiErrorCode.chatNotParticipant,
      ApiErrorCode.chatNotFound,
    ]) {
      test('${code.name} on load closes the chat even with a cache', () async {
        final cubit = _cubit(Failure(code: code));
        await cubit.getChatDetail(id: 'c1');
        expect(cubit.state, isA<ChatDetailUnavailable>());
      });
    }

    test('other load failures keep showing the cache', () async {
      final cubit = _cubit(const Failure(code: ApiErrorCode.noInternet));
      await cubit.getChatDetail(id: 'c1');
      expect(cubit.state, isA<ChatDetailLoaded>());
    });

    test('does not close a chat that is not on screen', () async {
      // e.g. the splash screen preloading chats.
      final cubit = _cubit(_notParticipant, openChatId: null);
      await cubit.getChatDetail(id: 'c1');
      expect(cubit.state, isNot(isA<ChatDetailUnavailable>()));
    });

    test('a send rejected as not-participant closes the chat', () async {
      final cubit = _cubit(_notParticipant)
        ..emit(
          const ChatDetailLoaded(
            messages: [],
            isTyping: false,
            isSyncing: false,
          ),
        );
      await cubit.sendMessage(chatId: 'c1', content: 'hi');
      expect(cubit.state, isA<ChatDetailUnavailable>());
    });

    test('other send failures only mark the message failed', () async {
      final cubit = _cubit(const Failure(code: ApiErrorCode.timeout))
        ..emit(
          const ChatDetailLoaded(
            messages: [],
            isTyping: false,
            isSyncing: false,
          ),
        );
      await cubit.sendMessage(chatId: 'c1', content: 'hi');
      final state = cubit.state as ChatDetailLoaded;
      expect(state.messages.single.status, MessageStatus.failed);
    });
  });
}
