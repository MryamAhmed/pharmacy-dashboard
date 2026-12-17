/// Widget tests for the Pharmacy list building blocks: `PharmacyCardWidget`,
/// `PharmacyVerifiedMarkWidget`, `FiltersTap`, `SearchBarWidget`,
/// `PharmacyManagementListWidget` and `PharmacyListSkeletonWidget`.
library;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pharmacy_app/core/constants/test_keys.dart';
import 'package:pharmacy_app/core/enums/pharmacy_filter.dart';
import 'package:pharmacy_app/features/home/domain/entities/pharmacy_entity.dart';
import 'package:pharmacy_app/features/home/presentation/pharmacy_management_tab/pharmcy/cubit/pharmacy_cubit.dart';
import 'package:pharmacy_app/features/home/presentation/pharmacy_management_tab/pharmcy/cubit/pharmacy_states.dart';
import 'package:pharmacy_app/features/home/presentation/pharmacy_management_tab/pharmcy/widgets/filters_tab_widget.dart';
import 'package:pharmacy_app/features/home/presentation/pharmacy_management_tab/pharmcy/widgets/pharmacy_card_widget.dart';
import 'package:pharmacy_app/features/home/presentation/pharmacy_management_tab/pharmcy/widgets/pharmacy_list_skeleton_widget.dart';
import 'package:pharmacy_app/features/home/presentation/pharmacy_management_tab/pharmcy/widgets/pharmacy_management_list_widget.dart';
import 'package:pharmacy_app/features/home/presentation/pharmacy_management_tab/pharmcy/widgets/pharmacy_verified_mark_widget.dart';
import 'package:pharmacy_app/features/home/presentation/pharmacy_management_tab/pharmcy/widgets/search_bar_widget.dart';
import 'package:pharmacy_app/shared/presentation/widgets/app_cached_image.dart';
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
    stubCubit(cubit, const PharmacyState());
    when(() => cubit.refresh()).thenAnswer((_) async {});
    when(() => cubit.search(any())).thenReturn(null);
    when(() => cubit.selectFilter(any())).thenReturn(null);
    when(() => cubit.verifyPharmacy(any())).thenAnswer((_) async {});
    when(() => cubit.openPharmacyDetails(any())).thenAnswer((_) async {});
  });

  Future<void> pump(
    WidgetTester tester,
    Widget child, {
    PharmacyState? state,
  }) async {
    useTallPhone(tester);
    if (state != null) stubCubit(cubit, state);
    await tester.pumpWidget(
      homeHost(
        child,
        providers: [BlocProvider<PharmacyCubit>.value(value: cubit)],
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));
  }

  group('PharmacyCardWidget', () {
    testWidgets('shows name, owner, address and a Verify button', (
      tester,
    ) async {
      await pump(tester, PharmacyCardWidget(pharmacy: _F.pharmacy()));

      expect(appTextOf(tester, TestKeys.pharmacyName), 'Al Shifa Pharmacy');
      expect(appTextOf(tester, TestKeys.pharmacyOwner), 'Owner: Hassan Ali');
      expect(
        appTextOf(tester, TestKeys.pharmacyLocation),
        '12 Nile Street, Cairo',
      );
      expect(
        find.byKey(const Key('${TestKeys.pharmacyVerified}_p1')),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key(TestKeys.pharmacyVerifiedDoneMark)),
        findsNothing,
      );
    });

    testWidgets('uses the first letter of the name as the avatar', (
      tester,
    ) async {
      await pump(tester, PharmacyCardWidget(pharmacy: _F.pharmacy()));
      expect(appTextOf(tester, TestKeys.textAvatarLabel), 'A');
    });

    testWidgets('shows the cached image when a logo exists', (tester) async {
      await pump(
        tester,
        PharmacyCardWidget(
          pharmacy: _F.pharmacy(logo: 'data:image/png;base64,@@invalid'),
        ),
      );
      expect(find.byType(AppCachedImage), findsOneWidget);
      expect(find.byKey(const Key(TestKeys.textAvatarLabel)), findsNothing);
    });

    testWidgets('falls back to the owner name when the pharmacy has none', (
      tester,
    ) async {
      await pump(
        tester,
        PharmacyCardWidget(
          pharmacy: _F.pharmacy(name: null, owner: 'Hassan Ali'),
        ),
      );
      expect(appTextOf(tester, TestKeys.pharmacyName), 'Hassan Ali');
      expect(appTextOf(tester, TestKeys.textAvatarLabel), 'H');
    });

    testWidgets('shows "Unnamed" with an empty avatar when nothing is known', (
      tester,
    ) async {
      await pump(
        tester,
        PharmacyCardWidget(pharmacy: _F.pharmacy(name: null, owner: null)),
      );
      expect(appTextOf(tester, TestKeys.pharmacyName), 'Unnamed');
      expect(appTextOf(tester, TestKeys.textAvatarLabel), '');
      // Owner line degrades to just the label.
      expect(appTextOf(tester, TestKeys.pharmacyOwner), 'Owner: ');
    });

    testWidgets('a missing address renders an empty line, not "null"', (
      tester,
    ) async {
      await pump(
        tester,
        PharmacyCardWidget(pharmacy: _F.pharmacy(address: null)),
      );
      expect(appTextOf(tester, TestKeys.pharmacyLocation), '');
    });

    testWidgets('a verified pharmacy shows the done mark instead of Verify', (
      tester,
    ) async {
      await pump(
        tester,
        PharmacyCardWidget(pharmacy: _F.pharmacy(status: 'Verified')),
      );
      expect(
        find.byKey(const Key(TestKeys.pharmacyVerifiedDoneMark)),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('${TestKeys.pharmacyVerified}_p1')),
        findsNothing,
      );
    });

    testWidgets('Verify calls the cubit with this pharmacy', (tester) async {
      final pharmacy = _F.pharmacy();
      await pump(tester, PharmacyCardWidget(pharmacy: pharmacy));

      await tester.tap(
        find.byKey(const Key('${TestKeys.pharmacyVerified}_p1')),
      );

      verify(() => cubit.verifyPharmacy(pharmacy)).called(1);
      verifyNever(() => cubit.openPharmacyDetails(any()));
    });

    testWidgets('tapping the card body opens the details', (tester) async {
      final pharmacy = _F.pharmacy();
      await pump(tester, PharmacyCardWidget(pharmacy: pharmacy));

      await tester.tap(find.byKey(const Key(TestKeys.pharmacyName)));

      verify(() => cubit.openPharmacyDetails(pharmacy)).called(1);
    });

    testWidgets('the Verify button is disabled while verifying', (
      tester,
    ) async {
      await pump(
        tester,
        PharmacyCardWidget(pharmacy: _F.pharmacy()),
        state: const PharmacyState(verifyingId: 'p1'),
      );

      final button = tester.widget<ElevatedButton>(
        find.descendant(
          of: find.byKey(const Key('${TestKeys.pharmacyVerified}_p1')),
          matching: find.byType(ElevatedButton),
        ),
      );
      expect(button.onPressed, isNull);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('a locally verified id shows the done mark', (tester) async {
      await pump(
        tester,
        PharmacyCardWidget(pharmacy: _F.pharmacy(status: 'Weird')),
        state: const PharmacyState(verifiedIds: {'p1'}),
      );
      expect(
        find.byKey(const Key(TestKeys.pharmacyVerifiedDoneMark)),
        findsOneWidget,
      );
    });
  });

  group('PharmacyVerifiedMarkWidget', () {
    testWidgets('is a green check with a "Verified" semantic label', (
      tester,
    ) async {
      await pump(tester, const PharmacyVerifiedMarkWidget());

      final icon = tester.widget<Icon>(
        find.byKey(const Key(TestKeys.pharmacyVerifiedDoneMark)),
      );
      expect(icon.icon, Icons.check_circle);
      expect(icon.semanticLabel, 'Verified');
    });
  });

  group('FiltersTap', () {
    testWidgets('renders the four chips with their labels', (tester) async {
      await pump(tester, const FiltersTap(state: PharmacyState()));

      expect(find.text('All'), findsOneWidget);
      expect(find.text('Pending'), findsOneWidget);
      expect(find.text('Approved'), findsOneWidget);
      expect(find.text('Rejected'), findsOneWidget);
    });

    testWidgets('tapping each chip reports that filter', (tester) async {
      await pump(tester, const FiltersTap(state: PharmacyState()));

      for (final filter in PharmacyFilter.values) {
        await tester.tap(
          find.byKey(Key('${TestKeys.pharmacyFilterTab}_${filter.name}')),
        );
        verify(() => cubit.selectFilter(filter)).called(1);
      }
    });

    testWidgets('the selected chip is filled with the primary colour', (
      tester,
    ) async {
      await pump(
        tester,
        const FiltersTap(
          state: PharmacyState(selectedFilter: PharmacyFilter.approved),
        ),
      );

      Color? fill(PharmacyFilter filter) {
        final container = tester.widget<Container>(
          find.descendant(
            of: find.byKey(Key('${TestKeys.pharmacyFilterTab}_${filter.name}')),
            matching: find.byType(Container),
          ),
        );
        return (container.decoration as BoxDecoration).color;
      }

      expect(fill(PharmacyFilter.approved), isNot(fill(PharmacyFilter.all)));
      expect(fill(PharmacyFilter.all), Colors.white);
    });
  });

  group('SearchBarWidget', () {
    testWidgets('forwards typing to the cubit', (tester) async {
      await pump(tester, const SearchBarWidget());

      await tester.enterText(
        find.byKey(const Key(TestKeys.pharmacySearchField)),
        'nile',
      );

      verify(() => cubit.search('nile')).called(1);
      expect(find.text('nile'), findsOneWidget);
    });
  });

  group('PharmacyManagementListWidget', () {
    testWidgets(
      'shows the total, the chips, the search and the filtered cards',
      (tester) async {
        await pump(
          tester,
          PharmacyManagementListWidget(
            state: PharmacyState(
              isLoading: false,
              pharmacies: _F.pharmacies,
              selectedFilter: PharmacyFilter.pending,
            ),
          ),
        );

        expect(appTextOf(tester, TestKeys.numberOfRegistered), '3 registered');
        expect(find.byType(FiltersTap), findsOneWidget);
        expect(find.byType(SearchBarWidget), findsOneWidget);
        expect(find.byType(PharmacyCardWidget), findsOneWidget);
      },
    );

    testWidgets('shows the empty message when the filter leaves nothing', (
      tester,
    ) async {
      await pump(
        tester,
        PharmacyManagementListWidget(
          state: PharmacyState(
            isLoading: false,
            pharmacies: [_F.pharmacy(status: 'Pending')],
            selectedFilter: PharmacyFilter.rejected,
          ),
        ),
      );
      expect(
        appTextOf(tester, TestKeys.pharmacyEmptyState),
        'No pharmacies found',
      );
    });
  });

  group('PharmacyListSkeletonWidget', () {
    testWidgets('renders dummy cards under a shimmer', (tester) async {
      await pump(tester, const PharmacyListSkeletonWidget());

      expect(find.byType(PharmacyCardWidget), findsWidgets);
      expect(
        tester.widgetList<AppSkeleton>(find.byType(AppSkeleton)).first.enabled,
        true,
      );
    });
  });
}
