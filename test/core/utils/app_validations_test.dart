/// Unit tests for [AppValidations.emailRegExp].
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:pharmacy_app/core/utils/app_validations.dart';

void main() {
  bool ok(String v) => AppValidations.emailRegExp.hasMatch(v);

  test('accepts well-formed addresses', () {
    expect(ok('a@b.co'), isTrue);
    expect(ok('first.last+tag@sub.example.com'), isTrue);
  });

  test('rejects malformed addresses', () {
    expect(ok(''), isFalse);
    expect(ok('plain'), isFalse);
    expect(ok('no-at.example.com'), isFalse);
    expect(ok('a@b'), isFalse); // no dot in the domain
    expect(ok('a b@c.com'), isFalse); // whitespace
    expect(ok('a@@b.com'), isFalse);
    expect(ok('@b.com'), isFalse);
  });
}
