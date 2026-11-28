import 'dart:developer';

import 'package:vignesh_project_01/core/services/socket_service.dart';
import 'package:vignesh_project_01/features/chat/data/data_sources/chat_data_sources/chat_data_source.dart';
import 'package:vignesh_project_01/features/chat/data/models/message/message_model.dart';

class ChatSocketDataSourceImpl implements ChatSocketDataSource {
  ChatSocketDataSourceImpl({required this.socketService});

  final SocketService socketService;

  @override
  Stream<MessageModel> get incomingMessages =>
      socketService.messages.expand((data) {
        try {
          return [MessageModel.fromJson(data)];
        } catch (e) {
          log('❌ Ignored unparseable incoming message: $e');
          return const <MessageModel>[];
        }
      });

  @override
  Stream<String> get chatsRead => socketService.chatsRead;

  @override
  Stream<void> get connected => socketService.connected;
}
