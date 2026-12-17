/// Widget tests for `HomeShellScreen` (bottom-navigation host): the landing
/// tab loads at once, other tabs load lazily on first visit only, tab
/// switching, and the Home quick actions driving the shell.
library;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pharmacy_app/core/constants/test_keys.dart';
import 'package:pharmacy_app/core/enums/pharmacy_filter.dart';
import 'package:pharmacy_app/features/home/presentation/doctors_tab/doctors/cubit/doctors_cubit.dart';
import 'package:pharmacy_app/features/home/presentation/doctors_tab/doctors/cubit/doctors_state.dart';
import 'package:pharmacy_app/features/home/presentation/home_shell/screens/home_shell_screen.dart';
import 'package:pharmacy_app/features/home/presentation/home_tab/cubit/home_tab_cubit.dart';
import 'package:pharmacy_app/features/home/presentation/home_tab/cubit/home_tab_state.dart';
import 'package:pharmacy_app/features/home/presentation/pharmacy_management_tab/pharmcy/cubit/pharmacy_cubit.dart';
import 'package:pharmacy_app/features/home/presentation/pharmacy_management_tab/pharmcy/cubit/pharmacy_states.dart';
import 'package:pharmacy_app/features/home/presentation/rate_modules_tab/rate/cubit/rate_cubit.dart';
import 'package:pharmacy_app/features/home/presentation/rate_modules_tab/rate/cubit/rate_state.dart';
import 'package:pharmacy_app/shared/presentation/cubit/general_cubit.dart';
import 'package:pharmacy_app/shared/presentation/cubit/general_state.dart';

import '../../../../../helpers/fixtures/home_presentation_fixtures.dart';
import '../../../../../helpers/mocks/home_presentation_mocks.dart';

typedef _F = HomePresentationFixtures;

void main() {
  late MockHomeTabCubit homeCubit;
  late MockPharmacyCubit pharmacyCubit;
  late MockRateCubit rateCubit;
  late MockDoctorsCubit doctorsCubit;
  late MockHomeGeneralCubit generalCubit;

  setUpAll(() async {
    await loadTestFonts();
    registerFallbackValue(PharmacyFilter.all);
  });

  setUp(() {
    homeCubit = MockHomeTabCubit();
    pharmacyCubit = MockPharmacyCubit();
    rateCubit = MockRateCubit();
    doctorsCubit = MockDoctorsCubit();
    generalCubit = MockHomeGeneralCubit();

    // Every tab renders (IndexedStack builds them all), so give each a
    // loaded state.
    stubCubit(
      homeCubit,
      HomeTabState(
        isLoading: false,
        homeSummaryEntity: _F.summary,
        recentActivities: _F.activities,
        isActivitiesLoading: false,
      ),
    );
    stubCubit(
      pharmacyCubit,
      PharmacyState(isLoading: false, pharmacies: _F.pharmacies),
    );
    stubCubit(rateCubit, RateState(isLoading: false, rates: _F.rates));
    stubCubit(
      doctorsCubit,
      DoctorsState(isLoading: false, doctors: _F.doctors),
    );
    stubCubit(generalCubit, const GeneralState());

    when(() => homeCubit.load()).thenAnswer((_) async {});
    when(() => pharmacyCubit.load()).thenAnswer((_) async {});
    when(() => rateCubit.load()).thenAnswer((_) async {});
    when(() => doctorsCubit.load()).thenAnswer((_) async {});
    when(() => pharmacyCubit.selectFilter(any())).thenReturn(null);
  });

  Future<void> pumpShell(WidgetTester tester) async {
    useTallPhone(tester);
    await tester.pumpWidget(
      homeHost(
        const HomeShellScreen(key: Key(TestKeys.homeShellScaffold)),
        providers: [
          BlocProvider<GeneralCubit>.value(value: generalCubit),
          BlocProvider<HomeTabCubit>.value(value: homeCubit),
          BlocProvider<PharmacyCubit>.value(value: pharmacyCubit),
          BlocProvider<RateCubit>.value(value: rateCubit),
          BlocProvider<DoctorsCubit>.value(value: doctorsCubit),
        ],
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));
  }

  int shownTab(WidgetTester tester) =>
      tester.widget<IndexedStack>(find.byType(IndexedStack)).index!;

  testWidgets('lands on Home and loads only the Home tab', (tester) async {
    await pumpShell(tester);

    expect(shownTab(tester), 0);
    verify(() => homeCubit.load()).called(1);
    verifyNever(() => pharmacyCubit.load());
    verifyNever(() => rateCubit.load());
    verifyNever(() => doctorsCubit.load());
    expect(find.byKey(const Key(TestKeys.homeBottomNavBar)), findsOneWidget);
  });

  testWidgets('each nav item opens its tab and asks that cubit to load', (
    tester,
  ) async {
    await pumpShell(tester);

    await tester.tap(find.byTooltip('Pharmacy'));
    await tester.pump(const Duration(milliseconds: 100));
    expect(shownTab(tester), 1);
    verify(() => pharmacyCubit.load()).called(1);

    await tester.tap(find.byTooltip('Rate'));
    await tester.pump(const Duration(milliseconds: 100));
    expect(shownTab(tester), 2);
    verify(() => rateCubit.load()).called(1);

    await tester.tap(find.byTooltip('Users'));
    await tester.pump(const Duration(milliseconds: 100));
    expect(shownTab(tester), 3);
    verify(() => doctorsCubit.load()).called(1);

    await tester.tap(find.byTooltip('Home'));
    await tester.pump(const Duration(milliseconds: 100));
    expect(shownTab(tester), 0);
  });

  testWidgets(
    're-opening a tab calls load again (the cubit makes it a no-op)',
    (tester) async {
      await pumpShell(tester);

      await tester.tap(find.byTooltip('Rate'));
      await tester.tap(find.byTooltip('Home'));
      await tester.tap(find.byTooltip('Rate'));
      await tester.pump(const Duration(milliseconds: 100));

      // The shell is not responsible for de-duplicating: `load()` itself is
      // idempotent (covered by the cubit tests).
      verify(() => rateCubit.load()).called(2);
    },
  );

  testWidgets('the Rate tab shows its screen title after switching', (
    tester,
  ) async {
    await pumpShell(tester);

    await tester.tap(find.byTooltip('Rate'));
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('Pending Ratings'), findsOneWidget);
  });

  group('quick actions drive the shell', () {
    testWidgets('Approve Rating switches to the Rate tab and loads it', (
      tester,
    ) async {
      await pumpShell(tester);

      await tester.tap(find.byKey(const Key(TestKeys.approveRating)));
      await tester.pump(const Duration(milliseconds: 100));

      expect(shownTab(tester), 2);
      verify(() => rateCubit.load()).called(1);
    });

    testWidgets('Verify Users switches to the Users tab and loads it', (
      tester,
    ) async {
      await pumpShell(tester);

      await tester.tap(find.byKey(const Key(TestKeys.verifyUsers)));
      await tester.pump(const Duration(milliseconds: 100));

      expect(shownTab(tester), 3);
      verify(() => doctorsCubit.load()).called(1);
    });

    testWidgets('Verify Pharmacies pre-selects Pending and loads the tab', (
      tester,
    ) async {
      await pumpShell(tester);

      await tester.tap(find.byKey(const Key(TestKeys.verifyPharmacies)));
      await tester.pump(const Duration(milliseconds: 100));

      expect(shownTab(tester), 1);
      verify(
        () => pharmacyCubit.selectFilter(PharmacyFilter.pending),
      ).called(1);
      verify(() => pharmacyCubit.load()).called(1);
    });
  });
}
