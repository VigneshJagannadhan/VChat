import 'package:fpdart/fpdart.dart';
import 'package:vchat/core/exceptions/failure.dart';
import 'package:vchat/features/user/domain/entities/user_entity.dart';
import 'package:vchat/features/user/domain/entities/user_list_response_enitity.dart';

abstract class UserRepository {
  Either<Failure, UserListResponseEntity> fetchUserList({String? search});
  Future<Either<Failure, UserListResponseEntity>> syncUserList({
    String? search,
  });

  Either<Failure, UserEntity> getProfileDetail();
  Future<Either<Failure, UserEntity>> syncProfileDetail();

  /// Saves the new display name on the server, then caches the result.
  Future<Either<Failure, UserEntity>> updateProfile({required String name});
}
