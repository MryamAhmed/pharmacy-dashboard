/// Unit tests for [DataRateModel]: `Dashboard/reviews` item parsing,
/// serialising and entity mapping.
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:pharmacy_app/core/constants/api_param_constatnts.dart';
import 'package:pharmacy_app/features/home/data/models/data_rate_model.dart';

import '../../../../helpers/fixtures/home_fixtures.dart';

void main() {
  group('DataRateModel.fromJson', () {
    test('maps every field', () {
      final model = DataRateModel.fromJson(HomeFixtures.rateJson);

      expect(model.id, 'r1');
      expect(model.comment, 'Great work');
      expect(model.profilePicture, 'https://img.example/p.png');
      expect(model.reviewerName, 'Sara');
      expect(model.reviewerPosition, 'Manager');
      expect(model.rate, 4);
      expect(model.reviewerId, 'rv1');
      expect(model.revieweeId, 'rw1');
      expect(model.revieweeName, 'Dr. Omar');
      expect(model.revieweeAddress, 'Cairo');
      expect(model.exp, 'test');
      expect(model.createdAt, '2026-04-01T09:00:00');
    });

    test('decimal rate is rounded to whole stars', () {
      DataRateModel withRate(num value) =>
          DataRateModel.fromJson({ApiParamConstants.rate: value});

      expect(withRate(4.0).rate, 4);
      expect(withRate(3.4).rate, 3);
      expect(withRate(3.5).rate, 4);
      expect(withRate(5).rate, 5);
    });

    test('empty map leaves every field null', () {
      final model = DataRateModel.fromJson(const {});

      expect(model.id, isNull);
      expect(model.comment, isNull);
      expect(model.rate, isNull);
      expect(model.revieweeAddress, isNull);
      expect(model.exp, isNull);
      expect(model.createdAt, isNull);
    });

    test('numeric revieweeAddress / exp are stringified, not thrown on', () {
      final model = DataRateModel.fromJson({
        ApiParamConstants.revieweeAddress: 12,
        ApiParamConstants.exp: 3,
      });

      expect(model.revieweeAddress, '12');
      expect(model.exp, '3');
    });

    test('null revieweeAddress / exp stay null', () {
      final model = DataRateModel.fromJson({
        ApiParamConstants.revieweeAddress: null,
        ApiParamConstants.exp: null,
      });

      expect(model.revieweeAddress, isNull);
      expect(model.exp, isNull);
    });

    test('a non-numeric rate throws (callApiList turns it into a Left)', () {
      // Documents current behaviour: `rate` is cast with `as num?`.
      expect(
        () => DataRateModel.fromJson({ApiParamConstants.rate: 'five'}),
        throwsA(isA<TypeError>()),
      );
    });

    test('a non-string id throws (callApiList turns it into a Left)', () {
      // Documents current behaviour: plain String fields are assigned
      // directly, unlike revieweeAddress / exp which use toString().
      expect(
        () => DataRateModel.fromJson({ApiParamConstants.id: 5}),
        throwsA(isA<TypeError>()),
      );
    });
  });

  group('DataRateModel.toJson', () {
    test('uses the ApiParamConstants keys', () {
      final json = DataRateModel.fromJson(HomeFixtures.rateJson).toJson();

      expect(json[ApiParamConstants.id], 'r1');
      expect(json[ApiParamConstants.comment], 'Great work');
      expect(json[ApiParamConstants.rate], 4);
      expect(json[ApiParamConstants.reviewerName], 'Sara');
      expect(json[ApiParamConstants.revieweeName], 'Dr. Omar');
      expect(json[ApiParamConstants.createdAt], '2026-04-01T09:00:00');
      expect(json.length, 12);
    });

    test('round-trips through fromJson', () {
      final first = DataRateModel.fromJson(HomeFixtures.rateJson);
      final second = DataRateModel.fromJson(first.toJson());

      expect(second.toJson(), first.toJson());
    });
  });

  group('DataRateModel.toDomain', () {
    test('returns an entity with the same values', () {
      final entity = DataRateModel.fromJson(HomeFixtures.rateJson).toDomain();
      final expected = HomeFixtures.rate;

      expect(entity.id, expected.id);
      expect(entity.comment, expected.comment);
      expect(entity.profilePicture, expected.profilePicture);
      expect(entity.reviewerName, expected.reviewerName);
      expect(entity.reviewerPosition, expected.reviewerPosition);
      expect(entity.rate, expected.rate);
      expect(entity.reviewerId, expected.reviewerId);
      expect(entity.revieweeId, expected.revieweeId);
      expect(entity.revieweeName, expected.revieweeName);
      expect(entity.revieweeAddress, expected.revieweeAddress);
      expect(entity.exp, expected.exp);
      expect(entity.createdAt, expected.createdAt);
    });

    test('keeps nulls for an empty model', () {
      final entity = DataRateModel().toDomain();

      expect(entity.id, isNull);
      expect(entity.rate, isNull);
    });
  });
}
