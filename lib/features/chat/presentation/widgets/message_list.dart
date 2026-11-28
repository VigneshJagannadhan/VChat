import 'dart:math';

import 'package:flutter/material.dart';
import 'package:vignesh_project_01/core/extensions/theme_extensions.dart';
import 'package:vignesh_project_01/features/chat/presentation/cubits/chat_detail/chat_detail_states.dart';
import 'package:vignesh_project_01/features/chat/presentation/widgets/message_bubble.dart';
import 'package:vignesh_project_01/features/chat/presentation/widgets/typing_message_bubble.dart';
import 'package:vignesh_project_01/features/chat/presentation/widgets/unread_messages_divider.dart';
import 'package:vignesh_project_01/core/themes/app_dimens.dart';
import 'package:vignesh_project_01/l10n/app_localizations.dart';
import 'package:vignesh_project_01/shared/presentation/widgets/text/label_text.dart';

class MessageList extends StatefulWidget {
  const MessageList({super.key, required this.state});

  final ChatDetailLoaded state;

  /// Where the unread divider is scrolled to: 0 is the bottom of the
  /// list, 1 the top. Leaves a little of the older messages above it.
  static const double dividerAlignment = 0.85;

  @override
  State<MessageList> createState() => _MessageListState();
}

class _MessageListState extends State<MessageList> {
  final _controller = ScrollController();
  final _dividerKey = GlobalKey();

  /// The divider already scrolled to, so it only happens once.
  String? _revealedFor;

  ChatDetailLoaded get state => widget.state;

  @override
  void initState() {
    super.initState();
    _scheduleReveal();
  }

  @override
  void didUpdateWidget(MessageList oldWidget) {
    super.didUpdateWidget(oldWidget);
    _scheduleReveal();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _scheduleReveal() {
    final id = state.firstUnreadMessageId;
    if (id == null || id == _revealedFor) return;
    _revealedFor = id;
    WidgetsBinding.instance.addPostFrameCallback((_) => _revealDivider());
  }

  /// Scrolls up a screen at a time until the divider is built, then puts
  /// it near the top with the unread messages below. If they all fit on
  /// screen, the list stays at the bottom.
  void _revealDivider([int attempt = 0]) {
    if (!mounted || !_controller.hasClients) return;

    final dividerContext = _dividerKey.currentContext;
    if (dividerContext != null) {
      Scrollable.ensureVisible(
        dividerContext,
        alignment: MessageList.dividerAlignment,
      );
      return;
    }

    final position = _controller.position;
    if (attempt >= 50 || position.pixels >= position.maxScrollExtent) return;
    position.jumpTo(
      min(
        position.pixels + position.viewportDimension,
        position.maxScrollExtent,
      ),
    );
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _revealDivider(attempt + 1),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: ListView.builder(
            controller: _controller,
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            reverse: true,
            itemCount: state.messages.length,
            itemBuilder: (context, index) {
              final message = state.messages[index];
              final isLastItem = index == state.messages.length - 1;
              bool showDateHeader = false;

              if (isLastItem) {
                showDateHeader = true;
              } else {
                final nextMessage = state.messages[index + 1]; // Older message
                if (!_isSameDay(message.createdAt, nextMessage.createdAt)) {
                  showDateHeader = true;
                }
              }

              return Column(
                children: [
                  if (showDateHeader)
                    _buildDateHeader(context, message.createdAt),
                  if (message.id == state.firstUnreadMessageId)
                    UnreadMessagesDivider(
                      key: _dividerKey,
                      count: state.unreadCount,
                    ),
                  MessageBubble(message: message),
                ],
              );
            },
          ),
        ),
        if (state.isTyping) const TypingMessageBubble(),
      ],
    );
  }

  bool _isSameDay(DateTime? date1, DateTime? date2) {
    if (date1 == null || date2 == null) return false;
    final d1 = date1.toLocal();
    final d2 = date2.toLocal();
    return d1.year == d2.year && d1.month == d2.month && d1.day == d2.day;
  }

  Widget _buildDateHeader(BuildContext context, DateTime? date) {
    if (date == null) return const SizedBox.shrink();
    final localDate = date.toLocal();
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final headerDate = DateTime(localDate.year, localDate.month, localDate.day);

    final l10n = AppLocalizations.of(context)!;
    String text;
    if (headerDate == today) {
      text = l10n.todayLabel;
    } else if (headerDate == yesterday) {
      text = l10n.yesterdayLabel;
    } else {
      // Simple date format: DD/MM/YYYY
      text = '${localDate.day}/${localDate.month}/${localDate.year}';
    }

    return Container(
      margin: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      decoration: ShapeDecoration(
        color: context.colors.surfaceContainerHighest,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
      ),
      child: LabelText.medium(text),
    );
  }
}
