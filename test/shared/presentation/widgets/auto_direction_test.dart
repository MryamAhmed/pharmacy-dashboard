/// Widget tests for [AutoDirection]: text direction follows the text.
library;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pharmacy_app/shared/presentation/widgets/auto_direction.dart';

import '../../../helpers/test_host.dart';

void main() {
  Future<TextDirection> directionFor(
    WidgetTester tester,
    String text, {
    TextDirection ambient = TextDirection.ltr,
  }) async {
    late TextDirection result;
    await tester.pumpWidget(
      testHost(
        Directionality(
          textDirection: ambient,
          child: AutoDirection(
            key: const Key('ad'),
            text: text,
            child: Builder(
              builder: (context) {
                result = Directionality.of(context);
                return const SizedBox();
              },
            ),
          ),
        ),
      ),
    );
    return result;
  }

  testWidgets('Arabic text is rtl', (tester) async {
    expect(await directionFor(tester, 'مرحبا بالعالم'), TextDirection.rtl);
  });

  testWidgets('Latin text is ltr even inside an rtl ambient', (tester) async {
    expect(
      await directionFor(tester, 'Hello', ambient: TextDirection.rtl),
      TextDirection.ltr,
    );
  });

  testWidgets('empty text keeps the ambient direction', (tester) async {
    expect(
      await directionFor(tester, '', ambient: TextDirection.rtl),
      TextDirection.rtl,
    );
    expect(
      await directionFor(tester, '', ambient: TextDirection.ltr),
      TextDirection.ltr,
    );
  });
}
