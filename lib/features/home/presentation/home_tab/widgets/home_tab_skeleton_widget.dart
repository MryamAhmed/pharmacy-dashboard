import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

import '../../../../../core/constants/app_constants.dart';
import '../../../../../core/constants/app_values.dart';
import '../../../../../shared/presentation/widgets/app_skeleton.dart';
import '../../../domain/entities/home_summary_entity.dart';
import 'home_dashboard_items_widget.dart';
import 'quick_actions_widget.dart';
import 'recent_activity_skeleton_widget.dart';

/// Loading placeholder for the whole Home tab body (counters, quick actions
/// and recent activity) while the dashboard summary loads.
class HomeTabSkeletonWidget extends StatelessWidget {
  const HomeTabSkeletonWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return AppSkeleton(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: AppPaddings.p24),
        // The skeleton is not interactive; no scrolling needed.
        physics: const NeverScrollableScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Non-zero dummy numbers so the counter bones have a width.
            const HomeDashboardItemsWidget(
              homeSummaryEntity: HomeSummaryEntity(
                totalDoctors: SkeletonConstants.counter,
                totalPharmacies: SkeletonConstants.counter,
                totalActiveJobs: SkeletonConstants.counter,
                totalApplications: SkeletonConstants.counter,
                totalReviews: SkeletonConstants.counter,
                totalClosedJobs: SkeletonConstants.counter,
                totalApprovedApplications: SkeletonConstants.counter,
              ),
            ),
            const Gap(AppSpace.s24),
            QuickActionsWidget(onOpenTab: (_) {}),
            const Gap(AppSpace.s24),
            const RecentActivitySkeletonWidget(),
          ],
        ),
      ),
    );
  }
}
