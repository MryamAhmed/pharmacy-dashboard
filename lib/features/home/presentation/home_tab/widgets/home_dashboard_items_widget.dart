import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

import '../../../../../core/constants/app_values.dart';
import '../../../../../core/constants/test_keys.dart';
import '../../../../../core/extensions/build_context_localizations.dart';
import '../../../../../core/themes/app_colors.dart';
import '../../../domain/entities/home_summary_entity.dart';
import 'home_dashboard_item_widget.dart';

/// The Home tab's counter cards, two per row. The last three (Active Jobs,
/// Closed Jobs, Approved Applications) reuse the first three cards' colors.
class HomeDashboardItemsWidget extends StatelessWidget {
  const HomeDashboardItemsWidget({super.key, required this.homeSummaryEntity});
  final HomeSummaryEntity homeSummaryEntity;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: HomeDashboardItemWidget(
                itemColor: AppColors.primaryColor,
                titleKey: TestKeys.homeDashboardTitle1,
                subTitle: l10n.homeDashboardUsersSubtitle,
                subTitleKey: TestKeys.homeDashboardSubTitle1,
                title: homeSummaryEntity.totalDoctors.toString(),
              ),
            ),
            const Gap(AppSpace.s12),
            Expanded(
              child: HomeDashboardItemWidget(
                itemColor: AppColors.dashboardItem2Color,
                titleKey: TestKeys.homeDashboardTitle2,
                subTitle: l10n.homeDashboardActiveJobsSubtitle,
                subTitleKey: TestKeys.homeDashboardSubTitle2,
                title: homeSummaryEntity.totalActiveJobs.toString(),
              ),
            ),
          ],
        ),
        const Gap(AppSpace.s8),
        Row(
          children: [
            Expanded(
              child: HomeDashboardItemWidget(
                itemColor: AppColors.dashboardItem3Color,
                titleKey: TestKeys.homeDashboardTitle3,
                subTitle: l10n.homeDashboardPharmaciesSubtitle,
                subTitleKey: TestKeys.homeDashboardSubTitle3,
                title: homeSummaryEntity.totalPharmacies.toString(),
              ),
            ),
            const Gap(AppSpace.s12),
            Expanded(
              child: HomeDashboardItemWidget(
                itemColor: AppColors.dashboardItem4Color,
                titleKey: TestKeys.homeDashboardTitle4,
                subTitle: l10n.homeDashboardApplicationsSubtitle,
                subTitleKey: TestKeys.homeDashboardSubTitle4,
                title: homeSummaryEntity.totalApplications.toString(),
              ),
            ),
          ],
        ),
        const Gap(AppSpace.s8),
        // Cards 5-7 reuse the colors of cards 1, 2 and 3.
        Row(
          children: [
            Expanded(
              child: HomeDashboardItemWidget(
                itemColor: AppColors.primaryColor,
                titleKey: TestKeys.homeDashboardTitle5,
                // Was a second "Active Jobs" card (duplicate of card 2); the
                // API's `totalReviews` was never shown.
                subTitle: l10n.homeDashboardReviewsSubtitle,
                subTitleKey: TestKeys.homeDashboardSubTitle5,
                title: homeSummaryEntity.totalReviews.toString(),
              ),
            ),
            const Gap(AppSpace.s12),
            Expanded(
              child: HomeDashboardItemWidget(
                itemColor: AppColors.dashboardItem2Color,
                titleKey: TestKeys.homeDashboardTitle6,
                subTitle: l10n.homeDashboardClosedJobsSubtitle,
                subTitleKey: TestKeys.homeDashboardSubTitle6,
                title: homeSummaryEntity.totalClosedJobs.toString(),
              ),
            ),
          ],
        ),
        const Gap(AppSpace.s8),
        Row(
          children: [
            Expanded(
              child: HomeDashboardItemWidget(
                itemColor: AppColors.dashboardItem3Color,
                titleKey: TestKeys.homeDashboardTitle7,
                subTitle: l10n.homeDashboardApprovedApplicationsSubtitle,
                subTitleKey: TestKeys.homeDashboardSubTitle7,
                title: homeSummaryEntity.totalApprovedApplications.toString(),
              ),
            ),
            const Gap(AppSpace.s12),
            // Empty half keeps the 7th card the same width as the others.
            const Expanded(child: SizedBox.shrink()),
          ],
        ),
      ],
    );
  }
}
