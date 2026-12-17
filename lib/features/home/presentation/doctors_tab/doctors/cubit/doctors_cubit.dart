// Package imports:
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:injectable/injectable.dart';

// Project imports:
import '../../../../../../core/router/app_routes.dart';
import '../../../../domain/entities/doctor_entity.dart';
import '../../../../domain/usecases/get_doctors_usecase.dart';
import 'doctors_state.dart';

/// Drives the Users (doctors) tab: loads `GET Dashboard/Doctors` the
/// first time the tab is opened ([load]), filters by search text, and opens a doctor's details.
@injectable
class DoctorsCubit extends Cubit<DoctorsState> {
  DoctorsCubit(this._getDoctorsUseCase, this._goRouter)
    : super(const DoctorsState());

  final GetDoctorsUseCase _getDoctorsUseCase;
  final GoRouter _goRouter;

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

  /// Fetches the list. Also used to refresh after a block — it doesn't set
  /// `isLoading`, so a refresh doesn't flash a full-screen spinner.
  Future<void> _load() async {
    final result = await _getDoctorsUseCase();
    if (isClosed) return;
    result.fold(
      (error) => emit(state.copyWith(isLoading: false, error: error)),
      (doctors) =>
          emit(state.copyWith(isLoading: false, doctors: doctors, error: null)),
    );
  }

  /// Search box changed.
  void search(String query) => emit(state.copyWith(query: query));

  /// Opens the details screen for a tapped card. The details screen pops
  /// with `true` after the doctor is deleted (blocked).
  ///
  /// The doctor is removed from the list right away — the server can take
  /// many seconds to answer, and waiting for the refetch made the deleted
  /// card stay visible. The list is then refetched in the background to stay
  /// in sync with the server.
  Future<void> openDoctorDetails(DoctorEntity doctor) async {
    final changed = await _goRouter.pushNamed<bool>(
      AppRouteNames.doctorDetails,
      extra: doctor,
    );
    if (isClosed || changed != true) return;
    emit(
      state.copyWith(
        doctors: state.doctors.where((d) => d.id != doctor.id).toList(),
      ),
    );
    await _load();
  }
}
