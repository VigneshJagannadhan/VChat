import 'package:fpdart/fpdart.dart';
import 'package:vchat/core/exceptions/failure.dart';
import 'package:vchat/shared/domain/entities/update_entity.dart';

abstract class UpdateRepository {
  Either<Failure, UpdateEntity> getCachedUpdate();
  Future<Either<Failure, UpdateEntity>> syncUpdate();
}
