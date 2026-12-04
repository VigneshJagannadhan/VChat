import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:vchat/core/exceptions/api_error_code.dart';
import 'package:vchat/core/exceptions/failure.dart';
import 'package:vchat/core/services/api_service.dart';
import 'package:vchat/core/services/server_wake_service.dart';

/// Answers each ping with the next queued result and records the options.
class _FakeApiService extends Fake implements ApiService {
  _FakeApiService(this._results);

  final List<Either<Failure, Response>> _results;
  final List<Options?> calls = [];

  @override
  Future<Either<Failure, Response>> get({
    required String route,
    Map<String, dynamic>? query,
    Options? options,
  }) async {
    calls.add(options);
    return _results.removeAt(0);
  }
}

final _ok = Right<Failure, Response>(
  Response(requestOptions: RequestOptions(), statusCode: 200),
);
const _timeout = Left<Failure, Response>(Failure(code: ApiErrorCode.timeout));
const _gateway = Left<Failure, Response>(Failure(statusCode: 503));
const _offline = Left<Failure, Response>(
  Failure(code: ApiErrorCode.noInternet),
);

ServerWakeService _service(
  _FakeApiService api, {
  Duration maxWait = const Duration(seconds: 5),
}) => ServerWakeService(
  apiService: api,
  maxWait: maxWait,
  retryDelay: Duration.zero,
);

void main() {
  test('succeeds on the first answer', () async {
    final api = _FakeApiService([_ok]);
    expect((await _service(api).wakeUp()).isRight(), isTrue);
    expect(api.calls, hasLength(1));
  });

  test('keeps trying through timeouts and gateway errors', () async {
    final api = _FakeApiService([_timeout, _gateway, _ok]);
    expect((await _service(api).wakeUp()).isRight(), isTrue);
    expect(api.calls, hasLength(3));
  });

  test('gives up straight away when offline', () async {
    final api = _FakeApiService([_offline, _ok]);
    final result = await _service(api).wakeUp();
    expect(result.getLeft().toNullable()?.code, ApiErrorCode.noInternet);
    expect(api.calls, hasLength(1));
  });

  test('gives up once the wait runs out', () async {
    final api = _FakeApiService([_timeout, _ok]);
    final result = await _service(api, maxWait: Duration.zero).wakeUp();
    expect(result.getLeft().toNullable()?.code, ApiErrorCode.timeout);
    expect(api.calls, hasLength(1));
  });

  test('uses a long timeout and accepts any non-gateway status', () async {
    final api = _FakeApiService([_ok]);
    await _service(api).wakeUp();
    final options = api.calls.single!;

    expect(options.receiveTimeout, greaterThan(const Duration(seconds: 4)));
    final accepts = options.validateStatus!;
    expect(accepts(200), isTrue);
    expect(accepts(404), isTrue, reason: 'any app answer means awake');
    expect(accepts(500), isTrue, reason: 'any app answer means awake');
    expect(accepts(503), isFalse, reason: 'host gateway, still starting');
  });
}
