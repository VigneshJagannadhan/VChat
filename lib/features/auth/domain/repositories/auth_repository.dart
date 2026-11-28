import 'package:fpdart/fpdart.dart';
import 'package:vchat/core/exceptions/failure.dart';
import 'package:vchat/features/auth/data/models/auth/auth_model.dart';

abstract class AuthRepository {
  Future<Either<Failure, AuthModel>> signIn({
    required Map<String, dynamic> userData,
  });

  Future<Either<Failure, AuthModel>> signUp({
    required Map<String, dynamic> userData,
  });
}
