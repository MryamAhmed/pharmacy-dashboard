/// Tests the one endpoint that builds a path from input.
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:pharmacy_app/core/constants/app_endpoints.dart';

void main() {
  test('deleteReview appends the review id', () {
    expect(AppEndPoints.deleteReview('42'), '/Dashboard/review/42');
    expect(
      AppEndPoints.deleteReview('abc-1'),
      '${AppEndPoints.reviews.replaceFirst('reviews', 'review')}/abc-1',
    );
  });

  test('every endpoint is an absolute path', () {
    for (final e in [
      AppEndPoints.login,
      AppEndPoints.homeSummary,
      AppEndPoints.recentActivities,
      AppEndPoints.reviews,
      AppEndPoints.pharmacies,
      AppEndPoints.verifyPharmacy,
      AppEndPoints.unverifyPharmacy,
      AppEndPoints.doctors,
      AppEndPoints.blockDoctor,
    ]) {
      expect(e, startsWith('/'));
    }
  });
}
