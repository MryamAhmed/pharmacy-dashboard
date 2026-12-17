/// Cubit tests for `HomeTabCubit`: the Home tab loads the dashboard counters
/// and the Recent Activity list together, is idempotent, can retry after a
/// failed first load, and keeps old data when a pull-to-refresh fails.
library;

import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pharmacy_app/features/home/domain/entities/home_summary_entity.dart';
import 'package:pharmacy_app/features/home/domain/entities/recent_activity_entity.dart';
import 'package:pharmacy_app/features/home/presentation/home_tab/cubit/home_tab_cubit.dart';
import 'package:pharmacy_app/features/home/presentation/home_tab/cubit/home_tab_state.dart';
import 'package:pharmacy_app/shared/domain/entities/app_error.dart';

import '../../../../../helpers/fixtures/home_presentation_fixtures.dart';
import '../../../../../helpers/mocks/home_presentation_mocks.dart';

typedef _F = HomePresentationFixtures;

void main() {
  late MockGetHomeSummaryUseCase summaryUseCase;
  late MockGetRecentActivitiesUseCase activitiesUseCase;

  setUp(() {
    summaryUseCase = MockGetHomeSummaryUseCase();
    activitiesUseCase = MockGetRecentActivitiesUseCase();
  });

  HomeTabCubit build() => HomeTabCubit(summaryUseCase, activitiesUseCase);

  /// Stubs both requests to succeed with fixture data.
  void stubSuccess({
    HomeSummaryEntity summary = _F.summary,
    List<RecentActivityEntity>? activities,
  }) {
    when(() => summaryUseCase()).thenAnswer((_) async => Right(summary));
    when(
      () => activitiesUseCase(),
    ).thenAnswer((_) async => Right(activities ?? _F.activities));
  }

  /// A loaded state to seed refresh tests with.
  HomeTabState loadedState() => const HomeTabState(
    isLoading: false,
    homeSummaryEntity: _F.summary,
    recentActivities: [
      RecentActivityEntity(userName: 'Old', activityType: 'Registered'),
    ],
    isActivitiesLoading: false,
  );

  group('initial state', () {
    test('starts loading with no data and no error', () {
      final state = build().state;
      expect(state.isLoading, true);
      expect(state.isActivitiesLoading, true);
      expect(state.isRefreshing, false);
      expect(state.homeSummaryEntity, isNull);
      expect(state.recentActivities, isEmpty);
      expect(state.error, isNull);
      expect(state.refreshError, isNull);
    });

    test('does not call any use case until load() runs', () {
      build();
      verifyNever(() => summaryUseCase());
      verifyNever(() => activitiesUseCase());
    });
  });

  group('load', () {
    blocTest<HomeTabCubit, HomeTabState>(
      'emits the counters first, then the activities',
      build: () {
        stubSuccess();
        return build();
      },
      act: (c) => c.load(),
      expect: () => [
        // Counters arrive first and stop the full-screen skeleton.
        isA<HomeTabState>()
            .having((s) => s.isLoading, 'isLoading', false)
            .having((s) => s.homeSummaryEntity, 'summary', _F.summary)
            .having((s) => s.isActivitiesLoading, 'activities loading', true),
        // Then the activity list replaces its own skeleton.
        isA<HomeTabState>()
            .having((s) => s.isActivitiesLoading, 'activities loading', false)
            .having((s) => s.recentActivities.length, 'activities', 4),
      ],
    );

    blocTest<HomeTabCubit, HomeTabState>(
      'starts both requests before awaiting either',
      build: () {
        final summary = Completer<Either<AppError, HomeSummaryEntity>>();
        when(() => summaryUseCase()).thenAnswer((_) => summary.future);
        when(
          () => activitiesUseCase(),
        ).thenAnswer((_) async => Right(_F.activities));
        return build();
      },
      act: (c) {
        c.load();
      },
      // Nothing is emitted yet, but the (slower) summary must not delay the
      // activities request from starting.
      verify: (_) {
        verify(() => summaryUseCase()).called(1);
        verify(() => activitiesUseCase()).called(1);
      },
    );

    blocTest<HomeTabCubit, HomeTabState>(
      'summary failure exposes the error but keeps the activities request',
      build: () {
        when(
          () => summaryUseCase(),
        ).thenAnswer((_) async => const Left(_F.error));
        when(
          () => activitiesUseCase(),
        ).thenAnswer((_) async => Right(_F.activities));
        return build();
      },
      act: (c) => c.load(),
      expect: () => [
        isA<HomeTabState>()
            .having((s) => s.isLoading, 'isLoading', false)
            .having((s) => s.error, 'error', _F.error)
            .having((s) => s.homeSummaryEntity, 'summary', isNull),
        isA<HomeTabState>()
            .having((s) => s.isActivitiesLoading, 'activities loading', false)
            .having((s) => s.recentActivities, 'activities', isNotEmpty),
      ],
    );

    blocTest<HomeTabCubit, HomeTabState>(
      'a failed activities request leaves the section empty, counters intact',
      build: () {
        when(
          () => summaryUseCase(),
        ).thenAnswer((_) async => const Right(_F.summary));
        when(
          () => activitiesUseCase(),
        ).thenAnswer((_) async => const Left(_F.error));
        return build();
      },
      act: (c) => c.load(),
      expect: () => [
        isA<HomeTabState>().having(
          (s) => s.homeSummaryEntity,
          'summary',
          _F.summary,
        ),
        isA<HomeTabState>()
            .having((s) => s.isActivitiesLoading, 'activities loading', false)
            .having((s) => s.recentActivities, 'activities', isEmpty)
            // The activity failure must never replace the counters.
            .having((s) => s.error, 'error', isNull)
            .having((s) => s.homeSummaryEntity, 'summary', _F.summary),
      ],
    );

    blocTest<HomeTabCubit, HomeTabState>(
      'is idempotent once it succeeded',
      build: () {
        stubSuccess();
        return build();
      },
      act: (c) async {
        await c.load();
        await c.load();
        await c.load();
      },
      verify: (_) {
        verify(() => summaryUseCase()).called(1);
        verify(() => activitiesUseCase()).called(1);
      },
    );

    blocTest<HomeTabCubit, HomeTabState>(
      'concurrent load() calls only start one fetch',
      build: () {
        stubSuccess();
        return build();
      },
      act: (c) => Future.wait([c.load(), c.load()]),
      verify: (_) => verify(() => summaryUseCase()).called(1),
    );

    blocTest<HomeTabCubit, HomeTabState>(
      'a failed first load can be retried by calling load again',
      build: () {
        var calls = 0;
        when(() => summaryUseCase()).thenAnswer(
          (_) async =>
              calls++ == 0 ? const Left(_F.error) : const Right(_F.summary),
        );
        when(
          () => activitiesUseCase(),
        ).thenAnswer((_) async => Right(_F.activities));
        return build();
      },
      act: (c) async {
        await c.load();
        await c.load();
      },
      verify: (c) {
        verify(() => summaryUseCase()).called(2);
        // The retry replaced the error with real data.
        expect(c.state.error, isNull);
        expect(c.state.homeSummaryEntity, _F.summary);
      },
    );

    test('a response arriving after the cubit closed is ignored', () async {
      final summary = Completer<Either<AppError, HomeSummaryEntity>>();
      when(() => summaryUseCase()).thenAnswer((_) => summary.future);
      when(
        () => activitiesUseCase(),
      ).thenAnswer((_) async => Right(_F.activities));
      final cubit = build();
      final emitted = <HomeTabState>[];
      final sub = cubit.stream.listen(emitted.add);

      final loading = cubit.load();
      // The user leaves the page while the request is still running.
      await cubit.close();
      summary.complete(const Right(_F.summary));
      await loading; // must not throw "emit after close"

      expect(emitted, isEmpty);
      await sub.cancel();
    });
  });

  group('refresh', () {
    blocTest<HomeTabCubit, HomeTabState>(
      'shimmers while refetching, then publishes the new data',
      build: () {
        stubSuccess(
          summary: _F.updatedSummary,
          activities: [
            const RecentActivityEntity(
              userName: 'New',
              activityType: 'JobPosted',
            ),
          ],
        );
        return build();
      },
      seed: loadedState,
      act: (c) => c.refresh(),
      expect: () => [
        isA<HomeTabState>().having((s) => s.isRefreshing, 'refreshing', true),
        isA<HomeTabState>().having(
          (s) => s.homeSummaryEntity,
          'summary',
          _F.updatedSummary,
        ),
        isA<HomeTabState>().having(
          (s) => s.recentActivities.single.userName,
          'activity',
          'New',
        ),
        isA<HomeTabState>()
            .having((s) => s.isRefreshing, 'refreshing', false)
            // A pull-to-refresh never resets the full-screen loading flag.
            .having((s) => s.isLoading, 'isLoading', false),
      ],
    );

    blocTest<HomeTabCubit, HomeTabState>(
      'failure with data on screen keeps the data and reports refreshError',
      build: () {
        when(
          () => summaryUseCase(),
        ).thenAnswer((_) async => const Left(_F.error));
        when(
          () => activitiesUseCase(),
        ).thenAnswer((_) async => Right(_F.activities));
        return build();
      },
      seed: loadedState,
      act: (c) => c.refresh(),
      expect: () => [
        isA<HomeTabState>().having((s) => s.isRefreshing, 'refreshing', true),
        // The request failed: error is set first...
        isA<HomeTabState>().having((s) => s.error, 'error', _F.error),
        // (activities of the same refresh)
        isA<HomeTabState>().having(
          (s) => s.recentActivities.length,
          'activities',
          4,
        ),
        // ...then moved to refreshError so the screen shows a SnackBar and
        // not the full-screen error view.
        isA<HomeTabState>()
            .having((s) => s.refreshError, 'refreshError', _F.error)
            .having((s) => s.error, 'error', isNull)
            .having((s) => s.homeSummaryEntity, 'old summary kept', _F.summary),
        isA<HomeTabState>().having((s) => s.isRefreshing, 'refreshing', false),
      ],
    );

    blocTest<HomeTabCubit, HomeTabState>(
      'failure with NO data keeps `error` so the screen shows the error view',
      build: () {
        when(
          () => summaryUseCase(),
        ).thenAnswer((_) async => const Left(_F.error));
        when(
          () => activitiesUseCase(),
        ).thenAnswer((_) async => const Left(_F.error));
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
        expect(c.state.homeSummaryEntity, isNull);
      },
    );

    blocTest<HomeTabCubit, HomeTabState>(
      'a second failed refresh reports a new refreshError (state is re-armed)',
      build: () {
        var calls = 0;
        when(() => summaryUseCase()).thenAnswer(
          (_) async =>
              calls++ == 0 ? const Left(_F.error) : const Left(_F.otherError),
        );
        when(
          () => activitiesUseCase(),
        ).thenAnswer((_) async => Right(_F.activities));
        return build();
      },
      seed: loadedState,
      act: (c) async {
        await c.refresh();
        await c.refresh();
      },
      verify: (c) {
        // refreshError is cleared at the start of each refresh, so the
        // second failure is a fresh transition the screen can listen to.
        expect(c.state.refreshError, _F.otherError);
      },
    );
  });
}
