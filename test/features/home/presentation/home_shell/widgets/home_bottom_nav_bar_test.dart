/// Widget tests for `HomeBottomNavBar`: four icon-only items with tooltips,
/// selection state and tap reporting.
library;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pharmacy_app/core/constants/test_keys.dart';
import 'package:pharmacy_app/features/home/presentation/home_shell/widgets/home_bottom_nav_bar.dart';

import '../../../../../helpers/mocks/home_presentation_mocks.dart';

void main() {
  Future<void> pump(
    WidgetTester tester, {
    required int currentIndex,
    ValueChanged<int>? onTap,
  }) async {
    useTallPhone(tester);
    await tester.pumpWidget(
      homeHost(
        Align(
          alignment: Alignment.bottomCenter,
          child: HomeBottomNavBar(
            currentIndex: currentIndex,
            onTap: onTap ?? (_) {},
          ),
        ),
      ),
    );
    await tester.pump();
  }

  BottomNavigationBar bar(WidgetTester tester) =>
      tester.widget(find.byKey(const Key(TestKeys.homeBottomNavBar)));

  testWidgets('has four items with Home / Pharmacy / Rate / Users tooltips', (
    tester,
  ) async {
    await pump(tester, currentIndex: 0);

    expect(bar(tester).items.length, 4);
    for (final tooltip in ['Home', 'Pharmacy', 'Rate', 'Users']) {
      expect(find.byTooltip(tooltip), findsOneWidget, reason: tooltip);
    }
  });

  testWidgets('is icon-only (labels hidden)', (tester) async {
    await pump(tester, currentIndex: 0);

    expect(bar(tester).showSelectedLabels, false);
    expect(bar(tester).showUnselectedLabels, false);
  });

  testWidgets('reflects the current index', (tester) async {
    await pump(tester, currentIndex: 2);
    expect(bar(tester).currentIndex, 2);
  });

  testWidgets('reports the tapped index', (tester) async {
    final taps = <int>[];
    await pump(tester, currentIndex: 0, onTap: taps.add);

    await tester.tap(find.byTooltip('Users'));
    await tester.tap(find.byTooltip('Pharmacy'));

    expect(taps, [3, 1]);
  });
}
