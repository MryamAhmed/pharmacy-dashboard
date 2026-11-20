import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

import '../../../../shared/domain/entities/app_error.dart';
import '../../domain/entities/doctor_entity.dart';
import '../../domain/repositories/doctor_repository.dart';
import '../datasources/doctor_remote_data_source.dart';

/// Maps the doctor data source's models/failures to domain entities/errors.
@LazySingleton(as: DoctorRepository)
class DoctorRepositoryImpl implements DoctorRepository {
  const DoctorRepositoryImpl(this._dataSource);

  final DoctorRemoteDataSource _dataSource;

  @override
  Future<Either<AppError, List<DoctorEntity>>> getDoctors() async {
    final result = await _dataSource.getDoctors();
    return result.fold(
      (failure) => Left(failure.toAppError()),
      (models) => Right(models.map((m) => m.toDomain()).toList()),
    );
  }

  @override
  Future<Either<AppError, Unit>> blockDoctor(String doctorId) async {
    final result = await _dataSource.blockDoctor(doctorId);
    // Success carries no data — only the failure side needs mapping.
    return result.mapLeft((failure) => failure.toAppError());
  }
}
