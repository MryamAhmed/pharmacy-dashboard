/// Widget tests for `PharmacyDetailsScreen`: header, Pharmacy/Owner tabs,
/// documents, the Verify / Reject bar (confirm dialog, loaders, disabled and
/// done states) and the failure SnackBar; plus real-cubit flows.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pharmacy_app/core/constants/test_keys.dart';
import 'package:pharmacy_app/core/enums/pharmacy_details_tab.dart';
import 'package:pharmacy_app/features/home/presentation/pharmacy_management_tab/pharmacy_details/cubit/pharmacy_datails_cubit.dart';
import 'package:pharmacy_app/features/home/presentation/pharmacy_management_tab/pharmacy_details/cubit/pharmacy_details_states.dart';
import 'package:pharmacy_app/features/home/presentation/pharmacy_management_tab/pharmacy_details/screens/pharmacy_details_screen.dart';
import 'package:pharmacy_app/features/home/presentation/pharmacy_management_tab/pharmacy_details/widgets/owner_information_section_widget.dart';
import 'package:pharmacy_app/features/home/presentation/pharmacy_management_tab/pharmacy_details/widgets/pharmacy_information_section_widget.dart';
import 'package:pharmacy_app/shared/domain/entities/app_error.dart';

import '../../../../../../helpers/fixtures/home_presentation_fixtures.dart';
import '../../../../../../helpers/mocks/home_presentation_mocks.dart';

typedef _F = HomePresentationFixtures;

const _taxCardUri = 'data:image/png;base64,AAAA';

void main() {
  late MockPharmacyDetailsCubit cubit;

  setUpAll(() async {
    await loadTestFonts();
    registerFallbackValue(PharmacyDetailsTab.pharmacy);
  });

  setUp(() {
    cubit = MockPharmacyDetailsCubit();
    when(() => cubit.changeTab(any())).thenReturn(null);
    when(() => cubit.verify()).thenAnswer((_) async {});
    when(() => cubit.reject()).thenAnswer((_) async {});
    when(
      () => cubit.openDocument(any(), source: any(named: 'source')),
    ).thenReturn(null);
  });

  Future<void> pumpScreen(
    WidgetTester tester,
    PharmacyDetailsState state, {
    Stream<PharmacyDetailsState>? stream,
    PharmacyDetailsCubit? override,
  }) async {
    useTallPhone(tester);
    if (override == null) stubCubit(cubit, state, stream: stream);
    await tester.pumpWidget(
      homeHost(
        const PharmacyDetailsScreen(key: Key(TestKeys.pharmacyDetailsPage)),
        providers: [
          BlocProvider<PharmacyDetailsCubit>.value(value: override ?? cubit),
        ],
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));
  }

  PharmacyDetailsState stateFor({
    String status = 'Pending',
    PharmacyDetailsTab tab = PharmacyDetailsTab.pharmacy,
    bool verifying = false,
    bool rejecting = false,
    bool done = false,
    String? taxCard,
    String? nationalId,
  }) => PharmacyDetailsState(
    pharmacy: _F.pharmacy(
      status: status,
      taxCard: taxCard,
      ownerNationalId: nationalId,
    ),
    selectedTab: tab,
    isVerifying: verifying,
    isRejecting: rejecting,
    isVerifyDone: done,
  );

  ElevatedButton buttonOf(WidgetTester tester, String key) => tester.widget(
    find.descendant(
      of: find.byKey(Key(key)),
      matching: find.byType(ElevatedButton),
    ),
  );

  group('header and Pharmacy tab', () {
    testWidgets('shows the pharmacy name, address and avatar letter', (
      tester,
    ) async {
      await pumpScreen(tester, stateFor());

      expect(
        appTextOf(tester, TestKeys.pharmacyDetailsName),
        'Al Shifa Pharmacy',
      );
      expect(
        appTextOf(tester, TestKeys.pharmacyDetailsAddress),
        '12 Nile Street, Cairo',
      );
      expect(appTextOf(tester, TestKeys.textAvatarLabel), 'A');
    });

    testWidgets('the Pharmacy section is the default with its rows', (
      tester,
    ) async {
      await pumpScreen(tester, stateFor());

      expect(find.byType(PharmacyInformationSectionWidget), findsOneWidget);
      expect(find.byType(OwnerInformationSectionWidget), findsNothing);
      expect(find.text('0100000001'), findsOneWidget);
      expect(find.text('Retail'), findsOneWidget);
      expect(find.text('https://alshifa.example'), findsOneWidget);
      expect(find.text('Documents Uploaded'), findsOneWidget);
    });

    testWidgets('the Tax Card View button is disabled without a usable file', (
      tester,
    ) async {
      await pumpScreen(tester, stateFor(taxCard: 'junk'));

      expect(
        buttonOf(tester, TestKeys.pharmacyDetailsDocumentViewButton).onPressed,
        isNull,
      );
    });

    testWidgets('View opens the tax card in the preview', (tester) async {
      await pumpScreen(tester, stateFor(taxCard: _taxCardUri));

      await tester.tap(
        find.byKey(const Key(TestKeys.pharmacyDetailsDocumentViewButton)),
      );

      verify(
        () => cubit.openDocument('Tax Card', source: _taxCardUri),
      ).called(1);
    });
  });

  group('tabs', () {
    testWidgets('tapping Owner asks the cubit to switch', (tester) async {
      await pumpScreen(tester, stateFor());

      await tester.tap(find.byKey(const Key(TestKeys.pharmacyDetailsOwnerTab)));

      verify(() => cubit.changeTab(PharmacyDetailsTab.owner)).called(1);
    });

    testWidgets('tapping Pharmacy asks the cubit to switch back', (
      tester,
    ) async {
      await pumpScreen(tester, stateFor(tab: PharmacyDetailsTab.owner));

      await tester.tap(find.byKey(const Key(TestKeys.pharmacyDetailsTab)));

      verify(() => cubit.changeTab(PharmacyDetailsTab.pharmacy)).called(1);
    });

    testWidgets(
      'the Owner tab shows the owner\'s data with a localized gender',
      (tester) async {
        await pumpScreen(tester, stateFor(tab: PharmacyDetailsTab.owner));

        expect(find.byType(OwnerInformationSectionWidget), findsOneWidget);
        expect(find.text('Hassan Ali'), findsOneWidget);
        expect(find.text('0100000002'), findsOneWidget);
        expect(find.text('Cairo University'), findsOneWidget);
        expect(find.text('Male'), findsOneWidget);
        // The birth date is formatted for the locale.
        expect(find.text('May 17, 1990'), findsOneWidget);
      },
    );

    testWidgets('the owner ID document opens only when it is a real file', (
      tester,
    ) async {
      await pumpScreen(
        tester,
        stateFor(tab: PharmacyDetailsTab.owner, nationalId: _taxCardUri),
      );

      await tester.tap(
        find.byKey(const Key(TestKeys.pharmacyDetailsDocumentViewButton)),
      );

      verify(
        () =>
            cubit.openDocument('Owner National ID (PDF)', source: _taxCardUri),
      ).called(1);
    });

    testWidgets('a plain national-ID NUMBER is not treated as a document', (
      tester,
    ) async {
      await pumpScreen(
        tester,
        stateFor(tab: PharmacyDetailsTab.owner, nationalId: '29001010101010'),
      );
      expect(
        buttonOf(tester, TestKeys.pharmacyDetailsDocumentViewButton).onPressed,
        isNull,
      );
    });
  });

  group('actions bar', () {
    testWidgets('shows Verify and Reject for a pending pharmacy', (
      tester,
    ) async {
      await pumpScreen(tester, stateFor());

      expect(
        find.byKey(const Key(TestKeys.pharmacyDetailsVerifyButton)),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key(TestKeys.pharmacyDetailsRejectButton)),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key(TestKeys.pharmacyDetailsVerifiedDoneMark)),
        findsNothing,
      );
      expect(
        buttonOf(tester, TestKeys.pharmacyDetailsVerifyButton).onPressed,
        isNotNull,
      );
      expect(
        buttonOf(tester, TestKeys.pharmacyDetailsRejectButton).onPressed,
        isNotNull,
      );
    });

    testWidgets('Verify calls the cubit straight away (no dialog)', (
      tester,
    ) async {
      await pumpScreen(tester, stateFor());

      await tester.tap(
        find.byKey(const Key(TestKeys.pharmacyDetailsVerifyButton)),
      );
      await tester.pump(const Duration(milliseconds: 300));

      verify(() => cubit.verify()).called(1);
      expect(find.byKey(const Key(TestKeys.confirmDialog)), findsNothing);
    });

    testWidgets('Reject asks for confirmation and does nothing on Cancel', (
      tester,
    ) async {
      await pumpScreen(tester, stateFor());

      await tester.tap(
        find.byKey(const Key(TestKeys.pharmacyDetailsRejectButton)),
      );
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('Reject this pharmacy?'), findsOneWidget);
      verifyNever(() => cubit.reject());

      await tester.tap(
        find.byKey(const Key(TestKeys.confirmDialogCancelButton)),
      );
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.byKey(const Key(TestKeys.confirmDialog)), findsNothing);
      verifyNever(() => cubit.reject());
    });

    testWidgets('confirming Reject calls the cubit', (tester) async {
      await pumpScreen(tester, stateFor());

      await tester.tap(
        find.byKey(const Key(TestKeys.pharmacyDetailsRejectButton)),
      );
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(
        find.byKey(const Key(TestKeys.confirmDialogConfirmButton)),
      );
      await tester.pump(const Duration(milliseconds: 300));

      verify(() => cubit.reject()).called(1);
    });

    testWidgets('while verifying: loader on Verify, Reject disabled', (
      tester,
    ) async {
      await pumpScreen(tester, stateFor(verifying: true));

      expect(
        find.descendant(
          of: find.byKey(const Key(TestKeys.pharmacyDetailsVerifyButton)),
          matching: find.byType(CircularProgressIndicator),
        ),
        findsOneWidget,
      );
      expect(
        buttonOf(tester, TestKeys.pharmacyDetailsVerifyButton).onPressed,
        isNull,
      );
      expect(
        buttonOf(tester, TestKeys.pharmacyDetailsRejectButton).onPressed,
        isNull,
      );
    });

    testWidgets('while rejecting: loader on Reject, Verify disabled', (
      tester,
    ) async {
      await pumpScreen(tester, stateFor(rejecting: true));

      expect(
        find.descendant(
          of: find.byKey(const Key(TestKeys.pharmacyDetailsRejectButton)),
          matching: find.byType(CircularProgressIndicator),
        ),
        findsOneWidget,
      );
      expect(
        buttonOf(tester, TestKeys.pharmacyDetailsVerifyButton).onPressed,
        isNull,
      );
      expect(
        buttonOf(tester, TestKeys.pharmacyDetailsRejectButton).onPressed,
        isNull,
      );
    });

    testWidgets('after a successful verify the done mark replaces Verify', (
      tester,
    ) async {
      await pumpScreen(tester, stateFor(done: true));

      expect(
        find.byKey(const Key(TestKeys.pharmacyDetailsVerifiedDoneMark)),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key(TestKeys.pharmacyDetailsVerifyButton)),
        findsNothing,
      );
      // Reject is disabled until the screen closes.
      expect(
        buttonOf(tester, TestKeys.pharmacyDetailsRejectButton).onPressed,
        isNull,
      );
    });

    testWidgets('an already verified pharmacy shows the done mark', (
      tester,
    ) async {
      await pumpScreen(tester, stateFor(status: 'Verified'));

      expect(
        find.byKey(const Key(TestKeys.pharmacyDetailsVerifiedDoneMark)),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key(TestKeys.pharmacyDetailsVerifyButton)),
        findsNothing,
      );
      // Reject stays available to remove the verification.
      expect(
        buttonOf(tester, TestKeys.pharmacyDetailsRejectButton).onPressed,
        isNotNull,
      );
    });

    testWidgets('a failed action shows its error in a SnackBar', (
      tester,
    ) async {
      final controller = StreamController<PharmacyDetailsState>();
      addTearDown(controller.close);
      await pumpScreen(tester, stateFor(), stream: controller.stream);

      controller.add(stateFor().copyWith(error: _F.error));
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.byType(SnackBar), findsOneWidget);
      expect(find.text('Server exploded'), findsOneWidget);
    });
  });

  group('with the real cubit', () {
    late MockVerifyPharmacyUseCase verifyUseCase;
    late MockUnverifyPharmacyUseCase unverifyUseCase;
    late MockHomeGoRouter router;
    late PharmacyDetailsCubit realCubit;

    setUp(() {
      verifyUseCase = MockVerifyPharmacyUseCase();
      unverifyUseCase = MockUnverifyPharmacyUseCase();
      router = MockHomeGoRouter();
      realCubit = PharmacyDetailsCubit(
        _F.pharmacy(),
        verifyUseCase,
        unverifyUseCase,
        router,
      );
    });

    tearDown(() => realCubit.close());

    testWidgets('switches between the Pharmacy and Owner sections', (
      tester,
    ) async {
      await pumpScreen(tester, stateFor(), override: realCubit);

      await tester.tap(find.byKey(const Key(TestKeys.pharmacyDetailsOwnerTab)));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byType(OwnerInformationSectionWidget), findsOneWidget);
      expect(find.byType(PharmacyInformationSectionWidget), findsNothing);

      await tester.tap(find.byKey(const Key(TestKeys.pharmacyDetailsTab)));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byType(PharmacyInformationSectionWidget), findsOneWidget);
    });

    testWidgets('Verify shows the done mark, then the screen pops with true', (
      tester,
    ) async {
      when(
        () => verifyUseCase('p1'),
      ).thenAnswer((_) async => const Right(unit));
      await pumpScreen(tester, stateFor(), override: realCubit);

      await tester.tap(
        find.byKey(const Key(TestKeys.pharmacyDetailsVerifyButton)),
      );
      await tester.pump(const Duration(milliseconds: 100));

      // Done mark is visible BEFORE the delayed pop.
      expect(
        find.byKey(const Key(TestKeys.pharmacyDetailsVerifiedDoneMark)),
        findsOneWidget,
      );
      verifyNever(() => router.pop(any()));

      await tester.pump(const Duration(seconds: 1));
      verify(() => router.pop(true)).called(1);
    });

    testWidgets(
      'a failed Verify shows the error and keeps both buttons usable',
      (tester) async {
        when(
          () => verifyUseCase('p1'),
        ).thenAnswer((_) async => const Left(_F.error));
        await pumpScreen(tester, stateFor(), override: realCubit);

        await tester.tap(
          find.byKey(const Key(TestKeys.pharmacyDetailsVerifyButton)),
        );
        await tester.pump(const Duration(milliseconds: 100));
        await tester.pump(const Duration(milliseconds: 100));

        expect(find.text('Server exploded'), findsOneWidget);
        expect(
          buttonOf(tester, TestKeys.pharmacyDetailsVerifyButton).onPressed,
          isNotNull,
        );
        expect(
          buttonOf(tester, TestKeys.pharmacyDetailsRejectButton).onPressed,
          isNotNull,
        );
      },
    );

    testWidgets('confirmed Reject calls unverify and pops with true', (
      tester,
    ) async {
      final pending = Completer<Either<AppError, Unit>>();
      when(() => unverifyUseCase('p1')).thenAnswer((_) => pending.future);
      await pumpScreen(tester, stateFor(), override: realCubit);

      await tester.tap(
        find.byKey(const Key(TestKeys.pharmacyDetailsRejectButton)),
      );
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(
        find.byKey(const Key(TestKeys.confirmDialogConfirmButton)),
      );
      await tester.pump(const Duration(milliseconds: 300));

      // In flight: Reject shows its loader.
      expect(
        find.descendant(
          of: find.byKey(const Key(TestKeys.pharmacyDetailsRejectButton)),
          matching: find.byType(CircularProgressIndicator),
        ),
        findsOneWidget,
      );

      pending.complete(const Right(unit));
      await tester.pump(const Duration(milliseconds: 100));
      verify(() => router.pop(true)).called(1);
    });
  });
}
