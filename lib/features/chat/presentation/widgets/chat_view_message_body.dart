import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:vchat/core/extensions/api_error_l10n_extensions.dart';
import 'package:vchat/features/chat/presentation/cubits/chat_detail/chat_detail_cubit.dart';
import 'package:vchat/features/chat/presentation/cubits/chat_detail/chat_detail_states.dart';
import 'package:vchat/features/chat/presentation/widgets/message_list.dart';
import 'package:vchat/l10n/app_localizations.dart';
import 'package:vchat/shared/presentation/widgets/app_empty_view.dart';
import 'package:vchat/shared/presentation/widgets/app_error_view.dart';
import 'package:vchat/shared/presentation/widgets/app_loader.dart';

class ChatViewMessageBody extends StatelessWidget {
  const ChatViewMessageBody({super.key});

  @override
  Widget build(BuildContext context) {
    final emptyView = AppEmptyView(
      message: AppLocalizations.of(context)!.sendMessagePlaceholder,
    );

    return BlocBuilder<ChatDetailCubit, ChatDetailState>(
      builder: (context, state) => switch (state) {
        ChatDetailFailure(:final failure) => AppErrorView(
          message: AppLocalizations.of(context)!.failureMessage(failure),
        ),
        ChatDetailLoading() => const AppLoader(),
        ChatDetailLoaded(:final messages) when messages.isEmpty => emptyView,
        ChatDetailLoaded() => MessageList(state: state),
        ChatDetailInitial() => emptyView,
        // The screen is closing.
        ChatDetailUnavailable() => const SizedBox.shrink(),
      },
    );
  }
}
