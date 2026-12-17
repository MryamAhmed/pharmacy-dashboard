/// Unit tests for the Rate tab enums: [RateStatus] parsing and the
/// [RateRatingFilter] star buckets.
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:pharmacy_app/core/enums/rate_rating_filter.dart';
import 'package:pharmacy_app/core/enums/rate_status.dart';

void main() {
  group('RateStatus.fromValue', () {
    test('maps the known backend words', () {
      expect(RateStatus.fromValue('approve'), RateStatus.approve);
      expect(RateStatus.fromValue('reject'), RateStatus.reject);
      expect(RateStatus.fromValue('pending'), RateStatus.pending);
    });

    test('defaults to pending for null or unknown values', () {
      expect(RateStatus.fromValue(null), RateStatus.pending);
      expect(RateStatus.fromValue(''), RateStatus.pending);
      expect(RateStatus.fromValue('whatever'), RateStatus.pending);
    });
  });

  group('RateRatingFilter.matches', () {
    test('all matches every rate', () {
      for (var r = 0; r <= 6; r++) {
        expect(RateRatingFilter.all.matches(r), isTrue);
      }
    });

    test('five / four / three match only their own star count', () {
      expect(RateRatingFilter.five.matches(5), isTrue);
      expect(RateRatingFilter.five.matches(4), isFalse);
      expect(RateRatingFilter.four.matches(4), isTrue);
      expect(RateRatingFilter.four.matches(5), isFalse);
      expect(RateRatingFilter.three.matches(3), isTrue);
      expect(RateRatingFilter.three.matches(2), isFalse);
    });

    test('oneOrTwo groups one and two stars together', () {
      expect(RateRatingFilter.oneOrTwo.matches(1), isTrue);
      expect(RateRatingFilter.oneOrTwo.matches(2), isTrue);
      expect(RateRatingFilter.oneOrTwo.matches(3), isFalse);
      expect(RateRatingFilter.oneOrTwo.matches(0), isFalse);
    });

    test('every rate 1-5 falls in exactly one non-all bucket', () {
      final buckets = RateRatingFilter.values.where(
        (f) => f != RateRatingFilter.all,
      );
      for (var r = 1; r <= 5; r++) {
        expect(buckets.where((f) => f.matches(r)).length, 1, reason: '$r');
      }
    });
  });
}
