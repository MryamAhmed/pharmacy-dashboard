import 'package:flutter/material.dart';

import '../../../../../../core/constants/app_constants.dart';
import '../../../../../../core/constants/app_values.dart';
import '../../../../../../shared/presentation/widgets/app_skeleton.dart';
import '../../../../domain/entities/doctor_entity.dart';
import '../cubit/doctors_state.dart';
import 'doctors_list_widget.dart';

/// Loading placeholder for the Users tab: the real list widget (count,
/// search box, doctor cards) filled with dummy doctors.
class DoctorsListSkeletonWidget extends StatelessWidget {
  const DoctorsListSkeletonWidget({super.key});

  @override
  Widget build(BuildContext context) {
    // Dummy cards — only their shape matters.
    final fakeState = DoctorsState(
      isLoading: false,
      doctors: List.generate(
        SkeletonConstants.doctorCount,
        (i) => DoctorEntity(
          id: '${SkeletonConstants.idPrefix}$i',
          username: SkeletonConstants.doctorName,
        ),
      ),
    );
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppPaddings.p24),
      child: AppSkeleton(child: DoctorsListWidget(state: fakeState)),
    );
  }
}
