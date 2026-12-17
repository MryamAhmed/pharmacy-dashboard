/// Widget tests for `DoctorDetailsScreen`: header, About / Rating tabs, the
/// Delete confirm dialog flow, the loading state of Delete and the failure
/// SnackBar. The last group uses the REAL cubit for tab switching and delete.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pharmacy_app/core/constants/test_keys.dart';
import 'package:pharmacy_app/core/enums/doctor_details_tab.dart';
import 'package:pharmacy_app/features/home/presentation/doctors_tab/doctor_details/cubit/doctor_details_cubit.dart';
import 'package:pharmacy_app/features/home/presentation/doctors_tab/doctor_details/cubit/doctor_details_state.dart';
import 'package:pharmacy_app/features/home/presentation/doctors_tab/doctor_details/screens/doctor_details_screen.dart';
import 'package:pharmacy_app/features/home/presentation/doctors_tab/doctor_details/widgets/doctor_details_about_widget.dart';
import 'package:pharmacy_app/features/home/presentation/doctors_tab/doctor_details/widgets/doctor_details_rating_widget.dart';

import '../../../../../../helpers/fixtures/home_presentation_fixtures.dart';
import '../../../../../../helpers/mocks/home_presentation_mocks.dart';

typedef _F = HomePresentationFixtures;

void main() {
  late MockDoctorDetailsCubit cubit;

  setUpAll(() async {
    await loadTestFonts();
    registerFallbackValue(DoctorDetailsTab.about);
  });

  setUp(() {
    cubit = MockDoctorDetailsCubit();
    when(() => cubit.changeTab(any())).thenReturn(null);
    when(() => cubit.block()).thenAnswer((_) async {});
  });

  Future<void> pumpScreen(
    WidgetTester tester,
    DoctorDetailsState state, {
    Stream<DoctorDetailsState>? stream,
    DoctorDetailsCubit? override,
  }) async {
    useTallPhone(tester);
    if (override == null) stubCubit(cubit, state, stream: stream);
    await tester.pumpWidget(
      homeHost(
        const DoctorDetailsScreen(key: Key(TestKeys.doctorDetailsPage)),
        providers: [
          BlocProvider<DoctorDetailsCubit>.value(value: override ?? cubit),
        ],
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));
  }

  DoctorDetailsState stateFor({
    DoctorDetailsTab tab = DoctorDetailsTab.about,
    bool blocking = false,
    bool noRatings = false,
  }) => DoctorDetailsState(
    doctor: _F.doctor(ratings: noRatings ? const [] : null),
    selectedTab: tab,
    isBlocking: blocking,
  );

  ElevatedButton deleteButton(WidgetTester tester) => tester.widget(
    find.descendant(
      of: find.byKey(const Key(TestKeys.doctorDetailsDeleteButton)),
      matching: find.byType(ElevatedButton),
    ),
  );

  group('header and About tab', () {
    testWidgets('shows the doctor name, city and avatar initials', (
      tester,
    ) async {
      await pumpScreen(tester, stateFor());

      expect(appTextOf(tester, TestKeys.doctorDetailsName), 'Maryam Ahmed');
      expect(appTextOf(tester, TestKeys.doctorDetailsCity), 'Giza');
      expect(appTextOf(tester, TestKeys.textAvatarLabel), 'MA');
    });

    testWidgets('About is the default tab, with the personal rows', (
      tester,
    ) async {
      await pumpScreen(tester, stateFor());

      expect(find.byType(DoctorDetailsAboutWidget), findsOneWidget);
      expect(find.byType(DoctorDetailsRatingWidget), findsNothing);
      expect(find.text('0111111111'), findsOneWidget);
      expect(find.text('Egyptian'), findsOneWidget);
      // The gender is localized and the birth date formatted.
      expect(find.text('Female'), findsOneWidget);
      expect(find.text('Mar 4, 1992'), findsOneWidget);
      expect(find.text('Arabic, English'), findsOneWidget);
    });

    testWidgets('lists work experience entries and joined skills', (
      tester,
    ) async {
      await pumpScreen(tester, stateFor());

      expect(
        find.byKey(const Key(TestKeys.doctorDetailsWorkTitle)),
        findsOneWidget,
      );
      expect(find.text('Pharmacist at Nile Pharmacy'), findsOneWidget);
      expect(find.text('Intern at Care'), findsOneWidget);
      expect(
        find.byKey(const Key(TestKeys.doctorDetailsSkillsTitle)),
        findsOneWidget,
      );
      expect(find.text('Dispensing · Inventory'), findsOneWidget);
    });
  });

  group('tabs', () {
    testWidgets('tapping Rating asks the cubit to switch tab', (tester) async {
      await pumpScreen(tester, stateFor());

      await tester.tap(find.byKey(const Key(TestKeys.doctorDetailsRatingTab)));

      verify(() => cubit.changeTab(DoctorDetailsTab.rating)).called(1);
    });

    testWidgets('tapping About asks the cubit to switch tab', (tester) async {
      await pumpScreen(tester, stateFor(tab: DoctorDetailsTab.rating));

      await tester.tap(find.byKey(const Key(TestKeys.doctorDetailsAboutTab)));

      verify(() => cubit.changeTab(DoctorDetailsTab.about)).called(1);
    });

    testWidgets('the Rating tab lists the doctor\'s reviews', (tester) async {
      await pumpScreen(tester, stateFor(tab: DoctorDetailsTab.rating));

      expect(find.byType(DoctorDetailsRatingWidget), findsOneWidget);
      expect(find.byType(DoctorDetailsAboutWidget), findsNothing);
      expect(
        find.byKey(const Key('${TestKeys.doctorRatingItem}_r1')),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('${TestKeys.doctorRatingItem}_r2')),
        findsOneWidget,
      );
    });

    testWidgets('the Rating tab shows an empty message without reviews', (
      tester,
    ) async {
      await pumpScreen(
        tester,
        stateFor(tab: DoctorDetailsTab.rating, noRatings: true),
      );
      expect(appTextOf(tester, TestKeys.doctorRatingsEmpty), 'No ratings yet');
    });
  });

  group('Delete', () {
    testWidgets('asks for confirmation first and does nothing on Cancel', (
      tester,
    ) async {
      await pumpScreen(tester, stateFor());

      await tester.tap(
        find.byKey(const Key(TestKeys.doctorDetailsDeleteButton)),
      );
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.byKey(const Key(TestKeys.confirmDialog)), findsOneWidget);
      expect(find.text('Delete this user?'), findsOneWidget);
      verifyNever(() => cubit.block());

      await tester.tap(
        find.byKey(const Key(TestKeys.confirmDialogCancelButton)),
      );
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.byKey(const Key(TestKeys.confirmDialog)), findsNothing);
      verifyNever(() => cubit.block());
    });

    testWidgets('confirming blocks the doctor', (tester) async {
      await pumpScreen(tester, stateFor());

      await tester.tap(
        find.byKey(const Key(TestKeys.doctorDetailsDeleteButton)),
      );
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(
        find.byKey(const Key(TestKeys.confirmDialogConfirmButton)),
      );
      await tester.pump(const Duration(milliseconds: 300));

      verify(() => cubit.block()).called(1);
    });

    testWidgets('shows a loader and disables the button while blocking', (
      tester,
    ) async {
      await pumpScreen(tester, stateFor(blocking: true));

      expect(
        find.descendant(
          of: find.byKey(const Key(TestKeys.doctorDetailsDeleteButton)),
          matching: find.byType(CircularProgressIndicator),
        ),
        findsOneWidget,
      );
      expect(deleteButton(tester).onPressed, isNull);
    });

    testWidgets('the button is enabled when idle', (tester) async {
      await pumpScreen(tester, stateFor());
      expect(deleteButton(tester).onPressed, isNotNull);
    });

    testWidgets('a failed delete shows the error in a SnackBar', (
      tester,
    ) async {
      final controller = StreamController<DoctorDetailsState>();
      addTearDown(controller.close);
      await pumpScreen(tester, stateFor(), stream: controller.stream);

      controller.add(stateFor().copyWith(error: _F.error));
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.byType(SnackBar), findsOneWidget);
      expect(find.text('Server exploded'), findsOneWidget);
    });
  });

  group('with the real cubit', () {
    late MockBlockDoctorUseCase blockUseCase;
    late MockHomeGoRouter router;
    late DoctorDetailsCubit realCubit;

    setUp(() {
      blockUseCase = MockBlockDoctorUseCase();
      router = MockHomeGoRouter();
      realCubit = DoctorDetailsCubit(_F.doctor(), blockUseCase, router);
    });

    tearDown(() => realCubit.close());

    testWidgets('switches between the About and Rating sections', (
      tester,
    ) async {
      await pumpScreen(tester, stateFor(), override: realCubit);
      expect(find.byType(DoctorDetailsAboutWidget), findsOneWidget);

      await tester.tap(find.byKey(const Key(TestKeys.doctorDetailsRatingTab)));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byType(DoctorDetailsRatingWidget), findsOneWidget);
      expect(find.byType(DoctorDetailsAboutWidget), findsNothing);

      await tester.tap(find.byKey(const Key(TestKeys.doctorDetailsAboutTab)));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byType(DoctorDetailsAboutWidget), findsOneWidget);
    });

    testWidgets('confirmed delete calls the use case and pops with true', (
      tester,
    ) async {
      when(() => blockUseCase('d1')).thenAnswer((_) async => const Right(unit));
      await pumpScreen(tester, stateFor(), override: realCubit);

      await tester.tap(
        find.byKey(const Key(TestKeys.doctorDetailsDeleteButton)),
      );
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(
        find.byKey(const Key(TestKeys.confirmDialogConfirmButton)),
      );
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pump(const Duration(milliseconds: 100));

      verify(() => blockUseCase('d1')).called(1);
      verify(() => router.pop(true)).called(1);
    });

    testWidgets(
      'a failed delete surfaces the error and re-enables the button',
      (tester) async {
        when(
          () => blockUseCase('d1'),
        ).thenAnswer((_) async => const Left(_F.error));
        await pumpScreen(tester, stateFor(), override: realCubit);

        await tester.tap(
          find.byKey(const Key(TestKeys.doctorDetailsDeleteButton)),
        );
        await tester.pump(const Duration(milliseconds: 300));
        await tester.tap(
          find.byKey(const Key(TestKeys.confirmDialogConfirmButton)),
        );
        await tester.pump(const Duration(milliseconds: 300));
        await tester.pump(const Duration(milliseconds: 100));

        expect(find.text('Server exploded'), findsOneWidget);
        expect(deleteButton(tester).onPressed, isNotNull);
        verifyNever(() => router.pop(any()));
      },
    );
  });
}
