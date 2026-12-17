/// Widget tests for [showAppErrorSnackBar].
library;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pharmacy_app/l10n/app_localizations_en.dart';
import 'package:pharmacy_app/shared/domain/entities/app_error.dart';
import 'package:pharmacy_app/shared/presentation/widgets/app_error_snack_bar.dart';

import '../../../helpers/test_host.dart';

void main() {
  Future<void> show(WidgetTester tester, AppError error) async {
    await tester.pumpWidget(
      testHost(
        Builder(
          builder: (context) => TextButton(
            onPressed: () => showAppErrorSnackBar(context, error),
            child: const Text('go'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('go'));
    await tester.pump(); // schedule the snack bar
    await tester.pump(const Duration(milliseconds: 400)); // finish entrance
  }

  testWidgets('shows the backend message', (tester) async {
    await show(tester, const AppError(message: 'Nope'));
    expect(find.byType(SnackBar), findsOneWidget);
    expect(find.text('Nope'), findsOneWidget);
  });

  testWidgets('shows the localized network text for network errors', (
    tester,
  ) async {
    await show(tester, const AppError(isNetwork: true));
    expect(find.text(AppLocalizationsEn().errorNetwork), findsOneWidget);
  });
}
