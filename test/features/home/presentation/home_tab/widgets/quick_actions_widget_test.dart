/// Widget tests for the Home tab Quick Actions: `QuickActionsItemWidget`
/// (one tile) and `QuickActionsWidget` (the three tiles that switch tabs).
library;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pharmacy_app/core/constants/test_keys.dart';
import 'package:pharmacy_app/core/enums/home_shell_tab.dart';
import 'package:pharmacy_app/core/enums/pharmacy_filter.dart';
import 'package:pharmacy_app/features/home/presentation/home_tab/widgets/quick_actions_item_widget.dart';
import 'package:pharmacy_app/features/home/presentation/home_tab/widgets/quick_actions_widget.dart';
import 'package:pharmacy_app/features/home/presentation/pharmacy_management_tab/pharmcy/cubit/pharmacy_cubit.dart';
import 'package:pharmacy_app/features/home/presentation/pharmacy_management_tab/pharmcy/cubit/pharmacy_states.dart';

import '../../../../../helpers/mocks/home_presentation_mocks.dart';

void main() {
  setUpAll(() async {
    await loadTestFonts();
    // `any()` on an enum parameter needs a fallback value.
    registerFallbackValue(PharmacyFilter.all);
  });

  group('QuickActionsItemWidget', () {
    testWidgets('shows its label and calls onTap when tapped', (tester) async {
      useTallPhone(tester);
      var taps = 0;
      await tester.pumpWidget(
        homeHost(
          QuickActionsItemWidget(
            itemColor: Colors.blue,
            itemKey: 'tile',
            itemName: 'Do something',
            onTap: () => taps++,
          ),
        ),
      );

      expect(find.text('Do something'), findsOneWidget);
      await tester.tap(find.byKey(const Key('tile')));
      expect(taps, 1);
    });
  });

  group('QuickActionsWidget', () {
    late MockPharmacyCubit pharmacyCubit;
    late List<HomeShellTab> openedTabs;

    setUp(() {
      pharmacyCubit = MockPharmacyCubit();
      stubCubit(pharmacyCubit, const PharmacyState());
      when(() => pharmacyCubit.selectFilter(any())).thenReturn(null);
      openedTabs = [];
    });

    Future<void> pump(WidgetTester tester) async {
      useTallPhone(tester);
      await tester.pumpWidget(
        homeHost(
          QuickActionsWidget(onOpenTab: openedTabs.add),
          providers: [BlocProvider<PharmacyCubit>.value(value: pharmacyCubit)],
        ),
      );
    }

    testWidgets('shows the title and the three localized actions', (
      tester,
    ) async {
      await pump(tester);

      expect(appTextOf(tester, TestKeys.homeQuickActions), 'Quick Actions');
      expect(find.text('Approve Rating'), findsOneWidget);
      expect(find.text('Verify Users'), findsOneWidget);
      expect(find.text('Verify Pharmacies'), findsOneWidget);
    });

    testWidgets('Approve Rating opens the Rate tab', (tester) async {
      await pump(tester);

      await tester.tap(find.byKey(const Key(TestKeys.approveRating)));

      expect(openedTabs, [HomeShellTab.rates]);
      verifyNever(() => pharmacyCubit.selectFilter(any()));
    });

    testWidgets('Verify Users opens the Users tab', (tester) async {
      await pump(tester);

      await tester.tap(find.byKey(const Key(TestKeys.verifyUsers)));

      expect(openedTabs, [HomeShellTab.users]);
    });

    testWidgets(
      'Verify Pharmacies pre-selects Pending, then opens the Pharmacy tab',
      (tester) async {
        await pump(tester);

        await tester.tap(find.byKey(const Key(TestKeys.verifyPharmacies)));

        verify(
          () => pharmacyCubit.selectFilter(PharmacyFilter.pending),
        ).called(1);
        expect(openedTabs, [HomeShellTab.pharmacies]);
      },
    );
  });
}
