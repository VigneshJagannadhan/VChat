import 'package:equatable/equatable.dart';
import 'package:vignesh_project_01/core/extensions/date_time_extensions.dart';
import 'package:vignesh_project_01/features/chat/domain/entities/last_message_entity.dart';
import 'package:vignesh_project_01/features/chat/domain/entities/participant_entity.dart';

class ChatEntity extends Equatable {
  final String? id;
  final ParticipantEntity? participant;
  final LastMessageEntity? lastMessage;

  const ChatEntity({this.id, this.participant, this.lastMessage});

  @override
  List<Object?> get props => [id, participant, lastMessage];

  String get participantName => participant?.displayName ?? '';

  String get lastMessageContent => lastMessage?.content ?? '';

  String get lastMessageTime => lastMessage?.createdAt?.messageFormat() ?? '';

  /// Same match as the backend search: the other participant's username
  /// contains [query], case-insensitive. A blank query matches everything.
  bool matchesSearch(String? query) {
    final q = query?.trim().toLowerCase() ?? '';
    if (q.isEmpty) return true;
    return (participant?.username?.toLowerCase() ?? '').contains(q);
  }
}
