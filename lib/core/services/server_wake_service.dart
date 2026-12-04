import 'package:dio/dio.dart';
import 'package:fpdart/fpdart.dart';
import 'package:vchat/core/constants/app_urls.dart';
import 'package:vchat/core/exceptions/api_error_code.dart';
import 'package:vchat/core/exceptions/failure.dart';
import 'package:vchat/core/services/api_service.dart';

/// Wakes the backend before the app's first real requests.
///
/// The backend runs on a free hosting tier that sleeps after a period of
/// inactivity and can take up to a minute to start again. Regular requests
/// use short timeouts (see [ApiService]) and would fail during that start,
/// so the splash screen calls [wakeUp] first, with a much longer limit.
class ServerWakeService {
  ServerWakeService({
    required this.apiService,
    this.maxWait = const Duration(seconds: 75),
    this.retryDelay = const Duration(seconds: 2),
  });

  final ApiService apiService;

  /// Longest time to wait for the server to start.
  final Duration maxWait;

  /// Pause between attempts while the server is still starting.
  final Duration retryDelay;

  /// Gateway errors from the host while the server is still starting.
  static const _startingStatusCodes = {502, 503, 504};

  /// Floor for one attempt's timeout. Dio rejects a negative timeout and
  /// treats zero as "no timeout", so the remaining time can't be used as is.
  static const _minAttemptTimeout = Duration(seconds: 1);

  /// Public and cheap; the backend has no dedicated health route.
  static const _pingRoute = AppUrls.checkForUpdate;

  /// Completes with [unit] as soon as the server answers.
  ///
  /// Any answer except a gateway error counts, even an error status like
  /// 404: it proves the server is running. Keeps trying while the server is
  /// starting (timeouts, gateway errors) until [maxWait] runs out. Returns
  /// other failures, like no internet, right away.
  Future<Either<Failure, Unit>> wakeUp() async {
    final deadline = DateTime.now().add(maxWait);

    while (true) {
      final remaining = deadline.difference(DateTime.now());
      final result = await apiService.get(
        route: _pingRoute,
        options: Options(
          receiveTimeout: remaining > _minAttemptTimeout
              ? remaining
              : _minAttemptTimeout,
          validateStatus: (status) =>
              status != null && !_startingStatusCodes.contains(status),
        ),
      );

      final failure = result.getLeft().toNullable();
      if (failure == null) return const Right(unit);

      final retryAt = DateTime.now().add(retryDelay);
      if (!_isStarting(failure) || retryAt.isAfter(deadline)) {
        return Left(failure);
      }
      await Future<void>.delayed(retryDelay);
    }
  }

  static bool _isStarting(Failure failure) =>
      failure.code == ApiErrorCode.timeout ||
      _startingStatusCodes.contains(failure.statusCode);
}
