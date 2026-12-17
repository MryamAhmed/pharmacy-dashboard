/// Unit tests for [HomeSummaryEntity] defaults.
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:pharmacy_app/features/home/domain/entities/home_summary_entity.dart';

void main() {
  test('every counter defaults to 0', () {
    const summary = HomeSummaryEntity();

    expect(summary.totalDoctors, 0);
    expect(summary.totalPharmacies, 0);
    expect(summary.totalActiveJobs, 0);
    expect(summary.totalApplications, 0);
    expect(summary.totalReviews, 0);
    expect(summary.totalClosedJobs, 0);
    expect(summary.totalApprovedApplications, 0);
  });

  test('named values are kept', () {
    const summary = HomeSummaryEntity(totalDoctors: 5, totalClosedJobs: 2);

    expect(summary.totalDoctors, 5);
    expect(summary.totalClosedJobs, 2);
    expect(summary.totalPharmacies, 0);
  });
}
