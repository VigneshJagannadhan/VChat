import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:vignesh_project_01/core/routes/app_keys.dart';
import 'package:vignesh_project_01/features/auth/presentation/cubits/auth/auth_cubit.dart';
import 'package:vignesh_project_01/features/auth/presentation/cubits/auth/auth_states.dart';
import 'package:vignesh_project_01/features/auth/presentation/views/auth_view.dart';
import 'package:vignesh_project_01/features/chat/presentation/cubits/chat_detail/chat_detail_cubit.dart';
import 'package:vignesh_project_01/features/chat/presentation/cubits/chat_list/chat_list_cubit.dart';
import 'package:vignesh_project_01/features/user/presentation/cubits/user/user_cubit.dart';
import 'package:vignesh_project_01/features/user/presentation/cubits/user_list/user_list_cubit.dart';
import 'package:vignesh_project_01/shared/presentation/cubits/session_scoped.dart';

/// The only place logout is turned into app state changes, for a manual
/// logout and an expired session alike.
///
/// Resets every user-scoped cubit, then goes to login with the back stack
/// cleared, so neither Back nor a cubit can show the previous user's data.
class SessionEndListener extends StatelessWidget {
  const SessionEndListener({super.key, required this.child});

  final Widget child;

  /// Every cubit that holds one user's data. Add new ones here.
  static List<SessionScoped<Object?>> userScopedCubits(BuildContext context) =>
      [
        context.read<ChatCubit>(),
        context.read<ChatDetailCubit>(),
        context.read<UserListCubit>(),
        context.read<UserCubit>(),
      ];

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthCubit, AuthState>(
      listener: (context, state) {
        if (state case LoggedOut(:final reason)) {
          for (final cubit in userScopedCubits(context)) {
            cubit.reset();
          }
          navigatorKey.currentState?.pushNamedAndRemoveUntil(
            AuthView.route,
            (_) => false,
            arguments: reason,
          );
        }
      },
      child: child,
    );
  }
}
