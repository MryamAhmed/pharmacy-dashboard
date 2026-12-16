import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

import '../../../../shared/domain/entities/app_error.dart';
import '../repositories/doctor_repository.dart';

/// Blocks a doctor (the Delete button on the doctor details screen).
@injectable
class BlockDoctorUseCase {
  const BlockDoctorUseCase(this._repository);

  final DoctorRepository _repository;

  Future<Either<AppError, Unit>> call(String doctorId) =>
      _repository.blockDoctor(doctorId);
}
