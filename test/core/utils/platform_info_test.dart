/// [PlatformInfo] mirrors the host platform flags at start-up.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pharmacy_app/core/utils/platform_info.dart';

void main() {
  test('isWeb mirrors kIsWeb', () {
    expect(PlatformInfo.isWeb, kIsWeb);
  });

  test('the test host is neither iOS nor Android', () {
    expect(PlatformInfo.isIOS, isFalse);
    expect(PlatformInfo.isAndroid, isFalse);
  });
}
