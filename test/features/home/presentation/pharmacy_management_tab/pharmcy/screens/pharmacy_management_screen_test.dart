/// Widget tests for `PharmacyManagementScreen`: skeleton, error view + Retry,
/// populated list, filter chips, search, the Verify button states, opening a
/// pharmacy, the action-error SnackBar, and an end-to-end group with the REAL
/// cubit (filtering and the Verify → done-mark flow).
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pharmacy_app/core/constants/test_keys.dart';
import 'package:pharmacy_app/core/enums/pharmacy_filter.dart';
import 'package:pharmacy_app/features/home/domain/entities/pharmacy_entity.dart';
import 'package:pharmacy_app/features/home/presentation/pharmacy_management_tab/pharmcy/cubit/pharmacy_cubit.dart';
import 'package:pharmacy_app/features/home/presentation/pharmacy_management_tab/pharmcy/cubit/pharmacy_states.dart';
import 'package:pharmacy_app/features/home/presentation/pharmacy_management_tab/pharmcy/screens/pharmacy_management_screen.dart';
import 'package:pharmacy_app/features/home/presentation/pharmacy_management_tab/pharmcy/widgets/pharmacy_card_widget.dart';
import 'package:pharmacy_app/features/home/presentation/pharmacy_management_tab/pharmcy/widgets/pharmacy_list_skeleton_widget.dart';
import 'package:pharmacy_app/shared/domain/entities/app_error.dart';
import 'package:pharmacy_app/shared/presentation/widgets/app_error_view.dart';
import 'package:pharmacy_app/shared/presentation/widgets/app_skeleton.dart';

import '../../../../../../helpers/fixtures/home_presentation_fixtures.dart';
import '../../../../../../helpers/mocks/home_presentation_mocks.dart';

typedef _F = HomePresentationFixtures;

void main() {
  late MockPharmacyCubit cubit;

  setUpAll(() async {
    await loadTestFonts();
    registerFallbackValue(PharmacyFilter.all);
    registerFallbackValue(PharmacyEntity());
  });

  setUp(() {
    cubit = MockPharmacyCubit();
    when(() => cubit.refresh()).thenAnswer((_) async {});
    when(() => cubit.search(any())).thenReturn(null);
    when(() => cubit.selectFilter(any())).thenReturn(null);
    when(() => cubit.verifyPharmacy(any())).thenAnswer((_) async {});
    when(() => cubit.openPharmacyDetails(any())).thenAnswer((_) async {});
  });

  Future<void> pumpScreen(
    WidgetTester tester,
    PharmacyState state, {
    Stream<PharmacyState>? stream,
    PharmacyCubit? override,
  }) async {
    useTallPhone(tester);
    if (override == null) stubCubit(cubit, state, stream: stream);
    await tester.pumpWidget(
      homeHost(
        const PharmacyManagementScreen(
          key: Key(TestKeys.pharmacyManagementPage),
        ),
        providers: [
          BlocProvider<PharmacyCubit>.value(value: override ?? cubit),
        ],
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));
  }

  PharmacyState loaded({
    List<PharmacyEntity>? pharmacies,
    PharmacyFilter filter = PharmacyFilter.all,
    String query = '',
    String? verifyingId,
    Set<String> verifiedIds = const {},
    bool refreshing = false,
  }) => PharmacyState(
    isLoading: false,
    pharmacies: pharmacies ?? _F.pharmacies,
    selectedFilter: filter,
    query: query,
    verifyingId: verifyingId,
    verifiedIds: verifiedIds,
    isRefreshing: refreshing,
  );

  Finder card(String id) => find.ancestor(
    of: find.byKey(Key('${TestKeys.pharmacyVerified}_$id')),
    matching: find.byType(PharmacyCardWidget),
  );

  testWidgets('shows the "Pharmacy Management" title', (tester) async {
    await pumpScreen(tester, loaded());
    expect(appTextOf(tester, TestKeys.appBarTitle), 'Pharmacy Management');
  });

  group('loading', () {
    testWidgets('shows the list skeleton while the first load runs', (
      tester,
    ) async {
      await pumpScreen(tester, const PharmacyState());

      expect(find.byType(PharmacyListSkeletonWidget), findsOneWidget);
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
        const PharmacyState(
          isLoading: false,
          error: _F.error,
          isRefreshing: true,
        ),
      );
      expect(find.byType(PharmacyListSkeletonWidget), findsOneWidget);
    });
  });

  group('error', () {
    testWidgets('first-load failure shows the error view and Retry works', (
      tester,
    ) async {
      await pumpScreen(
        tester,
        const PharmacyState(isLoading: false, error: _F.error),
      );

      expect(find.byType(AppErrorView), findsOneWidget);
      expect(appTextOf(tester, TestKeys.errorViewMessage), 'Server exploded');
      expect(find.byKey(const Key(TestKeys.pharmacyEmptyState)), findsNothing);

      await tester.tap(find.byKey(const Key(TestKeys.errorViewRetryButton)));
      await tester.pump();
      verify(() => cubit.refresh()).called(1);
    });

    testWidgets('an error with data on screen keeps the list', (tester) async {
      await pumpScreen(tester, loaded().copyWith(error: _F.error));
      expect(find.byType(AppErrorView), findsNothing);
      expect(find.byType(PharmacyCardWidget), findsNWidgets(3));
    });
  });

  group('data', () {
    testWidgets('shows the registered count, filters, search and cards', (
      tester,
    ) async {
      await pumpScreen(tester, loaded());

      expect(appTextOf(tester, TestKeys.numberOfRegistered), '3 registered');
      for (final filter in PharmacyFilter.values) {
        expect(
          find.byKey(Key('${TestKeys.pharmacyFilterTab}_${filter.name}')),
          findsOneWidget,
        );
      }
      expect(
        find.byKey(const Key(TestKeys.pharmacySearchField)),
        findsOneWidget,
      );
      expect(find.byType(PharmacyCardWidget), findsNWidgets(3));
    });

    testWidgets('the selected chip narrows the cards but not the total', (
      tester,
    ) async {
      await pumpScreen(tester, loaded(filter: PharmacyFilter.approved));

      expect(find.byType(PharmacyCardWidget), findsOneWidget);
      expect(appTextOf(tester, TestKeys.numberOfRegistered), '3 registered');
    });

    testWidgets('the search text narrows the cards', (tester) async {
      await pumpScreen(tester, loaded(query: 'aya'));
      // Owner "Aya" → Test Pharmacy.
      expect(find.byType(PharmacyCardWidget), findsOneWidget);
    });

    testWidgets('shows the empty state when nothing matches', (tester) async {
      await pumpScreen(tester, loaded(query: 'zzz'));

      expect(
        appTextOf(tester, TestKeys.pharmacyEmptyState),
        'No pharmacies found',
      );
      expect(find.byType(PharmacyCardWidget), findsNothing);
    });

    testWidgets('shows the empty state when there are no pharmacies at all', (
      tester,
    ) async {
      await pumpScreen(tester, loaded(pharmacies: const []));
      expect(
        find.byKey(const Key(TestKeys.pharmacyEmptyState)),
        findsOneWidget,
      );
      expect(appTextOf(tester, TestKeys.numberOfRegistered), '0 registered');
    });

    testWidgets('tapping a filter chip calls selectFilter', (tester) async {
      await pumpScreen(tester, loaded());

      await tester.tap(
        find.byKey(
          Key('${TestKeys.pharmacyFilterTab}_${PharmacyFilter.pending.name}'),
        ),
      );

      verify(() => cubit.selectFilter(PharmacyFilter.pending)).called(1);
    });

    testWidgets('typing in the search box calls search', (tester) async {
      await pumpScreen(tester, loaded());

      await tester.enterText(
        find.byKey(const Key(TestKeys.pharmacySearchField)),
        'egy',
      );

      verify(() => cubit.search('egy')).called(1);
    });

    testWidgets('shimmers the list while refreshing', (tester) async {
      await pumpScreen(tester, loaded(refreshing: true));
      expect(
        tester.widget<AppSkeleton>(find.byType(AppSkeleton)).enabled,
        true,
      );
      expect(find.byType(PharmacyCardWidget), findsNWidgets(3));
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
  });

  group('card actions', () {
    testWidgets('Verify on a card verifies that pharmacy', (tester) async {
      await pumpScreen(tester, loaded());

      await tester.tap(
        find.byKey(const Key('${TestKeys.pharmacyVerified}_p1')),
      );

      final verified =
          verify(() => cubit.verifyPharmacy(captureAny())).captured.single
              as PharmacyEntity;
      expect(verified.id, 'p1');
    });

    testWidgets('tapping a card opens its details', (tester) async {
      await pumpScreen(tester, loaded());

      await tester.tap(find.text('Yara Pharmacy'));

      final opened =
          verify(() => cubit.openPharmacyDetails(captureAny())).captured.single
              as PharmacyEntity;
      expect(opened.id, 'p1');
    });

    testWidgets('only the verifying card shows a loader', (tester) async {
      await pumpScreen(tester, loaded(verifyingId: 'p1'));

      expect(
        find.descendant(
          of: card('p1'),
          matching: find.byType(CircularProgressIndicator),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: card('p3'),
          matching: find.byType(CircularProgressIndicator),
        ),
        findsNothing,
      );
    });

    testWidgets('an approved pharmacy shows the done mark, not Verify', (
      tester,
    ) async {
      await pumpScreen(tester, loaded());

      // p2 is "Approved" on the server.
      expect(
        find.byKey(const Key('${TestKeys.pharmacyVerified}_p2')),
        findsNothing,
      );
      expect(
        find.byKey(const Key('${TestKeys.pharmacyVerified}_p1')),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key(TestKeys.pharmacyVerifiedDoneMark)),
        findsOneWidget,
      );
    });

    testWidgets('a locally verified id switches that card to the done mark', (
      tester,
    ) async {
      await pumpScreen(tester, loaded(verifiedIds: {'p1'}));

      expect(
        find.byKey(const Key('${TestKeys.pharmacyVerified}_p1')),
        findsNothing,
      );
      expect(
        find.byKey(const Key(TestKeys.pharmacyVerifiedDoneMark)),
        findsNWidgets(2),
      );
    });

    testWidgets('a failed Verify shows its error in a SnackBar', (
      tester,
    ) async {
      final controller = StreamController<PharmacyState>();
      addTearDown(controller.close);
      await pumpScreen(tester, loaded(), stream: controller.stream);

      controller.add(loaded().copyWith(actionError: _F.error));
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.byType(SnackBar), findsOneWidget);
      expect(find.text('Server exploded'), findsOneWidget);
      // The list stays visible under the SnackBar.
      expect(find.byType(PharmacyCardWidget), findsNWidgets(3));
    });
  });

  group('with the real cubit', () {
    late MockPharmacyUseCase getUseCase;
    late MockVerifyPharmacyUseCase verifyUseCase;
    late MockHomeGoRouter router;
    late PharmacyCubit realCubit;

    setUp(() {
      getUseCase = MockPharmacyUseCase();
      verifyUseCase = MockVerifyPharmacyUseCase();
      router = MockHomeGoRouter();
      realCubit = PharmacyCubit(getUseCase, verifyUseCase, router);
    });

    tearDown(() => realCubit.close());

    testWidgets('filter chips and search narrow the list together', (
      tester,
    ) async {
      when(() => getUseCase()).thenAnswer((_) async => Right(_F.pharmacies));
      await pumpScreen(tester, const PharmacyState(), override: realCubit);
      await realCubit.load();
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.byType(PharmacyCardWidget), findsNWidgets(3));

      await tester.tap(
        find.byKey(
          Key('${TestKeys.pharmacyFilterTab}_${PharmacyFilter.pending.name}'),
        ),
      );
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.byType(PharmacyCardWidget), findsOneWidget);
      expect(find.text('Yara Pharmacy'), findsOneWidget);

      await tester.tap(
        find.byKey(
          Key('${TestKeys.pharmacyFilterTab}_${PharmacyFilter.all.name}'),
        ),
      );
      await tester.enterText(
        find.byKey(const Key(TestKeys.pharmacySearchField)),
        'egy',
      );
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.byType(PharmacyCardWidget), findsOneWidget);
      expect(find.text('Egy Pharmacy'), findsOneWidget);
    });

    testWidgets('Verify → loader → done mark that survives the refetch', (
      tester,
    ) async {
      final pending = Completer<Either<AppError, Unit>>();
      when(() => getUseCase()).thenAnswer((_) async => Right(_F.pharmacies));
      when(() => verifyUseCase('p1')).thenAnswer((_) => pending.future);
      await pumpScreen(tester, const PharmacyState(), override: realCubit);
      await realCubit.load();
      await tester.pump(const Duration(milliseconds: 100));

      await tester.tap(
        find.byKey(const Key('${TestKeys.pharmacyVerified}_p1')),
      );
      await tester.pump(const Duration(milliseconds: 100));
      // Request in flight → this card shows a spinner.
      expect(
        find.descendant(
          of: card('p1'),
          matching: find.byType(CircularProgressIndicator),
        ),
        findsOneWidget,
      );

      pending.complete(const Right(unit));
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pump(const Duration(milliseconds: 100));

      // Done mark replaces the button; the refetch (server still says
      // "Pending") must not bring the Verify button back.
      expect(
        find.byKey(const Key('${TestKeys.pharmacyVerified}_p1')),
        findsNothing,
      );
      expect(
        find.byKey(const Key(TestKeys.pharmacyVerifiedDoneMark)),
        findsNWidgets(2),
      );
    });

    testWidgets('failed load → error view → Retry shows the list', (
      tester,
    ) async {
      var calls = 0;
      when(() => getUseCase()).thenAnswer(
        (_) async => calls++ == 0 ? const Left(_F.error) : Right(_F.pharmacies),
      );
      await pumpScreen(tester, const PharmacyState(), override: realCubit);
      await realCubit.load();
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.byType(AppErrorView), findsOneWidget);

      await tester.tap(find.byKey(const Key(TestKeys.errorViewRetryButton)));
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.byType(AppErrorView), findsNothing);
      expect(find.byType(PharmacyCardWidget), findsNWidgets(3));
    });
  });
}
