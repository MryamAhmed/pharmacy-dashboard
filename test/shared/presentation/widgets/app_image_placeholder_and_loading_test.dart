/// Tests for the small visual widgets [AppImagePlaceholder],
/// [AppLoadingWidget] and [AppSkeleton].
library;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pharmacy_app/core/themes/app_colors.dart';
import 'package:pharmacy_app/shared/presentation/widgets/app_image_placeholder.dart';
import 'package:pharmacy_app/shared/presentation/widgets/app_loading_widget.dart';
import 'package:pharmacy_app/shared/presentation/widgets/app_skeleton.dart';
import 'package:skeletonizer/skeletonizer.dart';

import '../../../helpers/test_host.dart';

void main() {
  group('AppImagePlaceholder', () {
    testWidgets('shows the broken-image icon at the requested size', (
      tester,
    ) async {
      await tester.pumpWidget(
        testHost(
          const Center(child: AppImagePlaceholder(width: 40, height: 30)),
        ),
      );
      expect(find.byIcon(Icons.image_not_supported_outlined), findsOneWidget);
      expect(
        tester.getSize(find.byType(AppImagePlaceholder)),
        const Size(40, 30),
      );
    });
  });

  group('AppLoadingWidget', () {
    testWidgets('uses the brand color by default', (tester) async {
      await tester.pumpWidget(testHost(const AppLoadingWidget()));
      final indicator = tester.widget<CircularProgressIndicator>(
        find.byType(CircularProgressIndicator),
      );
      expect(indicator.color, AppColors.primaryColor);
    });

    testWidgets('accepts a custom color', (tester) async {
      await tester.pumpWidget(
        testHost(const AppLoadingWidget(color: Colors.orange)),
      );
      final indicator = tester.widget<CircularProgressIndicator>(
        find.byType(CircularProgressIndicator),
      );
      expect(indicator.color, Colors.orange);
    });
  });

  group('AppSkeleton', () {
    // Skeletonizer is abstract (its concrete widget is private), so match by
    // supertype rather than runtimeType.
    Finder skeletonizer() => find.byWidgetPredicate((w) => w is Skeletonizer);

    testWidgets('enabled by default and passes the flag to Skeletonizer', (
      tester,
    ) async {
      await tester.pumpWidget(
        testHost(const AppSkeleton(child: Text('content'))),
      );
      // Shimmer animates forever: single pump only.
      expect(skeletonizer(), findsOneWidget);
      expect(tester.widget<Skeletonizer>(skeletonizer()).enabled, isTrue);
    });

    testWidgets('enabled:false shows the real content', (tester) async {
      await tester.pumpWidget(
        testHost(const AppSkeleton(enabled: false, child: Text('content'))),
      );
      expect(tester.widget<Skeletonizer>(skeletonizer()).enabled, isFalse);
      expect(find.text('content'), findsOneWidget);
    });
  });
}
