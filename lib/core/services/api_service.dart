import 'dart:developer';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:fpdart/fpdart.dart';
import 'package:vchat/core/constants/app_urls.dart';
import 'package:vchat/core/di/locator.dart';
import 'package:vchat/core/exceptions/api_error_parser.dart';
import 'package:vchat/core/exceptions/failure.dart';
import 'package:vchat/core/interceptors/retry_interceptor.dart';
import 'package:vchat/core/interceptors/session_expiry_interceptor.dart';
import 'package:vchat/core/interceptors/token_interceptor.dart';
import 'package:vchat/core/services/session_events.dart';
import 'package:vchat/shared/others/providers/token_provider.dart';

class ApiService {
  late Dio _dio;
  Dio get dio => _dio;

  ApiService() {
    _dio = Dio(
      BaseOptions(
        baseUrl: AppUrls.baseUrl,
        // Fail fast when the server is unreachable; RetryInterceptor
        // deliberately doesn't retry timeouts.
        connectTimeout: const Duration(seconds: 8),
        receiveTimeout: const Duration(seconds: 15),
      ),
    );

    final tokenProvider = locator<TokenProvider>();
    _dio.interceptors.addAll([
      TokenInterceptor(tokenProvider: tokenProvider),
      RetryInterceptor(dio: _dio),
      SessionExpiryInterceptor(
        tokenProvider: tokenProvider,
        onSessionExpired: locator<SessionEvents>().notifyExpired,
        excludedPaths: {AppUrls.signin, AppUrls.signup},
      ),
      // Debug only: it prints to the device log, which other apps and
      // tools can read, and bodies include passwords and tokens.
      if (kDebugMode) LogInterceptor(requestBody: true, responseBody: true),
    ]);
  }

  /// [options] overrides the defaults for this request only, e.g. a longer
  /// timeout.
  Future<Either<Failure, Response>> get({
    required String route,
    Map<String, dynamic>? query,
    Options? options,
  }) => _send(() => _dio.get(route, queryParameters: query, options: options));

  Future<Either<Failure, Response>> post({
    required String route,
    Map<String, dynamic>? data,
    Map<String, dynamic>? query,
  }) => _send(() => _dio.post(route, queryParameters: query, data: data));

  Future<Either<Failure, Response>> put({
    required String route,
    Map<String, dynamic>? data,
    Map<String, dynamic>? query,
  }) => _send(() => _dio.put(route, queryParameters: query, data: data));

  Future<Either<Failure, Response>> delete({
    required String route,
    Map<String, dynamic>? data,
    Map<String, dynamic>? query,
  }) => _send(() => _dio.delete(route, queryParameters: query, data: data));

  Future<Either<Failure, Response>> _send(
    Future<Response> Function() request,
  ) async {
    try {
      return Right(await request());
    } on DioException catch (e) {
      final failure = failureFromDioException(e);
      log('API request failed: $failure');
      return Left(failure);
    } catch (e) {
      log('API request failed unexpectedly: $e');
      return Left(Failure(debugMessage: e.toString()));
    }
  }
}
