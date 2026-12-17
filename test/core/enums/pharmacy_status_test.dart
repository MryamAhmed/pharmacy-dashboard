/// Unit tests for [PharmacyStatus] normalisation and membership helpers.
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:pharmacy_app/core/enums/pharmacy_status.dart';

void main() {
  group('PharmacyStatus.normalize', () {
    test('null stays null', () {
      expect(PharmacyStatus.normalize(null), isNull);
    });

    test('lowercases and strips spaces, underscores and hyphens', () {
      expect(PharmacyStatus.normalize('Not Verified'), 'notverified');
      expect(PharmacyStatus.normalize('not_verified'), 'notverified');
      expect(PharmacyStatus.normalize('Not-Verified'), 'notverified');
      expect(PharmacyStatus.normalize('PENDING'), 'pending');
    });
  });

  group('PharmacyStatus.isAnyOf', () {
    test('matches any listed status case-insensitively', () {
      expect(
        PharmacyStatus.isAnyOf('VERIFIED', const [
          PharmacyStatus.verified,
          PharmacyStatus.approved,
        ]),
        isTrue,
      );
    });

    test('returns false for null, unknown, or unlisted statuses', () {
      const list = [PharmacyStatus.pending];
      expect(PharmacyStatus.isAnyOf(null, list), isFalse);
      expect(PharmacyStatus.isAnyOf('mystery', list), isFalse);
      expect(PharmacyStatus.isAnyOf('verified', list), isFalse);
    });

    test('an empty list never matches', () {
      expect(PharmacyStatus.isAnyOf('pending', const []), isFalse);
    });
  });
}
