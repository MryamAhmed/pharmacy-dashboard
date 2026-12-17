import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:pharmacy_app/gen/assets.gen.dart';

import '../../../../../core/constants/app_values.dart';
import '../../../../../core/constants/test_keys.dart';
import '../../../../../core/extensions/string_x.dart';
import '../../../../../core/extensions/build_context_localizations.dart';
import '../../../../../core/themes/app_text_style.dart';
import '../../../../../core/utils/date_converter.dart';
import '../../../../../shared/presentation/widgets/app_text.dart';
import '../../../domain/entities/recent_activity_entity.dart';
import 'recent_activity_item_widget.dart';

/// "Recent Activity" section of the Home tab, filled from
/// `GET Dashboard/GetRecent`. Shows a short message when the API has none.
class RecentActivityWidget extends StatelessWidget {
  const RecentActivityWidget({super.key, required this.activities});

  final List<RecentActivityEntity> activities;

  /// Localized sentence for one activity, built from its type + user name.
  String _message(BuildContext context, RecentActivityEntity activity) {
    final l10n = context.l10n;
    final name = activity.userName.orUnnamed(context);
    if (activity.isRegistration) return l10n.recentActivityRegistered(name);
    if (activity.isJobPosted) return l10n.recentActivityJobPosted(name);
    if (activity.isJobClosed) return l10n.recentActivityJobClosed(name);
    return l10n.recentActivityGeneric(name);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppText(
          key: const Key(TestKeys.homeRecentActivity),
          text: context.l10n.recentActivityTitle,
          style: AppTextStyles.bold16,
        ),
        const Gap(AppSpace.s12),
        if (activities.isEmpty)
          AppText(
            key: const Key(TestKeys.recentActivityEmpty),
            text: context.l10n.recentActivityEmpty,
            style: AppTextStyles.regular12Hintstyle,
          )
        else
          for (var i = 0; i < activities.length; i++) ...[
            if (i > 0) const Gap(AppSpace.s8),
            RecentActivityItemWidget(
              // Same icons as the Figma: NEW badge for registrations,
              // pharmacy building for everything else.
              icon:
                  (activities[i].isRegistration
                          ? Assets.images.icons.recentActivityNewIcon
                          : Assets.images.icons.recentActivityPharmacyIcon)
                      .image(width: 24.spMin, height: 24.spMin),
              itemKey: '${TestKeys.recentActivityItem}_$i',
              itemName: _message(context, activities[i]),
              duration: timeAgo(context.l10n, activities[i].createdAt ?? ''),
              durationKey: '${TestKeys.recentActivityDuration}_$i',
            ),
          ],
      ],
    );
  }
}
