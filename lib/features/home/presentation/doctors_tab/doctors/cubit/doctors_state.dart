// Package imports:
import 'package:freezed_annotation/freezed_annotation.dart';

// Project imports:
import '../../../../../../shared/domain/entities/app_error.dart';
import '../../../../domain/entities/doctor_entity.dart';

part 'doctors_state.freezed.dart';

/// State for the Users (doctors) tab: the loaded list and the search text.
@freezed
abstract class DoctorsState with _$DoctorsState {
  const DoctorsState._();

  const factory DoctorsState({
    @Default(true) bool isLoading,

    /// True while a pull-to-refresh refetch runs — the content shimmers.
    @Default(false) bool isRefreshing,

    /// Set when a pull-to-refresh fails while old data is on screen — shown
    /// once as a SnackBar.
    AppError? refreshError,
    @Default([]) List<DoctorEntity> doctors,

    /// Current search-box text; filters [visibleDoctors] by name.
    @Default('') String query,

    /// Kept as the raw domain [AppError] — the screen localizes it.
    AppError? error,
  }) = _DoctorsState;

  /// [doctors] whose name contains [query] (case-insensitive). The API has
  /// no search parameter, so filtering happens on the loaded list.
  List<DoctorEntity> get visibleDoctors {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return doctors;
    return doctors
        .where((d) => (d.username ?? '').toLowerCase().contains(q))
        .toList();
  }
}
