// Package imports:
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

// Project imports:
import '../../../../shared/domain/entities/app_error.dart';
import '../entities/recent_activity_entity.dart';
import '../repositories/home_repository.dart';

/// Fetches the Home tab's Recent Activity list.
@injectable
class GetRecentActivitiesUseCase {
  const GetRecentActivitiesUseCase(this._repository);

  final HomeRepository _repository;

  Future<Either<AppError, List<RecentActivityEntity>>> call() =>
      _repository.getRecentActivities();
}
