import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:vignesh_project_01/core/exceptions/api_error_code.dart';
import 'package:vignesh_project_01/core/exceptions/failure.dart';
import 'package:vignesh_project_01/core/services/api_service.dart';
import 'package:vignesh_project_01/features/user/data/data_sources/user_data_source/user_remote_data_source.dart';

/// Answers every PUT with a successful response carrying [body].
class _FakeApiService extends Fake implements ApiService {
  _FakeApiService(this.body);

  final Object? body;

  @override
  Future<Either<Failure, Response>> put({
    required String route,
    Map<String, dynamic>? data,
    Map<String, dynamic>? query,
  }) async => Right(
    Response<dynamic>(
      requestOptions: RequestOptions(path: route),
      statusCode: 200,
      data: body,
    ),
  );
}

void main() {
  group('updateProfile', () {
    test('returns the updated user', () async {
      final source = UserRemoteDataSourcesImpl(
        apiService: _FakeApiService({
          '_id': 'u1',
          'username': 'Bob',
          'email': 'bob@example.com',
        }),
      );

      final result = await source.updateProfile(name: 'Bob');

      expect(result.getRight().toNullable()?.username, 'Bob');
    });

    test(
      'turns an unexpected body into a failure instead of throwing',
      () async {
        final source = UserRemoteDataSourcesImpl(
          apiService: _FakeApiService('<html>Bad Gateway</html>'),
        );

        final result = await source.updateProfile(name: 'Bob');

        expect(
          result.getLeft().toNullable()?.code,
          ApiErrorCode.invalidResponse,
        );
      },
    );
  });
}
