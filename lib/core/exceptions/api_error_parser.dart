import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:vignesh_project_01/core/exceptions/api_error_code.dart';
import 'package:vignesh_project_01/core/exceptions/failure.dart';

/// The single place a Dio error becomes a [Failure].
///
/// The backend's error body is `{"code": "...", "message": "..."}`.
Failure failureFromDioException(DioException e) {
  final debugMessage = '${e.type.name}: ${e.message ?? e.error}';

  return switch (e.type) {
    DioExceptionType.connectionTimeout ||
    DioExceptionType.sendTimeout ||
    DioExceptionType.receiveTimeout => Failure(
      code: ApiErrorCode.timeout,
      debugMessage: debugMessage,
    ),
    // Dio reports socket and DNS failures as connectionError.
    DioExceptionType.connectionError => Failure(
      code: ApiErrorCode.noInternet,
      debugMessage: debugMessage,
    ),
    DioExceptionType.badResponse => _fromErrorResponse(e.response),
    // A body Dio couldn't decode surfaces as an unknown-type error.
    DioExceptionType.unknown when e.error is FormatException => Failure(
      code: ApiErrorCode.invalidResponse,
      statusCode: e.response?.statusCode,
      debugMessage: debugMessage,
    ),
    DioExceptionType.badCertificate ||
    DioExceptionType.cancel ||
    DioExceptionType.unknown => Failure(debugMessage: debugMessage),
  };
}

Failure _fromErrorResponse(Response<dynamic>? response) {
  final statusCode = response?.statusCode;
  final body = _decodeBody(response?.data);

  if (body == null) {
    return Failure(
      code: ApiErrorCode.invalidResponse,
      statusCode: statusCode,
      debugMessage: 'Unreadable error body: ${response?.data}',
    );
  }

  final code = body['code'];
  final message = body['message'];
  return Failure(
    code: ApiErrorCode.fromString(code is String ? code : null),
    serverMessage: message is String ? message : null,
    statusCode: statusCode,
  );
}

/// The body as a JSON object, or null if it isn't one. Dio leaves the body
/// as a String when the response isn't labelled as JSON.
Map<String, dynamic>? _decodeBody(Object? data) {
  if (data is Map<String, dynamic>) return data;
  if (data is String) {
    try {
      final decoded = jsonDecode(data);
      if (decoded is Map<String, dynamic>) return decoded;
    } on FormatException {
      return null;
    }
  }
  return null;
}
