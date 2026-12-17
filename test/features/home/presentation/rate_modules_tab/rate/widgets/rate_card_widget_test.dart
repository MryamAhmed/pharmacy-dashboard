/// Widget tests for the Rate list building blocks: `RateCardWidget`,
/// `TextAvatarWidget`, `RateTabsWidget`, `RateListWidget` and
/// `RateListSkeletonWidget`.
library;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pharmacy_app/core/constants/test_keys.dart';
import 'package:pharmacy_app/core/enums/rate_rating_filter.dart';
import 'package:pharmacy_app/features/home/presentation/rate_modules_tab/rate/cubit/rate_cubit.dart';
import 'package:pharmacy_app/features/home/presentation/rate_modules_tab/rate/cubit/rate_state.dart';
import 'package:pharmacy_app/features/home/presentation/rate_modules_tab/rate/widgets/rate_card_widget.dart';
import 'package:pharmacy_app/features/home/presentation/rate_modules_tab/rate/widgets/rate_list_skeleton_widget.dart';
import 'package:pharmacy_app/features/home/presentation/rate_modules_tab/rate/widgets/rate_list_widget.dart';
import 'package:pharmacy_app/features/home/presentation/rate_modules_tab/rate/widgets/rate_tabs_widget.dart';
import 'package:pharmacy_app/features/home/presentation/rate_modules_tab/rate/widgets/text_avatar_widget.dart';
import 'package:pharmacy_app/shared/presentation/widgets/app_cached_image.dart';
import 'package:pharmacy_app/shared/presentation/widgets/app_skeleton.dart';

import '../../../../../../helpers/fixtures/home_presentation_fixtures.dart';
import '../../../../../../helpers/mocks/home_presentation_mocks.dart';

typedef _F = HomePresentationFixtures;

void main() {
  late MockRateCubit cubit;

  setUpAll(() async {
    await loadTestFonts();
    registerFallbackValue(RateRatingFilter.all);
    registerFallbackValue(_F.rate());
  });

  setUp(() {
    cubit = MockRateCubit();
    stubCubit(cubit, const RateState());
    when(() => cubit.refresh()).thenAnswer((_) async {});
    when(() => cubit.selectFilter(any())).thenReturn(null);
    when(() => cubit.openRateDetails(any())).thenAnswer((_) async {});
  });

  Future<void> pump(WidgetTester tester, Widget child) async {
    useTallPhone(tester);
    await tester.pumpWidget(
      homeHost(child, providers: [BlocProvider<RateCubit>.value(value: cubit)]),
    );
    await tester.pump(const Duration(milliseconds: 100));
  }

  group('TextAvatarWidget', () {
    testWidgets('shows its title in a circle', (tester) async {
      await pump(tester, const TextAvatarWidget(title: 'MA'));
      expect(appTextOf(tester, TestKeys.textAvatarLabel), 'MA');
    });

    testWidgets('honours a custom size', (tester) async {
      await pump(tester, const TextAvatarWidget(title: 'X', size: 80));
      final size = tester.getSize(find.byType(TextAvatarWidget));
      expect(size.width, size.height);
      expect(size.width, greaterThan(40));
    });
  });

  group('RateCardWidget', () {
    testWidgets('shows reviewer, reviewee, stars, time and comment', (
      tester,
    ) async {
      await pump(tester, RateCardWidget(rate: _F.rate(id: 'r1', rate: 4)));

      expect(
        appTextOf(tester, '${TestKeys.pharmacyRateLabel}_r1'),
        'Sara Reviewer',
      );
      expect(
        appTextOf(tester, '${TestKeys.userRateLabel}_r1'),
        'for Dr Maryam',
      );
      expect(appTextOf(tester, '${TestKeys.rateDurationLabel}_r1'), '3 h ago');
      expect(
        appTextOf(tester, '${TestKeys.rateDescriptionLabel}_r1'),
        'Great and punctual pharmacist',
      );
      expect(find.text('★ ★ ★ ★'), findsOneWidget);
    });

    testWidgets('shows a different number of stars per rate', (tester) async {
      await pump(tester, RateCardWidget(rate: _F.rate(id: 'r1', rate: 2)));
      expect(find.text('★ ★'), findsOneWidget);
    });

    testWidgets('uses the shared image widget for the reviewer picture', (
      tester,
    ) async {
      await pump(tester, RateCardWidget(rate: _F.rate()));
      expect(find.byType(AppCachedImage), findsOneWidget);
    });

    testWidgets('blank names fall back to "Unnamed" and a blank reviewee', (
      tester,
    ) async {
      await pump(
        tester,
        RateCardWidget(
          rate: _F.rate(id: 'r1', reviewer: '', reviewee: null),
        ),
      );
      expect(appTextOf(tester, '${TestKeys.pharmacyRateLabel}_r1'), 'Unnamed');
      expect(appTextOf(tester, '${TestKeys.userRateLabel}_r1'), 'for ');
    });

    testWidgets('a missing date and comment render empty labels', (
      tester,
    ) async {
      await pump(
        tester,
        RateCardWidget(
          rate: _F.rate(id: 'r1', comment: null, createdAt: 'garbage'),
        ),
      );
      expect(appTextOf(tester, '${TestKeys.rateDurationLabel}_r1'), '');
      expect(appTextOf(tester, '${TestKeys.rateDescriptionLabel}_r1'), '');
    });

    testWidgets('very long names and comments do not overflow', (tester) async {
      final long = List.filled(30, 'Verylongword').join(' ');
      await pump(
        tester,
        RateCardWidget(
          rate: _F.rate(reviewer: long, reviewee: long, comment: long),
        ),
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('tapping the card opens the review through the cubit', (
      tester,
    ) async {
      final rate = _F.rate(id: 'r1');
      await pump(tester, RateCardWidget(rate: rate));

      await tester.tap(find.byKey(const Key('${TestKeys.rateCardItem}_r1')));

      verify(() => cubit.openRateDetails(rate)).called(1);
    });
  });

  group('RateTabsWidget', () {
    testWidgets('renders the five chips with their counts', (tester) async {
      await pump(
        tester,
        RateTabsWidget(state: RateState(isLoading: false, rates: _F.rates)),
      );

      expect(find.text('All (5)'), findsOneWidget);
      expect(find.text('5★ (1)'), findsOneWidget);
      expect(find.text('4★ (1)'), findsOneWidget);
      expect(find.text('3★ (1)'), findsOneWidget);
      expect(find.text('1-2★ (2)'), findsOneWidget);
    });

    testWidgets('tapping each chip reports its bucket', (tester) async {
      await pump(
        tester,
        RateTabsWidget(state: RateState(isLoading: false, rates: _F.rates)),
      );

      for (final filter in RateRatingFilter.values) {
        await tester.tap(
          find.byKey(Key('${TestKeys.rateFilterTab}_${filter.name}')),
        );
        verify(() => cubit.selectFilter(filter)).called(1);
      }
    });
  });

  group('RateListWidget', () {
    testWidgets('shows summary, chips and the filtered cards', (tester) async {
      await pump(
        tester,
        RateListWidget(
          state: RateState(
            isLoading: false,
            rates: _F.rates,
            selectedFilter: RateRatingFilter.five,
          ),
        ),
      );

      expect(
        appTextOf(tester, TestKeys.numberOfPending),
        '5 reviews waiting for approval',
      );
      expect(find.byType(RateTabsWidget), findsOneWidget);
      expect(find.byType(RateCardWidget), findsOneWidget);
    });

    testWidgets('shows the empty message when the bucket is empty', (
      tester,
    ) async {
      await pump(
        tester,
        const RateListWidget(state: RateState(isLoading: false)),
      );
      expect(appTextOf(tester, TestKeys.rateEmptyState), 'No reviews found');
    });
  });

  group('RateListSkeletonWidget', () {
    testWidgets('renders dummy cards under a shimmer', (tester) async {
      await pump(tester, const RateListSkeletonWidget());

      expect(find.byType(RateCardWidget), findsWidgets);
      expect(
        tester.widgetList<AppSkeleton>(find.byType(AppSkeleton)).first.enabled,
        true,
      );
    });
  });
}
