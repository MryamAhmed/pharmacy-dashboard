/// Cubit tests for `RateCubit` (pending ratings tab): lazy/idempotent load,
/// retry after a failed first load, pull-to-refresh, star filtering and
/// counts, and opening a review's details (double-tap guard, local removal
/// after a delete).
library;

import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pharmacy_app/core/enums/rate_rating_filter.dart';
import 'package:pharmacy_app/core/router/app_routes.dart';
import 'package:pharmacy_app/features/home/domain/entities/rate_entity.dart';
import 'package:pharmacy_app/features/home/presentation/rate_modules_tab/rate/cubit/rate_cubit.dart';
import 'package:pharmacy_app/features/home/presentation/rate_modules_tab/rate/cubit/rate_state.dart';
import 'package:pharmacy_app/shared/domain/entities/app_error.dart';

import '../../../../../../helpers/fixtures/home_presentation_fixtures.dart';
import '../../../../../../helpers/mocks/home_presentation_mocks.dart';

typedef _F = HomePresentationFixtures;

void main() {
  late MockGetRatesUseCase useCase;
  late MockHomeGoRouter router;

  setUp(() {
    useCase = MockGetRatesUseCase();
    router = MockHomeGoRouter();
  });

  RateCubit build() => RateCubit(useCase, router);

  /// Stubs `pushNamed<bool>` to resolve with [result].
  void stubPush(bool? result) {
    when(
      () => router.pushNamed<bool>(any(), extra: any(named: 'extra')),
    ).thenAnswer((_) async => result);
  }

  test('initial state is loading, empty, on the All filter', () {
    final state = build().state;
    expect(state.isLoading, true);
    expect(state.isRefreshing, false);
    expect(state.rates, isEmpty);
    expect(state.selectedFilter, RateRatingFilter.all);
    expect(state.error, isNull);
    expect(state.refreshError, isNull);
  });

  group('load', () {
    blocTest<RateCubit, RateState>(
      'load emits the rates and stops loading',
      build: () {
        when(() => useCase()).thenAnswer((_) async => Right(_F.rates));
        return build();
      },
      act: (c) => c.load(),
      expect: () => [
        isA<RateState>()
            .having((s) => s.isLoading, 'isLoading', false)
            .having((s) => s.rates.length, 'rates', 5),
      ],
    );

    blocTest<RateCubit, RateState>(
      'load failure emits the error and stops loading',
      build: () {
        when(() => useCase()).thenAnswer((_) async => const Left(_F.error));
        return build();
      },
      act: (c) => c.load(),
      expect: () => [
        isA<RateState>()
            .having((s) => s.isLoading, 'isLoading', false)
            .having((s) => s.error, 'error', _F.error)
            .having((s) => s.rates, 'rates', isEmpty),
      ],
    );

    blocTest<RateCubit, RateState>(
      'load is idempotent once it succeeded',
      build: () {
        when(() => useCase()).thenAnswer((_) async => Right(_F.rates));
        return build();
      },
      act: (c) async {
        await c.load();
        await c.load();
      },
      verify: (_) => verify(() => useCase()).called(1),
    );

    blocTest<RateCubit, RateState>(
      'a failed first load can be retried by calling load again',
      build: () {
        when(() => useCase()).thenAnswer((_) async => const Left(_F.error));
        return build();
      },
      act: (c) async {
        await c.load();
        await c.load();
      },
      expect: () => [
        isA<RateState>().having((s) => s.error, 'error', _F.error),
      ],
      verify: (_) => verify(() => useCase()).called(2),
    );

    blocTest<RateCubit, RateState>(
      'the retry clears the error and fills the list',
      build: () {
        var calls = 0;
        when(() => useCase()).thenAnswer(
          (_) async => calls++ == 0 ? const Left(_F.error) : Right(_F.rates),
        );
        return build();
      },
      act: (c) async {
        await c.load();
        await c.load();
      },
      verify: (c) {
        expect(c.state.error, isNull);
        expect(c.state.rates.length, 5);
      },
    );

    test('a response arriving after the cubit closed is ignored', () async {
      final pending = Completer<Either<AppError, List<RateEntity>>>();
      when(() => useCase()).thenAnswer((_) => pending.future);
      final cubit = build();
      final emitted = <RateState>[];
      final sub = cubit.stream.listen(emitted.add);

      final loading = cubit.load();
      await cubit.close();
      pending.complete(Right(_F.rates));
      await loading; // must not throw "emit after close"

      expect(emitted, isEmpty);
      await sub.cancel();
    });
  });

  group('refresh', () {
    final seeded = RateState(isLoading: false, rates: [_F.rate(id: 'old')]);

    blocTest<RateCubit, RateState>(
      'refresh success toggles isRefreshing and replaces the data',
      build: () {
        when(() => useCase()).thenAnswer((_) async => Right(_F.rates));
        return build();
      },
      seed: () => seeded,
      act: (c) => c.refresh(),
      expect: () => [
        isA<RateState>().having((s) => s.isRefreshing, 'refreshing', true),
        isA<RateState>().having((s) => s.rates.length, 'rates', 5),
        isA<RateState>().having((s) => s.isRefreshing, 'refreshing', false),
      ],
    );

    blocTest<RateCubit, RateState>(
      'refresh failure keeps the old data and reports refreshError',
      build: () {
        var calls = 0;
        when(() => useCase()).thenAnswer(
          (_) async => calls++ == 0 ? Right([_F.rate()]) : const Left(_F.error),
        );
        return build();
      },
      act: (c) async {
        await c.load();
        await c.refresh();
      },
      skip: 1, // the initial load emission
      expect: () => [
        isA<RateState>().having((s) => s.isRefreshing, 'refreshing', true),
        isA<RateState>().having((s) => s.error, 'error', _F.error),
        isA<RateState>()
            .having((s) => s.refreshError, 'refreshError', _F.error)
            .having((s) => s.error, 'error', isNull)
            .having((s) => s.rates.length, 'old data kept', 1),
        isA<RateState>().having((s) => s.isRefreshing, 'refreshing', false),
      ],
    );

    blocTest<RateCubit, RateState>(
      'refresh failure with no data keeps `error` (error view stays)',
      build: () {
        when(() => useCase()).thenAnswer((_) async => const Left(_F.error));
        return build();
      },
      act: (c) async {
        await c.load();
        await c.refresh();
      },
      verify: (c) {
        expect(c.state.error, _F.error);
        expect(c.state.refreshError, isNull);
        expect(c.state.isRefreshing, false);
      },
    );
  });

  group('selectFilter', () {
    blocTest<RateCubit, RateState>(
      'highlights the chosen star bucket',
      build: build,
      seed: () => RateState(isLoading: false, rates: _F.rates),
      act: (c) => c.selectFilter(RateRatingFilter.five),
      expect: () => [
        isA<RateState>()
            .having((s) => s.selectedFilter, 'filter', RateRatingFilter.five)
            .having((s) => s.filteredRates.map((r) => r.id), 'visible', ['r5']),
      ],
    );

    blocTest<RateCubit, RateState>(
      'selecting the same filter again emits nothing',
      build: build,
      seed: () => RateState(isLoading: false, rates: _F.rates),
      act: (c) => c.selectFilter(RateRatingFilter.all),
      expect: () => <RateState>[],
    );
  });

  group('state getters', () {
    final state = RateState(isLoading: false, rates: _F.rates);

    test('pendingRates is the whole loaded list', () {
      expect(state.pendingRates.length, 5);
    });

    test('filteredRates follows the selected bucket', () {
      expect(state.filteredRates.length, 5);
      expect(
        state
            .copyWith(selectedFilter: RateRatingFilter.oneOrTwo)
            .filteredRates
            .map((r) => r.id),
        ['r2', 'r1'],
      );
      expect(
        state
            .copyWith(selectedFilter: RateRatingFilter.three)
            .filteredRates
            .map((r) => r.id),
        ['r3'],
      );
      expect(
        state
            .copyWith(selectedFilter: RateRatingFilter.four)
            .filteredRates
            .map((r) => r.id),
        ['r4'],
      );
    });

    test('countFor counts each bucket independently of the selection', () {
      expect(state.countFor(RateRatingFilter.all), 5);
      expect(state.countFor(RateRatingFilter.five), 1);
      expect(state.countFor(RateRatingFilter.oneOrTwo), 2);
      expect(
        state
            .copyWith(selectedFilter: RateRatingFilter.five)
            .countFor(RateRatingFilter.four),
        1,
      );
    });

    test('a review with no rate counts as 0 stars (only under All)', () {
      final noRate = RateState(rates: [_F.rate(id: 'x', rate: null)]);
      expect(noRate.countFor(RateRatingFilter.all), 1);
      expect(noRate.countFor(RateRatingFilter.oneOrTwo), 0);
    });

    test('empty state has zero counts and no visible reviews', () {
      const empty = RateState();
      expect(empty.filteredRates, isEmpty);
      for (final filter in RateRatingFilter.values) {
        expect(empty.countFor(filter), 0);
      }
    });
  });

  group('openRateDetails', () {
    final rates = _F.rates;

    blocTest<RateCubit, RateState>(
      'pushes the details route with the review as `extra`',
      build: () {
        stubPush(null);
        return build();
      },
      seed: () => RateState(isLoading: false, rates: rates),
      act: (c) => c.openRateDetails(rates.first),
      expect: () => <RateState>[],
      verify: (_) => verify(
        () => router.pushNamed<bool>(
          AppRouteNames.rateDetails,
          extra: rates.first,
        ),
      ).called(1),
    );

    blocTest<RateCubit, RateState>(
      'a deleted review is removed locally without refetching',
      build: () {
        stubPush(true);
        return build();
      },
      seed: () => RateState(isLoading: false, rates: rates),
      act: (c) => c.openRateDetails(rates.first),
      expect: () => [
        isA<RateState>().having(
          (s) => s.rates.map((r) => r.id).toList(),
          'ids',
          ['r4', 'r3', 'r2', 'r1'],
        ),
      ],
      verify: (_) => verifyNever(() => useCase()),
    );

    blocTest<RateCubit, RateState>(
      'popping with false keeps the review',
      build: () {
        stubPush(false);
        return build();
      },
      seed: () => RateState(isLoading: false, rates: rates),
      act: (c) => c.openRateDetails(rates.first),
      expect: () => <RateState>[],
    );

    test('a fast double tap pushes the details screen only once', () async {
      final result = Completer<bool?>();
      when(
        () => router.pushNamed<bool>(any(), extra: any(named: 'extra')),
      ).thenAnswer((_) => result.future);
      final cubit = build();

      final first = cubit.openRateDetails(rates.first);
      final second = cubit.openRateDetails(rates.first);
      result.complete(false);
      await Future.wait([first, second]);

      verify(
        () => router.pushNamed<bool>(any(), extra: any(named: 'extra')),
      ).called(1);
      await cubit.close();
    });

    test('the guard is released after the details screen closes', () async {
      stubPush(false);
      final cubit = build();

      await cubit.openRateDetails(rates.first);
      await cubit.openRateDetails(rates.first);

      verify(
        () => router.pushNamed<bool>(any(), extra: any(named: 'extra')),
      ).called(2);
      await cubit.close();
    });
  });
}
