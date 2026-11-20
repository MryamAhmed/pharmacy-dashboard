import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

import '../../../../shared/domain/entities/app_error.dart';
import '../entities/doctor_entity.dart';
import '../repositories/doctor_repository.dart';

/// Loads the doctors list for the Users tab, without blocked doctors.
///
/// The Delete button calls `Dashboard/block`, which only sets the status to
/// "Blocked" — the backend still returns those doctors. For the admin they
/// are deleted, so this business rule drops them here.
@injectable
class GetDoctorsUseCase {
  const GetDoctorsUseCase(this._repository);

  final DoctorRepository _repository;

  Future<Either<AppError, List<DoctorEntity>>> call() async {
    final result = await _repository.getDoctors();
    return result.map(
      (doctors) => doctors.where((d) => !d.isBlocked).toList(),
    );
  }
}
