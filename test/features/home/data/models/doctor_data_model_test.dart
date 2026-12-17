/// Unit tests for [DoctorDataModel]: nested `Dashboard/Doctors` item parsing,
/// flattening of unknown-shape fields, and entity mapping.
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:pharmacy_app/core/constants/api_param_constatnts.dart';
import 'package:pharmacy_app/features/home/data/models/doctor_data_model.dart';

import '../../../../helpers/fixtures/home_fixtures.dart';

void main() {
  group('DoctorDataModel.fromJson', () {
    test('reads personal fields from the nested `doctor` object', () {
      final model = DoctorDataModel.fromJson(HomeFixtures.doctorItemJson);

      expect(model.id, HomeFixtures.doctorId);
      expect(model.username, 'yara');
      expect(model.profilePicture, 'https://img.example/d.png');
      expect(model.phoneNumber, '0122222222');
      expect(model.idNumber, '29901010101010');
      expect(model.dateOfBirth, '1999-01-01');
      expect(model.gender, 'female');
      expect(model.nationality, 'Egyptian');
      expect(model.city, 'Cairo');
      expect(model.preferredWorkArea, 'Nasr City');
      expect(model.status, '0');
      expect(model.languages, ['Arabic', 'English']);
    });

    test('reads sibling fields (education / experience / skills)', () {
      final model = DoctorDataModel.fromJson(HomeFixtures.doctorItemJson);

      expect(model.education, 'Cairo University');
      // An object entry is flattened to "value · value".
      expect(model.workExperience, ['Manager · El Ezaby']);
      expect(model.skills, ['Dispensing', 'Inventory']);
    });

    test('parses the ratings list into DataRateModels', () {
      final model = DoctorDataModel.fromJson(HomeFixtures.doctorItemJson);

      expect(model.ratings, hasLength(1));
      expect(model.ratings.single.id, 'r1');
      expect(model.ratings.single.rate, 4);
    });

    test('falls back to the `reviews` key when `ratings` is absent', () {
      final model = DoctorDataModel.fromJson({
        ApiParamConstants.doctor: const <String, dynamic>{},
        ApiParamConstants.doctorReviews: [HomeFixtures.rateJson],
      });

      expect(model.ratings.single.comment, 'Great work');
    });

    test('empty map gives null scalars and empty lists', () {
      final model = DoctorDataModel.fromJson(const {});

      expect(model.id, isNull);
      expect(model.username, isNull);
      expect(model.status, isNull);
      expect(model.education, isNull);
      expect(model.languages, isEmpty);
      expect(model.workExperience, isEmpty);
      expect(model.skills, isEmpty);
      expect(model.ratings, isEmpty);
    });

    test('a non-map `doctor` value is tolerated', () {
      final model = DoctorDataModel.fromJson({
        ApiParamConstants.doctor: 'oops',
        ApiParamConstants.education: 'MSc',
      });

      expect(model.id, isNull);
      expect(model.education, 'MSc');
    });

    test('numeric values are stringified, not thrown on', () {
      final model = DoctorDataModel.fromJson({
        ApiParamConstants.doctor: {
          ApiParamConstants.userId: 42,
          ApiParamConstants.phoneNumber: 1012345678,
          ApiParamConstants.status: 0,
        },
      });

      expect(model.id, '42');
      expect(model.phoneNumber, '1012345678');
      expect(model.status, '0');
    });

    test('null / empty nested lists and nulls give empty collections', () {
      final model = DoctorDataModel.fromJson({
        ApiParamConstants.doctor: {ApiParamConstants.languages: null},
        ApiParamConstants.workExperience: [],
        ApiParamConstants.skills: null,
        ApiParamConstants.education: null,
        ApiParamConstants.certificates: null,
      });

      expect(model.languages, isEmpty);
      expect(model.workExperience, isEmpty);
      expect(model.skills, isEmpty);
      expect(model.education, isNull);
    });

    test('a non-list skills value gives an empty list', () {
      final model = DoctorDataModel.fromJson({
        ApiParamConstants.skills: 'Dispensing',
      });

      expect(model.skills, isEmpty);
    });

    test('empty strings and empty maps become null / are dropped', () {
      final model = DoctorDataModel.fromJson({
        ApiParamConstants.doctor: {
          ApiParamConstants.nationality: '',
          ApiParamConstants.city: <String, dynamic>{},
        },
        ApiParamConstants.education: '',
        // null and empty-object entries are dropped from lists.
        ApiParamConstants.skills: ['Dispensing', null, '', <String, dynamic>{}],
      });

      expect(model.nationality, isNull);
      expect(model.city, isNull);
      expect(model.education, isNull);
      expect(model.skills, ['Dispensing']);
    });

    test('object values: nulls, empties and nested structures are skipped', () {
      final model = DoctorDataModel.fromJson({
        ApiParamConstants.education: {
          'degree': 'BSc',
          'school': null,
          'note': '',
          'nested': {'a': 1},
          'list': [1],
          'year': 2020,
        },
      });

      expect(model.education, 'BSc · 2020');
    });

    test('non-object entries in the ratings list are ignored', () {
      final model = DoctorDataModel.fromJson({
        ApiParamConstants.doctorRatings: [
          'bad',
          1,
          null,
          HomeFixtures.rateJson,
        ],
      });

      expect(model.ratings, hasLength(1));
    });

    test('a non-list ratings value gives an empty list', () {
      final model = DoctorDataModel.fromJson({
        ApiParamConstants.doctorRatings: 'none',
      });

      expect(model.ratings, isEmpty);
    });
  });

  group('DoctorDataModel.toDomain', () {
    test('maps all fields including ratings', () {
      final entity = DoctorDataModel.fromJson(
        HomeFixtures.doctorItemJson,
      ).toDomain();

      expect(entity.id, HomeFixtures.doctorId);
      expect(entity.username, 'yara');
      expect(entity.profilePicture, 'https://img.example/d.png');
      expect(entity.phoneNumber, '0122222222');
      expect(entity.idNumber, '29901010101010');
      expect(entity.dateOfBirth, '1999-01-01');
      expect(entity.gender, 'female');
      expect(entity.nationality, 'Egyptian');
      expect(entity.city, 'Cairo');
      expect(entity.preferredWorkArea, 'Nasr City');
      expect(entity.status, '0');
      expect(entity.education, 'Cairo University');
      expect(entity.languages, ['Arabic', 'English']);
      expect(entity.workExperience, ['Manager · El Ezaby']);
      expect(entity.skills, ['Dispensing', 'Inventory']);
      expect(entity.ratings.single.id, 'r1');
      expect(entity.ratings.single.rate, 4);
      expect(entity.isBlocked, isFalse);
    });

    test('a "Blocked" status maps to a blocked entity', () {
      final entity = DoctorDataModel.fromJson(
        HomeFixtures.doctorItemWithStatus('d', 'Blocked'),
      ).toDomain();

      expect(entity.isBlocked, isTrue);
    });
  });
}
