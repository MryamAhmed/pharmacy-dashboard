/// Widget tests for `RateScreen` (pending ratings tab): skeleton, error view
/// + Retry, populated list with counted filter chips, filtering, empty
/// state, opening a review, refresh shimmer / SnackBar, plus real-cubit
/// flows for chip filtering and recovery after a failed load.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pharmacy_app/core/constants/test_keys.dart';
import 'package:pharmacy_app/core/enums/rate_rating_filter.dart';
import 'package:pharmacy_app/features/home/domain/entities/rate_entity.dart';
import 'package:pharmacy_app/features/home/presentation/rate_modules_tab/rate/cubit/rate_cubit.dart';
import 'package:pharmacy_app/features/home/presentation/rate_modules_tab/rate/cubit/rate_state.dart';
import 'package:pharmacy_app/features/home/presentation/rate_modules_tab/rate/screens/rate_screen.dart';
import 'package:pharmacy_app/features/home/presentation/rate_modules_tab/rate/widgets/rate_card_widget.dart';
import 'package:pharmacy_app/features/home/presentation/rate_modules_tab/rate/widgets/rate_list_skeleton_widget.dart';
import 'package:pharmacy_app/shared/presentation/widgets/app_error_view.dart';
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
    when(() => cubit.refresh()).thenAnswer((_) async {});
    when(() => cubit.selectFilter(any())).thenReturn(null);
    when(() => cubit.openRateDetails(any())).thenAnswer((_) async {});
  });

  Future<void> pumpScreen(
    WidgetTester tester,
    RateState state, {
    Stream<RateState>? stream,
    RateCubit? override,
  }) async {
    useTallPhone(tester);
    if (override == null) stubCubit(cubit, state, stream: stream);
    await tester.pumpWidget(
      homeHost(
        const RateScreen(key: Key(TestKeys.ratePage)),
        providers: [BlocProvider<RateCubit>.value(value: override ?? cubit)],
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));
  }

  RateState loaded({
    List<RateEntity>? rates,
    RateRatingFilter filter = RateRatingFilter.all,
    bool refreshing = false,
  }) => RateState(
    isLoading: false,
    rates: rates ?? _F.rates,
    selectedFilter: filter,
    isRefreshing: refreshing,
  );

  Finder chip(RateRatingFilter f) =>
      find.byKey(Key('${TestKeys.rateFilterTab}_${f.name}'));

  testWidgets('shows the "Pending Ratings" title', (tester) async {
    await pumpScreen(tester, loaded());
    expect(appTextOf(tester, TestKeys.appBarTitle), 'Pending Ratings');
  });

  group('loading', () {
    testWidgets('shows the list skeleton during the first load', (
      tester,
    ) async {
      await pumpScreen(tester, const RateState());

      expect(find.byType(RateListSkeletonWidget), findsOneWidget);
      expect(find.byType(AppErrorView), findsNothing);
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
        const RateState(isLoading: false, error: _F.error, isRefreshing: true),
      );
      expect(find.byType(RateListSkeletonWidget), findsOneWidget);
    });
  });

  group('error', () {
    testWidgets('first-load failure shows the error view and Retry works', (
      tester,
    ) async {
      await pumpScreen(
        tester,
        const RateState(isLoading: false, error: _F.error),
      );

      expect(find.byType(AppErrorView), findsOneWidget);
      expect(appTextOf(tester, TestKeys.errorViewMessage), 'Server exploded');

      await tester.tap(find.byKey(const Key(TestKeys.errorViewRetryButton)));
      await tester.pump();
      verify(() => cubit.refresh()).called(1);
    });
  });

  group('data', () {
    testWidgets('shows the pending count and a counted chip per bucket', (
      tester,
    ) async {
      await pumpScreen(tester, loaded());

      expect(
        appTextOf(tester, TestKeys.numberOfPending),
        '5 reviews waiting for approval',
      );
      expect(find.text('All (5)'), findsOneWidget);
      expect(find.text('5★ (1)'), findsOneWidget);
      expect(find.text('4★ (1)'), findsOneWidget);
      expect(find.text('3★ (1)'), findsOneWidget);
      expect(find.text('1-2★ (2)'), findsOneWidget);
      expect(find.byType(RateCardWidget), findsNWidgets(5));
    });

    testWidgets('uses the singular wording for exactly one review', (
      tester,
    ) async {
      await pumpScreen(tester, loaded(rates: [_F.rate()]));
      expect(
        appTextOf(tester, TestKeys.numberOfPending),
        '1 review waiting for approval',
      );
    });

    testWidgets('the selected bucket narrows the cards but not the counts', (
      tester,
    ) async {
      await pumpScreen(tester, loaded(filter: RateRatingFilter.oneOrTwo));

      expect(find.byType(RateCardWidget), findsNWidgets(2));
      expect(
        find.byKey(const Key('${TestKeys.rateCardItem}_r2')),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('${TestKeys.rateCardItem}_r1')),
        findsOneWidget,
      );
      expect(find.text('All (5)'), findsOneWidget);
    });

    testWidgets('a bucket without reviews shows the empty state', (
      tester,
    ) async {
      await pumpScreen(
        tester,
        loaded(rates: [_F.rate(rate: 5)], filter: RateRatingFilter.three),
      );
      expect(appTextOf(tester, TestKeys.rateEmptyState), 'No reviews found');
      expect(find.byType(RateCardWidget), findsNothing);
    });

    testWidgets('no reviews at all shows the empty state with zero counts', (
      tester,
    ) async {
      await pumpScreen(tester, loaded(rates: const []));
      expect(find.byKey(const Key(TestKeys.rateEmptyState)), findsOneWidget);
      expect(find.text('All (0)'), findsOneWidget);
    });

    testWidgets('tapping a chip calls selectFilter', (tester) async {
      await pumpScreen(tester, loaded());

      await tester.tap(chip(RateRatingFilter.four));

      verify(() => cubit.selectFilter(RateRatingFilter.four)).called(1);
    });

    testWidgets('tapping a card opens that review', (tester) async {
      await pumpScreen(tester, loaded());

      await tester.tap(find.byKey(const Key('${TestKeys.rateCardItem}_r4')));

      final opened =
          verify(() => cubit.openRateDetails(captureAny())).captured.single
              as RateEntity;
      expect(opened.id, 'r4');
    });

    testWidgets('shimmers the list while refreshing, keeping the cards', (
      tester,
    ) async {
      await pumpScreen(tester, loaded(refreshing: true));
      expect(
        tester.widget<AppSkeleton>(find.byType(AppSkeleton)).enabled,
        true,
      );
      expect(find.byType(RateCardWidget), findsNWidgets(5));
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

    testWidgets('a refresh failure shows a SnackBar and keeps the list', (
      tester,
    ) async {
      final controller = StreamController<RateState>();
      addTearDown(controller.close);
      await pumpScreen(tester, loaded(), stream: controller.stream);

      controller.add(loaded().copyWith(refreshError: _F.error));
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.byType(SnackBar), findsOneWidget);
      expect(find.text('Server exploded'), findsOneWidget);
      expect(find.byType(RateCardWidget), findsNWidgets(5));
    });
  });

  group('with the real cubit', () {
    late MockGetRatesUseCase useCase;
    late MockHomeGoRouter router;
    late RateCubit realCubit;

    setUp(() {
      useCase = MockGetRatesUseCase();
      router = MockHomeGoRouter();
      realCubit = RateCubit(useCase, router);
    });

    tearDown(() => realCubit.close());

    testWidgets('chips filter the list and All restores it', (tester) async {
      when(() => useCase()).thenAnswer((_) async => Right(_F.rates));
      await pumpScreen(tester, const RateState(), override: realCubit);
      await realCubit.load();
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.byType(RateCardWidget), findsNWidgets(5));

      await tester.tap(chip(RateRatingFilter.five));
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.byType(RateCardWidget), findsOneWidget);

      await tester.tap(chip(RateRatingFilter.all));
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.byType(RateCardWidget), findsNWidgets(5));
    });

    testWidgets('failed load → error view → Retry shows the cards', (
      tester,
    ) async {
      var calls = 0;
      when(() => useCase()).thenAnswer(
        (_) async => calls++ == 0 ? const Left(_F.error) : Right(_F.rates),
      );
      await pumpScreen(tester, const RateState(), override: realCubit);
      await realCubit.load();
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.byType(AppErrorView), findsOneWidget);

      await tester.tap(find.byKey(const Key(TestKeys.errorViewRetryButton)));
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.byType(AppErrorView), findsNothing);
      expect(find.byType(RateCardWidget), findsNWidgets(5));
    });

    testWidgets(
      'a deleted review disappears from the list after details pops true',
      (tester) async {
        when(() => useCase()).thenAnswer((_) async => Right(_F.rates));
        when(
          () => router.pushNamed<bool>(any(), extra: any(named: 'extra')),
        ).thenAnswer((_) async => true);
        await pumpScreen(tester, const RateState(), override: realCubit);
        await realCubit.load();
        await tester.pump(const Duration(milliseconds: 100));

        await tester.tap(find.byKey(const Key('${TestKeys.rateCardItem}_r5')));
        await tester.pump(const Duration(milliseconds: 100));
        await tester.pump(const Duration(milliseconds: 100));

        expect(
          find.byKey(const Key('${TestKeys.rateCardItem}_r5')),
          findsNothing,
        );
        expect(find.byType(RateCardWidget), findsNWidgets(4));
      },
    );
  });
}
