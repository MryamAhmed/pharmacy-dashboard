/// Unit tests for [RecentActivityModel]: `Dashboard/GetRecent` item parsing.
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:pharmacy_app/core/constants/api_param_constatnts.dart';
import 'package:pharmacy_app/features/home/data/models/recent_activity_model.dart';

import '../../../../helpers/fixtures/home_fixtures.dart';

void main() {
  group('RecentActivityModel.fromJson', () {
    test('maps userName, activityType and createdDate', () {
      final model = RecentActivityModel.fromJson(
        HomeFixtures.activityRegisteredJson,
      );

      expect(model.userName, 'Aya');
      expect(model.activityType, 'Registered');
      // The API names the timestamp `createdDate`, not `createdAt`.
      expect(model.createdAt, '2026-05-01T10:00:00');
    });

    test('missing userName / activityType fall back to empty strings', () {
      final model = RecentActivityModel.fromJson(const {});

      expect(model.userName, '');
      expect(model.activityType, '');
      expect(model.createdAt, isNull);
    });

    test('null values behave like missing keys', () {
      final model = RecentActivityModel.fromJson({
        ApiParamConstants.userName: null,
        ApiParamConstants.activityType: null,
        ApiParamConstants.createdDate: null,
      });

      expect(model.userName, '');
      expect(model.activityType, '');
      expect(model.createdAt, isNull);
    });

    test('non-string values are stringified instead of throwing', () {
      final model = RecentActivityModel.fromJson({
        ApiParamConstants.userName: 123,
        ApiParamConstants.activityType: 7,
        ApiParamConstants.createdDate: 1700000000,
      });

      expect(model.userName, '123');
      expect(model.activityType, '7');
      expect(model.createdAt, '1700000000');
    });

    test('the legacy `createdAt` key is ignored', () {
      final model = RecentActivityModel.fromJson({
        ApiParamConstants.createdAt: '2026-01-01',
      });

      expect(model.createdAt, isNull);
    });
  });

  group('RecentActivityModel.toDomain', () {
    test('returns an entity with the same values', () {
      final entity = RecentActivityModel.fromJson(
        HomeFixtures.activityJobPostedJson,
      ).toDomain();

      expect(entity.userName, 'El Ezaby');
      expect(entity.activityType, 'JobPosted');
      expect(entity.createdAt, '2026-05-02T11:30:00');
      expect(entity.isJobPosted, isTrue);
    });
  });
}
