// Package imports:
import 'package:freezed_annotation/freezed_annotation.dart';

// Project imports:
import '../../../../../shared/domain/entities/app_error.dart';
import '../../../domain/entities/home_summary_entity.dart';
import '../../../domain/entities/recent_activity_entity.dart';

part 'home_tab_state.freezed.dart';

/// State for the Home tab: the dashboard counters (`Dashboard/stats`) and
/// the Recent Activity list (`Dashboard/GetRecent`).
@freezed
abstract class HomeTabState with _$HomeTabState {
  const factory HomeTabState({
    @Default(true) bool isLoading,

    HomeSummaryEntity? homeSummaryEntity,

    /// Kept as the raw domain [AppError] (not a display string) — only the
    /// screen has a `BuildContext` to resolve it via `AppErrorX.localized()`.
    AppError? error,

    /// Recent Activity rows; empty when the API has none ("No activities
    /// found") or the request failed.
    @Default([]) List<RecentActivityEntity> recentActivities,

    /// True until the Recent Activity request finishes, so the section shows
    /// a skeleton instead of flashing "No recent activity".
    @Default(true) bool isActivitiesLoading,

    /// True while a pull-to-refresh refetch runs — the content shimmers.
    @Default(false) bool isRefreshing,

    /// Set when a pull-to-refresh fails while old data is on screen — shown
    /// once as a SnackBar.
    AppError? refreshError,
  }) = _HomeTabState;
}
