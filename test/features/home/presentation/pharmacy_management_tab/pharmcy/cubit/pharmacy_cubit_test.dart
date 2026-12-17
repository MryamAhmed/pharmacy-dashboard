/// Cubit tests for `PharmacyCubit` (Pharmacy Management tab): lazy load,
/// retry, thrown exceptions, pull-to-refresh, status chips + search, the
/// Verify tap (including the done-mark bookkeeping), and opening details.
library;

import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pharmacy_app/core/enums/pharmacy_filter.dart';
import 'package:pharmacy_app/core/router/app_routes.dart';
import 'package:pharmacy_app/features/home/domain/entities/pharmacy_entity.dart';
import 'package:pharmacy_app/features/home/presentation/pharmacy_management_tab/pharmcy/cubit/pharmacy_cubit.dart';
import 'package:pharmacy_app/features/home/presentation/pharmacy_management_tab/pharmcy/cubit/pharmacy_states.dart';
import 'package:pharmacy_app/shared/domain/entities/app_error.dart';

import '../../../../../../helpers/fixtures/home_presentation_fixtures.dart';
import '../../../../../../helpers/mocks/home_presentation_mocks.dart';

typedef _F = HomePresentationFixtures;

void main() {
  late MockPharmacyUseCase getUseCase;
  late MockVerifyPharmacyUseCase verifyUseCase;
  late MockHomeGoRouter router;

  setUp(() {
    getUseCase = MockPharmacyUseCase();
    verifyUseCase = MockVerifyPharmacyUseCase();
    router = MockHomeGoRouter();
  });

  PharmacyCubit build() => PharmacyCubit(getUseCase, verifyUseCase, router);

  /// Stubs `pushNamed<bool>` to resolve with [result].
  void stubPush(bool? result) {
    when(
      () => router.pushNamed<bool>(any(), extra: any(named: 'extra')),
    ).thenAnswer((_) async => result);
  }

  PharmacyState loaded({
    List<PharmacyEntity>? pharmacies,
    Set<String> verifiedIds = const {},
  }) => PharmacyState(
    isLoading: false,
    pharmacies: pharmacies ?? _F.pharmacies,
    verifiedIds: verifiedIds,
  );

  group('initial state', () {
    test('is loading, empty, on the All chip with no query', () {
      final state = build().state;
      expect(state.isLoading, true);
      expect(state.isRefreshing, false);
      expect(state.pharmacies, isEmpty);
      expect(state.selectedFilter, PharmacyFilter.all);
      expect(state.query, '');
      expect(state.error, isNull);
      expect(state.verifyingId, isNull);
      expect(state.actionError, isNull);
      expect(state.verifiedIds, isEmpty);
    });
  });

  group('load', () {
    blocTest<PharmacyCubit, PharmacyState>(
      'emits the pharmacies and stops loading',
      build: () {
        when(() => getUseCase()).thenAnswer((_) async => Right(_F.pharmacies));
        return build();
      },
      act: (c) => c.load(),
      expect: () => [
        isA<PharmacyState>()
            .having((s) => s.isLoading, 'isLoading', false)
            .having((s) => s.pharmacies.length, 'pharmacies', 3)
            .having((s) => s.error, 'error', isNull),
      ],
    );

    blocTest<PharmacyCubit, PharmacyState>(
      'failure emits the error and stops loading',
      build: () {
        when(() => getUseCase()).thenAnswer((_) async => const Left(_F.error));
        return build();
      },
      act: (c) => c.load(),
      expect: () => [
        isA<PharmacyState>()
            .having((s) => s.isLoading, 'isLoading', false)
            .having((s) => s.error, 'error', _F.error),
      ],
    );

    blocTest<PharmacyCubit, PharmacyState>(
      'an exception thrown by the use case becomes an error state',
      build: () {
        when(() => getUseCase()).thenThrow(StateError('parse failure'));
        return build();
      },
      act: (c) => c.load(),
      expect: () => [
        isA<PharmacyState>()
            .having((s) => s.isLoading, 'isLoading', false)
            .having(
              (s) => s.error?.message,
              'message',
              contains('parse failure'),
            ),
      ],
    );

    blocTest<PharmacyCubit, PharmacyState>(
      'is idempotent once it succeeded',
      build: () {
        when(() => getUseCase()).thenAnswer((_) async => Right(_F.pharmacies));
        return build();
      },
      act: (c) async {
        await c.load();
        await c.load();
      },
      verify: (_) => verify(() => getUseCase()).called(1),
    );

    blocTest<PharmacyCubit, PharmacyState>(
      'a failed first load can be retried by calling load again',
      build: () {
        var calls = 0;
        when(() => getUseCase()).thenAnswer(
          (_) async =>
              calls++ == 0 ? const Left(_F.error) : Right(_F.pharmacies),
        );
        return build();
      },
      act: (c) async {
        await c.load();
        await c.load();
      },
      expect: () => [
        isA<PharmacyState>().having((s) => s.error, 'error', _F.error),
        isA<PharmacyState>()
            .having((s) => s.error, 'error', isNull)
            .having((s) => s.pharmacies.length, 'pharmacies', 3),
      ],
      verify: (_) => verify(() => getUseCase()).called(2),
    );

    blocTest<PharmacyCubit, PharmacyState>(
      'a thrown exception on first load can also be retried',
      build: () {
        var calls = 0;
        when(() => getUseCase()).thenAnswer((_) async {
          if (calls++ == 0) throw StateError('boom');
          return Right(_F.pharmacies);
        });
        return build();
      },
      act: (c) async {
        await c.load();
        await c.load();
      },
      verify: (c) {
        expect(c.state.error, isNull);
        expect(c.state.pharmacies.length, 3);
      },
    );

    test('a response arriving after the cubit closed is ignored', () async {
      final pending = Completer<Either<AppError, List<PharmacyEntity>>>();
      when(() => getUseCase()).thenAnswer((_) => pending.future);
      final cubit = build();
      final emitted = <PharmacyState>[];
      final sub = cubit.stream.listen(emitted.add);

      final loading = cubit.load();
      await cubit.close();
      pending.complete(Right(_F.pharmacies));
      await loading; // must not throw "emit after close"

      expect(emitted, isEmpty);
      await sub.cancel();
    });
  });

  group('refresh', () {
    blocTest<PharmacyCubit, PharmacyState>(
      'toggles isRefreshing around the refetch and replaces the data',
      build: () {
        when(() => getUseCase()).thenAnswer(
          (_) async => Right([_F.pharmacy(id: 'n1'), _F.pharmacy(id: 'n2')]),
        );
        return build();
      },
      seed: () => loaded(),
      act: (c) => c.refresh(),
      expect: () => [
        isA<PharmacyState>().having((s) => s.isRefreshing, 'refreshing', true),
        isA<PharmacyState>().having(
          (s) => s.pharmacies.length,
          'pharmacies',
          2,
        ),
        isA<PharmacyState>().having((s) => s.isRefreshing, 'refreshing', false),
      ],
    );

    blocTest<PharmacyCubit, PharmacyState>(
      'failure keeps the old list and reports actionError',
      build: () {
        when(() => getUseCase()).thenAnswer((_) async => const Left(_F.error));
        return build();
      },
      seed: () => loaded(),
      act: (c) => c.refresh(),
      expect: () => [
        isA<PharmacyState>().having((s) => s.isRefreshing, 'refreshing', true),
        isA<PharmacyState>().having((s) => s.error, 'error', _F.error),
        // Moved to actionError so the screen shows a SnackBar, not the
        // full-screen error view.
        isA<PharmacyState>()
            .having((s) => s.actionError, 'actionError', _F.error)
            .having((s) => s.error, 'error', isNull)
            .having((s) => s.pharmacies.length, 'old data kept', 3),
        isA<PharmacyState>().having((s) => s.isRefreshing, 'refreshing', false),
      ],
    );

    blocTest<PharmacyCubit, PharmacyState>(
      'failure with no data keeps `error` (error view stays)',
      build: () {
        when(() => getUseCase()).thenAnswer((_) async => const Left(_F.error));
        return build();
      },
      act: (c) async {
        await c.load();
        await c.refresh();
      },
      verify: (c) {
        expect(c.state.error, _F.error);
        expect(c.state.actionError, isNull);
        expect(c.state.isRefreshing, false);
      },
    );

    blocTest<PharmacyCubit, PharmacyState>(
      'a plain refresh trusts the server: locally verified ids are cleared',
      build: () {
        when(() => getUseCase()).thenAnswer((_) async => Right(_F.pharmacies));
        return build();
      },
      seed: () => loaded(verifiedIds: {'p1'}),
      act: (c) => c.refresh(),
      verify: (c) => expect(c.state.verifiedIds, isEmpty),
    );
  });

  group('selectFilter / search', () {
    blocTest<PharmacyCubit, PharmacyState>(
      'selectFilter changes the chip and narrows filteredPharmacy',
      build: build,
      seed: () => loaded(),
      act: (c) => c.selectFilter(PharmacyFilter.approved),
      expect: () => [
        isA<PharmacyState>()
            .having((s) => s.selectedFilter, 'filter', PharmacyFilter.approved)
            .having((s) => s.filteredPharmacy.map((p) => p.id), 'visible', [
              'p2',
            ]),
      ],
    );

    blocTest<PharmacyCubit, PharmacyState>(
      'the Rejected chip also covers blocked / unverified words',
      build: build,
      seed: () => loaded(
        pharmacies: [
          _F.pharmacy(id: 'a', status: 'Blocked'),
          _F.pharmacy(id: 'b', status: 'not_verified'),
          _F.pharmacy(id: 'c', status: 'Pending'),
        ],
      ),
      act: (c) => c.selectFilter(PharmacyFilter.rejected),
      // "not_verified" normalises to "notverified", which is NOT one of the
      // known rejected words, so only the blocked one matches.
      verify: (c) => expect(c.state.filteredPharmacy.map((p) => p.id), ['a']),
    );

    blocTest<PharmacyCubit, PharmacyState>(
      'selecting the current chip again emits nothing',
      build: build,
      seed: () => loaded(),
      act: (c) => c.selectFilter(PharmacyFilter.all),
      expect: () => <PharmacyState>[],
    );

    blocTest<PharmacyCubit, PharmacyState>(
      'search matches pharmacy or owner name and combines with the chip',
      build: build,
      seed: () => loaded(),
      act: (c) {
        c.search('yara');
        c.selectFilter(PharmacyFilter.pending);
      },
      verify: (c) {
        // "Yara Pharmacy" (pending) and owner "Yara M" (approved) match the
        // text; only the pending one survives the chip.
        expect(c.state.filteredPharmacy.map((p) => p.id), ['p1']);
        // The header count stays the API total.
        expect(c.state.pharmacies.length, 3);
      },
    );

    blocTest<PharmacyCubit, PharmacyState>(
      'a query with no match gives an empty list',
      build: build,
      seed: () => loaded(),
      act: (c) => c.search('zzz'),
      verify: (c) => expect(c.state.filteredPharmacy, isEmpty),
    );

    blocTest<PharmacyCubit, PharmacyState>(
      'quick action flow: Pending chip replaces a stale selection',
      build: build,
      seed: () => loaded(),
      act: (c) {
        c.selectFilter(PharmacyFilter.rejected);
        c.selectFilter(PharmacyFilter.pending);
      },
      verify: (c) {
        expect(c.state.selectedFilter, PharmacyFilter.pending);
        expect(c.state.filteredPharmacy.map((p) => p.id), ['p1']);
      },
    );
  });

  group('state.isDone', () {
    test('true when the server reports verified/approved', () {
      final state = loaded();
      expect(state.isDone(_F.pharmacy(status: 'Verified')), true);
      expect(state.isDone(_F.pharmacy(status: 'approved')), true);
      expect(state.isDone(_F.pharmacy(status: 'Pending')), false);
    });

    test('true for an id marked locally, whatever the server word is', () {
      final state = loaded(verifiedIds: {'p1'});
      expect(state.isDone(_F.pharmacy(id: 'p1', status: 'Something')), true);
      expect(state.isDone(_F.pharmacy(id: 'p9', status: 'Something')), false);
    });
  });

  group('verifyPharmacy', () {
    final target = _F.pharmacy(id: 'p1');

    blocTest<PharmacyCubit, PharmacyState>(
      'success shows a loader, marks the id done, then refetches keeping it',
      build: () {
        when(
          () => verifyUseCase('p1'),
        ).thenAnswer((_) async => const Right(unit));
        // The server now says "Approved" for p1.
        when(() => getUseCase()).thenAnswer(
          (_) async => Right([
            _F.pharmacy(id: 'p1', status: 'Approved'),
            _F.pharmacy(id: 'p2', status: 'Approved'),
          ]),
        );
        return build();
      },
      seed: () => loaded(),
      act: (c) => c.verifyPharmacy(target),
      expect: () => [
        isA<PharmacyState>().having((s) => s.verifyingId, 'verifyingId', 'p1'),
        isA<PharmacyState>()
            .having((s) => s.verifyingId, 'verifyingId', isNull)
            .having((s) => s.verifiedIds, 'verifiedIds', {'p1'}),
        // The refetch right after a Verify keeps the done mark.
        isA<PharmacyState>()
            .having((s) => s.pharmacies.length, 'pharmacies', 2)
            .having((s) => s.verifiedIds, 'verifiedIds kept', {'p1'}),
      ],
    );

    blocTest<PharmacyCubit, PharmacyState>(
      'failure stores actionError and leaves the list and ids alone',
      build: () {
        when(
          () => verifyUseCase('p1'),
        ).thenAnswer((_) async => const Left(_F.error));
        return build();
      },
      seed: () => loaded(),
      act: (c) => c.verifyPharmacy(target),
      expect: () => [
        isA<PharmacyState>().having((s) => s.verifyingId, 'verifyingId', 'p1'),
        isA<PharmacyState>()
            .having((s) => s.verifyingId, 'verifyingId', isNull)
            .having((s) => s.actionError, 'actionError', _F.error)
            .having((s) => s.verifiedIds, 'verifiedIds', isEmpty)
            .having((s) => s.pharmacies.length, 'pharmacies', 3),
      ],
      // A failed verify must not refetch the list.
      verify: (_) => verifyNever(() => getUseCase()),
    );

    blocTest<PharmacyCubit, PharmacyState>(
      'a repeated failure clears the old actionError first',
      build: () {
        var calls = 0;
        when(() => verifyUseCase('p1')).thenAnswer(
          (_) async =>
              calls++ == 0 ? const Left(_F.error) : const Left(_F.otherError),
        );
        return build();
      },
      seed: () => loaded(),
      act: (c) async {
        await c.verifyPharmacy(target);
        await c.verifyPharmacy(target);
      },
      expect: () => [
        isA<PharmacyState>().having((s) => s.verifyingId, 'verifyingId', 'p1'),
        isA<PharmacyState>().having((s) => s.actionError, 'error', _F.error),
        isA<PharmacyState>()
            .having((s) => s.verifyingId, 'verifyingId', 'p1')
            .having((s) => s.actionError, 'error', isNull),
        isA<PharmacyState>().having(
          (s) => s.actionError,
          'error',
          _F.otherError,
        ),
      ],
    );

    blocTest<PharmacyCubit, PharmacyState>(
      'a pharmacy without an id sends nothing',
      build: build,
      seed: () => loaded(),
      act: (c) => c.verifyPharmacy(_F.pharmacy(id: null)),
      expect: () => <PharmacyState>[],
      verify: (_) => verifyNever(() => verifyUseCase(any())),
    );

    test('only one verify runs at a time', () async {
      final pending = Completer<Either<AppError, Unit>>();
      when(() => verifyUseCase(any())).thenAnswer((_) => pending.future);
      when(() => getUseCase()).thenAnswer((_) async => Right(_F.pharmacies));
      final cubit = build()..emit(loaded());

      final first = cubit.verifyPharmacy(target);
      await cubit.verifyPharmacy(_F.pharmacy(id: 'p2')); // ignored
      pending.complete(const Right(unit));
      await first;

      verify(() => verifyUseCase('p1')).called(1);
      verifyNever(() => verifyUseCase('p2'));
      await cubit.close();
    });

    test('closing the cubit mid-request does not refetch or emit', () async {
      final pending = Completer<Either<AppError, Unit>>();
      when(() => verifyUseCase('p1')).thenAnswer((_) => pending.future);
      final cubit = build()..emit(loaded());

      final verifying = cubit.verifyPharmacy(target);
      await cubit.close();
      pending.complete(const Right(unit));
      await verifying;

      verifyNever(() => getUseCase());
    });
  });

  group('openPharmacyDetails', () {
    final target = _F.pharmacy(id: 'p1');

    blocTest<PharmacyCubit, PharmacyState>(
      'pushes the details route with the pharmacy as `extra`',
      build: () {
        stubPush(null);
        return build();
      },
      seed: () => loaded(),
      act: (c) => c.openPharmacyDetails(target),
      expect: () => <PharmacyState>[],
      verify: (_) => verify(
        () => router.pushNamed<bool>(
          AppRouteNames.pharmacyDetails,
          extra: target,
        ),
      ).called(1),
    );

    blocTest<PharmacyCubit, PharmacyState>(
      'popping with true (verified/rejected) refetches the list',
      build: () {
        stubPush(true);
        when(() => getUseCase()).thenAnswer(
          (_) async => Right([_F.pharmacy(id: 'p1', status: 'Approved')]),
        );
        return build();
      },
      seed: () => loaded(),
      act: (c) => c.openPharmacyDetails(target),
      expect: () => [
        isA<PharmacyState>().having(
          (s) => s.pharmacies.length,
          'pharmacies',
          1,
        ),
      ],
      verify: (_) => verify(() => getUseCase()).called(1),
    );

    blocTest<PharmacyCubit, PharmacyState>(
      'popping with false does not refetch',
      build: () {
        stubPush(false);
        return build();
      },
      seed: () => loaded(),
      act: (c) => c.openPharmacyDetails(target),
      verify: (_) => verifyNever(() => getUseCase()),
    );

    test('a fast double tap pushes the details screen only once', () async {
      final result = Completer<bool?>();
      when(
        () => router.pushNamed<bool>(any(), extra: any(named: 'extra')),
      ).thenAnswer((_) => result.future);
      final cubit = build();

      final first = cubit.openPharmacyDetails(target);
      final second = cubit.openPharmacyDetails(target);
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

      await cubit.openPharmacyDetails(target);
      await cubit.openPharmacyDetails(target);

      verify(
        () => router.pushNamed<bool>(any(), extra: any(named: 'extra')),
      ).called(2);
      await cubit.close();
    });
  });
}
