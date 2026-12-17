import 'package:flutter_test/flutter_test.dart';
import 'package:pharmacy_app/core/enums/pharmacy_filter.dart';
import 'package:pharmacy_app/core/enums/pharmacy_status.dart';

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

  group('PharmacyFilter.statuses', () {
    test('all has no statuses (it matches everything)', () {
      expect(PharmacyFilter.all.statuses, isEmpty);
    });

    test('each chip groups the expected API words', () {
      expect(PharmacyFilter.pending.statuses, [PharmacyStatus.pending]);
      expect(PharmacyFilter.approved.statuses, [
        PharmacyStatus.verified,
        PharmacyStatus.approved,
      ]);
      expect(PharmacyFilter.rejected.statuses, [
        PharmacyStatus.rejected,
        PharmacyStatus.unverified,
        PharmacyStatus.blocked,
        PharmacyStatus.suspended,
      ]);
    });

    test('no status is claimed by two chips', () {
      final all = PharmacyFilter.values.expand((f) => f.statuses).toList();
      expect(all.length, all.toSet().length);
    });
  });
}
