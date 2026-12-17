/// Tests for [AppFilterTab], [AppFilterTabsWidget] and
/// [AppFilterTabChipWidget].
library;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pharmacy_app/core/themes/app_colors.dart';
import 'package:pharmacy_app/shared/presentation/widgets/app_filter_tab.dart';
import 'package:pharmacy_app/shared/presentation/widgets/app_filter_tab_chip_widget.dart';
import 'package:pharmacy_app/shared/presentation/widgets/app_filter_tabs_widget.dart';

import '../../../helpers/test_host.dart';

void main() {
  const allKey = Key('tab-all');
  const pendingKey = Key('tab-pending');
  const doneKey = Key('tab-done');

  const tabs = [
    AppFilterTab<String>(value: 'all', title: 'All', itemKey: allKey, count: 9),
    AppFilterTab<String>(
      value: 'pending',
      title: 'Pending',
      itemKey: pendingKey,
    ),
    AppFilterTab<String>(
      value: 'done',
      title: 'Done',
      itemKey: doneKey,
      count: 0,
    ),
  ];

  /// Fill colour of the chip's container.
  Color? chipColor(WidgetTester tester, Key key) {
    final container = tester.widget<Container>(
      find.descendant(of: find.byKey(key), matching: find.byType(Container)),
    );
    return (container.decoration as BoxDecoration).color;
  }

  test('AppFilterTab holds its configuration (count is optional)', () {
    expect(tabs[0].count, 9);
    expect(tabs[1].count, isNull);
    expect(tabs[1].value, 'pending');
    expect(tabs[1].itemKey, pendingKey);
  });

  group('AppFilterTabsWidget', () {
    Future<void> pump(
      WidgetTester tester, {
      String selected = 'all',
      ValueChanged<String>? onSelected,
    }) => tester.pumpWidget(
      testHost(
        AppFilterTabsWidget<String>(
          tabs: tabs,
          selectedValue: selected,
          onSelected: onSelected ?? (_) {},
        ),
      ),
    );

    testWidgets('titles append the count only when one is given', (
      tester,
    ) async {
      await pump(tester);
      expect(find.text('All (9)'), findsOneWidget);
      expect(find.text('Pending'), findsOneWidget);
      // A zero count is still shown.
      expect(find.text('Done (0)'), findsOneWidget);
    });

    testWidgets('only the selected tab is filled with the brand color', (
      tester,
    ) async {
      await pump(tester, selected: 'pending');
      expect(chipColor(tester, pendingKey), AppColors.primaryColor);
      expect(chipColor(tester, allKey), AppColors.textWhite);
      expect(chipColor(tester, doneKey), AppColors.textWhite);
    });

    testWidgets('tapping a tab reports its value', (tester) async {
      final picked = <String>[];
      await pump(tester, onSelected: picked.add);

      await tester.tap(find.byKey(doneKey));
      await tester.tap(find.byKey(pendingKey));
      expect(picked, ['done', 'pending']);
    });

    testWidgets('an empty tab list renders nothing and does not crash', (
      tester,
    ) async {
      await tester.pumpWidget(
        testHost(
          AppFilterTabsWidget<String>(
            tabs: const [],
            selectedValue: 'x',
            onSelected: (_) {},
          ),
        ),
      );
      expect(find.byType(AppFilterTabChipWidget), findsNothing);
    });
  });

  group('AppFilterTabChipWidget', () {
    testWidgets('selected vs unselected styling and tap callback', (
      tester,
    ) async {
      var taps = 0;
      Future<void> pump(bool selected) => tester.pumpWidget(
        testHost(
          AppFilterTabChipWidget(
            key: const Key('chip'),
            title: 'Chip',
            isSelected: selected,
            onTap: () => taps++,
          ),
        ),
      );

      await pump(true);
      expect(chipColor(tester, const Key('chip')), AppColors.primaryColor);
      await pump(false);
      expect(chipColor(tester, const Key('chip')), AppColors.textWhite);

      await tester.tap(find.text('Chip'));
      expect(taps, 1);
    });
  });
}
