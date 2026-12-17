import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pharmacy_app/core/constants/test_keys.dart';
import 'package:pharmacy_app/shared/presentation/widgets/app_confirm_dialog.dart';

import '../../helpers/test_host.dart';

/// The dialog resolves to true only when the user confirms.
void main() {
  Future<bool?> openAndTap(WidgetTester tester, String? tapKey) async {
    bool? result;
    await tester.pumpWidget(
      testHost(
        Builder(
          builder: (context) => TextButton(
            onPressed: () async => result = await AppConfirmDialog.show(
              context,
              title: 'Delete?',
              message: 'Cannot be undone',
              confirmText: 'Delete',
            ),
            child: const Text('open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.text('Delete?'), findsOneWidget);
    if (tapKey != null) {
      await tester.tap(find.byKey(Key(tapKey)));
    } else {
      // Tap the barrier (outside the dialog) to dismiss.
      await tester.tapAt(const Offset(5, 5));
    }
    await tester.pumpAndSettle();
    return result;
  }

  testWidgets('confirm returns true', (tester) async {
    expect(
      await openAndTap(tester, TestKeys.confirmDialogConfirmButton),
      isTrue,
    );
  });

  testWidgets('cancel returns false', (tester) async {
    expect(
      await openAndTap(tester, TestKeys.confirmDialogCancelButton),
      isFalse,
    );
  });

  testWidgets('tapping outside returns false', (tester) async {
    expect(await openAndTap(tester, null), isFalse);
  });
}
