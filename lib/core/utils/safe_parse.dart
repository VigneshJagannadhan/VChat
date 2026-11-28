import 'package:fpdart/fpdart.dart';
import 'package:vignesh_project_01/core/exceptions/api_error_code.dart';
import 'package:vignesh_project_01/core/exceptions/failure.dart';

/// Runs [parser] on a successful response body, turning a body that
/// doesn't match the model into an [ApiErrorCode.invalidResponse] failure.
Either<Failure, T> safeParse<T>(T Function() parser) {
  try {
    return Right(parser());
  } catch (e) {
    return Left(
      Failure(code: ApiErrorCode.invalidResponse, debugMessage: e.toString()),
    );
  }
}
