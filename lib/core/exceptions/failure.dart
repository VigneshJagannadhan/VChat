import 'package:vignesh_project_01/core/exceptions/api_error_code.dart';

/// A failed operation, carried on the left side of an `Either`.
///
/// Show it to users through `AppLocalizations.failureMessage`, never by
/// reading its fields directly.
class Failure {
  const Failure({
    this.code = ApiErrorCode.unknown,
    this.serverMessage,
    this.statusCode,
    this.debugMessage,
  });

  /// What the UI branches on.
  final ApiErrorCode code;

  /// The backend's English `message`. Only shown to users when [code] is
  /// [ApiErrorCode.unknown], as a fallback for codes this app doesn't know.
  final String? serverMessage;

  /// HTTP status, when a response arrived.
  final int? statusCode;

  /// Details for logs only (exception text, cache misses). Never shown to
  /// users: it isn't localized and may be technical.
  final String? debugMessage;

  @override
  String toString() =>
      'Failure(${code.name}, status: $statusCode, '
      'server: $serverMessage, debug: $debugMessage)';
}
