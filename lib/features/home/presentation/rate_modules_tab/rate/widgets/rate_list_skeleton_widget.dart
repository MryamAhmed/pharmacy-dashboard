import 'package:flutter/material.dart';

import '../../../../../../core/constants/app_constants.dart';
import '../../../../../../core/constants/app_values.dart';
import '../../../../../../shared/presentation/widgets/app_skeleton.dart';
import '../../../../domain/entities/rate_entity.dart';
import '../cubit/rate_state.dart';
import 'rate_list_widget.dart';

/// Loading placeholder for the Rate tab: the real list widget (summary,
/// star tabs, review cards) filled with dummy reviews.
class RateListSkeletonWidget extends StatelessWidget {
  const RateListSkeletonWidget({super.key});

  @override
  Widget build(BuildContext context) {
    // Dummy reviews — only their shape matters.
    final fakeState = RateState(
      isLoading: false,
      rates: List.generate(
        SkeletonConstants.rateCount,
        (i) => RateEntity(
          id: '${SkeletonConstants.idPrefix}$i',
          comment: SkeletonConstants.reviewComment,
          profilePicture: null,
          reviewerName: SkeletonConstants.reviewerName,
          reviewerPosition: SkeletonConstants.reviewerPosition,
          reviewerId: SkeletonConstants.reviewerId,
          rate: 5,
          revieweeId: SkeletonConstants.revieweeId,
          revieweeName: SkeletonConstants.revieweeName,
          createdAt: DateTime.now().toIso8601String(),
        ),
      ),
    );
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppPaddings.p24),
      child: AppSkeleton(child: RateListWidget(state: fakeState)),
    );
  }
}
