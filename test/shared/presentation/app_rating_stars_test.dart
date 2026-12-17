// Flutter imports:
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

// Project imports:
import 'package:pharmacy_app/shared/presentation/widgets/app_rating_stars.dart';
import '../../helpers/test_host.dart';

void main() {
  Future<String> render(WidgetTester tester, int? rate) async {
    await tester.pumpWidget(
      testHost(AppRatingStars(rate: rate, style: const TextStyle())),
    );
    return tester
        .widget<Text>(
          find.descendant(
            of: find.byType(AppRatingStars),
            matching: find.byType(Text),
          ),
        )
        .data!;
  }

  testWidgets('draws one ★ per star', (tester) async {
    expect(await render(tester, 3), '★ ★ ★');
  });

  testWidgets('null and negative rates draw nothing', (tester) async {
    expect(await render(tester, null), '');
    expect(await render(tester, -1), '');
  });

  testWidgets('rates above 5 are clamped to 5 stars', (tester) async {
    expect(await render(tester, 12), '★ ★ ★ ★ ★');
  });
}
