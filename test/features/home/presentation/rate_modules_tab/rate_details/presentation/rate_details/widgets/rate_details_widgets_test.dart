/// Widget tests for the rate-details cards: pending banner, reviewer card,
/// "Rating for" card, rating stars, review text, context card and the
/// bottom Delete bar.
library;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pharmacy_app/core/constants/test_keys.dart';
import 'package:pharmacy_app/features/home/presentation/rate_modules_tab/rate_details/presentation/rate_details/cubit/rate_details_cubit.dart';
import 'package:pharmacy_app/features/home/presentation/rate_modules_tab/rate_details/presentation/rate_details/cubit/rate_details_state.dart';
import 'package:pharmacy_app/features/home/presentation/rate_modules_tab/rate_details/presentation/rate_details/widgets/rate_details_bottom_navigators_widget.dart';
import 'package:pharmacy_app/features/home/presentation/rate_modules_tab/rate_details/presentation/rate_details/widgets/rate_details_context_card_widget.dart';
import 'package:pharmacy_app/features/home/presentation/rate_modules_tab/rate_details/presentation/rate_details/widgets/rate_details_pending_widget.dart';
import 'package:pharmacy_app/features/home/presentation/rate_modules_tab/rate_details/presentation/rate_details/widgets/rate_details_pharmacy_card_widget.dart';
import 'package:pharmacy_app/features/home/presentation/rate_modules_tab/rate_details/presentation/rate_details/widgets/rate_details_rate_text_card_widget.dart';
import 'package:pharmacy_app/features/home/presentation/rate_modules_tab/rate_details/presentation/rate_details/widgets/rate_details_user_card_widget.dart';
import 'package:pharmacy_app/features/home/presentation/rate_modules_tab/rate_details/presentation/rate_details/widgets/rate_given_widget.dart';
import 'package:pharmacy_app/shared/presentation/widgets/app_cached_image.dart';

import '../../../../../../../../helpers/fixtures/home_presentation_fixtures.dart';
import '../../../../../../../../helpers/mocks/home_presentation_mocks.dart';

typedef _F = HomePresentationFixtures;

void main() {
  late MockRateDetailsCubit cubit;

  setUpAll(loadTestFonts);

  setUp(() {
    cubit = MockRateDetailsCubit();
    stubCubit(cubit, RateDetailsState(rate: _F.rate()));
    when(() => cubit.deleteRate()).thenAnswer((_) async {});
  });

  Future<void> pump(WidgetTester tester, Widget child) async {
    useTallPhone(tester);
    await tester.pumpWidget(
      homeHost(
        SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: child,
        ),
        providers: [BlocProvider<RateDetailsCubit>.value(value: cubit)],
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));
  }

  group('RateDetailsPendingWidget', () {
    testWidgets('shows the relative submission time', (tester) async {
      await pump(tester, RateDetailsPendingWidget(rate: _F.rate()));
      expect(
        appTextOf(tester, TestKeys.rateDetailsDate),
        '⏳  Pending approval — submitted 3 h ago',
      );
    });

    testWidgets('an unparseable date leaves the time empty', (tester) async {
      await pump(
        tester,
        RateDetailsPendingWidget(rate: _F.rate(createdAt: 'nope')),
      );
      expect(
        appTextOf(tester, TestKeys.rateDetailsDate),
        contains('Pending approval'),
      );
    });
  });

  group('RateDetailsPharmacyCardWidget', () {
    testWidgets('shows the reviewer\'s initial and name', (tester) async {
      await pump(tester, RateDetailsPharmacyCardWidget(rate: _F.rate()));

      expect(
        appTextOf(tester, TestKeys.rateDetailsPharmacyName),
        'Sara Reviewer',
      );
      expect(appTextOf(tester, TestKeys.textAvatarLabel), 'S');
      expect(find.byType(AppCachedImage), findsNothing);
    });

    testWidgets('a blank reviewer is shown as "Unnamed" with an empty avatar', (
      tester,
    ) async {
      await pump(
        tester,
        RateDetailsPharmacyCardWidget(rate: _F.rate(reviewer: null)),
      );

      expect(appTextOf(tester, TestKeys.rateDetailsPharmacyName), 'Unnamed');
      expect(appTextOf(tester, TestKeys.textAvatarLabel), '');
    });
  });

  group('RateDetailsUserCardWidget', () {
    testWidgets('shows initials, name and "exp · address"', (tester) async {
      await pump(tester, RateDetailsUserCardWidget(rate: _F.rate()));

      expect(appTextOf(tester, TestKeys.rateDetailsRateLabel), 'Rating for');
      expect(appTextOf(tester, TestKeys.textAvatarLabel), 'DM');
      expect(appTextOf(tester, TestKeys.rateDetailsUserName), 'Dr Maryam');
      expect(
        appTextOf(tester, TestKeys.rateDetailsUserAddress),
        '5 years · Maadi',
      );
    });

    testWidgets('hides the subtitle when neither exp nor address exist', (
      tester,
    ) async {
      await pump(
        tester,
        RateDetailsUserCardWidget(rate: _F.rate(exp: '', address: null)),
      );
      expect(
        find.byKey(const Key(TestKeys.rateDetailsUserAddress)),
        findsNothing,
      );
    });

    testWidgets('joins only the parts that exist', (tester) async {
      await pump(
        tester,
        RateDetailsUserCardWidget(rate: _F.rate(exp: null, address: 'Maadi')),
      );
      expect(appTextOf(tester, TestKeys.rateDetailsUserAddress), 'Maadi');
    });
  });

  group('RateGivenWidget', () {
    testWidgets('shows the label and one star per point', (tester) async {
      await pump(tester, RateGivenWidget(rate: _F.rate(rate: 3)));

      expect(
        appTextOf(tester, TestKeys.rateDetailsRatingGivenLabel),
        'Rating Given',
      );
      expect(find.text('★ ★ ★'), findsOneWidget);
    });

    testWidgets('a missing or out-of-range rate is clamped', (tester) async {
      await pump(tester, RateGivenWidget(rate: _F.rate(rate: 12)));
      expect(find.text('★ ★ ★ ★ ★'), findsOneWidget);

      await pump(tester, RateGivenWidget(rate: _F.rate(rate: null)));
      expect(find.text(''), findsWidgets);
    });
  });

  group('RateDetailsRateTextCardWidget', () {
    testWidgets('shows the label and the comment', (tester) async {
      await pump(tester, RateDetailsRateTextCardWidget(rate: _F.rate()));

      expect(
        appTextOf(tester, TestKeys.rateDetailsRatingTextLabel),
        'Review Text',
      );
      expect(
        appTextOf(tester, TestKeys.rateDetailsDescription),
        'Great and punctual pharmacist',
      );
    });

    testWidgets('a missing comment renders an empty card', (tester) async {
      await pump(
        tester,
        RateDetailsRateTextCardWidget(rate: _F.rate(comment: null)),
      );
      expect(appTextOf(tester, TestKeys.rateDetailsDescription), '');
    });
  });

  group('RateDetailsContextCardWidget', () {
    testWidgets('shows the reviewer position', (tester) async {
      await pump(tester, RateDetailsContextCardWidget(rate: _F.rate()));

      expect(appTextOf(tester, TestKeys.rateDetailsContextLabel), 'Context');
      expect(
        appTextOf(tester, TestKeys.rateDetailsPostionContext),
        'Position: Branch manager',
      );
    });

    testWidgets('a missing position shows "-"', (tester) async {
      await pump(
        tester,
        RateDetailsContextCardWidget(rate: _F.rate(position: '')),
      );
      expect(
        appTextOf(tester, TestKeys.rateDetailsPostionContext),
        'Position: -',
      );
    });
  });

  group('RateDetailsBottomNavigatorsWidget', () {
    Future<void> pumpBar(WidgetTester tester) => pump(
      tester,
      const RateDetailsBottomNavigatorsWidget(
        backgroundColor: Colors.red,
        rejectedColor: true,
      ),
    );

    testWidgets('shows the Reject Rating button', (tester) async {
      await pumpBar(tester);
      expect(find.text('Reject Rating'), findsOneWidget);
    });

    testWidgets('confirming the dialog deletes the review', (tester) async {
      await pumpBar(tester);

      await tester.tap(find.byKey(const Key(TestKeys.rateDetailsButtonLabel)));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(
        find.byKey(const Key(TestKeys.confirmDialogConfirmButton)),
      );
      await tester.pump(const Duration(milliseconds: 300));

      verify(() => cubit.deleteRate()).called(1);
    });

    testWidgets('cancelling the dialog keeps the review', (tester) async {
      await pumpBar(tester);

      await tester.tap(find.byKey(const Key(TestKeys.rateDetailsButtonLabel)));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(
        find.byKey(const Key(TestKeys.confirmDialogCancelButton)),
      );
      await tester.pump(const Duration(milliseconds: 300));

      verifyNever(() => cubit.deleteRate());
    });

    testWidgets('shows a loader while deleting', (tester) async {
      stubCubit(cubit, RateDetailsState(rate: _F.rate(), isDeleting: true));
      await pumpBar(tester);

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text('Reject Rating'), findsNothing);
    });
  });
}
