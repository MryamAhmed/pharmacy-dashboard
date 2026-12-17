/// Cubit tests for `PharmacyDetailsCubit`: tab switching, opening a
/// document preview, and the Verify (done-mark delay, then pop) and Reject
/// actions with their busy / double-tap guards.
library;

import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pharmacy_app/core/constants/app_constants.dart';
import 'package:pharmacy_app/core/enums/pharmacy_details_tab.dart';
import 'package:pharmacy_app/core/router/app_routes.dart';
import 'package:pharmacy_app/features/home/presentation/pharmacy_management_tab/document_preview/document_preview_args.dart';
import 'package:pharmacy_app/features/home/presentation/pharmacy_management_tab/pharmacy_details/cubit/pharmacy_datails_cubit.dart';
import 'package:pharmacy_app/features/home/presentation/pharmacy_management_tab/pharmacy_details/cubit/pharmacy_details_states.dart';
import 'package:pharmacy_app/shared/domain/entities/app_error.dart';

import '../../../../../../helpers/fixtures/home_presentation_fixtures.dart';
import '../../../../../../helpers/mocks/home_presentation_mocks.dart';

typedef _F = HomePresentationFixtures;

void main() {
  late MockVerifyPharmacyUseCase verifyUseCase;
  late MockUnverifyPharmacyUseCase unverifyUseCase;
  late MockHomeGoRouter router;

  setUp(() {
    verifyUseCase = MockVerifyPharmacyUseCase();
    unverifyUseCase = MockUnverifyPharmacyUseCase();
    router = MockHomeGoRouter();
  });

  PharmacyDetailsCubit build({String? id = 'p1', String? status = 'Pending'}) =>
      PharmacyDetailsCubit(
        _F.pharmacy(id: id, status: status),
        verifyUseCase,
        unverifyUseCase,
        router,
      );

  group('initial state', () {
    test('holds the pharmacy on the Pharmacy tab, idle', () {
      final state = build().state;
      expect(state.pharmacy.id, 'p1');
      expect(state.selectedTab, PharmacyDetailsTab.pharmacy);
      expect(state.isVerifying, false);
      expect(state.isRejecting, false);
      expect(state.isVerifyDone, false);
      expect(state.error, isNull);
    });
  });

  group('state getters', () {
    PharmacyDetailsState state({
      String status = 'Pending',
      bool verifying = false,
      bool rejecting = false,
      bool done = false,
    }) => PharmacyDetailsState(
      pharmacy: _F.pharmacy(status: status),
      isVerifying: verifying,
      isRejecting: rejecting,
      isVerifyDone: done,
    );

    test('isBusy is true for any running or finished action', () {
      expect(state().isBusy, false);
      expect(state(verifying: true).isBusy, true);
      expect(state(rejecting: true).isBusy, true);
      expect(state(done: true).isBusy, true);
    });

    test('showVerifiedMark follows the server status or a fresh verify', () {
      expect(state().showVerifiedMark, false);
      expect(state(status: 'Verified').showVerifiedMark, true);
      expect(state(status: 'Approved').showVerifiedMark, true);
      expect(state(done: true).showVerifiedMark, true);
    });
  });

  group('changeTab', () {
    blocTest<PharmacyDetailsCubit, PharmacyDetailsState>(
      'switches to the Owner tab',
      build: build,
      act: (c) => c.changeTab(PharmacyDetailsTab.owner),
      expect: () => [
        isA<PharmacyDetailsState>().having(
          (s) => s.selectedTab,
          'tab',
          PharmacyDetailsTab.owner,
        ),
      ],
    );

    blocTest<PharmacyDetailsCubit, PharmacyDetailsState>(
      'selecting the current tab emits nothing',
      build: build,
      act: (c) => c.changeTab(PharmacyDetailsTab.pharmacy),
      expect: () => <PharmacyDetailsState>[],
    );
  });

  group('openDocument', () {
    test('pushes the preview route with the title and source', () {
      // The cubit does not await the push, but the mock must still hand back
      // a Future.
      when(
        () => router.pushNamed<Object?>(any(), extra: any(named: 'extra')),
      ).thenAnswer((_) async => null);
      final cubit = build();
      cubit.openDocument('Tax Card', source: 'data:image/png;base64,AAAA');

      final args =
          verify(
                () => router.pushNamed<Object?>(
                  AppRouteNames.documentPreview,
                  extra: captureAny(named: 'extra'),
                ),
              ).captured.single
              as DocumentPreviewArgs;
      expect(args.title, 'Tax Card');
      expect(args.source, 'data:image/png;base64,AAAA');
      expect(args.isPdf, false);
      cubit.close();
    });
  });

  group('verify', () {
    blocTest<PharmacyDetailsCubit, PharmacyDetailsState>(
      'success shows the loader, then the done mark, then pops with true',
      build: () {
        when(
          () => verifyUseCase('p1'),
        ).thenAnswer((_) async => const Right(unit));
        return build();
      },
      act: (c) => c.verify(),
      expect: () => [
        isA<PharmacyDetailsState>().having(
          (s) => s.isVerifying,
          'verifying',
          true,
        ),
        isA<PharmacyDetailsState>()
            .having((s) => s.isVerifying, 'verifying', false)
            .having((s) => s.isVerifyDone, 'done', true)
            .having((s) => s.showVerifiedMark, 'mark', true),
      ],
      // verify() resolves only after the done-mark delay and the pop.
      verify: (_) => verify(() => router.pop(true)).called(1),
    );

    test('waits for the done-mark delay before popping', () async {
      when(
        () => verifyUseCase('p1'),
      ).thenAnswer((_) async => const Right(unit));
      final cubit = build();

      final verifying = cubit.verify();
      // Let the request resolve, but stay inside the delay window.
      await Future<void>.delayed(AppConstants.pharmacyVerifyDoneDelay ~/ 4);
      expect(cubit.state.isVerifyDone, true);
      verifyNever(() => router.pop(any()));

      await verifying;
      verify(() => router.pop(true)).called(1);
      await cubit.close();
    });

    test('leaving during the done-mark delay does not pop', () async {
      when(
        () => verifyUseCase('p1'),
      ).thenAnswer((_) async => const Right(unit));
      final cubit = build();

      final verifying = cubit.verify();
      await Future<void>.delayed(AppConstants.pharmacyVerifyDoneDelay ~/ 4);
      await cubit.close(); // user pressed back
      await verifying;

      verifyNever(() => router.pop(any()));
    });

    blocTest<PharmacyDetailsCubit, PharmacyDetailsState>(
      'failure stores the error, stays open and re-enables the buttons',
      build: () {
        when(
          () => verifyUseCase('p1'),
        ).thenAnswer((_) async => const Left(_F.error));
        return build();
      },
      act: (c) => c.verify(),
      expect: () => [
        isA<PharmacyDetailsState>().having(
          (s) => s.isVerifying,
          'verifying',
          true,
        ),
        isA<PharmacyDetailsState>()
            .having((s) => s.isVerifying, 'verifying', false)
            .having((s) => s.isVerifyDone, 'done', false)
            .having((s) => s.isBusy, 'busy', false)
            .having((s) => s.error, 'error', _F.error),
      ],
      verify: (_) => verifyNever(() => router.pop(any())),
    );

    blocTest<PharmacyDetailsCubit, PharmacyDetailsState>(
      'a pharmacy without an id sends nothing',
      build: () => build(id: null),
      act: (c) => c.verify(),
      expect: () => <PharmacyDetailsState>[],
      verify: (_) => verifyNever(() => verifyUseCase(any())),
    );

    blocTest<PharmacyDetailsCubit, PharmacyDetailsState>(
      'is ignored once the done mark is showing (busy guard)',
      build: build,
      seed: () =>
          PharmacyDetailsState(pharmacy: _F.pharmacy(), isVerifyDone: true),
      act: (c) => c.verify(),
      expect: () => <PharmacyDetailsState>[],
      verify: (_) => verifyNever(() => verifyUseCase(any())),
    );

    blocTest<PharmacyDetailsCubit, PharmacyDetailsState>(
      'is ignored while a reject is running (busy guard)',
      build: build,
      seed: () =>
          PharmacyDetailsState(pharmacy: _F.pharmacy(), isRejecting: true),
      act: (c) => c.verify(),
      expect: () => <PharmacyDetailsState>[],
      verify: (_) => verifyNever(() => verifyUseCase(any())),
    );

    test('a second tap while verifying is ignored', () async {
      final pending = Completer<Either<AppError, Unit>>();
      when(() => verifyUseCase('p1')).thenAnswer((_) => pending.future);
      final cubit = build();

      final first = cubit.verify();
      await cubit.verify(); // ignored: isVerifying is true
      pending.complete(const Left(_F.error)); // fail fast: no delay needed
      await first;

      verify(() => verifyUseCase('p1')).called(1);
      await cubit.close();
    });

    test('closing the cubit mid-request does nothing afterwards', () async {
      final pending = Completer<Either<AppError, Unit>>();
      when(() => verifyUseCase('p1')).thenAnswer((_) => pending.future);
      final cubit = build();

      final verifying = cubit.verify();
      await cubit.close();
      pending.complete(const Right(unit));
      await verifying;

      verifyNever(() => router.pop(any()));
    });
  });

  group('reject', () {
    blocTest<PharmacyDetailsCubit, PharmacyDetailsState>(
      'success shows the loader, then pops with true',
      build: () {
        when(
          () => unverifyUseCase('p1'),
        ).thenAnswer((_) async => const Right(unit));
        return build();
      },
      act: (c) => c.reject(),
      expect: () => [
        isA<PharmacyDetailsState>().having(
          (s) => s.isRejecting,
          'rejecting',
          true,
        ),
        isA<PharmacyDetailsState>()
            .having((s) => s.isRejecting, 'rejecting', false)
            .having((s) => s.error, 'error', isNull),
      ],
      verify: (_) => verify(() => router.pop(true)).called(1),
    );

    blocTest<PharmacyDetailsCubit, PharmacyDetailsState>(
      'failure stores the error and does not pop',
      build: () {
        when(
          () => unverifyUseCase('p1'),
        ).thenAnswer((_) async => const Left(_F.error));
        return build();
      },
      act: (c) => c.reject(),
      expect: () => [
        isA<PharmacyDetailsState>().having(
          (s) => s.isRejecting,
          'rejecting',
          true,
        ),
        isA<PharmacyDetailsState>()
            .having((s) => s.isRejecting, 'rejecting', false)
            .having((s) => s.error, 'error', _F.error),
      ],
      verify: (_) => verifyNever(() => router.pop(any())),
    );

    blocTest<PharmacyDetailsCubit, PharmacyDetailsState>(
      'a pharmacy without an id sends nothing',
      build: () => build(id: null),
      act: (c) => c.reject(),
      expect: () => <PharmacyDetailsState>[],
      verify: (_) => verifyNever(() => unverifyUseCase(any())),
    );

    blocTest<PharmacyDetailsCubit, PharmacyDetailsState>(
      'is ignored while a verify is running (busy guard)',
      build: build,
      seed: () =>
          PharmacyDetailsState(pharmacy: _F.pharmacy(), isVerifying: true),
      act: (c) => c.reject(),
      expect: () => <PharmacyDetailsState>[],
      verify: (_) => verifyNever(() => unverifyUseCase(any())),
    );

    blocTest<PharmacyDetailsCubit, PharmacyDetailsState>(
      'is ignored after Verify succeeded (done mark showing)',
      build: build,
      seed: () =>
          PharmacyDetailsState(pharmacy: _F.pharmacy(), isVerifyDone: true),
      act: (c) => c.reject(),
      expect: () => <PharmacyDetailsState>[],
      verify: (_) => verifyNever(() => unverifyUseCase(any())),
    );

    test('a second tap while rejecting is ignored', () async {
      final pending = Completer<Either<AppError, Unit>>();
      when(() => unverifyUseCase('p1')).thenAnswer((_) => pending.future);
      final cubit = build();

      final first = cubit.reject();
      await cubit.reject(); // ignored: isRejecting is true
      pending.complete(const Right(unit));
      await first;

      verify(() => unverifyUseCase('p1')).called(1);
      await cubit.close();
    });

    test('closing the cubit mid-request does not pop', () async {
      final pending = Completer<Either<AppError, Unit>>();
      when(() => unverifyUseCase('p1')).thenAnswer((_) => pending.future);
      final cubit = build();

      final rejecting = cubit.reject();
      await cubit.close();
      pending.complete(const Right(unit));
      await rejecting;

      verifyNever(() => router.pop(any()));
    });
  });
}
