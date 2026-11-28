import 'package:vchat/features/chat/domain/entities/chat_entity.dart';

class ChatResponseEntity {
  List<ChatEntity>? chats;
  int? page;
  int? pages;
  int? total;

  ChatResponseEntity({this.chats, this.page, this.pages, this.total});
}
