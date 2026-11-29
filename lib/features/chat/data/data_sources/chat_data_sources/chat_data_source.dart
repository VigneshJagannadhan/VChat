import 'package:fpdart/fpdart.dart';
import 'package:vignesh_project_01/core/exceptions/failure.dart';
import 'package:vignesh_project_01/features/chat/data/models/chat/chat_model.dart';
import 'package:vignesh_project_01/features/chat/data/models/chat_detail/chat_detail_response_model.dart';
import 'package:vignesh_project_01/features/chat/data/models/chat_response/chat_response_model.dart';
import 'package:vignesh_project_01/features/chat/data/models/message/message_model.dart';

abstract class ChatRemoteDataSource {
  /// ---------------------- CHAT LIST ----------------------
  Future<Either<Failure, ChatResponseModel>> getChatList({String? search});

  /// ---------------------- CHAT ROOM ID ----------------------
  Future<Either<Failure, ChatModel>> getChatRoomId({required String id});

  /// ---------------------- CHAT DETAIL ----------------------
  Future<Either<Failure, ChatDetailResponseModel>> getChatDetail({
    required String id,
  });

  /// ---------------------- SEND MESSAGE ----------------------
  Future<Either<Failure, MessageModel>> sendMessage({
    required String userId,
    required String content,
  });

  /// ---------------------- MARK READ ----------------------
  /// Marks every message in [chatId] up to now as read by me.
  Future<Either<Failure, void>> markChatRead({required String chatId});
}

abstract class ChatLocalDataSource {
  /// ---------------------- CHAT LIST ----------------------
  Either<Failure, ChatResponseModel> getChatList();
  Future<void> saveChatList(ChatResponseModel chatResponseModel);

  /// ---------------------- CHAT DETAIL ----------------------
  Either<Failure, ChatDetailResponseModel> getChatDetail({required String id});
  Future<void> saveChatDetail({
    required String id,
    required ChatDetailResponseModel chatDetailResponseModel,
  });
}

abstract class ChatSocketDataSource {
  /// Messages from other users, as they arrive.
  Stream<MessageModel> get incomingMessages;

  /// Chat ids I marked as read, on this or another of my devices.
  Stream<String> get chatsRead;

  /// Fires on every (re)connect. Messages sent while disconnected are not
  /// replayed.
  Stream<void> get connected;
}
