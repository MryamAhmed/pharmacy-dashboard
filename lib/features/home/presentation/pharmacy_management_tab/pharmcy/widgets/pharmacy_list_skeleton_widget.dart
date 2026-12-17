import 'package:flutter/material.dart';

import '../../../../../../core/constants/app_constants.dart';
import '../../../../../../core/constants/app_values.dart';
import '../../../../../../shared/presentation/widgets/app_skeleton.dart';
import '../../../../domain/entities/pharmacy_entity.dart';
import '../cubit/pharmacy_states.dart';
import 'pharmacy_management_list_widget.dart';

/// Loading placeholder for the Pharmacy Management tab: the real list widget
/// (count, filter chips, search, cards) filled with dummy pharmacies.
class PharmacyListSkeletonWidget extends StatelessWidget {
  const PharmacyListSkeletonWidget({super.key});

  @override
  Widget build(BuildContext context) {
    // Dummy cards — only their shape matters.
    final fakeState = PharmacyState(
      isLoading: false,
      pharmacies: List.generate(
        SkeletonConstants.pharmacyCount,
        (i) => PharmacyEntity(
          id: '${SkeletonConstants.idPrefix}$i',
          pharmacyName: SkeletonConstants.pharmacyName,
          address: SkeletonConstants.pharmacyAddress,
          ownerName: SkeletonConstants.ownerName,
          status: SkeletonConstants.pharmacyStatus,
        ),
      ),
    );
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppPaddings.p24),
      child: AppSkeleton(child: PharmacyManagementListWidget(state: fakeState)),
    );
  }
}
