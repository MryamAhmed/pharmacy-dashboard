/// Widget tests for [AppText] (thin wrapper over AutoSizeText).
library;

import 'package:auto_size_text/auto_size_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pharmacy_app/shared/presentation/widgets/app_text.dart';

import '../../../helpers/test_host.dart';

void main() {
  testWidgets('renders the text and forwards every styling option', (
    tester,
  ) async {
    const style = TextStyle(fontSize: 20, color: Colors.red);
    await tester.pumpWidget(
      testHost(
        const AppText(
          text: 'Hello',
          style: style,
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          textDirection: TextDirection.rtl,
          minFontSize: 10,
          softWrap: false,
        ),
      ),
    );

    expect(find.text('Hello'), findsOneWidget);
    final auto = tester.widget<AutoSizeText>(find.byType(AutoSizeText));
    expect(auto.style, style);
    expect(auto.textAlign, TextAlign.center);
    expect(auto.maxLines, 2);
    expect(auto.overflow, TextOverflow.ellipsis);
    expect(auto.textDirection, TextDirection.rtl);
    expect(auto.minFontSize, 10);
    expect(auto.softWrap, isFalse);
  });

  testWidgets('defaults: minFontSize 8, soft wrap on', (tester) async {
    await tester.pumpWidget(testHost(const AppText(text: 'x')));
    final auto = tester.widget<AutoSizeText>(find.byType(AutoSizeText));
    expect(auto.minFontSize, 8);
    expect(auto.softWrap, isTrue);
    expect(auto.maxLines, isNull);
  });
}
