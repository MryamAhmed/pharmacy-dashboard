/// Tests the light/dark [MainTheme] branches (per-mode palette).
library;

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pharmacy_app/core/themes/app_colors.dart';
import 'package:pharmacy_app/core/themes/main_theme.dart';

void main() {
  /// The theme uses ScreenUtil (`.h`, `.r`), so build it inside a
  /// ScreenUtilInit and capture it.
  Future<ThemeData> build(WidgetTester tester, bool dark) async {
    late ThemeData theme;
    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(375, 812),
        builder: (_, _) {
          theme = dark ? MainTheme.darkTheme : MainTheme.lightTheme;
          return const SizedBox();
        },
      ),
    );
    return theme;
  }

  testWidgets('light theme', (tester) async {
    final theme = await build(tester, false);
    expect(theme.brightness, Brightness.light);
    expect(theme.scaffoldBackgroundColor, AppColors.mainWhiteColor);
    expect(theme.colorScheme.error, AppColors.mainRedColor);
    expect(theme.colorScheme.onSurface, AppColors.textBlack);
    expect(theme.inputDecorationTheme.filled, isTrue);
    expect(theme.appBarTheme.elevation, 0);
  });

  testWidgets('dark theme uses the dark surfaces', (tester) async {
    final theme = await build(tester, true);
    expect(theme.brightness, Brightness.dark);
    expect(theme.scaffoldBackgroundColor, const Color(0xFF101218));
    expect(theme.colorScheme.onSurface, AppColors.textWhite);
    expect(theme.colorScheme.error, AppColors.mainRedColor);
  });

  testWidgets('both themes share the brand cursor and progress colors', (
    tester,
  ) async {
    for (final dark in [false, true]) {
      final theme = await build(tester, dark);
      expect(theme.textSelectionTheme.cursorColor, AppColors.primaryColor);
      expect(theme.progressIndicatorTheme.color, AppColors.primaryColor);
    }
  });
}
