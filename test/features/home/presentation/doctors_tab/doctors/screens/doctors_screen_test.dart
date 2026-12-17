/// Widget tests for `DoctorsScreen` (Users tab): skeleton while loading,
/// error view + Retry, the populated list, empty states, search, opening a
/// doctor, the refresh shimmer and the refresh-error SnackBar. A final group
/// wires the REAL cubit (mock use case) to prove search filtering end to end.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pharmacy_app/core/constants/test_keys.dart';
import 'package:pharmacy_app/features/home/domain/entities/doctor_entity.dart';
import 'package:pharmacy_app/features/home/presentation/doctors_tab/doctors/cubit/doctors_cubit.dart';
import 'package:pharmacy_app/features/home/presentation/doctors_tab/doctors/cubit/doctors_state.dart';
import 'package:pharmacy_app/features/home/presentation/doctors_tab/doctors/screens/doctors_screen.dart';
import 'package:pharmacy_app/features/home/presentation/doctors_tab/doctors/widgets/doctor_card_widget.dart';
import 'package:pharmacy_app/features/home/presentation/doctors_tab/doctors/widgets/doctors_list_skeleton_widget.dart';
import 'package:pharmacy_app/shared/presentation/widgets/app_error_view.dart';
import 'package:pharmacy_app/shared/presentation/widgets/app_skeleton.dart';

import '../../../../../../helpers/fixtures/home_presentation_fixtures.dart';
import '../../../../../../helpers/mocks/home_presentation_mocks.dart';

typedef _F = HomePresentationFixtures;

void main() {
  late MockDoctorsCubit cubit;

  setUpAll(() async {
    await loadTestFonts();
    registerFallbackValue(const DoctorEntity());
  });

  setUp(() {
    cubit = MockDoctorsCubit();
    when(() => cubit.refresh()).thenAnswer((_) async {});
    when(() => cubit.search(any())).thenReturn(null);
    when(() => cubit.openDoctorDetails(any())).thenAnswer((_) async {});
  });

  Future<void> pumpScreen(
    WidgetTester tester,
    DoctorsState state, {
    Stream<DoctorsState>? stream,
    DoctorsCubit? override,
  }) async {
    useTallPhone(tester);
    if (override == null) stubCubit(cubit, state, stream: stream);
    await tester.pumpWidget(
      homeHost(
        const DoctorsScreen(key: Key(TestKeys.doctorsPage)),
        providers: [BlocProvider<DoctorsCubit>.value(value: override ?? cubit)],
      ),
    );
    // Shimmer never settles: advance a fixed amount instead.
    await tester.pump(const Duration(milliseconds: 100));
  }

  DoctorsState loaded({
    List<DoctorEntity>? doctors,
    String query = '',
    bool refreshing = false,
  }) => DoctorsState(
    isLoading: false,
    doctors: doctors ?? _F.doctors,
    query: query,
    isRefreshing: refreshing,
  );

  testWidgets('shows the "Users" title in the app bar', (tester) async {
    await pumpScreen(tester, loaded());
    expect(appTextOf(tester, TestKeys.appBarTitle), 'Users');
  });

  group('loading', () {
    testWidgets('shows the list skeleton while the first load runs', (
      tester,
    ) async {
      await pumpScreen(tester, const DoctorsState());

      expect(find.byType(DoctorsListSkeletonWidget), findsOneWidget);
      expect(find.byType(AppErrorView), findsNothing);
      // The outer wrapper is the placeholder's shimmer (the dummy list inside
      // has its own, idle one).
      expect(
        tester.widgetList<AppSkeleton>(find.byType(AppSkeleton)).first.enabled,
        true,
      );
    });

    testWidgets('keeps the skeleton while retrying a failed load', (
      tester,
    ) async {
      await pumpScreen(
        tester,
        const DoctorsState(
          isLoading: false,
          error: _F.error,
          isRefreshing: true,
        ),
      );
      expect(find.byType(DoctorsListSkeletonWidget), findsOneWidget);
      expect(find.byType(AppErrorView), findsNothing);
    });
  });

  group('error', () {
    testWidgets('first-load failure shows the error view, not an empty list', (
      tester,
    ) async {
      await pumpScreen(
        tester,
        const DoctorsState(isLoading: false, error: _F.error),
      );

      expect(find.byType(AppErrorView), findsOneWidget);
      expect(appTextOf(tester, TestKeys.errorViewMessage), 'Server exploded');
      expect(find.byKey(const Key(TestKeys.doctorsEmptyState)), findsNothing);
    });

    testWidgets('Retry calls refresh on the cubit', (tester) async {
      await pumpScreen(
        tester,
        const DoctorsState(isLoading: false, error: _F.error),
      );

      await tester.tap(find.byKey(const Key(TestKeys.errorViewRetryButton)));
      await tester.pump();

      verify(() => cubit.refresh()).called(1);
    });
  });

  group('data', () {
    testWidgets('lists a card per doctor with the registered count', (
      tester,
    ) async {
      await pumpScreen(tester, loaded());

      expect(appTextOf(tester, TestKeys.doctorsCount), '3 registered');
      expect(find.byType(DoctorCardWidget), findsNWidgets(3));
      expect(
        appTextOf(tester, '${TestKeys.doctorCardName}_d1'),
        'Maryam Ahmed',
      );
      expect(find.byType(DoctorsListSkeletonWidget), findsNothing);
    });

    testWidgets('only the matching doctors show for a query, count stays', (
      tester,
    ) async {
      await pumpScreen(tester, loaded(query: 'aya'));

      expect(find.byType(DoctorCardWidget), findsOneWidget);
      expect(
        find.byKey(const Key('${TestKeys.doctorCardItem}_d2')),
        findsOneWidget,
      );
      // The header is the API total, not the search result count.
      expect(appTextOf(tester, TestKeys.doctorsCount), '3 registered');
    });

    testWidgets('no doctors shows the empty state', (tester) async {
      await pumpScreen(tester, loaded(doctors: const []));

      expect(appTextOf(tester, TestKeys.doctorsEmptyState), 'No users found');
      expect(appTextOf(tester, TestKeys.doctorsCount), '0 registered');
      expect(find.byType(DoctorCardWidget), findsNothing);
    });

    testWidgets('a query with no match shows the empty state', (tester) async {
      await pumpScreen(tester, loaded(query: 'zzz'));
      expect(find.byKey(const Key(TestKeys.doctorsEmptyState)), findsOneWidget);
    });

    testWidgets('typing in the search box forwards the text to the cubit', (
      tester,
    ) async {
      await pumpScreen(tester, loaded());

      await tester.enterText(
        find.byKey(const Key(TestKeys.doctorsSearchField)),
        'aya',
      );

      verify(() => cubit.search('aya')).called(1);
    });

    testWidgets('tapping a card opens that doctor', (tester) async {
      await pumpScreen(tester, loaded());

      await tester.tap(find.byKey(const Key('${TestKeys.doctorCardItem}_d2')));

      final opened =
          verify(() => cubit.openDoctorDetails(captureAny())).captured.single
              as DoctorEntity;
      expect(opened.id, 'd2');
    });

    testWidgets('shimmers the list while a refresh is running', (tester) async {
      await pumpScreen(tester, loaded(refreshing: true));

      expect(
        tester.widget<AppSkeleton>(find.byType(AppSkeleton)).enabled,
        true,
      );
      // Old cards stay under the shimmer.
      expect(find.byType(DoctorCardWidget), findsNWidgets(3));
    });

    testWidgets('pulling the list down calls refresh', (tester) async {
      await pumpScreen(tester, loaded());

      await tester.fling(
        find.byType(ListView).first,
        const Offset(0, 400),
        1000,
      );
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pump(const Duration(seconds: 1));

      verify(() => cubit.refresh()).called(1);
    });
  });

  group('refresh failure', () {
    testWidgets('shows a SnackBar and keeps the list', (tester) async {
      final controller = StreamController<DoctorsState>();
      addTearDown(controller.close);
      await pumpScreen(tester, loaded(), stream: controller.stream);

      controller.add(loaded().copyWith(refreshError: _F.error));
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.byType(SnackBar), findsOneWidget);
      expect(find.text('Server exploded'), findsOneWidget);
      expect(find.byType(DoctorCardWidget), findsNWidgets(3));
    });
  });

  group('with the real cubit', () {
    late MockGetDoctorsUseCase useCase;
    late MockHomeGoRouter router;
    late DoctorsCubit realCubit;

    setUp(() {
      useCase = MockGetDoctorsUseCase();
      router = MockHomeGoRouter();
      realCubit = DoctorsCubit(useCase, router);
    });

    tearDown(() => realCubit.close());

    testWidgets(
      'load → populated; typing narrows the list; clearing restores',
      (tester) async {
        when(() => useCase()).thenAnswer((_) async => Right(_F.doctors));
        await pumpScreen(tester, const DoctorsState(), override: realCubit);
        // Still the skeleton: nothing loaded yet.
        expect(find.byType(DoctorsListSkeletonWidget), findsOneWidget);

        await realCubit.load();
        await tester.pump(const Duration(milliseconds: 100));
        expect(find.byType(DoctorCardWidget), findsNWidgets(3));

        await tester.enterText(
          find.byKey(const Key(TestKeys.doctorsSearchField)),
          'omar',
        );
        await tester.pump(const Duration(milliseconds: 100));
        expect(find.byType(DoctorCardWidget), findsOneWidget);

        await tester.enterText(
          find.byKey(const Key(TestKeys.doctorsSearchField)),
          '',
        );
        await tester.pump(const Duration(milliseconds: 100));
        expect(find.byType(DoctorCardWidget), findsNWidgets(3));
      },
    );

    testWidgets('failed load → error view; Retry recovers', (tester) async {
      var calls = 0;
      when(() => useCase()).thenAnswer(
        (_) async => calls++ == 0 ? const Left(_F.error) : Right(_F.doctors),
      );
      await pumpScreen(tester, const DoctorsState(), override: realCubit);

      await realCubit.load();
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.byType(AppErrorView), findsOneWidget);

      await tester.tap(find.byKey(const Key(TestKeys.errorViewRetryButton)));
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.byType(AppErrorView), findsNothing);
      expect(find.byType(DoctorCardWidget), findsNWidgets(3));
    });
  });
}
