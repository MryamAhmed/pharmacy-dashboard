// Package imports:
import 'package:freezed_annotation/freezed_annotation.dart';

// Project imports:
import '../../../../../../core/enums/doctor_details_tab.dart';
import '../../../../../../shared/domain/entities/app_error.dart';
import '../../../../domain/entities/doctor_entity.dart';

part 'doctor_details_state.freezed.dart';

/// State for the doctor details screen: the tapped [doctor] (both tabs read
/// it — About and Rating come from the same `Dashboard/Doctors` item), the
/// selected tab, and the Delete (block) status.
@freezed
abstract class DoctorDetailsState with _$DoctorDetailsState {
  const factory DoctorDetailsState({
    required DoctorEntity doctor,
    @Default(DoctorDetailsTab.about) DoctorDetailsTab selectedTab,

    /// True while `Dashboard/block` is in flight (Delete shows a loader).
    @Default(false) bool isBlocking,

    /// Set when the block fails — shown in a SnackBar.
    AppError? error,
  }) = _DoctorDetailsState;
}
