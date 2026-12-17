/// Unit tests for [LoginUseCase] with a mocked repository.
library;

import 'package:fpdart/fpdart.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pharmacy_app/features/auth/domian/usecases/login_use_case.dart';
import 'package:pharmacy_app/shared/domain/entities/app_error.dart';

import '../../../../helpers/fixtures/auth_fixtures.dart';
import '../../../../helpers/mocks/auth_mocks.dart';

void main() {
  late MockLoginRepository repository;
  late LoginUseCase useCase;

  setUp(() {
    repository = MockLoginRepository();
    useCase = LoginUseCase(repository);
  });

  test('delegates to the repository and returns its Right', () async {
    when(
      () => repository.login(AuthFixtures.email, AuthFixtures.password),
    ).thenAnswer((_) async => Right(AuthFixtures.authEntity));

    final result = await useCase.login(
      AuthFixtures.email,
      AuthFixtures.password,
    );

    expect(result.isRight(), isTrue);
    result.map((e) => expect(e.token, AuthFixtures.token));
    verify(
      () => repository.login(AuthFixtures.email, AuthFixtures.password),
    ).called(1);
  });

  test('propagates the repository Left unchanged', () async {
    const error = AppError(code: 'INVALID_CREDENTIALS', statusCode: 401);
    when(
      () => repository.login(any(), any()),
    ).thenAnswer((_) async => const Left(error));

    final result = await useCase.login('e', 'p');

    expect(result, const Left<AppError, dynamic>(error));
  });
}
