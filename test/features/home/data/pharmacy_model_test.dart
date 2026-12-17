import 'package:flutter_test/flutter_test.dart';
import 'package:pharmacy_app/core/constants/api_param_constatnts.dart';
import 'package:pharmacy_app/features/home/data/models/pharmasy_data_model.dart';
import 'package:pharmacy_app/features/home/domain/entities/pharmacy_entity.dart';

import '../../../helpers/fixtures/home_fixtures.dart';

/// Built from a real `Dashboard/pharmacies` item (logo/taxCard shortened).
void main() {
  final json = <String, dynamic>{
    'id': '16108981-b7a6-4f6a-9617-c33d368ba1e7',
    'website': '',
    'pharmacyName': 'yara',
    'pharmacyPhoneNumber': '0100000000',
    'logo': 'data:image/png;base64,AAAA',
    'taxCard': 'data:image/png;base64,AAAA',
    'verificationStatus': 'Pending',
    'pharmacyAddress': 'Al Daqahliya, Shrbeen',
    'pharmacyIndustry': 'others',
    'pharmacyOwnerName': 'Yara Mohamed',
    'ownerGender': 'female',
    'ownerIdNumber': null,
  };

  test('fromJson + toDomain map the fields the card shows', () {
    final entity = PharmasyDataModel.fromJson(json).toDomain();
    expect(entity.pharmacyName, 'yara');
    expect(entity.address, 'Al Daqahliya, Shrbeen');
    expect(entity.ownerName, 'Yara Mohamed');
    expect(entity.status, 'Pending');
    expect(entity.logo, startsWith('data:image'));
  });

  test(
    'displayName falls back to the owner name when pharmacyName is null',
    () {
      final noName = PharmacyEntity(pharmacyName: null, ownerName: 'Aya');
      expect(noName.displayName, 'Aya');
      expect(
        PharmacyEntity(pharmacyName: '  ', ownerName: 'Aya').displayName,
        'Aya',
      );
      expect(
        PharmacyEntity(pharmacyName: 'yara', ownerName: 'Aya').displayName,
        'yara',
      );
      expect(PharmacyEntity().displayName, '');
    },
  );

  test('reads the owner ID document from the real key `ownerIdNumber`', () {
    final withDoc = PharmasyDataModel.fromJson({
      ...json,
      'ownerIdNumber': 'data:application/pdf;base64,AAAA',
    }).toDomain();
    expect(withDoc.nationalIdDocument, startsWith('data:application/pdf'));

    // null in the API → no document, so the View button stays disabled.
    expect(
      PharmasyDataModel.fromJson(json).toDomain().nationalIdDocument,
      isNull,
    );
  });

  // ---------- Extended coverage (all fields, edge cases, toJson) ----------

  group('PharmasyDataModel.fromJson (full payload)', () {
    test('maps every field of a full item', () {
      final model = PharmasyDataModel.fromJson(HomeFixtures.pharmacyJson);

      expect(model.id, HomeFixtures.pharmacyId);
      expect(model.website, 'https://yara.example');
      expect(model.pharmacyName, 'yara');
      expect(model.pharmacyPhoneNumber, '0100000000');
      expect(model.logo, 'data:image/png;base64,AAAA');
      expect(model.taxCard, 'data:image/png;base64,BBBB');
      expect(model.verificationStatus, 'Pending');
      expect(model.pharmacyAddress, 'Al Daqahliya, Shrbeen');
      expect(model.pharmacyIndustry, 'others');
      expect(model.pharmacyOwnerName, 'Yara Mohamed');
      expect(model.pharmacyOwnerPhoneNumber, '0111111111');
      expect(model.ownerUniversity, 'Mansoura');
      expect(model.ownerFaculty, 'Pharmacy');
      expect(model.ownerSpecification, 'Clinical');
      expect(model.ownerDateOfBirth, '1995-01-01');
      expect(model.ownerGender, 'female');
      expect(model.ownerNationalId, 'data:application/pdf;base64,CCCC');
    });

    test('empty map leaves every field null', () {
      final model = PharmasyDataModel.fromJson(const {});

      expect(model.toJson().values, everyElement(isNull));
    });

    test('numeric / bool values are stringified instead of throwing', () {
      final model = PharmasyDataModel.fromJson({
        ApiParamConstants.pharmacyPhoneNumber: 100000000,
        ApiParamConstants.ownerDateOfBirth: 19950101,
        ApiParamConstants.website: false,
      });

      expect(model.pharmacyPhoneNumber, '100000000');
      expect(model.ownerDateOfBirth, '19950101');
      expect(model.website, 'false');
    });

    test('reads the status from `verificationStatus`, not `status`', () {
      final model = PharmasyDataModel.fromJson({
        'status': 'Verified',
        ApiParamConstants.verificationStatus: 'Pending',
      });

      expect(model.verificationStatus, 'Pending');
    });
  });

  group('PharmasyDataModel.toDomain (full payload)', () {
    test('matches the pre-built entity fixture field by field', () {
      final entity = PharmasyDataModel.fromJson(
        HomeFixtures.pharmacyJson,
      ).toDomain();
      final expected = HomeFixtures.pharmacy;

      expect(entity.id, expected.id);
      expect(entity.pharmacyName, expected.pharmacyName);
      expect(entity.pharmacyPhoneNumber, expected.pharmacyPhoneNumber);
      expect(entity.website, expected.website);
      expect(entity.logo, expected.logo);
      expect(entity.taxCard, expected.taxCard);
      expect(entity.status, expected.status);
      expect(entity.address, expected.address);
      expect(entity.industry, expected.industry);
      expect(entity.ownerName, expected.ownerName);
      expect(entity.ownerPhoneNumber, expected.ownerPhoneNumber);
      expect(entity.ownerUniversity, expected.ownerUniversity);
      expect(entity.ownerFaculty, expected.ownerFaculty);
      expect(entity.ownerSpecification, expected.ownerSpecification);
      expect(entity.ownerDateOfBirth, expected.ownerDateOfBirth);
      expect(entity.ownerGender, expected.ownerGender);
      expect(entity.ownerNationalId, expected.ownerNationalId);
    });
  });

  group('PharmasyDataModel.toJson', () {
    test('uses the ApiParamConstants keys and round-trips', () {
      final model = PharmasyDataModel.fromJson(HomeFixtures.pharmacyJson);
      final out = model.toJson();

      expect(out[ApiParamConstants.verificationStatus], 'Pending');
      expect(out[ApiParamConstants.pharmacyName], 'yara');
      // The wire key for the owner ID document is `ownerIdNumber`.
      expect(out['ownerIdNumber'], 'data:application/pdf;base64,CCCC');
      expect(out, HomeFixtures.pharmacyJson);
    });
  });
}
