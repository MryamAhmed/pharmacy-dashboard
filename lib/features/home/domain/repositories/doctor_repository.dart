import 'package:fpdart/fpdart.dart';

import '../../../../shared/domain/entities/app_error.dart';
import '../entities/doctor_entity.dart';

/// Domain-facing contract for the doctors (Users) tab.
abstract class DoctorRepository {
  Future<Either<AppError, List<DoctorEntity>>> getDoctors();

  /// Blocks the doctor with [doctorId].
  Future<Either<AppError, Unit>> blockDoctor(String doctorId);
}
