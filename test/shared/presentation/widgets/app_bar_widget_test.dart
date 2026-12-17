/// Widget tests for [AppBarWidget].
library;

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:pharmacy_app/core/constants/test_keys.dart';
import 'package:pharmacy_app/shared/presentation/widgets/app_bar_widget.dart';

void main() {
  /// Mounts [bar] in a Scaffold's appBar slot (testHost only fills the body).
  Future<void> pumpBar(WidgetTester tester, AppBarWidget bar) =>
      tester.pumpWidget(
        ScreenUtilInit(
          designSize: const Size(375, 812),
          builder: (_, _) => MaterialApp(home: Scaffold(appBar: bar)),
        ),
      );

  Finder backButton() => find.byKey(const Key(TestKeys.appBarBackButton));

  testWidgets('shows the title and a back button by default', (tester) async {
    await pumpBar(tester, AppBarWidget(title: 'Details', onBackTap: () {}));

    expect(find.text('Details'), findsOneWidget);
    expect(find.byKey(const Key(TestKeys.appBarTitle)), findsOneWidget);
    expect(backButton(), findsOneWidget);
  });

  testWidgets('showBackButton:false hides the back button', (tester) async {
    await pumpBar(
      tester,
      const AppBarWidget(title: 'Home', showBackButton: false),
    );
    expect(backButton(), findsNothing);
    expect(find.text('Home'), findsOneWidget);
  });

  testWidgets('tapping back calls onBackTap', (tester) async {
    var taps = 0;
    await pumpBar(tester, AppBarWidget(title: 'T', onBackTap: () => taps++));

    await tester.tap(backButton());
    expect(taps, 1);
  });

  testWidgets('applies a custom title style and background color', (
    tester,
  ) async {
    await pumpBar(
      tester,
      const AppBarWidget(
        title: 'Styled',
        titleStyle: TextStyle(fontSize: 31),
        backgroundColor: Colors.amber,
        showBackButton: false,
      ),
    );
    final bar = tester.widget<AppBar>(find.byType(AppBar));
    expect(bar.backgroundColor, Colors.amber);
    final text = tester.widget<Text>(
      find.descendant(
        of: find.byKey(const Key(TestKeys.appBarTitle)),
        matching: find.byType(Text),
      ),
    );
    expect(text.style?.fontSize, 31);
  });

  testWidgets('preferredSize uses the shared app bar height', (tester) async {
    late Size size;
    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(375, 812),
        builder: (_, _) {
          size = const AppBarWidget(title: 'x').preferredSize;
          return const SizedBox();
        },
      ),
    );
    expect(size.height, greaterThan(0));
  });

  testWidgets('without onBackTap, back pops the current GoRouter route', (
    tester,
  ) async {
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) => const Scaffold(body: Text('first')),
        ),
        GoRoute(
          path: '/second',
          builder: (_, _) =>
              const Scaffold(appBar: AppBarWidget(title: 'Second')),
        ),
      ],
    );
    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(375, 812),
        builder: (_, _) => MaterialApp.router(routerConfig: router),
      ),
    );
    router.push('/second');
    await tester.pumpAndSettle();
    expect(find.text('Second'), findsOneWidget);

    await tester.tap(backButton());
    await tester.pumpAndSettle();
    expect(find.text('first'), findsOneWidget);
    expect(find.text('Second'), findsNothing);
  });
}
