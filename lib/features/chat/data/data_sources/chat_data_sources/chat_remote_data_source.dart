import 'package:fpdart/fpdart.dart';
import 'package:vignesh_project_01/core/constants/app_urls.dart';
import 'package:vignesh_project_01/core/exceptions/failure.dart';
import 'package:vignesh_project_01/core/services/api_service.dart';
import 'package:vignesh_project_01/core/utils/safe_parse.dart';
import 'package:vignesh_project_01/features/chat/data/data_sources/chat_data_sources/chat_data_source.dart';
import 'package:vignesh_project_01/features/chat/data/models/chat/chat_model.dart';
import 'package:vignesh_project_01/features/chat/data/models/chat_detail/chat_detail_response_model.dart';
import 'package:vignesh_project_01/features/chat/data/models/chat_response/chat_response_model.dart';
import 'package:vignesh_project_01/features/chat/data/models/message/message_model.dart';

class ChatRemoteDataSourcesImpl extends ChatRemoteDataSource {
  ApiService apiService;
  ChatRemoteDataSourcesImpl({required this.apiService});

  /// ---------------------- CHAT LIST ----------------------
  @override
  Future<Either<Failure, ChatResponseModel>> getChatList({
    String? search,
  }) async {
    var result = await apiService.get(
      route: AppUrls.chats,
      query: search != null ? {'search': search} : null,
    );
    return result.fold(
      (error) => Left(error),
      (response) => safeParse(() => ChatResponseModel.fromJson(response.data)),
    );
  }

  /// ---------------------- CHAT DETAIL ----------------------
  @override
  Future<Either<Failure, ChatDetailResponseModel>> getChatDetail({
    required String id,
  }) async {
    var result = await apiService.get(route: '${AppUrls.chats}/$id/messages');
    return result.fold(
      (error) => Left(error),
      (response) =>
          safeParse(() => ChatDetailResponseModel.fromJson(response.data)),
    );
  }

  /// ---------------------- GET CHAT ROOM ID ----------------------
  @override
  Future<Either<Failure, ChatModel>> getChatRoomId({required String id}) async {
    var result = await apiService.post(
      route: AppUrls.chats,
      data: {"userId": id},
    );
    return result.fold(
      (error) => Left(error),
      (response) => safeParse(() => ChatModel.fromJson(response.data)),
    );
  }

  /// ---------------------- SEND MESSAGE ----------------------
  @override
  Future<Either<Failure, MessageModel>> sendMessage({
    required String userId,
    required String content,
  }) async {
    var result = await apiService.post(
      route: '${AppUrls.chats}/$userId/messages',
      data: {"content": content},
    );
    // The server responds with the created message.
    return result.fold(
      (error) => Left(error),
      (response) => safeParse(() => MessageModel.fromJson(response.data)),
    );
  }

  /// ---------------------- MARK READ ----------------------
  @override
  Future<Either<Failure, void>> markChatRead({required String chatId}) async {
    final result = await apiService.post(
      route: '${AppUrls.chats}/$chatId/read',
    );
    return result.map((_) {});
  }
}
