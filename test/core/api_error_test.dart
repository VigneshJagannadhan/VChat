import 'package:dio/dio.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vignesh_project_01/core/exceptions/api_error_code.dart';
import 'package:vignesh_project_01/core/exceptions/api_error_parser.dart';
import 'package:vignesh_project_01/core/exceptions/failure.dart';
import 'package:vignesh_project_01/core/extensions/api_error_l10n_extensions.dart';
import 'package:vignesh_project_01/l10n/app_localizations.dart';

DioException _dioError(
  DioExceptionType type, {
  Object? body,
  int? status,
  Object? error,
}) {
  final options = RequestOptions(path: '/test');
  return DioException(
    requestOptions: options,
    type: type,
    error: error,
    response: status == null
        ? null
        : Response<dynamic>(
            requestOptions: options,
            statusCode: status,
            data: body,
          ),
  );
}

void main() {
  group('ApiErrorCode.fromString', () {
    test('maps every backend code to its value', () {
      for (final code in ApiErrorCode.values) {
        final wire = code.wireValue;
        if (wire == null) continue;
        expect(ApiErrorCode.fromString(wire), code, reason: wire);
      }
    });

    test('maps a few known codes explicitly', () {
      expect(
        ApiErrorCode.fromString('AUTH_TOKEN_EXPIRED'),
        ApiErrorCode.authTokenExpired,
      );
      expect(
        ApiErrorCode.fromString('CHAT_SELF_MESSAGE'),
        ApiErrorCode.chatSelfMessage,
      );
    });

    test('maps unknown, null, empty and wrong-case codes to unknown', () {
      expect(ApiErrorCode.fromString('SOMETHING_NEW'), ApiErrorCode.unknown);
      expect(ApiErrorCode.fromString(null), ApiErrorCode.unknown);
      expect(ApiErrorCode.fromString(''), ApiErrorCode.unknown);
      expect(
        ApiErrorCode.fromString('auth_token_expired'),
        ApiErrorCode.unknown,
      );
    });

    test('never produces a client-only value from a string', () {
      for (final name in ['noInternet', 'timeout', 'invalidResponse']) {
        expect(ApiErrorCode.fromString(name), ApiErrorCode.unknown);
      }
    });
  });

  group('failureFromDioException', () {
    test('reads code, message and status from a JSON error body', () {
      final failure = failureFromDioException(
        _dioError(
          DioExceptionType.badResponse,
          status: 401,
          body: {
            'code': 'AUTH_TOKEN_EXPIRED',
            'message': 'Not authorized, token expired',
          },
        ),
      );

      expect(failure.code, ApiErrorCode.authTokenExpired);
      expect(failure.serverMessage, 'Not authorized, token expired');
      expect(failure.statusCode, 401);
    });

    test('decodes a JSON error body Dio left as a string', () {
      final failure = failureFromDioException(
        _dioError(
          DioExceptionType.badResponse,
          status: 404,
          body: '{"code":"CHAT_NOT_FOUND","message":"Chat not found"}',
        ),
      );

      expect(failure.code, ApiErrorCode.chatNotFound);
      expect(failure.serverMessage, 'Chat not found');
    });

    test('keeps the message of a code the app does not know', () {
      final failure = failureFromDioException(
        _dioError(
          DioExceptionType.badResponse,
          status: 400,
          body: {'code': 'BRAND_NEW_CODE', 'message': 'New thing failed'},
        ),
      );

      expect(failure.code, ApiErrorCode.unknown);
      expect(failure.serverMessage, 'New thing failed');
    });

    test('treats a non-JSON error body as an invalid response', () {
      final failure = failureFromDioException(
        _dioError(
          DioExceptionType.badResponse,
          status: 502,
          body: '<html>Bad Gateway</html>',
        ),
      );

      expect(failure.code, ApiErrorCode.invalidResponse);
      expect(failure.statusCode, 502);
      expect(failure.serverMessage, isNull);
    });

    test('ignores code and message fields of the wrong type', () {
      final failure = failureFromDioException(
        _dioError(
          DioExceptionType.badResponse,
          status: 500,
          body: {'code': 42, 'message': false},
        ),
      );

      expect(failure.code, ApiErrorCode.unknown);
      expect(failure.serverMessage, isNull);
    });

    test('maps timeouts to timeout', () {
      for (final type in [
        DioExceptionType.connectionTimeout,
        DioExceptionType.sendTimeout,
        DioExceptionType.receiveTimeout,
      ]) {
        expect(
          failureFromDioException(_dioError(type)).code,
          ApiErrorCode.timeout,
          reason: type.name,
        );
      }
    });

    test('maps connection errors to noInternet', () {
      expect(
        failureFromDioException(
          _dioError(DioExceptionType.connectionError),
        ).code,
        ApiErrorCode.noInternet,
      );
    });

    test('maps an undecodable body to invalidResponse', () {
      expect(
        failureFromDioException(
          _dioError(
            DioExceptionType.unknown,
            error: const FormatException('bad json'),
          ),
        ).code,
        ApiErrorCode.invalidResponse,
      );
    });
  });

  group('AppLocalizations.apiErrorMessage', () {
    final en = lookupAppLocalizations(const Locale('en'));

    test('unknown falls back to the server message', () {
      expect(
        en.apiErrorMessage(ApiErrorCode.unknown, serverMessage: 'From server'),
        'From server',
      );
    });

    test('unknown falls back to errorUnknown without a server message', () {
      expect(en.apiErrorMessage(ApiErrorCode.unknown), en.errorUnknown);
      expect(
        en.apiErrorMessage(ApiErrorCode.unknown, serverMessage: '  '),
        en.errorUnknown,
      );
    });

    test('a known code ignores the server message', () {
      expect(
        en.apiErrorMessage(
          ApiErrorCode.authTokenExpired,
          serverMessage: 'Not authorized, token expired',
        ),
        en.errorAuthTokenExpired,
      );
    });

    test('failureMessage uses the failure code and server message', () {
      expect(
        en.failureMessage(const Failure(code: ApiErrorCode.noInternet)),
        en.errorNoInternet,
      );
      expect(
        en.failureMessage(const Failure(serverMessage: 'From server')),
        'From server',
      );
      expect(
        en.failureMessage(const Failure(debugMessage: 'No cache found')),
        en.errorUnknown,
      );
    });

    for (final locale in AppLocalizations.supportedLocales) {
      test('every code except unknown has its own text in $locale', () {
        final l10n = lookupAppLocalizations(locale);
        const serverMessage = 'server message';

        for (final code in ApiErrorCode.values) {
          if (code == ApiErrorCode.unknown) continue;
          final text = l10n.apiErrorMessage(code, serverMessage: serverMessage);

          expect(text, isNotEmpty, reason: code.name);
          expect(text, isNot(serverMessage), reason: code.name);
          expect(text, isNot(l10n.errorUnknown), reason: code.name);
        }
      });
    }
  });
}
