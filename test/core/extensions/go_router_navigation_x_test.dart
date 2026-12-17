/// Tests `GoRouterNavigationX.clearStackAndGo` against a real [GoRouter].
library;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:pharmacy_app/core/extensions/go_router_navigation_x.dart';

void main() {
  GoRouter buildRouter() => GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(
        path: '/',
        name: 'root',
        builder: (_, _) => const Text('root-page'),
      ),
      GoRoute(path: '/a', name: 'a', builder: (_, _) => const Text('a-page')),
      GoRoute(path: '/b', name: 'b', builder: (_, _) => const Text('b-page')),
      GoRoute(
        path: '/home',
        name: 'home',
        builder: (_, _) => const Text('home-page'),
      ),
    ],
  );

  testWidgets('drops the whole stack and shows only the target route', (
    tester,
  ) async {
    final router = buildRouter();
    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    router.push('/a');
    await tester.pumpAndSettle();
    router.push('/b');
    await tester.pumpAndSettle();
    expect(router.canPop(), isTrue);

    router.clearStackAndGo('home');
    await tester.pumpAndSettle();

    expect(find.text('home-page'), findsOneWidget);
    // Nothing is left underneath, so back can never return to old screens.
    expect(router.canPop(), isFalse);
    expect(router.routerDelegate.currentConfiguration.matches.length, 1);
  });

  testWidgets('works when the stack already holds a single route', (
    tester,
  ) async {
    final router = buildRouter();
    await tester.pumpWidget(MaterialApp.router(routerConfig: router));

    router.clearStackAndGo('home');
    await tester.pumpAndSettle();

    expect(find.text('home-page'), findsOneWidget);
    expect(router.canPop(), isFalse);
  });
}
