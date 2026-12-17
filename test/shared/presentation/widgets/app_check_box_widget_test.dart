/// Widget tests for [AppCheckBoxWidget].
library;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pharmacy_app/shared/presentation/widgets/app_check_box_widget.dart';

import '../../../helpers/test_host.dart';

void main() {
  testWidgets('reflects value and reports taps with the new value', (
    tester,
  ) async {
    bool? changed;
    await tester.pumpWidget(
      testHost(AppCheckBoxWidget(value: false, onChanged: (v) => changed = v)),
    );

    expect(tester.widget<Checkbox>(find.byType(Checkbox)).value, isFalse);
    await tester.tap(find.byType(Checkbox));
    expect(changed, isTrue);
  });

  testWidgets('checked state is rendered', (tester) async {
    await tester.pumpWidget(
      testHost(AppCheckBoxWidget(value: true, onChanged: (_) {})),
    );
    expect(tester.widget<Checkbox>(find.byType(Checkbox)).value, isTrue);
  });

  testWidgets('scale defaults to 0.8 and can be overridden', (tester) async {
    await tester.pumpWidget(
      testHost(AppCheckBoxWidget(value: false, onChanged: (_) {})),
    );
    // Transform.scale builds a Transform; read its matrix scale.
    double scaleOf() => tester
        .widget<Transform>(
          find
              .descendant(
                of: find.byType(AppCheckBoxWidget),
                matching: find.byType(Transform),
              )
              .first, // outermost = the widget's own Transform.scale
        )
        .transform
        .entry(0, 0); // x scale (z stays 1.0)
    expect(scaleOf(), closeTo(0.8, 1e-9));

    await tester.pumpWidget(
      testHost(AppCheckBoxWidget(value: false, onChanged: (_) {}, scale: 1.2)),
    );
    expect(scaleOf(), closeTo(1.2, 1e-9));
  });
}
