/// Widget tests for [AppComingSoonView].
library;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pharmacy_app/shared/presentation/widgets/app_coming_soon_view.dart';

import '../../../helpers/test_host.dart';

void main() {
  testWidgets('shows icon, title and subtitle', (tester) async {
    await tester.pumpWidget(
      testHost(
        const AppComingSoonView(
          icon: Icons.construction,
          title: 'Coming soon',
          subtitle: 'Stay tuned',
        ),
      ),
    );

    expect(find.byIcon(Icons.construction), findsOneWidget);
    expect(find.text('Coming soon'), findsOneWidget);
    expect(find.text('Stay tuned'), findsOneWidget);
  });

  testWidgets('subtitle is optional', (tester) async {
    await tester.pumpWidget(
      testHost(
        const AppComingSoonView(icon: Icons.construction, title: 'Soon'),
      ),
    );
    expect(find.text('Soon'), findsOneWidget);
    // Only the title is rendered as text.
    expect(find.byType(Text), findsOneWidget);
  });
}
