/// Widget tests for the pharmacy details building blocks: header, info rows,
/// tab pill, document row, verified mark and the Pharmacy / Owner sections
/// (including their "-" placeholders).
library;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pharmacy_app/core/constants/test_keys.dart';
import 'package:pharmacy_app/features/home/domain/entities/pharmacy_entity.dart';
import 'package:pharmacy_app/features/home/presentation/pharmacy_management_tab/pharmacy_details/cubit/pharmacy_datails_cubit.dart';
import 'package:pharmacy_app/features/home/presentation/pharmacy_management_tab/pharmacy_details/cubit/pharmacy_details_states.dart';
import 'package:pharmacy_app/features/home/presentation/pharmacy_management_tab/pharmacy_details/widgets/information_tab_item_widget.dart';
import 'package:pharmacy_app/features/home/presentation/pharmacy_management_tab/pharmacy_details/widgets/information_widget.dart';
import 'package:pharmacy_app/features/home/presentation/pharmacy_management_tab/pharmacy_details/widgets/owner_information_section_widget.dart';
import 'package:pharmacy_app/features/home/presentation/pharmacy_management_tab/pharmacy_details/widgets/pharmacy_details_verified_mark_widget.dart';
import 'package:pharmacy_app/features/home/presentation/pharmacy_management_tab/pharmacy_details/widgets/pharmacy_document_widget.dart';
import 'package:pharmacy_app/features/home/presentation/pharmacy_management_tab/pharmacy_details/widgets/pharmacy_info_title.dart';
import 'package:pharmacy_app/features/home/presentation/pharmacy_management_tab/pharmacy_details/widgets/pharmacy_information_section_widget.dart';
import 'package:pharmacy_app/shared/presentation/widgets/app_cached_image.dart';

import '../../../../../../helpers/fixtures/home_presentation_fixtures.dart';
import '../../../../../../helpers/mocks/home_presentation_mocks.dart';

typedef _F = HomePresentationFixtures;

const _fileUri = 'data:image/png;base64,AAAA';

void main() {
  late MockPharmacyDetailsCubit cubit;

  setUpAll(loadTestFonts);

  setUp(() {
    cubit = MockPharmacyDetailsCubit();
    stubCubit(cubit, PharmacyDetailsState(pharmacy: _F.pharmacy()));
    when(
      () => cubit.openDocument(any(), source: any(named: 'source')),
    ).thenReturn(null);
  });

  Future<void> pump(WidgetTester tester, Widget child) async {
    useTallPhone(tester);
    await tester.pumpWidget(
      homeHost(
        SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: child,
        ),
        providers: [BlocProvider<PharmacyDetailsCubit>.value(value: cubit)],
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));
  }

  group('PharmacyInfoTitle', () {
    testWidgets('shows the letter avatar, name and address without a logo', (
      tester,
    ) async {
      await pump(tester, PharmacyInfoTitle(pharmacy: _F.pharmacy()));

      expect(appTextOf(tester, TestKeys.textAvatarLabel), 'A');
      expect(
        appTextOf(tester, TestKeys.pharmacyDetailsName),
        'Al Shifa Pharmacy',
      );
      expect(
        appTextOf(tester, TestKeys.pharmacyDetailsAddress),
        '12 Nile Street, Cairo',
      );
    });

    testWidgets('shows the cached image when there is a logo', (tester) async {
      await pump(
        tester,
        PharmacyInfoTitle(pharmacy: _F.pharmacy(logo: _fileUri)),
      );
      expect(find.byType(AppCachedImage), findsOneWidget);
      expect(find.byKey(const Key(TestKeys.textAvatarLabel)), findsNothing);
    });

    testWidgets('falls back to the owner, then "Unnamed"', (tester) async {
      await pump(
        tester,
        PharmacyInfoTitle(
          pharmacy: _F.pharmacy(name: ' ', owner: 'Hassan'),
        ),
      );
      expect(appTextOf(tester, TestKeys.pharmacyDetailsName), 'Hassan');

      await pump(
        tester,
        PharmacyInfoTitle(pharmacy: _F.pharmacy(name: null, owner: null)),
      );
      expect(appTextOf(tester, TestKeys.pharmacyDetailsName), 'Unnamed');
      expect(appTextOf(tester, TestKeys.textAvatarLabel), '');
    });
  });

  group('InformationWidget', () {
    testWidgets('shows a title and its value', (tester) async {
      await pump(tester, const InformationWidget(title: 'Phone', value: '010'));
      expect(find.text('Phone'), findsOneWidget);
      expect(find.text('010'), findsOneWidget);
    });
  });

  group('InformationTabItemWidget', () {
    testWidgets('shows its label and reports taps', (tester) async {
      var taps = 0;
      await pump(
        tester,
        InformationTabItemWidget(
          key: const Key('pill'),
          label: 'Owner',
          isSelected: false,
          onTap: () => taps++,
        ),
      );

      await tester.tap(find.text('Owner'));
      expect(taps, 1);
    });

    testWidgets('only the selected pill is white', (tester) async {
      Color? fill(bool selected) {
        final pill = tester.widget<AnimatedContainer>(
          find.descendant(
            of: find.byKey(const Key('pill')),
            matching: find.byType(AnimatedContainer),
          ),
        );
        return (pill.decoration as BoxDecoration).color;
      }

      await pump(
        tester,
        InformationTabItemWidget(
          key: const Key('pill'),
          label: 'A',
          isSelected: true,
          onTap: () {},
        ),
      );
      expect(fill(true), Colors.white);

      await pump(
        tester,
        InformationTabItemWidget(
          key: const Key('pill'),
          label: 'A',
          isSelected: false,
          onTap: () {},
        ),
      );
      expect(fill(false), Colors.transparent);
    });
  });

  group('PharmacyDocumentWidget', () {
    testWidgets('shows the document name and an enabled View button', (
      tester,
    ) async {
      var views = 0;
      await pump(
        tester,
        PharmacyDocumentWidget(name: 'Tax Card', onViewPressed: () => views++),
      );

      expect(
        appTextOf(tester, TestKeys.pharmacyDetailsDocumentName),
        'Tax Card',
      );
      await tester.tap(
        find.byKey(const Key(TestKeys.pharmacyDetailsDocumentViewButton)),
      );
      expect(views, 1);
    });

    testWidgets('View is disabled when there is no file', (tester) async {
      await pump(tester, const PharmacyDocumentWidget(name: 'Tax Card'));

      final button = tester.widget<ElevatedButton>(
        find.descendant(
          of: find.byKey(const Key(TestKeys.pharmacyDetailsDocumentViewButton)),
          matching: find.byType(ElevatedButton),
        ),
      );
      expect(button.onPressed, isNull);
    });

    testWidgets('a very long name does not overflow the row', (tester) async {
      await pump(
        tester,
        PharmacyDocumentWidget(
          name: List.filled(20, 'Document').join(' '),
          onViewPressed: () {},
        ),
      );
      expect(tester.takeException(), isNull);
    });
  });

  group('PharmacyDetailsVerifiedMarkWidget', () {
    testWidgets('is a white check with a "Verified" semantic label', (
      tester,
    ) async {
      await pump(tester, const PharmacyDetailsVerifiedMarkWidget());

      expect(
        find.byKey(const Key(TestKeys.pharmacyDetailsVerifiedDoneMark)),
        findsOneWidget,
      );
      final icon = tester.widget<Icon>(find.byType(Icon));
      expect(icon.icon, Icons.check_circle);
      expect(icon.semanticLabel, 'Verified');
    });
  });

  group('PharmacyInformationSectionWidget', () {
    testWidgets('shows the pharmacy rows and the Tax Card document', (
      tester,
    ) async {
      await pump(
        tester,
        PharmacyInformationSectionWidget(
          pharmacy: _F.pharmacy(taxCard: _fileUri),
        ),
      );

      expect(
        find.byKey(const Key(TestKeys.pharmacyDetailsPharmacySection)),
        findsOneWidget,
      );
      for (final label in ['Phone', 'Industry', 'Owner Name', 'Website']) {
        expect(find.text(label), findsOneWidget, reason: label);
      }
      expect(find.text('Hassan Ali'), findsOneWidget);
      expect(find.text('Tax Card'), findsOneWidget);
    });

    testWidgets('empty values show "-"', (tester) async {
      await pump(
        tester,
        PharmacyInformationSectionWidget(pharmacy: PharmacyEntity()),
      );
      // phone, industry, owner, website.
      expect(find.text('-'), findsNWidgets(4));
    });

    testWidgets('the View button opens the document through the cubit', (
      tester,
    ) async {
      await pump(
        tester,
        PharmacyInformationSectionWidget(
          pharmacy: _F.pharmacy(taxCard: _fileUri),
        ),
      );

      await tester.tap(
        find.byKey(const Key(TestKeys.pharmacyDetailsDocumentViewButton)),
      );

      verify(() => cubit.openDocument('Tax Card', source: _fileUri)).called(1);
    });
  });

  group('OwnerInformationSectionWidget', () {
    testWidgets('shows the owner rows', (tester) async {
      await pump(
        tester,
        OwnerInformationSectionWidget(pharmacy: _F.pharmacy()),
      );

      expect(
        find.byKey(const Key(TestKeys.pharmacyDetailsOwnerSection)),
        findsOneWidget,
      );
      for (final label in [
        'Owner Name',
        'Phone number',
        'University',
        'Faculty',
        'Specification',
        'Date of birth',
        'Gender',
      ]) {
        expect(find.text(label), findsOneWidget, reason: label);
      }
      expect(find.text('Clinical'), findsOneWidget);
      expect(find.text('Male'), findsOneWidget);
    });

    testWidgets('an unparseable birth date is shown as the API sent it', (
      tester,
    ) async {
      await pump(
        tester,
        OwnerInformationSectionWidget(
          pharmacy: PharmacyEntity(ownerDateOfBirth: 'long ago'),
        ),
      );
      expect(find.text('long ago'), findsOneWidget);
    });

    testWidgets('empty values show "-"', (tester) async {
      await pump(
        tester,
        OwnerInformationSectionWidget(pharmacy: PharmacyEntity()),
      );
      // name, phone, university, faculty, specification, birth date, gender.
      expect(find.text('-'), findsNWidgets(7));
    });
  });
}
