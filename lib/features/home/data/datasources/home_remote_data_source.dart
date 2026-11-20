// Package imports:
import 'package:fpdart/fpdart.dart';

// Project imports:
import '../../../../shared/data/models/failure.dart';
import '../models/data_home_summary_model.dart';
import '../models/recent_activity_model.dart';

/// Remote API contract for the Home tab.
abstract class HomeRemoteDataSource {
  /// `GET Dashboard/stats` — the dashboard counters.
  Future<Either<Failure, DataHomeSummaryModel>> getHomeSummary();

  /// `GET Dashboard/GetRecent` — the Recent Activity list.
  Future<Either<Failure, List<RecentActivityModel>>> getRecentActivities();
}
