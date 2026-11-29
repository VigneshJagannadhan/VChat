import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:vignesh_project_01/core/di/locator.dart';
import 'package:vignesh_project_01/core/exceptions/api_error_code.dart';
import 'package:vignesh_project_01/core/routes/app_args.dart';
import 'package:vignesh_project_01/features/auth/presentation/views/auth_view.dart';
import 'package:vignesh_project_01/features/auth/presentation/views/unknown_rouet_view.dart';
import 'package:vignesh_project_01/features/chat/domain/repositories/chat_repository.dart';
import 'package:vignesh_project_01/features/chat/presentation/cubits/start_chat/start_chat_cubit.dart';
import 'package:vignesh_project_01/features/chat/presentation/views/chat_list_view.dart';
import 'package:vignesh_project_01/features/chat/presentation/views/chat_view.dart';
import 'package:vignesh_project_01/features/user/presentation/views/user_list_view.dart';
import 'package:vignesh_project_01/features/user/presentation/views/user_profile_view.dart';
import 'package:vignesh_project_01/shared/presentation/views/splash_view.dart';

Route<dynamic> onGenerateRoute(RouteSettings settings) {
  switch (settings.name) {
    /// SPLASH SCREEN
    case SplashView.route:
      return MaterialPageRoute(builder: (context) => const SplashView());

    /// AUTH SCREEN
    case AuthView.route:
      return MaterialPageRoute(
        builder: (context) =>
            AuthView(sessionEndReason: settings.arguments as ApiErrorCode?),
      );

    /// CHAT LIST SCREEN / HOME SCREEN
    case ChatListView.route:
      return MaterialPageRoute(builder: (context) => const ChatListView());

    /// CHAT DETAIL SCREEN
    case ChatView.route:
      final args = settings.arguments as ChatDetailViewArgs?;
      return MaterialPageRoute(
        builder: (context) =>
            ChatView(chatId: args?.chatId, participant: args?.participant),
      );

    /// USER PROFILE SCREEN
    case UserProfileView.route:
      return MaterialPageRoute(builder: (context) => const UserProfileView());

    /// USER LIST SCREEN
    case UserListView.route:
      return MaterialPageRoute(
        builder: (context) => BlocProvider(
          create: (_) =>
              StartChatCubit(chatRepository: locator<ChatRepository>()),
          child: const UserListView(),
        ),
      );

    /// DEFAULT UNKNOWN SCREEN
    default:
      return MaterialPageRoute(builder: (_) => const UnknownRouteView());
  }
}
