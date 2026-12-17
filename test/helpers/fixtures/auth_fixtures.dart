// Project imports:
import 'package:pharmacy_app/core/constants/api_param_constatnts.dart';
import 'package:pharmacy_app/features/auth/data/models/login_data_model.dart';
import 'package:pharmacy_app/features/auth/domian/entities/login_entity.dart';

/// Fake data for the auth feature: raw API JSON, response model, entity.
class AuthFixtures {
  AuthFixtures._();

  static const token = 'test-token-123';
  static const username = 'Aya Admin';
  static const email = 'admin@pharmacy.com';
  static const password = 'secret123';
  static const roles = 'Admin';
  static const expiresOn = '2030-01-01T00:00:00Z';

  /// The login endpoint's `data` object, as the backend sends it.
  static Map<String, dynamic> get loginDataJson => {
    ApiParamConstants.token: token,
    ApiParamConstants.username: username,
    ApiParamConstants.email: email,
    ApiParamConstants.roles: roles,
    ApiParamConstants.expiresOn: expiresOn,
  };

  /// Same payload wrapped in the standard `{ success, data }` envelope.
  static Map<String, dynamic> get wrappedLoginJson => {
    'success': true,
    'data': loginDataJson,
  };

  static LoginDataResponse get loginResponse =>
      LoginDataResponse.fromJson(loginDataJson);

  static AuthEntity get authEntity => loginResponse.toDomain();
}
