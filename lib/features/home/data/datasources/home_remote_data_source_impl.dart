import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/constants/app_endpoints.dart';
import '../../../../shared/data/models/failure.dart';
import '../../../../shared/data/network/call_api.dart';
import '../../../../shared/data/network/dio_client_service.dart';
import '../models/data_home_summary_model.dart';
import '../models/recent_activity_model.dart';
import 'home_remote_data_source.dart';

/// Calls the Home tab's dashboard endpoints through the shared,
/// authenticated [DioClientService].
@LazySingleton(as: HomeRemoteDataSource)
class HomeRemoteDataSourceImpl implements HomeRemoteDataSource {
  const HomeRemoteDataSourceImpl({required this.dioClientService});
  final DioClientService dioClientService;

  @override
  Future<Either<Failure, DataHomeSummaryModel>> getHomeSummary() async {
    return await callApi(
      request: () => dioClientService.get(url: AppEndPoints.homeSummary),
      mapSuccess: (Map<String, dynamic> data) =>
          DataHomeSummaryModel.fromJson(data),
    );
  }

  // `{ success: true, data: [] }` is a valid empty result ("No activities
  // found"), not an error — callApiList returns Right([]) for it.
  @override
  Future<Either<Failure, List<RecentActivityModel>>> getRecentActivities() {
    return callApiList(
      request: () => dioClientService.get(url: AppEndPoints.recentActivities),
      mapItem: RecentActivityModel.fromJson,
    );
  }
}
