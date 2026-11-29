import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:vignesh_project_01/core/exceptions/api_error_code.dart';
import 'package:vignesh_project_01/core/exceptions/failure.dart';
import 'package:vignesh_project_01/features/chat/domain/repositories/chat_repository.dart';
import 'package:vignesh_project_01/features/chat/presentation/cubits/start_chat/start_chat_states.dart';
import 'package:vignesh_project_01/features/user/domain/entities/user_entity.dart';

/// Opens (or creates) the chat with a user picked from the user list.
///
/// Scoped to the user list screen, so its result never touches the chat
/// list's state.
class StartChatCubit extends Cubit<StartChatState> {
  StartChatCubit({required this.chatRepository}) : super(const StartChatIdle());

  final ChatRepository chatRepository;

  /// Ignored while another chat is being opened.
  Future<void> startChat(UserEntity user) async {
    final userId = user.id;
    if (state is StartChatInProgress || userId == null || userId.isEmpty) {
      return;
    }
    emit(StartChatInProgress(userId));

    final result = await chatRepository.getChatRoomId(id: userId);
    if (isClosed) return;

    result.fold((failure) => emit(StartChatFailure(failure)), (chat) {
      final chatId = chat.id;
      emit(
        chatId == null || chatId.isEmpty
            ? const StartChatFailure(
                Failure(
                  code: ApiErrorCode.invalidResponse,
                  debugMessage: 'Started chat has no id',
                ),
              )
            : StartChatSuccess(chatId: chatId, user: user),
      );
    });
  }
}
