// Package imports:
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

// Project imports:
import '../../../domain/usecases/get_home_summary_usecase.dart';
import '../../../domain/usecases/get_recent_activities_usecase.dart';
import 'home_tab_state.dart';

/// Drives the Home tab. When [load] is called (first visit) it loads the dashboard
/// counters and the Recent Activity list — both requests run at the same
/// time.
@injectable
class HomeTabCubit extends Cubit<HomeTabState> {
  HomeTabCubit(this._getHomeSummaryUseCase, this._getRecentActivitiesUseCase)
    : super(const HomeTabState());

  final GetHomeSummaryUseCase _getHomeSummaryUseCase;
  final GetRecentActivitiesUseCase _getRecentActivitiesUseCase;

  /// Set once [load] has run, so revisiting the tab never refetches.
  bool _started = false;

  /// Loads this tab's data the first time its tab is opened. The shell calls
  /// it on first visit, so no API runs until the user actually needs it.
  Future<void> load() async {
    if (_started) return;
    _started = true;
    await _load();
  }

  /// Pull-to-refresh: refetches without resetting `isLoading`, so the current
  /// content stays on screen (no skeleton flash) until the new data arrives.
  Future<void> refresh() async {
    // Shimmer the current content while the request runs.
    emit(state.copyWith(isRefreshing: true));
    await _load();
    if (isClosed) return;
    emit(state.copyWith(isRefreshing: false));
  }

  Future<void> _load() async {
    // Started together so the slower one doesn't delay the other.
    final summaryFuture = _getHomeSummaryUseCase();
    final activitiesFuture = _getRecentActivitiesUseCase();

    final summary = await summaryFuture;
    if (isClosed) return;
    summary.fold(
      (error) => emit(state.copyWith(isLoading: false, error: error)),
      (data) => emit(
        state.copyWith(isLoading: false, homeSummaryEntity: data, error: null),
      ),
    );

    final activities = await activitiesFuture;
    if (isClosed) return;
    // A failed activity request just leaves the section empty — it must not
    // replace the counters with an error.
    activities.fold(
      (_) => emit(state.copyWith(isActivitiesLoading: false)),
      (data) => emit(
        state.copyWith(recentActivities: data, isActivitiesLoading: false),
      ),
    );
  }
}
