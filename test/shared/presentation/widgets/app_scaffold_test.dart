/// Widget tests for [AppScaffold]: responsive body choice, app bar, safe area.
library;

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pharmacy_app/core/constants/test_keys.dart';
import 'package:pharmacy_app/shared/presentation/widgets/app_bar_widget.dart';
import 'package:pharmacy_app/shared/presentation/widgets/app_scaffold.dart';

void main() {
  Future<void> pump(WidgetTester tester, Widget scaffold) => tester.pumpWidget(
    ScreenUtilInit(
      designSize: const Size(375, 812),
      builder: (_, _) => MaterialApp(home: scaffold),
    ),
  );

  void setWidth(WidgetTester tester, double width) {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = Size(width, 800);
    addTearDown(tester.view.reset);
  }

  Finder mobile() => find.byKey(const Key(TestKeys.responsiveMobile));
  Finder web() => find.byKey(const Key(TestKeys.responsiveWeb));

  testWidgets('narrow screens use the mobile body even if a web body exists', (
    tester,
  ) async {
    setWidth(tester, 500);
    await pump(
      tester,
      const AppScaffold(
        key: Key('s'),
        mobileBody: Text('mobile'),
        webBody: Text('web'),
      ),
    );
    expect(mobile(), findsOneWidget);
    expect(web(), findsNothing);
    expect(find.text('mobile'), findsOneWidget);
  });

  testWidgets('wide screens use the web body when provided', (tester) async {
    setWidth(tester, 1200);
    await pump(
      tester,
      const AppScaffold(
        key: Key('s'),
        mobileBody: Text('mobile'),
        webBody: Text('web'),
      ),
    );
    expect(web(), findsOneWidget);
    expect(find.text('web'), findsOneWidget);
    expect(find.text('mobile'), findsNothing);
  });

  testWidgets('wide screens fall back to mobile when there is no web body', (
    tester,
  ) async {
    setWidth(tester, 1200);
    await pump(
      tester,
      const AppScaffold(key: Key('s'), mobileBody: Text('mobile')),
    );
    expect(mobile(), findsOneWidget);
  });

  testWidgets('no app bar by default; showAppBar adds one with the title', (
    tester,
  ) async {
    await pump(
      tester,
      const AppScaffold(key: Key('s'), mobileBody: SizedBox()),
    );
    expect(find.byType(AppBarWidget), findsNothing);

    await pump(
      tester,
      const AppScaffold(
        key: Key('s'),
        mobileBody: SizedBox(),
        showAppBar: true,
        appBarTitle: 'Title',
        showBackButton: false,
      ),
    );
    expect(find.byKey(const Key(TestKeys.appBarWidget)), findsOneWidget);
    expect(find.text('Title'), findsOneWidget);
    expect(find.byKey(const Key(TestKeys.appBarBackButton)), findsNothing);
  });

  testWidgets('safeArea toggles the SafeArea wrapper', (tester) async {
    await pump(
      tester,
      const AppScaffold(key: Key('s'), mobileBody: SizedBox()),
    );
    expect(
      find.descendant(
        of: find.byKey(const Key('s')),
        matching: find.byType(SafeArea),
      ),
      findsOneWidget,
    );

    await pump(
      tester,
      const AppScaffold(key: Key('s'), mobileBody: SizedBox(), safeArea: false),
    );
    expect(
      find.descendant(
        of: find.byKey(const Key('s')),
        matching: find.byType(SafeArea),
      ),
      findsNothing,
    );
  });

  testWidgets('forwards background color, bottom bar and FAB to Scaffold', (
    tester,
  ) async {
    await pump(
      tester,
      const AppScaffold(
        key: Key('s'),
        mobileBody: SizedBox(),
        backgroundColor: Colors.teal,
        bottomNavigationBar: Text('bottom'),
        floatingActionButton: Text('fab'),
        resizeToAvoidBottomInset: false,
      ),
    );
    final scaffold = tester.widget<Scaffold>(find.byType(Scaffold));
    expect(scaffold.backgroundColor, Colors.teal);
    expect(scaffold.resizeToAvoidBottomInset, isFalse);
    expect(find.text('bottom'), findsOneWidget);
    expect(find.text('fab'), findsOneWidget);
  });
}
