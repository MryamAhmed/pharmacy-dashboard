/// Cubit tests for `DoctorDetailsCubit`: tab switching and the Delete
/// (block) action — success pops with `true`, failure surfaces the error,
/// repeated taps and doctors without an id are ignored.
library;

import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pharmacy_app/core/enums/doctor_details_tab.dart';
import 'package:pharmacy_app/features/home/presentation/doctors_tab/doctor_details/cubit/doctor_details_cubit.dart';
import 'package:pharmacy_app/features/home/presentation/doctors_tab/doctor_details/cubit/doctor_details_state.dart';
import 'package:pharmacy_app/shared/domain/entities/app_error.dart';

import '../../../../../../helpers/fixtures/home_presentation_fixtures.dart';
import '../../../../../../helpers/mocks/home_presentation_mocks.dart';

typedef _F = HomePresentationFixtures;

void main() {
  late MockBlockDoctorUseCase blockUseCase;
  late MockHomeGoRouter router;

  setUp(() {
    blockUseCase = MockBlockDoctorUseCase();
    router = MockHomeGoRouter();
  });

  DoctorDetailsCubit build({String? id = 'd1'}) =>
      DoctorDetailsCubit(_F.doctor(id: id), blockUseCase, router);

  group('initial state', () {
    test('holds the tapped doctor on the About tab, idle', () {
      final state = build().state;
      expect(state.doctor.id, 'd1');
      expect(state.selectedTab, DoctorDetailsTab.about);
      expect(state.isBlocking, false);
      expect(state.error, isNull);
    });
  });

  group('changeTab', () {
    blocTest<DoctorDetailsCubit, DoctorDetailsState>(
      'switches to the Rating tab',
      build: build,
      act: (c) => c.changeTab(DoctorDetailsTab.rating),
      expect: () => [
        isA<DoctorDetailsState>().having(
          (s) => s.selectedTab,
          'tab',
          DoctorDetailsTab.rating,
        ),
      ],
    );

    blocTest<DoctorDetailsCubit, DoctorDetailsState>(
      'selecting the current tab emits nothing',
      build: build,
      act: (c) => c.changeTab(DoctorDetailsTab.about),
      expect: () => <DoctorDetailsState>[],
    );

    blocTest<DoctorDetailsCubit, DoctorDetailsState>(
      'can switch back and forth',
      build: build,
      act: (c) {
        c.changeTab(DoctorDetailsTab.rating);
        c.changeTab(DoctorDetailsTab.about);
      },
      expect: () => [
        isA<DoctorDetailsState>().having(
          (s) => s.selectedTab,
          'tab',
          DoctorDetailsTab.rating,
        ),
        isA<DoctorDetailsState>().having(
          (s) => s.selectedTab,
          'tab',
          DoctorDetailsTab.about,
        ),
      ],
    );
  });

  group('block', () {
    blocTest<DoctorDetailsCubit, DoctorDetailsState>(
      'success shows the loader, then pops with true',
      build: () {
        when(
          () => blockUseCase('d1'),
        ).thenAnswer((_) async => const Right(unit));
        return build();
      },
      act: (c) => c.block(),
      expect: () => [
        isA<DoctorDetailsState>().having((s) => s.isBlocking, 'blocking', true),
        isA<DoctorDetailsState>()
            .having((s) => s.isBlocking, 'blocking', false)
            .having((s) => s.error, 'error', isNull),
      ],
      // `true` tells the list screen to drop the doctor and refetch.
      verify: (_) => verify(() => router.pop(true)).called(1),
    );

    blocTest<DoctorDetailsCubit, DoctorDetailsState>(
      'failure stores the error and does not pop',
      build: () {
        when(
          () => blockUseCase('d1'),
        ).thenAnswer((_) async => const Left(_F.error));
        return build();
      },
      act: (c) => c.block(),
      expect: () => [
        isA<DoctorDetailsState>().having((s) => s.isBlocking, 'blocking', true),
        isA<DoctorDetailsState>()
            .having((s) => s.isBlocking, 'blocking', false)
            .having((s) => s.error, 'error', _F.error),
      ],
      verify: (_) => verifyNever(() => router.pop(any())),
    );

    blocTest<DoctorDetailsCubit, DoctorDetailsState>(
      'a repeated failure clears the old error first so it re-notifies',
      build: () {
        var calls = 0;
        when(() => blockUseCase('d1')).thenAnswer(
          (_) async =>
              calls++ == 0 ? const Left(_F.error) : const Left(_F.otherError),
        );
        return build();
      },
      act: (c) async {
        await c.block();
        await c.block();
      },
      expect: () => [
        isA<DoctorDetailsState>().having((s) => s.isBlocking, 'blocking', true),
        isA<DoctorDetailsState>().having((s) => s.error, 'error', _F.error),
        // Second tap: error is reset while the request runs...
        isA<DoctorDetailsState>()
            .having((s) => s.isBlocking, 'blocking', true)
            .having((s) => s.error, 'error', isNull),
        // ...so the second failure is a visible change for the listener.
        isA<DoctorDetailsState>().having(
          (s) => s.error,
          'error',
          _F.otherError,
        ),
      ],
    );

    blocTest<DoctorDetailsCubit, DoctorDetailsState>(
      'a doctor without an id sends nothing',
      build: () => build(id: null),
      act: (c) => c.block(),
      expect: () => <DoctorDetailsState>[],
      verify: (_) => verifyNever(() => blockUseCase(any())),
    );

    test('a second tap while blocking is ignored', () async {
      final pending = Completer<Either<AppError, Unit>>();
      when(() => blockUseCase('d1')).thenAnswer((_) => pending.future);
      final cubit = build();

      final first = cubit.block();
      await cubit.block(); // ignored: isBlocking is true
      pending.complete(const Right(unit));
      await first;

      verify(() => blockUseCase('d1')).called(1);
      await cubit.close();
    });

    test('closing the cubit mid-request does not pop or emit', () async {
      final pending = Completer<Either<AppError, Unit>>();
      when(() => blockUseCase('d1')).thenAnswer((_) => pending.future);
      final cubit = build();

      final blocking = cubit.block();
      await cubit.close(); // back pressed during a slow request
      pending.complete(const Right(unit));
      await blocking;

      verifyNever(() => router.pop(any()));
    });
  });
}
