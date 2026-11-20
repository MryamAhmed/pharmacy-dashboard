import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/constants/api_param_constatnts.dart';
import '../../../../core/constants/app_endpoints.dart';
import '../../../../shared/data/models/failure.dart';
import '../../../../shared/data/network/call_api.dart';
import '../../../../shared/data/network/dio_client_service.dart';
import '../models/doctor_data_model.dart';

/// Remote API contract for the doctors (Users) tab.
abstract class DoctorRemoteDataSource {
  /// `GET Dashboard/Doctors`.
  Future<Either<Failure, List<DoctorDataModel>>> getDoctors();

  /// `Dashboard/block?doctorId=` — the Delete button on doctor details.
  Future<Either<Failure, Unit>> blockDoctor(String doctorId);
}

/// Calls the dashboard doctor endpoints through the shared, authenticated
/// [DioClientService] (injected — never `DioClientService()`, which has no
/// token).
@LazySingleton(as: DoctorRemoteDataSource)
class DoctorRemoteDataSourceImpl implements DoctorRemoteDataSource {
  DoctorRemoteDataSourceImpl(this._dioClientService);

  final DioClientService _dioClientService;

  @override
  Future<Either<Failure, List<DoctorDataModel>>> getDoctors() {
    return callApiList(
      request: () => _dioClientService.get(url: AppEndPoints.doctors),
      mapItem: DoctorDataModel.fromJson,
    );
  }

  // Response is `{ message, success, data: true }` — nothing to parse, so a
  // 2xx counts as success (callApiNoData).
  // NOTE: the HTTP method wasn't specified. PUT is assumed because the
  // sibling Dashboard/verify and Dashboard/unverify are PUT. A 405 response
  // means it's another method — change `put` here.
  @override
  Future<Either<Failure, Unit>> blockDoctor(String doctorId) {
    return callApiNoData(
      request: () => _dioClientService.put(
        url: AppEndPoints.blockDoctor,
        queryParameters: {ApiParamConstants.doctorId: doctorId},
      ),
    );
  }
}
