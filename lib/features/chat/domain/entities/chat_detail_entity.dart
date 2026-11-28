import 'package:vignesh_project_01/features/chat/domain/entities/message_entity.dart';

class ChatDetailEntity {
  List<MessageEntity>? messages;
  int? page;
  int? pages;
  int? total;

  /// Unread messages from the other participant when this was fetched.
  int unreadCount;

  ChatDetailEntity({
    this.messages,
    this.page,
    this.pages,
    this.total,
    this.unreadCount = 0,
  });
}
