import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vignesh_project_01/core/exceptions/api_error_code.dart';
import 'package:vignesh_project_01/core/interceptors/session_expiry_interceptor.dart';
import 'package:vignesh_project_01/core/interceptors/token_interceptor.dart';
import 'package:vignesh_project_01/shared/others/providers/token_provider.dart';

class _FakeTokenProvider implements TokenProvider {
  _FakeTokenProvider(this.token);

  String? token;

  @override
  Future<String?> getAccessToken() async => token;

  @override
  void updateToken(String token) => this.token = token;

  @override
  void clear() => token = null;
}

/// Answers every request with [statusCode] and an error body carrying
/// [code]. [beforeResponse] runs after the request was sent, to simulate
/// what happens while it's in flight.
class _ErrorAdapter implements HttpClientAdapter {
  _ErrorAdapter({required this.statusCode, required this.code});

  final int statusCode;
  final String code;
  FutureOr<void> Function()? beforeResponse;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    await beforeResponse?.call();
    return ResponseBody.fromString(
      jsonEncode({'code': code, 'message': 'backend text'}),
      statusCode,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

class _Harness {
  _Harness({int statusCode = 401, required String code, String? token = 't1'})
    : tokens = _FakeTokenProvider(token),
      adapter = _ErrorAdapter(statusCode: statusCode, code: code) {
    dio = Dio(BaseOptions(baseUrl: 'http://test/api/'))
      ..httpClientAdapter = adapter
      ..interceptors.addAll([
        TokenInterceptor(tokenProvider: tokens),
        SessionExpiryInterceptor(
          tokenProvider: tokens,
          onSessionExpired: reported.add,
          excludedPaths: {'auth/login', 'auth/register'},
        ),
      ]);
  }

  final _FakeTokenProvider tokens;
  final _ErrorAdapter adapter;
  final reported = <ApiErrorCode>[];
  late final Dio dio;

  /// Sends a request that is expected to fail, and returns its error.
  Future<DioException> send(String path) async {
    try {
      await dio.get<dynamic>(path);
    } on DioException catch (e) {
      return e;
    }
    throw StateError('expected $path to fail');
  }
}

void main() {
  group('reports the session as ended', () {
    for (final code in SessionExpiryInterceptor.sessionEndingCodes) {
      test('for ${code.wireValue}', () async {
        final harness = _Harness(code: code.wireValue!);

        await harness.send('chats');

        expect(harness.reported, [code]);
      });
    }
  });

  test('still passes the error on to the caller', () async {
    final harness = _Harness(code: 'AUTH_TOKEN_EXPIRED');

    final error = await harness.send('chats');

    expect(error.response?.statusCode, 401);
  });

  test('ignores other error codes, including other 401s', () async {
    for (final (status, code) in [
      (401, 'AUTH_INVALID_CREDENTIALS'),
      (403, 'AUTH_ADMIN_REQUIRED'),
      (404, 'CHAT_NOT_FOUND'),
      (500, 'INTERNAL_SERVER_ERROR'),
      (401, 'SOMETHING_NEW'),
    ]) {
      final harness = _Harness(statusCode: status, code: code);
      await harness.send('chats');
      expect(harness.reported, isEmpty, reason: code);
    }
  });

  group('ignores login and register', () {
    for (final path in ['auth/login', 'auth/register']) {
      for (final code in ['AUTH_INVALID_CREDENTIALS', 'AUTH_TOKEN_EXPIRED']) {
        test('$code on $path', () async {
          final harness = _Harness(code: code);

          await harness.send(path);

          expect(harness.reported, isEmpty);
        });
      }
    }
  });

  test('reports once when several requests fail at once', () async {
    final harness = _Harness(code: 'AUTH_TOKEN_EXPIRED');

    await Future.wait([
      for (var i = 0; i < 5; i++) harness.send('chats/$i/messages'),
    ]);

    expect(harness.reported, [ApiErrorCode.authTokenExpired]);
  });

  test('ignores failures once the token was cleared by logout', () async {
    final harness = _Harness(code: 'AUTH_TOKEN_EXPIRED');
    // Logout finishes while the request is in flight.
    harness.adapter.beforeResponse = harness.tokens.clear;

    await harness.send('chats');

    expect(harness.reported, isEmpty);
  });

  test('ignores late failures from an earlier session', () async {
    final harness = _Harness(code: 'AUTH_TOKEN_INVALID');
    // A new login replaces the token while the old request is in flight.
    harness.adapter.beforeResponse = () => harness.tokens.updateToken('t2');

    await harness.send('chats');

    expect(harness.reported, isEmpty);
  });

  test('ignores requests made while logged out', () async {
    final harness = _Harness(code: 'AUTH_TOKEN_MISSING', token: null);

    await harness.send('user/fcm-token');

    expect(harness.reported, isEmpty);
  });

  test('reports again for the next session', () async {
    final harness = _Harness(code: 'AUTH_TOKEN_EXPIRED');
    await harness.send('chats');

    harness.tokens.updateToken('t2');
    await harness.send('chats');

    expect(harness.reported, [
      ApiErrorCode.authTokenExpired,
      ApiErrorCode.authTokenExpired,
    ]);
  });
}
