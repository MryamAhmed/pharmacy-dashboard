import 'package:flutter/material.dart';

import '../../../../../core/constants/app_constants.dart';
import '../../../../../shared/presentation/widgets/app_skeleton.dart';
import '../../../domain/entities/recent_activity_entity.dart';
import 'recent_activity_widget.dart';

/// Loading placeholder for the "Recent Activity" section: the real
/// [RecentActivityWidget] filled with dummy rows, shown as a shimmer while
/// `GET Dashboard/GetRecent` is still in flight.
class RecentActivitySkeletonWidget extends StatelessWidget {
  const RecentActivitySkeletonWidget({super.key});

  // Dummy rows — only their shape matters, the text is never read.
  static final List<RecentActivityEntity> _fakeActivities = [
    for (final type in SkeletonConstants.activityTypes)
      RecentActivityEntity(
        userName: SkeletonConstants.pharmacyName,
        activityType: type,
      ),
  ];

  @override
  Widget build(BuildContext context) {
    return AppSkeleton(
      child: RecentActivityWidget(activities: _fakeActivities),
    );
  }
}
