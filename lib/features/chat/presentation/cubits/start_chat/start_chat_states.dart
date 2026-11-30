import 'package:vignesh_project_01/core/exceptions/failure.dart';
import 'package:vignesh_project_01/features/user/domain/entities/user_entity.dart';

sealed class StartChatState {
  const StartChatState();
}

class StartChatIdle extends StartChatState {
  const StartChatIdle();
}

/// Opening a chat with the user [userId].
class StartChatInProgress extends StartChatState {
  const StartChatInProgress(this.userId);

  final String userId;
}

/// The chat with [user] exists and can be opened.
class StartChatSuccess extends StartChatState {
  const StartChatSuccess({required this.chatId, required this.user});

  final String chatId;
  final UserEntity user;
}

class StartChatFailure extends StartChatState {
  const StartChatFailure(this.failure);

  final Failure failure;
}
