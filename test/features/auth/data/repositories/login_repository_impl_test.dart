/// Unit tests for [LoginRepositoryImpl] with a mocked data source.
library;

import 'package:fpdart/fpdart.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pharmacy_app/features/auth/data/repositories/login_repository_impl.dart';
import 'package:pharmacy_app/shared/data/models/failure.dart';

import '../../../../helpers/fixtures/auth_fixtures.dart';
import '../../../../helpers/mocks/auth_mocks.dart';

void main() {
  late MockLoginRemoteDataSource dataSource;
  late LoginRepositoryImpl repository;

  setUp(() {
    dataSource = MockLoginRemoteDataSource();
    repository = LoginRepositoryImpl(dataSource);
  });

  test('Right(model) is mapped to the domain entity', () async {
    when(
      () => dataSource.login(
        email: any(named: 'email'),
        password: any(named: 'password'),
      ),
    ).thenAnswer((_) async => Right(AuthFixtures.loginResponse));

    final result = await repository.login(
      AuthFixtures.email,
      AuthFixtures.password,
    );

    verify(
      () => dataSource.login(
        email: AuthFixtures.email,
        password: AuthFixtures.password,
      ),
    ).called(1);
    result.fold((_) => fail('expected Right'), (entity) {
      expect(entity.token, AuthFixtures.token);
      expect(entity.role, AuthFixtures.roles);
      expect(entity.username, AuthFixtures.username);
    });
  });

  test(
    'Left(Failure) is propagated as an AppError with the same data',
    () async {
      when(
        () => dataSource.login(
          email: any(named: 'email'),
          password: any(named: 'password'),
        ),
      ).thenAnswer(
        (_) async => const Left(
          Failure(code: 'C', message: 'bad', statusCode: 401, isNetwork: false),
        ),
      );

      final result = await repository.login('e', 'p');

      result.fold((error) {
        expect(error.code, 'C');
        expect(error.message, 'bad');
        expect(error.statusCode, 401);
      }, (_) => fail('expected Left'));
    },
  );
}
