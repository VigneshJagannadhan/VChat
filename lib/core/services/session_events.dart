import 'dart:async';

import 'package:vchat/core/exceptions/api_error_code.dart';

/// Lets the HTTP layer report that the session is unusable without
/// depending on the auth feature. `AuthCubit` listens and logs out.
class SessionEvents {
  final _expired = StreamController<ApiErrorCode>.broadcast();

  /// The code the backend rejected the session with.
  Stream<ApiErrorCode> get expired => _expired.stream;

  void notifyExpired(ApiErrorCode code) => _expired.add(code);
}
