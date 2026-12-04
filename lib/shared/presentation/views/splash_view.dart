import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:vchat/core/di/locator.dart';
import 'package:vchat/core/exceptions/api_error_code.dart';
import 'package:vchat/core/extensions/theme_extensions.dart';
import 'package:vchat/core/helpers/navigation_helper.dart';
import 'package:vchat/core/services/server_wake_service.dart';
import 'package:vchat/core/services/storage_service.dart';
import 'package:vchat/features/auth/presentation/views/auth_view.dart';
import 'package:vchat/features/chat/presentation/cubits/chat_detail/chat_detail_cubit.dart';
import 'package:vchat/features/chat/presentation/cubits/chat_list/chat_list_cubit.dart';
import 'package:vchat/features/chat/presentation/cubits/chat_list/chat_list_states.dart';
import 'package:vchat/features/chat/presentation/views/chat_list_view.dart';
import 'package:vchat/core/themes/app_dimens.dart';
import 'package:vchat/l10n/app_localizations.dart';
import 'package:vchat/shared/presentation/widgets/app_error_view.dart';
import 'package:vchat/shared/presentation/widgets/app_loader.dart';
import 'package:vchat/shared/presentation/widgets/app_scaffold.dart';
import 'package:vchat/shared/presentation/widgets/text/body_text.dart';
import 'package:vchat/shared/presentation/widgets/text/headline_text.dart';

class SplashView extends StatefulWidget {
  static const String route = '/';
  const SplashView({super.key});

  @override
  State<SplashView> createState() => _SplashViewState();
}

class _SplashViewState extends State<SplashView> {
  /// How long a normal launch may take before the "waking up" note shows,
  /// so warm launches don't flash it.
  static const _wakeNoteDelay = Duration(seconds: 3);

  Timer? _wakeNoteTimer;
  bool _showWakeNote = false;
  bool _wakeFailed = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _start());
  }

  @override
  void dispose() {
    _wakeNoteTimer?.cancel();
    super.dispose();
  }

  Future<void> _start() async {
    setState(() {
      _wakeFailed = false;
      _showWakeNote = false;
    });
    _wakeNoteTimer?.cancel();
    _wakeNoteTimer = Timer(_wakeNoteDelay, () {
      if (mounted) setState(() => _showWakeNote = true);
    });

    final result = await locator<ServerWakeService>().wakeUp();
    _wakeNoteTimer?.cancel();
    if (!mounted) return;

    // Offline: carry on, so a signed-in user still gets cached chats.
    // Anything else means the server didn't start in time.
    final failure = result.getLeft().toNullable();
    if (failure != null && failure.code != ApiErrorCode.noInternet) {
      setState(() => _wakeFailed = true);
      return;
    }

    await _openFirstScreen();
  }

  Future<void> _openFirstScreen() async {
    StorageService storageService = locator<StorageService>();
    var token = await storageService.fetchAccessToken();
    if (token != null) {
      if (!mounted) return;
      await fetchAllChats();

      if (!mounted) return;
      NavigationHelper.pushReplacementNamed(
        context: context,
        route: ChatListView.route,
      );
    } else {
      if (!mounted) return;
      NavigationHelper.pushReplacementNamed(
        context: context,
        route: AuthView.route,
      );
    }
  }

  Future<void> fetchAllChats() async {
    ChatCubit chatCubit = context.read<ChatCubit>();
    ChatDetailCubit chatDetailCubit = context.read<ChatDetailCubit>();
    await chatCubit.getChatList();

    if (chatCubit.state is ChatListLoaded) {
      var chats = (chatCubit.state as ChatListLoaded).chats;

      await Future.wait<void>(
        List.generate(
          chats.length,
          (index) async =>
              await chatDetailCubit.getChatDetail(id: chats[index].id ?? ""),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    if (_wakeFailed) {
      return AppScaffold(
        body: AppErrorView(
          message: l10n.serverWakeFailedMessage,
          onRetry: _start,
        ),
      );
    }

    return AppScaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.screenHorizontal,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: AppSpacing.xl,
            children: [
              HeadlineText.small(l10n.appName),
              const AppLoader.inline(),
              if (_showWakeNote)
                BodyText.medium(
                  l10n.serverWakingUpMessage,
                  textAlign: TextAlign.center,
                  color: context.colors.onSurfaceVariant,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
