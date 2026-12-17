/// Unit tests for the activity-type getters on [RecentActivityEntity].
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:pharmacy_app/features/home/domain/entities/recent_activity_entity.dart';

void main() {
  RecentActivityEntity activity(String type) =>
      RecentActivityEntity(userName: 'Aya', activityType: type);

  group('RecentActivityEntity type getters', () {
    test('Registered sets only isRegistration', () {
      final a = activity('Registered');

      expect(a.isRegistration, isTrue);
      expect(a.isJobPosted, isFalse);
      expect(a.isJobClosed, isFalse);
    });

    test('JobPosted sets only isJobPosted', () {
      final a = activity('JobPosted');

      expect(a.isJobPosted, isTrue);
      expect(a.isRegistration, isFalse);
      expect(a.isJobClosed, isFalse);
    });

    test('JobClosed sets only isJobClosed', () {
      final a = activity('JobClosed');

      expect(a.isJobClosed, isTrue);
      expect(a.isRegistration, isFalse);
      expect(a.isJobPosted, isFalse);
    });

    test('matching is case-insensitive', () {
      expect(activity('REGISTERED').isRegistration, isTrue);
      expect(activity('jobposted').isJobPosted, isTrue);
      expect(activity('JOBCLOSED').isJobClosed, isTrue);
    });

    test('unknown or empty types match none', () {
      for (final type in ['Something', '']) {
        final a = activity(type);
        expect(a.isRegistration, isFalse);
        expect(a.isJobPosted, isFalse);
        expect(a.isJobClosed, isFalse);
      }
    });
  });
}
