import 'package:fpdart/fpdart.dart';
import 'package:vchat/core/constants/app_urls.dart';
import 'package:vchat/core/exceptions/failure.dart';
import 'package:vchat/core/services/api_service.dart';
import 'package:vchat/shared/data/data_sources/update/update_data_source.dart';
import 'package:vchat/shared/data/models/update_model.dart';

class UpdateRemoteDataSourceImpl implements UpdateRemoteDataSource {
  ApiService apiService;

  UpdateRemoteDataSourceImpl({required this.apiService});

  @override
  Future<Either<Failure, UpdateModel>> checkForUpdate() async {
    try {
      final result = await apiService.get(route: AppUrls.checkForUpdate);
      return result.map<UpdateModel>(
        (response) => UpdateModel.fromJson(response.data),
      );
    } catch (e) {
      return Left(Failure(debugMessage: e.toString()));
    }
  }
}
