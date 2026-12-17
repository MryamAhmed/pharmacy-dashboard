/// Widget tests for the Recent Activity section: `RecentActivityItemWidget`
/// (one row), `RecentActivityWidget` (the list with its messages, relative
/// times and empty state) and `RecentActivitySkeletonWidget`.
library;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pharmacy_app/core/constants/test_keys.dart';
import 'package:pharmacy_app/features/home/domain/entities/recent_activity_entity.dart';
import 'package:pharmacy_app/features/home/presentation/home_tab/widgets/recent_activity_item_widget.dart';
import 'package:pharmacy_app/features/home/presentation/home_tab/widgets/recent_activity_skeleton_widget.dart';
import 'package:pharmacy_app/features/home/presentation/home_tab/widgets/recent_activity_widget.dart';
import 'package:pharmacy_app/shared/presentation/widgets/app_skeleton.dart';

import '../../../../../helpers/fixtures/home_presentation_fixtures.dart';
import '../../../../../helpers/mocks/home_presentation_mocks.dart';

typedef _F = HomePresentationFixtures;

void main() {
  setUpAll(loadTestFonts);

  Future<void> pump(WidgetTester tester, Widget child) async {
    useTallPhone(tester);
    await tester.pumpWidget(
      homeHost(
        SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: child,
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));
  }

  group('RecentActivityItemWidget', () {
    testWidgets('shows the icon, the sentence and the time', (tester) async {
      await pump(
        tester,
        const RecentActivityItemWidget(
          icon: Icon(Icons.star, key: Key('icon')),
          itemKey: 'msg',
          itemName: 'Aya registered',
          duration: '3 h ago',
          durationKey: 'time',
        ),
      );

      expect(find.byKey(const Key('icon')), findsOneWidget);
      expect(appTextOf(tester, 'msg'), 'Aya registered');
      expect(appTextOf(tester, 'time'), '3 h ago');
    });

    testWidgets('a very long sentence wraps instead of overflowing', (
      tester,
    ) async {
      await pump(
        tester,
        RecentActivityItemWidget(
          icon: const Icon(Icons.star),
          itemKey: 'msg',
          itemName: List.filled(40, 'verylongword').join(' '),
          duration: '3 h ago',
          durationKey: 'time',
        ),
      );
      // A RenderFlex overflow would have failed the test already.
      expect(tester.takeException(), isNull);
      expect(appTextOf(tester, 'time'), '3 h ago');
    });
  });

  group('RecentActivityWidget', () {
    testWidgets('words each activity type differently', (tester) async {
      await pump(tester, RecentActivityWidget(activities: _F.activities));

      expect(appTextOf(tester, TestKeys.homeRecentActivity), 'Recent Activity');
      expect(
        appTextOf(tester, '${TestKeys.recentActivityItem}_0'),
        'Aya registered',
      );
      expect(
        appTextOf(tester, '${TestKeys.recentActivityItem}_1'),
        'Nile Pharmacy posted a job',
      );
      expect(
        appTextOf(tester, '${TestKeys.recentActivityItem}_2'),
        'Care Pharmacy closed a job',
      );
      // Unknown types fall back to the generic sentence.
      expect(
        appTextOf(tester, '${TestKeys.recentActivityItem}_3'),
        'Omar had an activity',
      );
    });

    testWidgets('shows a relative time, and nothing when there is no date', (
      tester,
    ) async {
      await pump(tester, RecentActivityWidget(activities: _F.activities));

      expect(
        appTextOf(tester, '${TestKeys.recentActivityDuration}_0'),
        '3 h ago',
      );
      expect(
        appTextOf(tester, '${TestKeys.recentActivityDuration}_1'),
        '20 min ago',
      );
      // `createdAt: null` → empty label, never a crash.
      expect(appTextOf(tester, '${TestKeys.recentActivityDuration}_2'), '');
    });

    testWidgets('activity type matching is case-insensitive', (tester) async {
      await pump(
        tester,
        const RecentActivityWidget(
          activities: [
            RecentActivityEntity(userName: 'Lo', activityType: 'REGISTERED'),
            RecentActivityEntity(userName: 'Lo', activityType: 'jobposted'),
          ],
        ),
      );
      expect(
        appTextOf(tester, '${TestKeys.recentActivityItem}_0'),
        'Lo registered',
      );
      expect(
        appTextOf(tester, '${TestKeys.recentActivityItem}_1'),
        'Lo posted a job',
      );
    });

    testWidgets('a blank user name is shown as "Unnamed"', (tester) async {
      await pump(
        tester,
        const RecentActivityWidget(
          activities: [
            RecentActivityEntity(userName: '  ', activityType: 'Registered'),
          ],
        ),
      );
      expect(
        appTextOf(tester, '${TestKeys.recentActivityItem}_0'),
        'Unnamed registered',
      );
    });

    testWidgets('renders one row per activity', (tester) async {
      await pump(tester, RecentActivityWidget(activities: _F.activities));
      expect(find.byType(RecentActivityItemWidget), findsNWidgets(4));
    });

    testWidgets('shows the empty message when the list is empty', (
      tester,
    ) async {
      await pump(tester, const RecentActivityWidget(activities: []));

      expect(
        appTextOf(tester, TestKeys.recentActivityEmpty),
        'No recent activity',
      );
      expect(find.byType(RecentActivityItemWidget), findsNothing);
    });
  });

  group('RecentActivitySkeletonWidget', () {
    testWidgets('renders dummy rows under a switched-on shimmer', (
      tester,
    ) async {
      await pump(tester, const RecentActivitySkeletonWidget());

      expect(find.byType(RecentActivityItemWidget), findsWidgets);
      expect(
        tester.widget<AppSkeleton>(find.byType(AppSkeleton)).enabled,
        true,
      );
    });
  });
}
