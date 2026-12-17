import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pharmacy_app/shared/presentation/widgets/app_cached_image.dart';
import 'package:pharmacy_app/shared/presentation/widgets/app_image_placeholder.dart';

import '../../helpers/test_host.dart';

/// A broken inline image must show the placeholder, not crash the screen.
void main() {
  testWidgets('truncated base64 data URI renders the placeholder', (
    tester,
  ) async {
    await tester.pumpWidget(
      testHost(
        const AppCachedImage(
          imageUrl: 'data:image/png;base64,@@not-base64@@',
          width: 40,
          height: 40,
        ),
      ),
    );
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.byType(AppImagePlaceholder), findsOneWidget);
  });

  // 1x1 transparent PNG, base64 encoded.
  const pngDataUri =
      'data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNkYPhfDwAChwGA60e6kgAAAABJRU5ErkJggg==';

  testWidgets('null and empty urls render the placeholder', (tester) async {
    await tester.pumpWidget(
      testHost(const AppCachedImage(imageUrl: null, width: 20, height: 20)),
    );
    expect(find.byType(AppImagePlaceholder), findsOneWidget);

    await tester.pumpWidget(
      testHost(const AppCachedImage(imageUrl: '', width: 20, height: 20)),
    );
    expect(find.byType(AppImagePlaceholder), findsOneWidget);
  });

  testWidgets('a valid data URI is decoded into an in-memory image', (
    tester,
  ) async {
    await tester.pumpWidget(
      testHost(
        const AppCachedImage(imageUrl: pngDataUri, width: 20, height: 20),
      ),
    );
    await tester.pump();

    expect(find.byType(AppImagePlaceholder), findsNothing);
    final image = tester.widget<Image>(find.byType(Image));
    expect(image.image, isA<ResizeImage>()); // cacheWidth applied
  });

  testWidgets('borderRadius wraps the image in a ClipRRect', (tester) async {
    await tester.pumpWidget(
      testHost(
        AppCachedImage(
          imageUrl: null,
          width: 20,
          height: 20,
          borderRadius: BorderRadius.circular(8),
        ),
      ),
    );
    expect(find.byType(ClipRRect), findsOneWidget);
  });

  testWidgets('without a borderRadius there is no ClipRRect', (tester) async {
    await tester.pumpWidget(
      testHost(const AppCachedImage(imageUrl: null, width: 20, height: 20)),
    );
    expect(find.byType(ClipRRect), findsNothing);
  });
}
