/// Widget tests for [AppButtonWidget]: label, loading, disabled states.
library;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pharmacy_app/shared/presentation/widgets/app_button_widget.dart';
import 'package:pharmacy_app/shared/presentation/widgets/app_text.dart';

import '../../../helpers/test_host.dart';

void main() {
  const key = Key('btn');

  Future<void> pump(
    WidgetTester tester, {
    VoidCallback? onPressed,
    bool isLoading = false,
    bool isEnabled = true,
    Color? backgroundColor,
    Color? textColor,
    double? width,
  }) => tester.pumpWidget(
    testHost(
      Center(
        child: AppButtonWidget(
          key: key,
          text: 'Save',
          onPressed: onPressed,
          isLoading: isLoading,
          isEnabled: isEnabled,
          backgroundColor: backgroundColor,
          textColor: textColor,
          width: width,
        ),
      ),
    ),
  );

  ElevatedButton button(WidgetTester t) => t.widget<ElevatedButton>(
    find.descendant(of: find.byKey(key), matching: find.byType(ElevatedButton)),
  );

  testWidgets('shows the label and calls onPressed on tap', (tester) async {
    var taps = 0;
    await pump(tester, onPressed: () => taps++);

    expect(find.text('Save'), findsOneWidget);
    await tester.tap(find.byKey(key));
    expect(taps, 1);
  });

  testWidgets('loading shows a spinner instead of the label and blocks taps', (
    tester,
  ) async {
    var taps = 0;
    // The spinner animates forever, so only pump single frames.
    await pump(tester, onPressed: () => taps++, isLoading: true);

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.byType(AppText), findsNothing);
    expect(button(tester).onPressed, isNull);
    await tester.tap(find.byKey(key), warnIfMissed: false);
    expect(taps, 0);
  });

  testWidgets('isEnabled:false disables the button', (tester) async {
    await pump(tester, onPressed: () {}, isEnabled: false);
    expect(button(tester).onPressed, isNull);
  });

  testWidgets('no onPressed means disabled', (tester) async {
    await pump(tester);
    expect(button(tester).onPressed, isNull);
  });

  testWidgets('is full width by default and honours an explicit width', (
    tester,
  ) async {
    await pump(tester, onPressed: () {});
    final fullWidth = tester.getSize(find.byKey(key)).width;
    expect(fullWidth, 800); // test surface width

    await pump(tester, onPressed: () {}, width: 120);
    expect(tester.getSize(find.byKey(key)).width, 120);
  });

  testWidgets('custom colors are applied to the button style', (tester) async {
    await pump(
      tester,
      onPressed: () {},
      backgroundColor: Colors.purple,
      textColor: Colors.yellow,
    );
    final style = button(tester).style!;
    expect(style.backgroundColor!.resolve({}), Colors.purple);
    expect(style.foregroundColor!.resolve({}), Colors.yellow);
  });
}
