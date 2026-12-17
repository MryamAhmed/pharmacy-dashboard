/// Tests for the `BuildContext` helpers (l10n + MediaQuery shortcuts).
library;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pharmacy_app/core/extensions/build_context_localizations.dart';

import '../../helpers/test_host.dart';

void main() {
  testWidgets('l10n resolves the active localizations', (tester) async {
    late String text;
    await tester.pumpWidget(
      testHost(
        Builder(
          builder: (context) {
            text = context.l10n.loginSubmitButton;
            return const SizedBox();
          },
        ),
      ),
    );
    expect(text, 'Login');
  });

  testWidgets('MediaQuery shortcuts reflect the media data', (tester) async {
    late BuildContext ctx;
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(
          size: Size(400, 800),
          viewInsets: EdgeInsets.only(bottom: 120),
          padding: EdgeInsets.only(top: 24, bottom: 16),
        ),
        child: Builder(
          builder: (context) {
            ctx = context;
            return const SizedBox();
          },
        ),
      ),
    );

    expect(ctx.screenWidth, 400);
    expect(ctx.screenHeight, 800);
    expect(ctx.viewInsetsBottom, 120);
    expect(ctx.viewPaddingTop, 24);
    expect(ctx.viewPaddingBottom, 16);
    expect(ctx.orientation, Orientation.portrait);
    expect(ctx.isPortrait, isTrue);
  });

  testWidgets('landscape sizes are not portrait', (tester) async {
    late BuildContext ctx;
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(size: Size(800, 400)),
        child: Builder(
          builder: (context) {
            ctx = context;
            return const SizedBox();
          },
        ),
      ),
    );
    expect(ctx.isPortrait, isFalse);
    expect(ctx.orientation, Orientation.landscape);
  });
}
