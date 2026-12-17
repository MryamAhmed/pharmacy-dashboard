/// Widget test for `HomeTabSkeletonWidget`, the loading placeholder of the
/// whole Home tab body.
library;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pharmacy_app/core/constants/test_keys.dart';
import 'package:pharmacy_app/features/home/presentation/home_tab/widgets/home_dashboard_item_widget.dart';
import 'package:pharmacy_app/features/home/presentation/home_tab/widgets/home_tab_skeleton_widget.dart';
import 'package:pharmacy_app/features/home/presentation/home_tab/widgets/recent_activity_skeleton_widget.dart';
import 'package:pharmacy_app/shared/presentation/widgets/app_skeleton.dart';

import '../../../../../helpers/mocks/home_presentation_mocks.dart';

void main() {
  setUpAll(loadTestFonts);

  testWidgets('shows counters, quick actions and activity as shimmer bones', (
    tester,
  ) async {
    useTallPhone(tester);
    await tester.pumpWidget(homeHost(const HomeTabSkeletonWidget()));
    // Shimmer never settles: advance a fixed amount instead.
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.byType(HomeDashboardItemWidget), findsNWidgets(7));
    expect(find.byKey(const Key(TestKeys.homeQuickActions)), findsOneWidget);
    expect(find.byType(RecentActivitySkeletonWidget), findsOneWidget);
    // Dummy counters (88) give the bones a realistic width.
    expect(appTextOf(tester, TestKeys.homeDashboardTitle1), '88');
    final skeletons = tester.widgetList<AppSkeleton>(find.byType(AppSkeleton));
    expect(skeletons.every((s) => s.enabled), true);
  });

  testWidgets('does not react to taps (pointer events ignored)', (
    tester,
  ) async {
    useTallPhone(tester);
    await tester.pumpWidget(homeHost(const HomeTabSkeletonWidget()));
    await tester.pump(const Duration(milliseconds: 100));

    // The quick-action tiles are inert placeholders: tapping must not throw
    // (no PharmacyCubit is provided here, so a real handler would crash).
    await tester.tap(
      find.byKey(const Key(TestKeys.verifyPharmacies)),
      warnIfMissed: false,
    );
    await tester.pump();
    expect(tester.takeException(), isNull);
  });
}
