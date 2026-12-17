/// Widget tests for the Users-list building blocks: `DoctorCardWidget`,
/// `DoctorAvatarWidget`, `DoctorsSearchBarWidget`, `DoctorsListWidget` and
/// `DoctorsListSkeletonWidget`.
library;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pharmacy_app/core/constants/test_keys.dart';
import 'package:pharmacy_app/features/home/domain/entities/doctor_entity.dart';
import 'package:pharmacy_app/features/home/presentation/doctors_tab/doctors/cubit/doctors_cubit.dart';
import 'package:pharmacy_app/features/home/presentation/doctors_tab/doctors/cubit/doctors_state.dart';
import 'package:pharmacy_app/features/home/presentation/doctors_tab/doctors/widgets/doctor_avatar_widget.dart';
import 'package:pharmacy_app/features/home/presentation/doctors_tab/doctors/widgets/doctor_card_widget.dart';
import 'package:pharmacy_app/features/home/presentation/doctors_tab/doctors/widgets/doctors_list_skeleton_widget.dart';
import 'package:pharmacy_app/features/home/presentation/doctors_tab/doctors/widgets/doctors_list_widget.dart';
import 'package:pharmacy_app/features/home/presentation/doctors_tab/doctors/widgets/doctors_search_bar_widget.dart';
import 'package:pharmacy_app/shared/presentation/widgets/app_cached_image.dart';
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
    stubCubit(cubit, const DoctorsState());
    when(() => cubit.refresh()).thenAnswer((_) async {});
    when(() => cubit.search(any())).thenReturn(null);
    when(() => cubit.openDoctorDetails(any())).thenAnswer((_) async {});
  });

  Future<void> pump(WidgetTester tester, Widget child) async {
    useTallPhone(tester);
    await tester.pumpWidget(
      homeHost(
        child,
        providers: [BlocProvider<DoctorsCubit>.value(value: cubit)],
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));
  }

  group('DoctorAvatarWidget', () {
    testWidgets('shows the initials when there is no picture', (tester) async {
      await pump(tester, DoctorAvatarWidget(doctor: _F.doctor()));

      expect(appTextOf(tester, TestKeys.textAvatarLabel), 'MA');
      expect(find.byType(AppCachedImage), findsNothing);
    });

    testWidgets('an empty picture string also falls back to initials', (
      tester,
    ) async {
      await pump(
        tester,
        const DoctorAvatarWidget(
          doctor: DoctorEntity(username: 'Aya', profilePicture: ''),
        ),
      );
      expect(appTextOf(tester, TestKeys.textAvatarLabel), 'A');
    });

    testWidgets('a missing name gives empty initials, never a crash', (
      tester,
    ) async {
      await pump(tester, const DoctorAvatarWidget(doctor: DoctorEntity()));
      expect(appTextOf(tester, TestKeys.textAvatarLabel), '');
    });

    testWidgets('uses the shared cached image when a picture exists', (
      tester,
    ) async {
      await pump(
        tester,
        // An invalid data URI: the image widget shows its placeholder.
        const DoctorAvatarWidget(
          doctor: DoctorEntity(
            username: 'Aya',
            profilePicture: 'data:image/png;base64,@@',
          ),
          size: 60,
        ),
      );
      expect(find.byType(AppCachedImage), findsOneWidget);
      expect(find.byKey(const Key(TestKeys.textAvatarLabel)), findsNothing);
    });
  });

  group('DoctorCardWidget', () {
    testWidgets('shows the name and the city', (tester) async {
      await pump(tester, DoctorCardWidget(doctor: _F.doctor()));

      expect(
        appTextOf(tester, '${TestKeys.doctorCardName}_d1'),
        'Maryam Ahmed',
      );
      expect(appTextOf(tester, '${TestKeys.doctorCardSubtitle}_d1'), 'Giza');
      expect(appTextOf(tester, TestKeys.textAvatarLabel), 'MA');
    });

    testWidgets('hides the city line when the doctor has none', (tester) async {
      await pump(tester, DoctorCardWidget(doctor: _F.doctor(city: null)));
      expect(
        find.byKey(const Key('${TestKeys.doctorCardSubtitle}_d1')),
        findsNothing,
      );
      await pump(tester, DoctorCardWidget(doctor: _F.doctor(city: '')));
      expect(
        find.byKey(const Key('${TestKeys.doctorCardSubtitle}_d1')),
        findsNothing,
      );
    });

    testWidgets('a blank name is shown as "Unnamed"', (tester) async {
      await pump(tester, DoctorCardWidget(doctor: _F.doctor(username: ' ')));
      expect(appTextOf(tester, '${TestKeys.doctorCardName}_d1'), 'Unnamed');
    });

    testWidgets('a very long name ellipsizes instead of overflowing', (
      tester,
    ) async {
      await pump(
        tester,
        DoctorCardWidget(
          doctor: _F.doctor(username: List.filled(30, 'Longname').join(' ')),
        ),
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('tapping opens the details of that doctor', (tester) async {
      final doctor = _F.doctor();
      await pump(tester, DoctorCardWidget(doctor: doctor));

      await tester.tap(find.byKey(const Key('${TestKeys.doctorCardItem}_d1')));

      verify(() => cubit.openDoctorDetails(doctor)).called(1);
    });
  });

  group('DoctorsSearchBarWidget', () {
    testWidgets('forwards every keystroke to the cubit', (tester) async {
      await pump(tester, const DoctorsSearchBarWidget());

      final field = find.byKey(const Key(TestKeys.doctorsSearchField));
      await tester.enterText(field, 'a');
      await tester.enterText(field, 'ay');

      verify(() => cubit.search('a')).called(1);
      verify(() => cubit.search('ay')).called(1);
    });

    testWidgets('keeps the typed text across rebuilds', (tester) async {
      await pump(tester, const DoctorsSearchBarWidget());
      await tester.enterText(
        find.byKey(const Key(TestKeys.doctorsSearchField)),
        'maryam',
      );
      await tester.pump();

      expect(find.text('maryam'), findsOneWidget);
    });
  });

  group('DoctorsListWidget', () {
    testWidgets('shows total count, search box and one card per doctor', (
      tester,
    ) async {
      await pump(
        tester,
        DoctorsListWidget(
          state: DoctorsState(isLoading: false, doctors: _F.doctors),
        ),
      );

      expect(appTextOf(tester, TestKeys.doctorsCount), '3 registered');
      expect(
        find.byKey(const Key(TestKeys.doctorsSearchField)),
        findsOneWidget,
      );
      expect(find.byType(DoctorCardWidget), findsNWidgets(3));
    });

    testWidgets('shows the empty message when nothing matches', (tester) async {
      await pump(
        tester,
        DoctorsListWidget(
          state: DoctorsState(
            isLoading: false,
            doctors: _F.doctors,
            query: 'zzz',
          ),
        ),
      );
      expect(appTextOf(tester, TestKeys.doctorsEmptyState), 'No users found');
    });
  });

  group('DoctorsListSkeletonWidget', () {
    testWidgets('renders dummy doctor cards under a shimmer', (tester) async {
      await pump(tester, const DoctorsListSkeletonWidget());

      expect(find.byType(DoctorCardWidget), findsWidgets);
      expect(
        tester.widgetList<AppSkeleton>(find.byType(AppSkeleton)).first.enabled,
        true,
      );
    });
  });
}
