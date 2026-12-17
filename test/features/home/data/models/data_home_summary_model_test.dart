/// Unit tests for [DataHomeSummaryModel]: `Dashboard/stats` parsing + mapping.
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:pharmacy_app/core/constants/api_param_constatnts.dart';
import 'package:pharmacy_app/features/home/data/models/data_home_summary_model.dart';

import '../../../../helpers/fixtures/home_fixtures.dart';

void main() {
  group('DataHomeSummaryModel.fromJson', () {
    test('maps every counter from the response', () {
      final model = DataHomeSummaryModel.fromJson(HomeFixtures.statsJson);

      expect(model.totalDoctors, HomeFixtures.totalDoctors);
      expect(model.totalPharmacies, HomeFixtures.totalPharmacies);
      expect(model.totalActiveJobs, HomeFixtures.totalActiveJobs);
      expect(model.totalApplications, HomeFixtures.totalApplications);
      expect(model.totalReviews, HomeFixtures.totalReviews);
      expect(model.totalClosedJobs, HomeFixtures.totalClosedJobs);
      expect(
        model.totalApprovedApplications,
        HomeFixtures.totalApprovedApplications,
      );
    });

    test('missing keys default to 0 instead of throwing', () {
      // closed-jobs / approved-applications keys are unconfirmed, so absent.
      final model = DataHomeSummaryModel.fromJson({
        ApiParamConstants.totalDoctors: 3,
      });

      expect(model.totalDoctors, 3);
      expect(model.totalPharmacies, 0);
      expect(model.totalClosedJobs, 0);
      expect(model.totalApprovedApplications, 0);
    });

    test('empty map gives all zeros', () {
      final model = DataHomeSummaryModel.fromJson(const {});

      expect([
        model.totalDoctors,
        model.totalPharmacies,
        model.totalActiveJobs,
        model.totalApplications,
        model.totalReviews,
        model.totalClosedJobs,
        model.totalApprovedApplications,
      ], everyElement(0));
    });

    test('null values default to 0', () {
      final model = DataHomeSummaryModel.fromJson({
        ApiParamConstants.totalDoctors: null,
        ApiParamConstants.totalReviews: null,
      });

      expect(model.totalDoctors, 0);
      expect(model.totalReviews, 0);
    });

    test('decimal numbers are truncated to int', () {
      final model = DataHomeSummaryModel.fromJson({
        ApiParamConstants.totalDoctors: 4.9,
      });

      expect(model.totalDoctors, 4);
    });

    test('non-numeric values (string / bool) default to 0', () {
      final model = DataHomeSummaryModel.fromJson({
        ApiParamConstants.totalDoctors: '12',
        ApiParamConstants.totalPharmacies: true,
      });

      expect(model.totalDoctors, 0);
      expect(model.totalPharmacies, 0);
    });
  });

  group('DataHomeSummaryModel.toDomain', () {
    test('copies every counter to the entity', () {
      final entity = DataHomeSummaryModel.fromJson(
        HomeFixtures.statsJson,
      ).toDomain();

      expect(entity.totalDoctors, HomeFixtures.totalDoctors);
      expect(entity.totalPharmacies, HomeFixtures.totalPharmacies);
      expect(entity.totalActiveJobs, HomeFixtures.totalActiveJobs);
      expect(entity.totalApplications, HomeFixtures.totalApplications);
      expect(entity.totalReviews, HomeFixtures.totalReviews);
      expect(entity.totalClosedJobs, HomeFixtures.totalClosedJobs);
      expect(
        entity.totalApprovedApplications,
        HomeFixtures.totalApprovedApplications,
      );
    });
  });
}
