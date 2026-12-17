/// Sanity checks for the route path / name constants and `appPage`.
library;

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:pharmacy_app/core/router/app_router.dart';
import 'package:pharmacy_app/core/router/app_routes.dart';

void main() {
  group('route constants', () {
    final paths = [
      AppRoutes.splash,
      AppRoutes.login,
      AppRoutes.home,
      AppRoutes.rateDetails,
      AppRoutes.pharmacyDetails,
      AppRoutes.doctorDetails,
      AppRoutes.documentPreview,
    ];
    final names = [
      AppRouteNames.splash,
      AppRouteNames.login,
      AppRouteNames.home,
      AppRouteNames.rateDetails,
      AppRouteNames.pharmacyDetails,
      AppRouteNames.doctorDetails,
      AppRouteNames.documentPreview,
    ];

    test('paths are absolute and unique', () {
      expect(paths.every((p) => p.startsWith('/')), isTrue);
      expect(paths.toSet().length, paths.length);
      expect(AppRoutes.splash, '/');
    });

    test('names are non-empty and unique', () {
      expect(names.every((n) => n.isNotEmpty), isTrue);
      expect(names.toSet().length, names.length);
    });
  });

  group('appPage', () {
    /// Builds the page's transition with a stopped animation inside a host.
    Future<void> pumpTransition(
      WidgetTester tester,
      CustomTransitionPage page,
    ) {
      return tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => page.transitionsBuilder(
              context,
              const AlwaysStoppedAnimation<double>(1),
              const AlwaysStoppedAnimation<double>(0),
              page.child,
            ),
          ),
        ),
      );
    }

    test('keeps key + child and uses a 400ms transition', () {
      const child = SizedBox();
      final page = appPage<void>(key: const ValueKey('k'), child: child);

      expect(page.key, const ValueKey('k'));
      expect(page.child, same(child));
      expect(page.transitionDuration, const Duration(milliseconds: 400));
    });

    testWidgets('fade transition when requested', (tester) async {
      final page = appPage<void>(
        key: const ValueKey('k'),
        child: const Text('body'),
        isFadeTransition: true,
      );
      await pumpTransition(tester, page);

      expect(find.byType(FadeTransition), findsWidgets);
      expect(find.byType(CupertinoPageTransition), findsNothing);
      expect(find.text('body'), findsOneWidget);
    });

    testWidgets('Cupertino slide transition by default on mobile', (
      tester,
    ) async {
      final page = appPage<void>(
        key: const ValueKey('k'),
        child: const Text('body'),
      );
      await pumpTransition(tester, page);

      expect(find.byType(CupertinoPageTransition), findsOneWidget);
      expect(find.text('body'), findsOneWidget);
    });
  });
}
