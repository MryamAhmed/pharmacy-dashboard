// Package imports:
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:injectable/injectable.dart';

// Project imports:
import '../../../../../../core/enums/doctor_details_tab.dart';
import '../../../../domain/entities/doctor_entity.dart';
import '../../../../domain/usecases/block_doctor_usecase.dart';
import 'doctor_details_state.dart';

/// Drives the doctor details screen. Created per navigation with the tapped
/// [DoctorEntity] (route `extra` → injectable `@factoryParam`).
///
/// Makes no fetch of its own: both the About and Rating tabs show data that
/// already came with the doctor from `GET Dashboard/Doctors`. Its only
/// request is the Delete button (`Dashboard/block`).
@injectable
class DoctorDetailsCubit extends Cubit<DoctorDetailsState> {
  DoctorDetailsCubit(
    @factoryParam DoctorEntity doctor,
    this._blockDoctorUseCase,
    this._goRouter,
  ) : super(DoctorDetailsState(doctor: doctor));

  final BlockDoctorUseCase _blockDoctorUseCase;
  final GoRouter _goRouter;

  /// Switches between About and Rating.
  void changeTab(DoctorDetailsTab tab) {
    // Bloc only de-duplicates equal states after its first emit, so guard.
    if (tab == state.selectedTab) return;
    emit(state.copyWith(selectedTab: tab));
  }

  /// Delete button → blocks the doctor. On success pops with `true` so the
  /// list ([DoctorsCubit.openDoctorDetails]) drops it and refetches.
  Future<void> block() async {
    final id = state.doctor.id;
    // Ignore double taps, and doctors without an id (nothing to send).
    if (state.isBlocking || id == null) return;

    // Clear the previous error so a repeated failure still reaches the
    // screen's listener.
    emit(state.copyWith(isBlocking: true, error: null));
    final result = await _blockDoctorUseCase(id);
    // Page already closed (e.g. back pressed during a slow request) → the
    // cubit is closed and nothing must be popped.
    if (isClosed) return;

    result.fold(
      (error) => emit(state.copyWith(isBlocking: false, error: error)),
      (_) {
        emit(state.copyWith(isBlocking: false));
        _goRouter.pop(true);
      },
    );
  }
}
