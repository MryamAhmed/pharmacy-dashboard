/// Unit tests for the web/mobile breakpoint decision in [Responsive].
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:pharmacy_app/core/constants/app_values.dart';
import 'package:pharmacy_app/core/utils/responsive.dart';

void main() {
  test('widths below the breakpoint use the mobile layout', () {
    expect(Responsive.isWeb(375), isFalse);
    expect(Responsive.isWeb(AppBreakpoints.web - 0.1), isFalse);
  });

  test('the breakpoint itself and wider use the web layout', () {
    expect(Responsive.isWeb(AppBreakpoints.web), isTrue);
    expect(Responsive.isWeb(1440), isTrue);
  });
}
