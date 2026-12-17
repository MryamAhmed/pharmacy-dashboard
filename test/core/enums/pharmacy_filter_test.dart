import 'package:flutter_test/flutter_test.dart';
import 'package:pharmacy_app/core/enums/pharmacy_filter.dart';

/// Which API `verificationStatus` words each Pharmacy Management filter chip
/// shows.
void main() {
  group('PharmacyFilter.matches', () {
    test('pending matches "Pending" in any case', () {
      expect(PharmacyFilter.pending.matches('Pending'), isTrue);
      expect(PharmacyFilter.pending.matches('PENDING'), isTrue);
      expect(PharmacyFilter.pending.matches('Verified'), isFalse);
    });

    test('approved matches Verified and Approved', () {
      expect(PharmacyFilter.approved.matches('Verified'), isTrue);
      expect(PharmacyFilter.approved.matches('approved'), isTrue);
      expect(PharmacyFilter.approved.matches('Pending'), isFalse);
    });

    test('rejected matches Rejected, Unverified, Blocked and Suspended', () {
      for (final s in ['Rejected', 'Unverified', 'Blocked', 'Suspended']) {
        expect(PharmacyFilter.rejected.matches(s), isTrue, reason: s);
      }
      expect(PharmacyFilter.rejected.matches('Pending'), isFalse);
    });

    test('ignores spaces, underscores, hyphens and case', () {
      expect(PharmacyFilter.pending.matches(' Pending '), isTrue);
      expect(PharmacyFilter.rejected.matches('un_verified'), isTrue);
      expect(PharmacyFilter.rejected.matches('UN-VERIFIED'), isTrue);
    });

    test('all matches every status, including null and unknown', () {
      for (final s in [null, 'Pending', 'Verified', 'Blocked', 'something']) {
        expect(PharmacyFilter.all.matches(s), isTrue, reason: '$s');
      }
    });

    test('null or unknown status matches no chip except all', () {
      for (final filter in PharmacyFilter.values.where(
        (f) => f != PharmacyFilter.all,
      )) {
        expect(filter.matches(null), isFalse);
        expect(filter.matches('something'), isFalse);
      }
    });
  });
}
