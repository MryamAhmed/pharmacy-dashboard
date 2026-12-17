/// Widget tests for the doctor details building blocks: header, About
/// section (empty values, date/gender formatting), Rating section and item,
/// the text card, the tab bar and the Delete action bar.
library;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pharmacy_app/core/constants/test_keys.dart';
import 'package:pharmacy_app/core/enums/doctor_details_tab.dart';
import 'package:pharmacy_app/features/home/domain/entities/doctor_entity.dart';
import 'package:pharmacy_app/features/home/presentation/doctors_tab/doctor_details/cubit/doctor_details_cubit.dart';
import 'package:pharmacy_app/features/home/presentation/doctors_tab/doctor_details/cubit/doctor_details_state.dart';
import 'package:pharmacy_app/features/home/presentation/doctors_tab/doctor_details/widgets/doctor_details_about_widget.dart';
import 'package:pharmacy_app/features/home/presentation/doctors_tab/doctor_details/widgets/doctor_details_actions_widget.dart';
import 'package:pharmacy_app/features/home/presentation/doctors_tab/doctor_details/widgets/doctor_details_header_widget.dart';
import 'package:pharmacy_app/features/home/presentation/doctors_tab/doctor_details/widgets/doctor_details_rating_widget.dart';
import 'package:pharmacy_app/features/home/presentation/doctors_tab/doctor_details/widgets/doctor_details_tab_bar_widget.dart';
import 'package:pharmacy_app/features/home/presentation/doctors_tab/doctor_details/widgets/doctor_details_text_card_widget.dart';
import 'package:pharmacy_app/features/home/presentation/doctors_tab/doctor_details/widgets/doctor_rating_item_widget.dart';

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
    stubCubit(cubit, DoctorDetailsState(doctor: _F.doctor()));
    when(() => cubit.changeTab(any())).thenReturn(null);
    when(() => cubit.block()).thenAnswer((_) async {});
  });

  Future<void> pump(WidgetTester tester, Widget child) async {
    useTallPhone(tester);
    await tester.pumpWidget(
      homeHost(
        SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: child,
        ),
        providers: [BlocProvider<DoctorDetailsCubit>.value(value: cubit)],
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));
  }

  group('DoctorDetailsHeaderWidget', () {
    testWidgets('shows avatar, name and city', (tester) async {
      await pump(tester, DoctorDetailsHeaderWidget(doctor: _F.doctor()));

      expect(appTextOf(tester, TestKeys.doctorDetailsName), 'Maryam Ahmed');
      expect(appTextOf(tester, TestKeys.doctorDetailsCity), 'Giza');
      expect(appTextOf(tester, TestKeys.textAvatarLabel), 'MA');
    });

    testWidgets(
      'omits the city line when there is none and names the unnamed',
      (tester) async {
        await pump(
          tester,
          DoctorDetailsHeaderWidget(
            doctor: _F.doctor(username: '', city: null),
          ),
        );

        expect(appTextOf(tester, TestKeys.doctorDetailsName), 'Unnamed');
        expect(find.byKey(const Key(TestKeys.doctorDetailsCity)), findsNothing);
      },
    );
  });

  group('DoctorDetailsAboutWidget', () {
    testWidgets('shows every row with the doctor\'s data', (tester) async {
      await pump(tester, DoctorDetailsAboutWidget(doctor: _F.doctor()));

      for (final label in [
        'Phone',
        'ID Number',
        'Date of Birth',
        'Gender',
        'Nationality',
        'Work Area',
        'Languages',
        'Education',
      ]) {
        expect(find.text(label), findsOneWidget, reason: label);
      }
      expect(find.text('29001010101010'), findsOneWidget);
      expect(find.text('Cairo'), findsOneWidget);
      expect(find.text('BSc Pharmacy'), findsOneWidget);
    });

    testWidgets('an empty doctor shows "-" in every slot', (tester) async {
      await pump(
        tester,
        const DoctorDetailsAboutWidget(doctor: DoctorEntity()),
      );

      // 8 info rows + 1 work entry + 1 skills card.
      expect(find.text('-'), findsNWidgets(10));
    });

    testWidgets('an unparseable birth date is shown as the API sent it', (
      tester,
    ) async {
      await pump(
        tester,
        const DoctorDetailsAboutWidget(
          doctor: DoctorEntity(dateOfBirth: '4th March', gender: 'Other'),
        ),
      );
      expect(find.text('4th March'), findsOneWidget);
      // Unknown genders are displayed verbatim.
      expect(find.text('Other'), findsOneWidget);
    });

    testWidgets('localizes male / female regardless of case', (tester) async {
      await pump(
        tester,
        const DoctorDetailsAboutWidget(doctor: DoctorEntity(gender: 'MALE')),
      );
      expect(find.text('Male'), findsOneWidget);
    });
  });

  group('DoctorDetailsTextCardWidget', () {
    testWidgets('renders its text', (tester) async {
      await pump(tester, const DoctorDetailsTextCardWidget(text: 'Hello card'));
      expect(find.text('Hello card'), findsOneWidget);
    });
  });

  group('DoctorRatingItemWidget', () {
    testWidgets('shows reviewer, time, stars and comment', (tester) async {
      await pump(
        tester,
        DoctorRatingItemWidget(rate: _F.rate(id: 'r1', rate: 4)),
      );

      expect(
        find.byKey(const Key('${TestKeys.doctorRatingItem}_r1')),
        findsOneWidget,
      );
      expect(find.text('Sara Reviewer'), findsOneWidget);
      expect(find.text('3 h ago'), findsOneWidget);
      expect(find.text('★ ★ ★ ★'), findsOneWidget);
      expect(find.text('Great and punctual pharmacist'), findsOneWidget);
    });

    testWidgets('hides the comment when it is empty', (tester) async {
      await pump(
        tester,
        DoctorRatingItemWidget(
          rate: _F.rate(id: 'r1', comment: ''),
        ),
      );
      expect(find.text('Great and punctual pharmacist'), findsNothing);
    });

    testWidgets('a missing date shows an empty time label', (tester) async {
      await pump(
        tester,
        DoctorRatingItemWidget(
          rate: _F.rate(id: 'r1', createdAt: 'not a date'),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(find.text('Sara Reviewer'), findsOneWidget);
    });
  });

  group('DoctorDetailsRatingWidget', () {
    testWidgets('renders one item per review', (tester) async {
      await pump(tester, DoctorDetailsRatingWidget(doctor: _F.doctor()));
      expect(find.byType(DoctorRatingItemWidget), findsNWidgets(2));
    });

    testWidgets('shows the empty message without reviews', (tester) async {
      await pump(
        tester,
        DoctorDetailsRatingWidget(doctor: _F.doctor(ratings: const [])),
      );
      expect(appTextOf(tester, TestKeys.doctorRatingsEmpty), 'No ratings yet');
    });
  });

  group('DoctorDetailsTabBarWidget', () {
    testWidgets('shows both tabs', (tester) async {
      await pump(tester, const DoctorDetailsTabBarWidget());
      expect(find.text('About'), findsOneWidget);
      expect(find.text('Rating'), findsOneWidget);
    });

    testWidgets('tapping a tab forwards it to the cubit', (tester) async {
      await pump(tester, const DoctorDetailsTabBarWidget());

      await tester.tap(find.byKey(const Key(TestKeys.doctorDetailsRatingTab)));
      await tester.tap(find.byKey(const Key(TestKeys.doctorDetailsAboutTab)));

      verify(() => cubit.changeTab(DoctorDetailsTab.rating)).called(1);
      verify(() => cubit.changeTab(DoctorDetailsTab.about)).called(1);
    });

    testWidgets('highlights the selected tab with a white pill', (
      tester,
    ) async {
      stubCubit(
        cubit,
        DoctorDetailsState(
          doctor: _F.doctor(),
          selectedTab: DoctorDetailsTab.rating,
        ),
      );
      await pump(tester, const DoctorDetailsTabBarWidget());

      Color? pillColor(String key) {
        final container = tester.widget<AnimatedContainer>(
          find.descendant(
            of: find.byKey(Key(key)),
            matching: find.byType(AnimatedContainer),
          ),
        );
        return (container.decoration as BoxDecoration).color;
      }

      expect(pillColor(TestKeys.doctorDetailsRatingTab), Colors.white);
      expect(pillColor(TestKeys.doctorDetailsAboutTab), Colors.transparent);
    });
  });

  group('DoctorDetailsActionsWidget', () {
    testWidgets('shows a Delete button', (tester) async {
      await pump(tester, const DoctorDetailsActionsWidget());
      expect(find.text('Delete'), findsOneWidget);
    });

    testWidgets('Delete → confirm dialog → block on confirm', (tester) async {
      await pump(tester, const DoctorDetailsActionsWidget());

      await tester.tap(
        find.byKey(const Key(TestKeys.doctorDetailsDeleteButton)),
      );
      await tester.pump(const Duration(milliseconds: 300));
      expect(
        find.text('The user will be blocked and removed from the list.'),
        findsOneWidget,
      );

      await tester.tap(
        find.byKey(const Key(TestKeys.confirmDialogConfirmButton)),
      );
      await tester.pump(const Duration(milliseconds: 300));

      verify(() => cubit.block()).called(1);
    });

    testWidgets('tapping outside the dialog dismisses it without blocking', (
      tester,
    ) async {
      await pump(tester, const DoctorDetailsActionsWidget());

      await tester.tap(
        find.byKey(const Key(TestKeys.doctorDetailsDeleteButton)),
      );
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tapAt(const Offset(2, 2)); // the dimmed barrier
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.byKey(const Key(TestKeys.confirmDialog)), findsNothing);
      verifyNever(() => cubit.block());
    });
  });
}
