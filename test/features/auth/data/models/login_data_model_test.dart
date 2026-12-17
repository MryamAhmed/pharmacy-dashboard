/// Unit tests for [LoginDataResponse]: fromJson, toJson and toDomain.
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:pharmacy_app/core/constants/api_param_constatnts.dart';
import 'package:pharmacy_app/features/auth/data/models/login_data_model.dart';

import '../../../../helpers/fixtures/auth_fixtures.dart';

void main() {
  group('fromJson', () {
    test('maps every field', () {
      final model = LoginDataResponse.fromJson(AuthFixtures.loginDataJson);
      expect(model.token, AuthFixtures.token);
      expect(model.username, AuthFixtures.username);
      expect(model.email, AuthFixtures.email);
      expect(model.roles, AuthFixtures.roles);
      expect(model.expiresOn, AuthFixtures.expiresOn);
    });

    test('username is optional', () {
      final json = {...AuthFixtures.loginDataJson}
        ..remove(ApiParamConstants.username);
      expect(LoginDataResponse.fromJson(json).username, isNull);
    });

    test('a missing required field throws', () {
      final json = {...AuthFixtures.loginDataJson}
        ..remove(ApiParamConstants.token);
      expect(() => LoginDataResponse.fromJson(json), throwsA(isA<TypeError>()));
    });
  });

  test('toJson uses the ApiParamConstants keys and round-trips', () {
    final json = AuthFixtures.loginResponse.toJson();
    expect(json, AuthFixtures.loginDataJson);
    expect(
      json.keys,
      containsAll([
        ApiParamConstants.token,
        ApiParamConstants.username,
        ApiParamConstants.email,
        ApiParamConstants.roles,
        ApiParamConstants.expiresOn,
      ]),
    );
  });

  test('toDomain maps roles to role and keeps the rest', () {
    final entity = AuthFixtures.loginResponse.toDomain();
    expect(entity.token, AuthFixtures.token);
    expect(entity.username, AuthFixtures.username);
    expect(entity.email, AuthFixtures.email);
    expect(entity.role, AuthFixtures.roles);
    expect(entity.expiresOn, AuthFixtures.expiresOn);
  });
}
