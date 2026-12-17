/// Unit tests for [LoginRemoteDataSourceImpl] with a mocked [DioClientService].
library;

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pharmacy_app/core/constants/app_endpoints.dart';
import 'package:pharmacy_app/core/constants/request_constants.dart';
import 'package:pharmacy_app/features/auth/data/datasources/login_remote_data_source_impl.dart';

import '../../../../helpers/fixtures/auth_fixtures.dart';
import '../../../../helpers/mocks/core_shared_mocks.dart';

void main() {
  late MockDioClientService dio;
  late LoginRemoteDataSourceImpl dataSource;

  Response<dynamic> reply(dynamic body, {int status = 200}) => Response(
    requestOptions: RequestOptions(path: AppEndPoints.login),
    statusCode: status,
    data: body,
  );

  /// Stubs the login POST to answer with [response].
  void stubPost(Response<dynamic> response) {
    when(
      () => dio.post(
        url: any(named: 'url'),
        data: any(named: 'data'),
      ),
    ).thenAnswer((_) async => response);
  }

  setUp(() {
    dio = MockDioClientService();
    dataSource = LoginRemoteDataSourceImpl(dio);
  });

  test('posts the credentials to the login endpoint', () async {
    stubPost(reply(AuthFixtures.wrappedLoginJson));

    await dataSource.login(
      email: AuthFixtures.email,
      password: AuthFixtures.password,
    );

    verify(
      () => dio.post(
        url: AppEndPoints.login,
        data: {
          RequestConstants.email: AuthFixtures.email,
          RequestConstants.password: AuthFixtures.password,
        },
      ),
    ).called(1);
  });

  test('wrapped 200 response returns Right(model)', () async {
    stubPost(reply(AuthFixtures.wrappedLoginJson));

    final result = await dataSource.login(email: 'e', password: 'p');

    expect(result.isRight(), isTrue);
    result.map((m) {
      expect(m.token, AuthFixtures.token);
      expect(m.username, AuthFixtures.username);
    });
  });

  test('direct (unwrapped) 200 response also returns Right', () async {
    stubPost(reply(AuthFixtures.loginDataJson));
    expect(
      (await dataSource.login(email: 'e', password: 'p')).isRight(),
      isTrue,
    );
  });

  test('a 401 response returns Left carrying the status and message', () async {
    stubPost(
      reply({'success': false, 'message': 'Bad credentials'}, status: 401),
    );

    final result = await dataSource.login(email: 'e', password: 'p');

    result.fold((f) {
      expect(f.statusCode, 401);
      expect(f.message, 'Bad credentials');
    }, (_) => fail('expected Left'));
  });

  test(
    'a DioException with a response returns Left with its message',
    () async {
      when(
        () => dio.post(
          url: any(named: 'url'),
          data: any(named: 'data'),
        ),
      ).thenThrow(
        DioException(
          requestOptions: RequestOptions(path: AppEndPoints.login),
          response: reply('Invalid email', status: 400),
        ),
      );

      final result = await dataSource.login(email: 'e', password: 'p');

      result.fold((f) {
        expect(f.statusCode, 400);
        expect(f.message, 'Invalid email');
      }, (_) => fail('expected Left'));
    },
  );

  test(
    'a malformed success payload returns Left instead of throwing',
    () async {
      // `token` missing -> LoginDataResponse.fromJson throws a TypeError.
      stubPost(
        reply({
          'success': true,
          'data': {'email': 'x'},
        }),
      );
      expect(
        (await dataSource.login(email: 'e', password: 'p')).isLeft(),
        isTrue,
      );
    },
  );
}
