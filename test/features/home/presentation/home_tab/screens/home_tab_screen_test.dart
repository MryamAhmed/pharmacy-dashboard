/// Widget tests for `HomeTabScreen`: greeting, skeleton while loading, the
/// error view with Retry, the populated dashboard, the activity skeleton,
/// the refresh shimmer, the refresh-error SnackBar and pull-to-refresh.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pharmacy_app/core/constants/test_keys.dart';
import 'package:pharmacy_app/core/enums/home_shell_tab.dart';
import 'package:pharmacy_app/features/home/domain/entities/recent_activity_entity.dart';
import 'package:pharmacy_app/features/home/presentation/home_tab/cubit/home_tab_cubit.dart';
import 'package:pharmacy_app/features/home/presentation/home_tab/cubit/home_tab_state.dart';
import 'package:pharmacy_app/features/home/presentation/home_tab/screens/home_tab_screen.dart';
import 'package:pharmacy_app/features/home/presentation/home_tab/widgets/home_tab_skeleton_widget.dart';
import 'package:pharmacy_app/features/home/presentation/home_tab/widgets/recent_activity_skeleton_widget.dart';
import 'package:pharmacy_app/features/home/presentation/home_tab/widgets/recent_activity_widget.dart';
import 'package:pharmacy_app/features/home/presentation/pharmacy_management_tab/pharmcy/cubit/pharmacy_cubit.dart';
import 'package:pharmacy_app/features/home/presentation/pharmacy_management_tab/pharmcy/cubit/pharmacy_states.dart';
import 'package:pharmacy_app/shared/presentation/cubit/general_cubit.dart';
import 'package:pharmacy_app/shared/presentation/cubit/general_state.dart';
import 'package:pharmacy_app/shared/presentation/widgets/app_error_view.dart';
import 'package:pharmacy_app/shared/presentation/widgets/app_skeleton.dart';
import 'package:pharmacy_app/shared/presentation/widgets/app_text.dart';

import '../../../../../helpers/fixtures/home_presentation_fixtures.dart';
import '../../../../../helpers/mocks/home_presentation_mocks.dart';

typedef _F = HomePresentationFixtures;

void main() {
  late MockHomeTabCubit homeCubit;
  late MockPharmacyCubit pharmacyCubit;
  late MockHomeGeneralCubit generalCubit;
  late List<HomeShellTab> openedTabs;

  // Realistic glyph widths (the default test font is far wider than DM Sans).
  setUpAll(loadTestFonts);

  setUp(() {
    homeCubit = MockHomeTabCubit();
    pharmacyCubit = MockPharmacyCubit();
    generalCubit = MockHomeGeneralCubit();
    openedTabs = [];
    stubCubit(pharmacyCubit, const PharmacyState());
    stubCubit(generalCubit, const GeneralState());
    when(() => homeCubit.refresh()).thenAnswer((_) async {});
  });

  /// Pumps the screen with [state] (optionally streaming later states).
  Future<void> pumpScreen(
    WidgetTester tester,
    HomeTabState state, {
    Stream<HomeTabState>? stream,
  }) async {
    useTallPhone(tester);
    stubCubit(homeCubit, state, stream: stream);
    await tester.pumpWidget(
      homeHost(
        HomeTabScreen(
          key: const Key(TestKeys.homeTabPage),
          onOpenTab: openedTabs.add,
        ),
        providers: [
          BlocProvider<GeneralCubit>.value(value: generalCubit),
          BlocProvider<HomeTabCubit>.value(value: homeCubit),
          BlocProvider<PharmacyCubit>.value(value: pharmacyCubit),
        ],
      ),
    );
    // The skeleton shimmer never settles: advance a fixed amount instead.
    await tester.pump(const Duration(milliseconds: 100));
  }

  HomeTabState loaded({
    bool activitiesLoading = false,
    bool refreshing = false,
    List<RecentActivityEntity>? activities,
  }) => HomeTabState(
    isLoading: false,
    homeSummaryEntity: _F.summary,
    recentActivities: activities ?? _F.activities,
    isActivitiesLoading: activitiesLoading,
    isRefreshing: refreshing,
  );

  String textOf(WidgetTester tester, String key) =>
      tester.widget<AppText>(find.byKey(Key(key))).text;

  group('greeting', () {
    testWidgets('shows plain "Hello" while the user name is unknown', (
      tester,
    ) async {
      await pumpScreen(tester, loaded());
      expect(textOf(tester, TestKeys.appBarTitle), 'Hello');
    });

    testWidgets('shows "Hello <name>" for a signed-in user', (tester) async {
      stubCubit(generalCubit, const GeneralState(userName: '  Maryam '));
      await pumpScreen(tester, loaded());
      // The name is trimmed before it goes into the greeting.
      expect(textOf(tester, TestKeys.appBarTitle), 'Hello Maryam');
    });

    testWidgets('a blank name falls back to plain "Hello"', (tester) async {
      stubCubit(generalCubit, const GeneralState(userName: '   '));
      await pumpScreen(tester, loaded());
      expect(textOf(tester, TestKeys.appBarTitle), 'Hello');
    });
  });

  group('loading', () {
    testWidgets('shows the whole-tab skeleton and no data', (tester) async {
      await pumpScreen(tester, const HomeTabState());

      expect(find.byType(HomeTabSkeletonWidget), findsOneWidget);
      expect(find.byType(AppErrorView), findsNothing);
      // Every shimmer wrapper on screen has its bones switched on.
      final skeletons = tester.widgetList<AppSkeleton>(
        find.byType(AppSkeleton),
      );
      expect(skeletons, isNotEmpty);
      expect(skeletons.every((s) => s.enabled), true);
    });

    testWidgets('keeps showing the skeleton while retrying a failed load', (
      tester,
    ) async {
      // failed + refreshing = the Retry button was just pressed.
      await pumpScreen(
        tester,
        const HomeTabState(
          isLoading: false,
          error: _F.error,
          isRefreshing: true,
        ),
      );
      expect(find.byType(HomeTabSkeletonWidget), findsOneWidget);
      expect(find.byType(AppErrorView), findsNothing);
    });
  });

  group('error', () {
    testWidgets('first-load failure shows the error view, not zero counters', (
      tester,
    ) async {
      await pumpScreen(
        tester,
        const HomeTabState(isLoading: false, error: _F.error),
      );

      expect(find.byType(AppErrorView), findsOneWidget);
      expect(textOf(tester, TestKeys.errorViewMessage), 'Server exploded');
      expect(find.byKey(const Key(TestKeys.homeDashboardTitle1)), findsNothing);
    });

    testWidgets('a network error shows the localized network message', (
      tester,
    ) async {
      await pumpScreen(
        tester,
        const HomeTabState(isLoading: false, error: _F.networkError),
      );
      expect(
        textOf(tester, TestKeys.errorViewMessage),
        contains('Network connection error'),
      );
    });

    testWidgets('Retry calls refresh on the cubit', (tester) async {
      await pumpScreen(
        tester,
        const HomeTabState(isLoading: false, error: _F.error),
      );

      await tester.tap(find.byKey(const Key(TestKeys.errorViewRetryButton)));
      await tester.pump();

      verify(() => homeCubit.refresh()).called(1);
    });

    testWidgets('an error with old data still shows the dashboard', (
      tester,
    ) async {
      // e.g. a failed refresh already moved to refreshError; `error` alone
      // with data must not hide the counters.
      await pumpScreen(tester, loaded().copyWith(error: _F.error));
      expect(find.byType(AppErrorView), findsNothing);
      expect(textOf(tester, TestKeys.homeDashboardTitle1), '11');
    });
  });

  group('data', () {
    testWidgets('shows the counters, quick actions and recent activity', (
      tester,
    ) async {
      await pumpScreen(tester, loaded());

      expect(textOf(tester, TestKeys.homeDashboardTitle1), '11');
      expect(textOf(tester, TestKeys.homeQuickActions), 'Quick Actions');
      expect(textOf(tester, TestKeys.homeRecentActivity), 'Recent Activity');
      expect(find.byType(HomeTabSkeletonWidget), findsNothing);
      expect(find.byType(RecentActivityWidget), findsOneWidget);
      expect(find.byType(RecentActivitySkeletonWidget), findsNothing);
    });

    testWidgets('the content is not shimmering when idle', (tester) async {
      await pumpScreen(tester, loaded());
      final skeleton = tester.widget<AppSkeleton>(find.byType(AppSkeleton));
      expect(skeleton.enabled, false);
    });

    testWidgets('shimmers the content while a refresh is running', (
      tester,
    ) async {
      await pumpScreen(tester, loaded(refreshing: true));
      final skeleton = tester.widget<AppSkeleton>(find.byType(AppSkeleton));
      expect(skeleton.enabled, true);
      // Old data stays on screen under the shimmer (no skeleton swap).
      expect(find.byType(HomeTabSkeletonWidget), findsNothing);
      expect(
        find.byKey(const Key(TestKeys.homeDashboardTitle1)),
        findsOneWidget,
      );
    });

    testWidgets('shows the activity skeleton until activities arrive', (
      tester,
    ) async {
      await pumpScreen(tester, loaded(activitiesLoading: true));

      expect(find.byType(RecentActivitySkeletonWidget), findsOneWidget);
      // Counters are already visible.
      expect(textOf(tester, TestKeys.homeDashboardTitle1), '11');
      // "No recent activity" must not flash while still loading.
      expect(find.byKey(const Key(TestKeys.recentActivityEmpty)), findsNothing);
    });

    testWidgets('shows the empty message when there are no activities', (
      tester,
    ) async {
      await pumpScreen(tester, loaded(activities: const []));
      expect(
        find.byKey(const Key(TestKeys.recentActivityEmpty)),
        findsOneWidget,
      );
      expect(
        textOf(tester, TestKeys.recentActivityEmpty),
        'No recent activity',
      );
    });

    testWidgets('quick actions open the matching shell tab', (tester) async {
      await pumpScreen(tester, loaded());

      await tester.tap(find.byKey(const Key(TestKeys.approveRating)));
      await tester.tap(find.byKey(const Key(TestKeys.verifyUsers)));

      expect(openedTabs, [HomeShellTab.rates, HomeShellTab.users]);
    });

    testWidgets('missing summary data renders zero counters', (tester) async {
      // Not failed, not loading, no summary (e.g. only activities loaded).
      await pumpScreen(
        tester,
        const HomeTabState(isLoading: false, isActivitiesLoading: false),
      );
      expect(textOf(tester, TestKeys.homeDashboardTitle1), '0');
    });
  });

  group('refresh', () {
    testWidgets('a refresh failure shows its message in a SnackBar once', (
      tester,
    ) async {
      final controller = StreamController<HomeTabState>();
      addTearDown(controller.close);
      await pumpScreen(tester, loaded(), stream: controller.stream);

      controller.add(loaded().copyWith(refreshError: _F.error));
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.byType(SnackBar), findsOneWidget);
      expect(find.text('Server exploded'), findsOneWidget);
    });

    testWidgets('pulling down triggers cubit.refresh', (tester) async {
      await pumpScreen(tester, loaded());

      await tester.fling(
        find.byType(SingleChildScrollView).first,
        const Offset(0, 400),
        1000,
      );
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pump(const Duration(seconds: 1));

      verify(() => homeCubit.refresh()).called(1);
    });
  });
}
