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

/// The login/register form field an error belongs to.
enum AuthField { email, password }

class AuthFailure extends AuthState {
  AuthFailure({required this.failure, this.field, this.revalidateForm = false});

  final Failure failure;

  /// Set when the error belongs under a form field. The UI shows it there
  /// instead of in a snackbar.
  final AuthField? field;

  /// The server says fields are missing, so the form should run its
  /// validators again to point at them.
  final bool revalidateForm;
}
