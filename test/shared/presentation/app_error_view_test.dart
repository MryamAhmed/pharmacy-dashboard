import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pharmacy_app/core/constants/test_keys.dart';
import 'package:pharmacy_app/l10n/app_localizations.dart';
import 'package:pharmacy_app/l10n/app_localizations_en.dart';
import 'package:pharmacy_app/shared/domain/entities/app_error.dart';
import 'package:pharmacy_app/shared/presentation/widgets/app_error_view.dart';

/// A failed first load shows the error and a Retry button.
void main() {
  Widget host(AppError error, Future<void> Function() onRetry) =>
      ScreenUtilInit(
        designSize: const Size(375, 812),
        builder: (_, _) => MaterialApp(
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: AppErrorView(error: error, onRetry: onRetry),
          ),
        ),
      );

  testWidgets('shows the server message and calls onRetry on tap', (
    tester,
  ) async {
    var retries = 0;
    await tester.pumpWidget(
      host(const AppError(message: 'Server down'), () async => retries++),
    );
    await tester.pump();

    expect(find.byKey(const Key(TestKeys.errorViewMessage)), findsOneWidget);
    expect(find.text('Server down'), findsOneWidget);

    await tester.tap(find.byKey(const Key(TestKeys.errorViewRetryButton)));
    await tester.pump();
    expect(retries, 1);
  });

  testWidgets('a network error shows the localized network text', (
    tester,
  ) async {
    await tester.pumpWidget(host(const AppError(isNetwork: true), () async {}));
    await tester.pump();
    expect(find.text(AppLocalizationsEn().errorNetwork), findsOneWidget);
  });

  testWidgets(
    'an empty error falls back to the generic text and a Retry label',
    (tester) async {
      await tester.pumpWidget(host(const AppError(), () async {}));
      await tester.pump();
      expect(find.text(AppLocalizationsEn().errorGeneric), findsOneWidget);
      expect(find.text(AppLocalizationsEn().errorRetryButton), findsOneWidget);
    },
  );

  testWidgets('pull-to-refresh also triggers onRetry', (tester) async {
    var retries = 0;
    await tester.pumpWidget(
      host(const AppError(message: 'x'), () async => retries++),
    );
    await tester.pump();

    await tester.fling(find.byType(ListView), const Offset(0, 300), 1000);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    expect(retries, 1);
  });
}
