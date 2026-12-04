import 'package:fpdart/fpdart.dart';
import 'package:vchat/core/exceptions/failure.dart';
import 'package:vchat/shared/data/data_sources/fcm_data_source.dart';
import 'package:vchat/shared/domain/repositories/fcm_repository.dart';

class FcmRepositoryImpl extends FcmRepository {
  final FcmDataSource fcmDataSource;

  FcmRepositoryImpl({required this.fcmDataSource});

  @override
  Future<Either<Failure, void>> removeToken() {
    return fcmDataSource.removeToken();
  }

  @override
  Future<Either<Failure, void>> saveToken({required String token}) {
    return fcmDataSource.saveToken(token: token);
  }
}
