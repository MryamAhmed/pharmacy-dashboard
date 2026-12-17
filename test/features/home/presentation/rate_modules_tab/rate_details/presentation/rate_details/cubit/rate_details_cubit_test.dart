/// Cubit tests for `RateDetailsCubit`: the Delete action (success pops with
/// `true`, failure surfaces the error, double taps / missing id ignored).
library;

import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pharmacy_app/features/home/presentation/rate_modules_tab/rate_details/presentation/rate_details/cubit/rate_details_cubit.dart';
import 'package:pharmacy_app/features/home/presentation/rate_modules_tab/rate_details/presentation/rate_details/cubit/rate_details_state.dart';
import 'package:pharmacy_app/shared/domain/entities/app_error.dart';

import '../../../../../../../../helpers/fixtures/home_presentation_fixtures.dart';
import '../../../../../../../../helpers/mocks/home_presentation_mocks.dart';

typedef _F = HomePresentationFixtures;

void main() {
  late MockDeleteRateUseCase deleteUseCase;
  late MockHomeGoRouter router;

  setUp(() {
    deleteUseCase = MockDeleteRateUseCase();
    router = MockHomeGoRouter();
  });

  RateDetailsCubit build({String? id = 'r1'}) =>
      RateDetailsCubit(_F.rate(id: id), deleteUseCase, router);

  test('initial state holds the review, idle and without error', () {
    final state = build().state;
    expect(state.rate.id, 'r1');
    expect(state.isDeleting, false);
    expect(state.error, isNull);
  });

  group('deleteRate', () {
    blocTest<RateDetailsCubit, RateDetailsState>(
      'success shows the loader, then pops with true',
      build: () {
        when(
          () => deleteUseCase('r1'),
        ).thenAnswer((_) async => const Right(unit));
        return build();
      },
      act: (c) => c.deleteRate(),
      expect: () => [
        isA<RateDetailsState>().having((s) => s.isDeleting, 'deleting', true),
        isA<RateDetailsState>()
            .having((s) => s.isDeleting, 'deleting', false)
            .having((s) => s.error, 'error', isNull),
      ],
      // `true` makes the Rate list drop the review without refetching.
      verify: (_) => verify(() => router.pop(true)).called(1),
    );

    blocTest<RateDetailsCubit, RateDetailsState>(
      'failure keeps the screen open and stores the error',
      build: () {
        when(
          () => deleteUseCase('r1'),
        ).thenAnswer((_) async => const Left(_F.error));
        return build();
      },
      act: (c) => c.deleteRate(),
      expect: () => [
        isA<RateDetailsState>().having((s) => s.isDeleting, 'deleting', true),
        isA<RateDetailsState>()
            .having((s) => s.isDeleting, 'deleting', false)
            .having((s) => s.error, 'error', _F.error),
      ],
      verify: (_) => verifyNever(() => router.pop(any())),
    );

    blocTest<RateDetailsCubit, RateDetailsState>(
      'retrying after a failure clears the error and can then succeed',
      build: () {
        var calls = 0;
        when(() => deleteUseCase('r1')).thenAnswer(
          (_) async => calls++ == 0 ? const Left(_F.error) : const Right(unit),
        );
        return build();
      },
      act: (c) async {
        await c.deleteRate();
        await c.deleteRate();
      },
      expect: () => [
        isA<RateDetailsState>().having((s) => s.isDeleting, 'deleting', true),
        isA<RateDetailsState>().having((s) => s.error, 'error', _F.error),
        isA<RateDetailsState>()
            .having((s) => s.isDeleting, 'deleting', true)
            .having((s) => s.error, 'error', isNull),
        isA<RateDetailsState>().having((s) => s.isDeleting, 'deleting', false),
      ],
      verify: (_) => verify(() => router.pop(true)).called(1),
    );

    blocTest<RateDetailsCubit, RateDetailsState>(
      'a review without an id sends nothing',
      build: () => build(id: null),
      act: (c) => c.deleteRate(),
      expect: () => <RateDetailsState>[],
      verify: (_) => verifyNever(() => deleteUseCase(any())),
    );

    test('a second tap while deleting is ignored', () async {
      final pending = Completer<Either<AppError, Unit>>();
      when(() => deleteUseCase('r1')).thenAnswer((_) => pending.future);
      final cubit = build();

      final first = cubit.deleteRate();
      await cubit.deleteRate(); // ignored: isDeleting is true
      pending.complete(const Right(unit));
      await first;

      verify(() => deleteUseCase('r1')).called(1);
      await cubit.close();
    });

    test('closing the cubit mid-request does not pop', () async {
      final pending = Completer<Either<AppError, Unit>>();
      when(() => deleteUseCase('r1')).thenAnswer((_) => pending.future);
      final cubit = build();

      final deleting = cubit.deleteRate();
      await cubit.close();
      pending.complete(const Right(unit));
      await deleting;

      verifyNever(() => router.pop(any()));
    });
  });
}
