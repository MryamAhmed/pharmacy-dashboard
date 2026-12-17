/// Widget tests for `RateDetailsScreen`: all the review cards, the
/// "Reject Rating" (delete) confirm flow, loader / disabled state, the failure
/// SnackBar, and real-cubit delete flows.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pharmacy_app/core/constants/test_keys.dart';
import 'package:pharmacy_app/features/home/domain/entities/rate_entity.dart';
import 'package:pharmacy_app/features/home/presentation/rate_modules_tab/rate_details/presentation/rate_details/cubit/rate_details_cubit.dart';
import 'package:pharmacy_app/features/home/presentation/rate_modules_tab/rate_details/presentation/rate_details/cubit/rate_details_state.dart';
import 'package:pharmacy_app/features/home/presentation/rate_modules_tab/rate_details/presentation/rate_details/screens/rate_details_screen.dart';
import 'package:pharmacy_app/shared/domain/entities/app_error.dart';

import '../../../../../../../../helpers/fixtures/home_presentation_fixtures.dart';
import '../../../../../../../../helpers/mocks/home_presentation_mocks.dart';

typedef _F = HomePresentationFixtures;

void main() {
  late MockRateDetailsCubit cubit;

  setUpAll(loadTestFonts);

  setUp(() {
    cubit = MockRateDetailsCubit();
    when(() => cubit.deleteRate()).thenAnswer((_) async {});
  });

  Future<void> pumpScreen(
    WidgetTester tester,
    RateDetailsState state, {
    Stream<RateDetailsState>? stream,
    RateDetailsCubit? override,
  }) async {
    useTallPhone(tester);
    if (override == null) stubCubit(cubit, state, stream: stream);
    await tester.pumpWidget(
      homeHost(
        const RateDetailsScreen(key: Key(TestKeys.rateDetailsPage)),
        providers: [
          BlocProvider<RateDetailsCubit>.value(value: override ?? cubit),
        ],
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));
  }

  RateDetailsState stateFor({RateEntity? rate, bool deleting = false}) =>
      RateDetailsState(rate: rate ?? _F.rate(rate: 5), isDeleting: deleting);

  ElevatedButton deleteButton(WidgetTester tester) => tester.widget(
    find.descendant(
      of: find.byKey(const Key(TestKeys.rateDetailsButtonLabel)),
      matching: find.byType(ElevatedButton),
    ),
  );

  group('content', () {
    testWidgets('shows the title and the pending-approval banner', (
      tester,
    ) async {
      await pumpScreen(tester, stateFor());

      expect(appTextOf(tester, TestKeys.appBarTitle), 'Review Details');
      expect(
        appTextOf(tester, TestKeys.rateDetailsDate),
        contains('Pending approval'),
      );
      expect(appTextOf(tester, TestKeys.rateDetailsDate), contains('3 h ago'));
    });

    testWidgets('shows the reviewer, the reviewee and the rating', (
      tester,
    ) async {
      await pumpScreen(tester, stateFor());

      // Reviewer card.
      expect(
        appTextOf(tester, TestKeys.rateDetailsPharmacyName),
        'Sara Reviewer',
      );
      // "Rating for" card: reviewee with experience and address.
      expect(appTextOf(tester, TestKeys.rateDetailsRateLabel), 'Rating for');
      expect(appTextOf(tester, TestKeys.rateDetailsUserName), 'Dr Maryam');
      expect(
        appTextOf(tester, TestKeys.rateDetailsUserAddress),
        '5 years · Maadi',
      );
      // Rating given.
      expect(
        appTextOf(tester, TestKeys.rateDetailsRatingGivenLabel),
        'Rating Given',
      );
      expect(find.text('★ ★ ★ ★ ★'), findsOneWidget);
    });

    testWidgets('shows the review text and the reviewer position', (
      tester,
    ) async {
      await pumpScreen(tester, stateFor());

      expect(
        appTextOf(tester, TestKeys.rateDetailsRatingTextLabel),
        'Review Text',
      );
      expect(
        appTextOf(tester, TestKeys.rateDetailsDescription),
        'Great and punctual pharmacist',
      );
      expect(appTextOf(tester, TestKeys.rateDetailsContextLabel), 'Context');
      expect(
        appTextOf(tester, TestKeys.rateDetailsPostionContext),
        'Position: Branch manager',
      );
    });
  });

  group('Reject Rating (delete)', () {
    testWidgets('asks for confirmation first; Cancel does nothing', (
      tester,
    ) async {
      await pumpScreen(tester, stateFor());

      await tester.tap(find.byKey(const Key(TestKeys.rateDetailsButtonLabel)));
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('Reject this rating?'), findsOneWidget);
      expect(
        find.text('The review will be permanently deleted.'),
        findsOneWidget,
      );
      verifyNever(() => cubit.deleteRate());

      await tester.tap(
        find.byKey(const Key(TestKeys.confirmDialogCancelButton)),
      );
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.byKey(const Key(TestKeys.confirmDialog)), findsNothing);
      verifyNever(() => cubit.deleteRate());
    });

    testWidgets('confirming deletes the review', (tester) async {
      await pumpScreen(tester, stateFor());

      await tester.tap(find.byKey(const Key(TestKeys.rateDetailsButtonLabel)));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(
        find.byKey(const Key(TestKeys.confirmDialogConfirmButton)),
      );
      await tester.pump(const Duration(milliseconds: 300));

      verify(() => cubit.deleteRate()).called(1);
    });

    testWidgets('shows a loader and disables the button while deleting', (
      tester,
    ) async {
      await pumpScreen(tester, stateFor(deleting: true));

      expect(
        find.descendant(
          of: find.byKey(const Key(TestKeys.rateDetailsButtonLabel)),
          matching: find.byType(CircularProgressIndicator),
        ),
        findsOneWidget,
      );
      expect(deleteButton(tester).onPressed, isNull);
    });

    testWidgets('a failed delete shows the error in a SnackBar', (
      tester,
    ) async {
      final controller = StreamController<RateDetailsState>();
      addTearDown(controller.close);
      await pumpScreen(tester, stateFor(), stream: controller.stream);

      controller.add(stateFor().copyWith(error: _F.error));
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.byType(SnackBar), findsOneWidget);
      expect(find.text('Server exploded'), findsOneWidget);
    });
  });

  group('with the real cubit', () {
    late MockDeleteRateUseCase deleteUseCase;
    late MockHomeGoRouter router;
    late RateDetailsCubit realCubit;

    setUp(() {
      deleteUseCase = MockDeleteRateUseCase();
      router = MockHomeGoRouter();
      realCubit = RateDetailsCubit(_F.rate(id: 'r1'), deleteUseCase, router);
    });

    tearDown(() => realCubit.close());

    Future<void> confirmDelete(WidgetTester tester) async {
      await tester.tap(find.byKey(const Key(TestKeys.rateDetailsButtonLabel)));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(
        find.byKey(const Key(TestKeys.confirmDialogConfirmButton)),
      );
      await tester.pump(const Duration(milliseconds: 300));
    }

    testWidgets('confirmed delete shows the loader, then pops with true', (
      tester,
    ) async {
      final pending = Completer<Either<AppError, Unit>>();
      when(() => deleteUseCase('r1')).thenAnswer((_) => pending.future);
      await pumpScreen(tester, stateFor(), override: realCubit);

      await confirmDelete(tester);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      pending.complete(const Right(unit));
      await tester.pump(const Duration(milliseconds: 100));

      verify(() => router.pop(true)).called(1);
    });

    testWidgets('a failed delete shows the error and re-enables the button', (
      tester,
    ) async {
      when(
        () => deleteUseCase('r1'),
      ).thenAnswer((_) async => const Left(_F.error));
      await pumpScreen(tester, stateFor(), override: realCubit);

      await confirmDelete(tester);
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.text('Server exploded'), findsOneWidget);
      expect(deleteButton(tester).onPressed, isNotNull);
      verifyNever(() => router.pop(any()));
    });
  });
}
