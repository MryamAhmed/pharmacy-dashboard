/// Widget tests for the Home tab counter cards: `HomeDashboardItemWidget`
/// (one card) and `HomeDashboardItemsWidget` (the seven-card grid).
library;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pharmacy_app/core/constants/test_keys.dart';
import 'package:pharmacy_app/features/home/domain/entities/home_summary_entity.dart';
import 'package:pharmacy_app/features/home/presentation/home_tab/widgets/home_dashboard_item_widget.dart';
import 'package:pharmacy_app/features/home/presentation/home_tab/widgets/home_dashboard_items_widget.dart';

import '../../../../../helpers/fixtures/home_presentation_fixtures.dart';
import '../../../../../helpers/mocks/home_presentation_mocks.dart';

typedef _F = HomePresentationFixtures;

void main() {
  setUpAll(loadTestFonts);

  group('HomeDashboardItemWidget', () {
    testWidgets('shows its title, subtitle and a coloured side bar', (
      tester,
    ) async {
      useTallPhone(tester);
      await tester.pumpWidget(
        homeHost(
          const HomeDashboardItemWidget(
            itemColor: Colors.green,
            title: '42',
            titleKey: 'myTitle',
            subTitle: 'Doctors',
            subTitleKey: 'mySub',
          ),
        ),
      );

      expect(appTextOf(tester, 'myTitle'), '42');
      expect(appTextOf(tester, 'mySub'), 'Doctors');
      // The title is painted in the card's accent colour.
      final title = tester.widget<Text>(
        find.descendant(
          of: find.byKey(const Key('myTitle')),
          matching: find.byType(Text),
        ),
      );
      expect(title.style?.color, Colors.green);
    });
  });

  group('HomeDashboardItemsWidget', () {
    Future<void> pump(WidgetTester tester, HomeSummaryEntity summary) async {
      useTallPhone(tester);
      await tester.pumpWidget(
        homeHost(
          SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: HomeDashboardItemsWidget(homeSummaryEntity: summary),
          ),
        ),
      );
    }

    testWidgets('maps every counter to its own card', (tester) async {
      await pump(tester, _F.summary);

      // Card order: users, active jobs, pharmacies, applications, reviews,
      // closed jobs, approved applications.
      expect(appTextOf(tester, TestKeys.homeDashboardTitle1), '11');
      expect(appTextOf(tester, TestKeys.homeDashboardTitle2), '33');
      expect(appTextOf(tester, TestKeys.homeDashboardTitle3), '22');
      expect(appTextOf(tester, TestKeys.homeDashboardTitle4), '44');
      expect(appTextOf(tester, TestKeys.homeDashboardTitle5), '55');
      expect(appTextOf(tester, TestKeys.homeDashboardTitle6), '66');
      expect(appTextOf(tester, TestKeys.homeDashboardTitle7), '77');
    });

    testWidgets('labels each card with its localized subtitle', (tester) async {
      await pump(tester, _F.summary);

      expect(appTextOf(tester, TestKeys.homeDashboardSubTitle1), 'Users');
      expect(appTextOf(tester, TestKeys.homeDashboardSubTitle2), 'Active Jobs');
      expect(appTextOf(tester, TestKeys.homeDashboardSubTitle3), 'Pharmacies');
      expect(
        appTextOf(tester, TestKeys.homeDashboardSubTitle4),
        'Applications',
      );
      expect(appTextOf(tester, TestKeys.homeDashboardSubTitle5), 'Reviews');
      expect(appTextOf(tester, TestKeys.homeDashboardSubTitle6), 'Closed Jobs');
      expect(
        appTextOf(tester, TestKeys.homeDashboardSubTitle7),
        'Approved Applications',
      );
    });

    testWidgets('an empty summary shows zeros everywhere', (tester) async {
      await pump(tester, const HomeSummaryEntity());

      for (final key in [
        TestKeys.homeDashboardTitle1,
        TestKeys.homeDashboardTitle2,
        TestKeys.homeDashboardTitle3,
        TestKeys.homeDashboardTitle4,
        TestKeys.homeDashboardTitle5,
        TestKeys.homeDashboardTitle6,
        TestKeys.homeDashboardTitle7,
      ]) {
        expect(appTextOf(tester, key), '0');
      }
    });

    testWidgets('renders seven cards', (tester) async {
      await pump(tester, _F.summary);
      expect(find.byType(HomeDashboardItemWidget), findsNWidgets(7));
    });
  });
}
