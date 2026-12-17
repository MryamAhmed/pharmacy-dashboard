/// Cubit tests for `DoctorsCubit` (Users tab): lazy/idempotent load, retry
/// after a failed first load, pull-to-refresh, search filtering, and opening
/// a doctor's details (including the double-tap guard and the optimistic
/// removal after a delete).
library;

import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pharmacy_app/core/router/app_routes.dart';
import 'package:pharmacy_app/features/home/domain/entities/doctor_entity.dart';
import 'package:pharmacy_app/features/home/presentation/doctors_tab/doctors/cubit/doctors_cubit.dart';
import 'package:pharmacy_app/features/home/presentation/doctors_tab/doctors/cubit/doctors_state.dart';
import 'package:pharmacy_app/shared/domain/entities/app_error.dart';

import '../../../../../../helpers/fixtures/home_presentation_fixtures.dart';
import '../../../../../../helpers/mocks/home_presentation_mocks.dart';

typedef _F = HomePresentationFixtures;

void main() {
  late MockGetDoctorsUseCase useCase;
  late MockHomeGoRouter router;

  setUp(() {
    useCase = MockGetDoctorsUseCase();
    router = MockHomeGoRouter();
  });

  DoctorsCubit build() => DoctorsCubit(useCase, router);

  /// Stubs `pushNamed<bool>` to resolve with [result].
  void stubPush(bool? result) {
    when(
      () => router.pushNamed<bool>(any(), extra: any(named: 'extra')),
    ).thenAnswer((_) async => result);
  }

  group('initial state', () {
    test('starts loading with an empty list and no query', () {
      final state = build().state;
      expect(state.isLoading, true);
      expect(state.isRefreshing, false);
      expect(state.doctors, isEmpty);
      expect(state.query, '');
      expect(state.error, isNull);
      expect(state.refreshError, isNull);
    });
  });

  group('load', () {
    blocTest<DoctorsCubit, DoctorsState>(
      'emits the doctors and stops loading',
      build: () {
        when(() => useCase()).thenAnswer((_) async => Right(_F.doctors));
        return build();
      },
      act: (c) => c.load(),
      expect: () => [
        isA<DoctorsState>()
            .having((s) => s.isLoading, 'isLoading', false)
            .having((s) => s.doctors.length, 'doctors', 3)
            .having((s) => s.error, 'error', isNull),
      ],
    );

    blocTest<DoctorsCubit, DoctorsState>(
      'failure emits the error and stops loading',
      build: () {
        when(() => useCase()).thenAnswer((_) async => const Left(_F.error));
        return build();
      },
      act: (c) => c.load(),
      expect: () => [
        isA<DoctorsState>()
            .having((s) => s.isLoading, 'isLoading', false)
            .having((s) => s.error, 'error', _F.error)
            .having((s) => s.doctors, 'doctors', isEmpty),
      ],
    );

    blocTest<DoctorsCubit, DoctorsState>(
      'is idempotent once it succeeded',
      build: () {
        when(() => useCase()).thenAnswer((_) async => Right(_F.doctors));
        return build();
      },
      act: (c) async {
        await c.load();
        await c.load();
      },
      verify: (_) => verify(() => useCase()).called(1),
    );

    blocTest<DoctorsCubit, DoctorsState>(
      'a failed first load can be retried by calling load again',
      build: () {
        var calls = 0;
        when(() => useCase()).thenAnswer(
          (_) async => calls++ == 0 ? const Left(_F.error) : Right(_F.doctors),
        );
        return build();
      },
      act: (c) async {
        await c.load();
        await c.load();
      },
      expect: () => [
        isA<DoctorsState>().having((s) => s.error, 'error', _F.error),
        // The retry clears the error and fills the list.
        isA<DoctorsState>()
            .having((s) => s.error, 'error', isNull)
            .having((s) => s.doctors.length, 'doctors', 3),
      ],
      verify: (_) => verify(() => useCase()).called(2),
    );

    test('a response arriving after the cubit closed is ignored', () async {
      final pending = Completer<Either<AppError, List<DoctorEntity>>>();
      when(() => useCase()).thenAnswer((_) => pending.future);
      final cubit = build();
      final emitted = <DoctorsState>[];
      final sub = cubit.stream.listen(emitted.add);

      final loading = cubit.load();
      await cubit.close();
      pending.complete(Right(_F.doctors));
      await loading; // must not throw "emit after close"

      expect(emitted, isEmpty);
      await sub.cancel();
    });
  });

  group('refresh', () {
    final seeded = DoctorsState(
      isLoading: false,
      doctors: [_F.doctor(id: 'old')],
    );

    blocTest<DoctorsCubit, DoctorsState>(
      'toggles isRefreshing around the refetch and replaces the data',
      build: () {
        when(() => useCase()).thenAnswer((_) async => Right(_F.doctors));
        return build();
      },
      seed: () => seeded,
      act: (c) => c.refresh(),
      expect: () => [
        isA<DoctorsState>().having((s) => s.isRefreshing, 'refreshing', true),
        isA<DoctorsState>().having((s) => s.doctors.length, 'doctors', 3),
        isA<DoctorsState>()
            .having((s) => s.isRefreshing, 'refreshing', false)
            .having((s) => s.isLoading, 'isLoading', false),
      ],
    );

    blocTest<DoctorsCubit, DoctorsState>(
      'failure keeps the old data and reports refreshError',
      build: () {
        when(() => useCase()).thenAnswer((_) async => const Left(_F.error));
        return build();
      },
      seed: () => seeded,
      act: (c) => c.refresh(),
      expect: () => [
        isA<DoctorsState>().having((s) => s.isRefreshing, 'refreshing', true),
        isA<DoctorsState>().having((s) => s.error, 'error', _F.error),
        isA<DoctorsState>()
            .having((s) => s.refreshError, 'refreshError', _F.error)
            .having((s) => s.error, 'error', isNull)
            .having((s) => s.doctors.single.id, 'old data kept', 'old'),
        isA<DoctorsState>().having((s) => s.isRefreshing, 'refreshing', false),
      ],
    );

    blocTest<DoctorsCubit, DoctorsState>(
      'failure with no data keeps `error` (screen shows the error view)',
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

    blocTest<DoctorsCubit, DoctorsState>(
      'retry from the error view (refresh) recovers once the server is back',
      build: () {
        var calls = 0;
        when(() => useCase()).thenAnswer(
          (_) async => calls++ == 0 ? const Left(_F.error) : Right(_F.doctors),
        );
        return build();
      },
      act: (c) async {
        await c.load();
        await c.refresh();
      },
      verify: (c) {
        expect(c.state.error, isNull);
        expect(c.state.doctors.length, 3);
      },
    );
  });

  group('search', () {
    blocTest<DoctorsCubit, DoctorsState>(
      'stores the query and narrows visibleDoctors by name',
      build: build,
      seed: () => DoctorsState(isLoading: false, doctors: _F.doctors),
      act: (c) => c.search('aya'),
      expect: () => [
        isA<DoctorsState>().having((s) => s.query, 'query', 'aya'),
      ],
      verify: (c) {
        expect(c.state.visibleDoctors.map((d) => d.id), ['d2']);
        // The total count shown in the header ignores the query.
        expect(c.state.doctors.length, 3);
      },
    );

    blocTest<DoctorsCubit, DoctorsState>(
      'clearing the query restores the whole list',
      build: build,
      seed: () =>
          DoctorsState(isLoading: false, doctors: _F.doctors, query: 'aya'),
      act: (c) => c.search(''),
      verify: (c) => expect(c.state.visibleDoctors.length, 3),
    );
  });

  group('state getters', () {
    test('visibleDoctors is case-insensitive and trims the query', () {
      final state = DoctorsState(doctors: _F.doctors, query: '  MARYAM ');
      expect(state.visibleDoctors.map((d) => d.id), ['d1']);
    });

    test('visibleDoctors returns everything for a blank query', () {
      final state = DoctorsState(doctors: _F.doctors, query: '   ');
      expect(state.visibleDoctors.length, 3);
    });

    test('doctors without a username never match a query', () {
      const state = DoctorsState(
        doctors: [
          DoctorEntity(id: 'x'),
          DoctorEntity(id: 'y', username: 'Yara'),
        ],
        query: 'y',
      );
      expect(state.visibleDoctors.map((d) => d.id), ['y']);
    });

    test('no match gives an empty list', () {
      final state = DoctorsState(doctors: _F.doctors, query: 'zzz');
      expect(state.visibleDoctors, isEmpty);
    });
  });

  group('openDoctorDetails', () {
    final doctors = _F.doctors;

    blocTest<DoctorsCubit, DoctorsState>(
      'pushes the details route with the doctor as `extra`',
      build: () {
        stubPush(null);
        return build();
      },
      seed: () => DoctorsState(isLoading: false, doctors: doctors),
      act: (c) => c.openDoctorDetails(doctors.first),
      verify: (_) => verify(
        () => router.pushNamed<bool>(
          AppRouteNames.doctorDetails,
          extra: doctors.first,
        ),
      ).called(1),
      // Backing out without deleting changes nothing.
      expect: () => <DoctorsState>[],
    );

    blocTest<DoctorsCubit, DoctorsState>(
      'popping with false changes nothing and does not refetch',
      build: () {
        stubPush(false);
        return build();
      },
      seed: () => DoctorsState(isLoading: false, doctors: doctors),
      act: (c) => c.openDoctorDetails(doctors.first),
      expect: () => <DoctorsState>[],
      verify: (_) => verifyNever(() => useCase()),
    );

    blocTest<DoctorsCubit, DoctorsState>(
      'after a delete the doctor disappears at once, then the list is refetched',
      build: () {
        stubPush(true);
        // The server's list differs from the local one so the refetch is
        // visible as a second emission.
        when(() => useCase()).thenAnswer(
          (_) async => Right([doctors[1], doctors[2], _F.doctor(id: 'd9')]),
        );
        return build();
      },
      seed: () => DoctorsState(isLoading: false, doctors: doctors),
      act: (c) => c.openDoctorDetails(doctors.first),
      expect: () => [
        // Optimistic removal: no waiting for the slow server.
        isA<DoctorsState>().having(
          (s) => s.doctors.map((d) => d.id).toList(),
          'ids',
          ['d2', 'd3'],
        ),
        // Background refetch brings the list back in sync.
        isA<DoctorsState>().having(
          (s) => s.doctors.map((d) => d.id).toList(),
          'ids',
          ['d2', 'd3', 'd9'],
        ),
      ],
      verify: (_) => verify(() => useCase()).called(1),
    );

    test('a fast double tap pushes the details screen only once', () async {
      final result = Completer<bool?>();
      when(
        () => router.pushNamed<bool>(any(), extra: any(named: 'extra')),
      ).thenAnswer((_) => result.future);
      final cubit = build();

      final first = cubit.openDoctorDetails(doctors.first);
      final second = cubit.openDoctorDetails(doctors.first);
      result.complete(false);
      await Future.wait([first, second]);

      verify(
        () => router.pushNamed<bool>(any(), extra: any(named: 'extra')),
      ).called(1);
      await cubit.close();
    });

    test('the guard is released once the details screen is closed', () async {
      stubPush(false);
      final cubit = build();

      await cubit.openDoctorDetails(doctors.first);
      await cubit.openDoctorDetails(doctors.first);

      verify(
        () => router.pushNamed<bool>(any(), extra: any(named: 'extra')),
      ).called(2);
      await cubit.close();
    });

    test('closing the cubit while details is open emits nothing', () async {
      final result = Completer<bool?>();
      when(
        () => router.pushNamed<bool>(any(), extra: any(named: 'extra')),
      ).thenAnswer((_) => result.future);
      final cubit = build();
      final emitted = <DoctorsState>[];
      final sub = cubit.stream.listen(emitted.add);

      final opening = cubit.openDoctorDetails(doctors.first);
      await cubit.close();
      result.complete(true);
      await opening;

      expect(emitted, isEmpty);
      verifyNever(() => useCase());
      await sub.cancel();
    });
  });
}
