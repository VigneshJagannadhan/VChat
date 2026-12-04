import 'package:fpdart/fpdart.dart';
import 'package:vchat/core/constants/app_urls.dart';
import 'package:vchat/core/exceptions/failure.dart';
import 'package:vchat/core/services/hive_service.dart';
import 'package:vchat/shared/data/data_sources/update/update_data_source.dart';
import 'package:vchat/shared/data/models/update_model.dart';

class UpdateLocalDataSourceImpl implements UpdateLocalDataSource {
  HiveService hiveService;

  UpdateLocalDataSourceImpl({required this.hiveService});

  @override
  Either<Failure, UpdateModel> checkForUpdate() {
    try {
      final result = hiveService.get(
        route: AppUrls.checkForUpdate,
        box: HiveService.appCacheBox,
      );
      if (result == null) {
        return const Left(Failure(debugMessage: "No cache found"));
      }
      return Right(UpdateModel.fromJson(result));
    } catch (e) {
      return Left(Failure(debugMessage: e.toString()));
    }
  }

  @override
  Future<void> saveUpdate({required UpdateModel updateModel}) async {
    await hiveService.save(
      route: AppUrls.checkForUpdate,
      box: HiveService.appCacheBox,
      value: updateModel.toJson(),
    );
  }
}
