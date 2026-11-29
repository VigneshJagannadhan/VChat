import 'package:dio/dio.dart';
import 'package:vignesh_project_01/core/exceptions/api_error_code.dart';
import 'package:vignesh_project_01/core/exceptions/api_error_parser.dart';
import 'package:vignesh_project_01/shared/others/providers/token_provider.dart';

/// Reports, once per session, that the backend rejected the session.
///
/// Only failures of the current session count: the request must have been
/// sent with the token the app holds now. That one rule:
/// - reports concurrent failures once (same token, already reported),
/// - ignores late responses from an earlier session (different token),
/// - ignores requests made while logging out (the token is gone).
///
/// The error is always passed on, so callers still get their failure.
class SessionExpiryInterceptor extends Interceptor {
  SessionExpiryInterceptor({
    required this.tokenProvider,
    required this.onSessionExpired,
    this.excludedPaths = const {},
  });

  static const sessionEndingCodes = {
    ApiErrorCode.authTokenExpired,
    ApiErrorCode.authTokenInvalid,
    ApiErrorCode.authTokenMissing,
    ApiErrorCode.authUserNotFound,
  };

  final TokenProvider tokenProvider;
  final void Function(ApiErrorCode code) onSessionExpired;

  /// Routes whose auth errors are form errors, not session expiry
  /// (login, register).
  final Set<String> excludedPaths;

  String? _reportedToken;

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    await _reportIfSessionEnded(err);
    handler.next(err);
  }

  Future<void> _reportIfSessionEnded(DioException err) async {
    final options = err.requestOptions;
    if (_isExcluded(options)) return;

    final code = failureFromDioException(err).code;
    if (!sessionEndingCodes.contains(code)) return;

    final currentToken = await tokenProvider.getAccessToken();
    if (currentToken == null || currentToken.isEmpty) return;
    if (_sentToken(options) != currentToken) return;

    // No await between this check and the assignment, so concurrent
    // failures can't both pass it.
    if (_reportedToken == currentToken) return;
    _reportedToken = currentToken;
    onSessionExpired(code);
  }

  bool _isExcluded(RequestOptions options) {
    final path = options.uri.path;
    return excludedPaths.any((excluded) => path.endsWith('/$excluded'));
  }

  /// The token `TokenInterceptor` attached, or null if none was.
  static String? _sentToken(RequestOptions options) {
    const prefix = 'Bearer ';
    final header = options.headers['Authorization'];
    if (header is! String || !header.startsWith(prefix)) return null;
    return header.substring(prefix.length);
  }
}
