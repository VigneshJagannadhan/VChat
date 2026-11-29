import 'package:vignesh_project_01/core/exceptions/api_error_code.dart';
import 'package:vignesh_project_01/core/exceptions/failure.dart';

sealed class AuthState {}

class AuthInitial extends AuthState {}

class AuthLoading extends AuthState {}

/// Emitted only once the session is fully set up, so the UI can navigate.
class LoginSuccess extends AuthState {}

/// Emitted only once the session is fully set up, so the UI can show the
/// registration confirmation.
class RegisterSuccess extends AuthState {}

/// The session was cleared. The app root navigates to login on this state.
class LoggedOut extends AuthState {
  LoggedOut({this.reason});

  /// Why the backend ended the session, or null for a manual logout.
  final ApiErrorCode? reason;
}

class AuthFailure extends AuthState {
  final Failure failure;
  AuthFailure({required this.failure});
}
