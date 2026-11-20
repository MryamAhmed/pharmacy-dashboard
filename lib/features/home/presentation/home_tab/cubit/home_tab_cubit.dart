// Package imports:
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

// Project imports:
import '../../../domain/usecases/get_home_summary_usecase.dart';
import '../../../domain/usecases/get_recent_activities_usecase.dart';
import 'home_tab_state.dart';

/// Drives the Home tab. As soon as it's created it loads the dashboard
/// counters and the Recent Activity list — both requests run at the same
/// time.
@injectable
class HomeTabCubit extends Cubit<HomeTabState> {
  HomeTabCubit(this._getHomeSummaryUseCase, this._getRecentActivitiesUseCase)
    : super(const HomeTabState()) {
    _load();
  }

  final GetHomeSummaryUseCase _getHomeSummaryUseCase;
  final GetRecentActivitiesUseCase _getRecentActivitiesUseCase;

  Future<void> _load() async {
    // Started together so the slower one doesn't delay the other.
    final summaryFuture = _getHomeSummaryUseCase();
    final activitiesFuture = _getRecentActivitiesUseCase();

    final summary = await summaryFuture;
    if (isClosed) return;
    summary.fold(
      (error) => emit(state.copyWith(isLoading: false, error: error)),
      (data) => emit(state.copyWith(isLoading: false, homeSummaryEntity: data)),
    );

    final activities = await activitiesFuture;
    if (isClosed) return;
    // A failed activity request just leaves the section empty — it must not
    // replace the counters with an error.
    activities.fold(
      (_) {},
      (data) => emit(state.copyWith(recentActivities: data)),
    );
  }
}
