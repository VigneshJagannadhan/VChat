import 'dart:async';
import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:vignesh_project_01/core/di/locator.dart';
import 'package:vignesh_project_01/core/services/socket_service.dart';
import 'package:vignesh_project_01/features/chat/data/models/message/message_model.dart';
import 'package:vignesh_project_01/features/chat/presentation/cubits/chat_detail/chat_detail_cubit.dart';
import 'package:vignesh_project_01/features/chat/presentation/cubits/chat_detail/chat_detail_states.dart';
import 'package:vignesh_project_01/features/chat/presentation/widgets/chat_view_appbar.dart';
import 'package:vignesh_project_01/features/chat/presentation/widgets/chat_view_bottom_nav.dart';
import 'package:vignesh_project_01/features/chat/presentation/widgets/chat_view_message_body.dart';
import 'package:vignesh_project_01/core/extensions/api_error_l10n_extensions.dart';
import 'package:vignesh_project_01/features/chat/presentation/views/chat_list_view.dart';
import 'package:vignesh_project_01/l10n/app_localizations.dart';
import 'package:vignesh_project_01/shared/others/snackbars/general_snackbar.dart';
import 'package:vignesh_project_01/shared/presentation/widgets/app_scaffold.dart';
import 'package:vignesh_project_01/shared/presentation/widgets/app_sync_banner.dart';
import 'package:vignesh_project_01/features/chat/domain/entities/participant_entity.dart';

class ChatView extends StatefulWidget {
  static const String route = '/chat_view';
  const ChatView({super.key, required this.chatId, this.participant});

  final String? chatId;
  final ParticipantEntity? participant;

  @override
  State<ChatView> createState() => _ChatViewState();
}

class _ChatViewState extends State<ChatView> {
  final TextEditingController _messageController = TextEditingController();
  ChatDetailCubit? _chatDetailCubit;
  SocketService socketService = locator<SocketService>();

  final List<StreamSubscription<Object?>> _socketSubscriptions = [];

  /// Set once the screen starts closing, so a second unavailable state
  /// during the pop animation doesn't pop the screen below too.
  bool _isLeaving = false;

  @override
  void initState() {
    super.initState();
    socketService.joinChat(widget.chatId ?? '');

    _chatDetailCubit = context.read<ChatDetailCubit>();

    _chatDetailCubit?.currentChatRoomId = widget.chatId;

    _socketSubscriptions.addAll([
      socketService.messages.listen((data) {
        try {
          final entity = MessageModel.fromJson(data).toEntity(isFromApi: true);
          _chatDetailCubit?.addIncomingMessage(entity);
        } catch (e, stack) {
          log('❌ Error processing message: $e\n$stack');
        }
      }),
      socketService.typingStarted.listen(
        (chatId) =>
            _chatDetailCubit?.typingStatus(isTyping: true, chatRoomId: chatId),
      ),
      socketService.typingStopped.listen(
        (chatId) =>
            _chatDetailCubit?.typingStatus(isTyping: false, chatRoomId: chatId),
      ),
    ]);

    WidgetsBinding.instance.addPostFrameCallback((v) async {
      if (widget.chatId != null) {
        await _chatDetailCubit?.getChatDetail(id: widget.chatId!);
      }
    });
  }

  @override
  void dispose() {
    _messageController.dispose();
    for (final subscription in _socketSubscriptions) {
      subscription.cancel();
    }
    socketService.leaveChat(widget.chatId ?? '');
    _chatDetailCubit?.leaveChat();
    super.dispose();
  }

  /// The chat is gone or no longer the user's: close it and say why.
  void _leaveUnavailableChat(BuildContext context, ChatDetailState state) {
    if (state is! ChatDetailUnavailable || _isLeaving) return;
    _isLeaving = true;
    showGeneralSnackbar(
      context: context,
      errorMessage: AppLocalizations.of(context)!.failureMessage(state.failure),
    );
    final navigator = Navigator.of(context);
    navigator.canPop()
        ? navigator.pop()
        : navigator.pushReplacementNamed(ChatListView.route);
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<ChatDetailCubit, ChatDetailState>(
      listener: _leaveUnavailableChat,
      child: AppScaffold(
        appBar: ChatViewAppBar(name: widget.participant?.displayName ?? ''),
        banner: BlocBuilder<ChatDetailCubit, ChatDetailState>(
          builder: (context, state) => AppSyncBanner(
            visible:
                state is ChatDetailLoading ||
                (state is ChatDetailLoaded && state.isSyncing),
            message: AppLocalizations.of(context)!.syncingMessagesLabel,
          ),
        ),
        body: Column(
          children: [
            const Expanded(child: ChatViewMessageBody()),
            ChatViewBottomNav(
              messageController: _messageController,
              chatId: widget.chatId,
            ),
          ],
        ),
      ),
    );
  }
}
