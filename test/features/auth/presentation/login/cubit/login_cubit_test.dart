/// Unit tests for [LoginCubit]: form toggles, local validation and the
/// submit flow (use case mocked; router + GeneralCubit mocked).
library;

import 'package:bloc_test/bloc_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pharmacy_app/core/constants/app_error_codes.dart';
import 'package:pharmacy_app/core/router/app_routes.dart';
import 'package:pharmacy_app/features/auth/presentation/login/cubit/login_cubit.dart';
import 'package:pharmacy_app/features/auth/presentation/login/cubit/login_state.dart';
import 'package:pharmacy_app/shared/domain/entities/app_error.dart';

import '../../../../../helpers/fixtures/auth_fixtures.dart';
import '../../../../../helpers/mocks/auth_mocks.dart';
import '../../../../../helpers/mocks/core_shared_mocks.dart';
import '../../../../../helpers/mocks/mock_cubits.dart';

void main() {
  late MockAppRouter router;
  late MockLoginUseCase useCase;
  late MockGeneralCubit general;

  setUp(() {
    router = MockAppRouter();
    useCase = MockLoginUseCase();
    general = MockGeneralCubit();

    // Router: a single-route stack, so clearStackAndGo only replaces.
    when(() => router.canPop()).thenReturn(false);
    when(
      () => router.pushReplacementNamed<Object?>(any()),
    ).thenAnswer((_) async => null);
    // GeneralCubit session writes succeed.
    when(
      () => general.setToken(
        AuthFixtures.token,
        rememberMe: any(named: 'rememberMe'),
      ),
    ).thenAnswer((_) async {});
    when(
      () => general.setUserName(
        AuthFixtures.username,
        rememberMe: any(named: 'rememberMe'),
      ),
    ).thenAnswer((_) async {});
  });

  LoginCubit build() => LoginCubit(router, useCase, general);

  /// Fills the form controllers before calling submit.
  Future<void> submitWith(
    LoginCubit c, {
    String email = AuthFixtures.email,
    String password = AuthFixtures.password,
  }) {
    c.emailController.text = email;
    c.passwordController.text = password;
    return c.submit();
  }

  test('initial state', () {
    final c = build();
    expect(c.state, const LoginState());
    expect(c.state.obscurePassword, isTrue);
    expect(c.state.rememberMe, isFalse);
    expect(c.state.isSubmitting, isFalse);
    expect(c.emailController.text, isEmpty);
  });

  group('form toggles', () {
    blocTest<LoginCubit, LoginState>(
      'toggleObscurePassword flips and flips back',
      build: build,
      act: (c) => c
        ..toggleObscurePassword()
        ..toggleObscurePassword(),
      expect: () => [
        const LoginState(obscurePassword: false),
        const LoginState(obscurePassword: true),
      ],
    );

    blocTest<LoginCubit, LoginState>(
      'toggleRememberMe flips the flag',
      build: build,
      act: (c) => c.toggleRememberMe(),
      expect: () => [const LoginState(rememberMe: true)],
    );

    blocTest<LoginCubit, LoginState>(
      'onEmailEdited clears the email error and the general error',
      build: build,
      seed: () => const LoginState(
        emailFieldError: AppErrorCodes.invalidEmail,
        passwordFieldError: AppErrorCodes.fieldRequired,
        error: AppError(message: 'x'),
      ),
      act: (c) => c.onEmailEdited(),
      expect: () => [
        const LoginState(passwordFieldError: AppErrorCodes.fieldRequired),
      ],
    );

    blocTest<LoginCubit, LoginState>(
      'onPasswordEdited clears the password error and the general error',
      build: build,
      seed: () => const LoginState(
        emailFieldError: AppErrorCodes.invalidEmail,
        passwordFieldError: AppErrorCodes.fieldRequired,
        error: AppError(message: 'x'),
      ),
      act: (c) => c.onPasswordEdited(),
      expect: () => [
        const LoginState(emailFieldError: AppErrorCodes.invalidEmail),
      ],
    );
  });

  group('submit - validation', () {
    blocTest<LoginCubit, LoginState>(
      'empty form flags both fields as required and never calls the use case',
      build: build,
      act: (c) => c.submit(),
      expect: () => [
        const LoginState(
          emailFieldError: AppErrorCodes.fieldRequired,
          passwordFieldError: AppErrorCodes.fieldRequired,
        ),
      ],
      verify: (_) => verifyNever(() => useCase.login(any(), any())),
    );

    blocTest<LoginCubit, LoginState>(
      'malformed email is flagged as invalid; password is fine',
      build: build,
      act: (c) => submitWith(c, email: 'not-an-email'),
      expect: () => [
        const LoginState(emailFieldError: AppErrorCodes.invalidEmail),
      ],
      verify: (_) => verifyNever(() => useCase.login(any(), any())),
    );

    blocTest<LoginCubit, LoginState>(
      'valid email with an empty password flags only the password',
      build: build,
      act: (c) => submitWith(c, password: ''),
      expect: () => [
        const LoginState(passwordFieldError: AppErrorCodes.fieldRequired),
      ],
    );

    blocTest<LoginCubit, LoginState>(
      'the email is trimmed before validation and use',
      build: build,
      setUp: () => when(
        () => useCase.login(AuthFixtures.email, AuthFixtures.password),
      ).thenAnswer((_) async => Right(AuthFixtures.authEntity)),
      act: (c) => submitWith(c, email: '  ${AuthFixtures.email}  '),
      verify: (_) => verify(
        () => useCase.login(AuthFixtures.email, AuthFixtures.password),
      ).called(1),
    );

    blocTest<LoginCubit, LoginState>(
      'resubmitting clears earlier field errors',
      build: build,
      seed: () => const LoginState(
        emailFieldError: AppErrorCodes.invalidEmail,
        error: AppError(message: 'old'),
      ),
      setUp: () => when(
        () => useCase.login(any(), any()),
      ).thenAnswer((_) async => Right(AuthFixtures.authEntity)),
      act: (c) => submitWith(c),
      expect: () => [
        // field errors + general error reset, then submitting on/off
        const LoginState(),
        const LoginState(isSubmitting: true),
        const LoginState(),
      ],
    );
  });

  group('submit - use case', () {
    blocTest<LoginCubit, LoginState>(
      'failure: loading, then the error is surfaced and loading stops',
      build: build,
      setUp: () => when(() => useCase.login(any(), any())).thenAnswer(
        (_) async => const Left(
          AppError(code: AppErrorCodes.invalidCredentials, statusCode: 401),
        ),
      ),
      act: (c) => submitWith(c),
      expect: () => [
        // First emit (field errors reset) equals the initial state by value
        // but is still emitted: Cubit only de-duplicates after the first emit.
        const LoginState(),
        const LoginState(isSubmitting: true),
        const LoginState(
          error: AppError(
            code: AppErrorCodes.invalidCredentials,
            statusCode: 401,
          ),
        ),
      ],
      verify: (_) {
        verifyNever(
          () => general.setToken(any(), rememberMe: any(named: 'rememberMe')),
        );
        verifyNever(() => router.pushReplacementNamed<Object?>(any()));
      },
    );

    blocTest<LoginCubit, LoginState>(
      'success: stores the session, stops loading and goes home',
      build: build,
      setUp: () => when(
        () => useCase.login(AuthFixtures.email, AuthFixtures.password),
      ).thenAnswer((_) async => Right(AuthFixtures.authEntity)),
      act: (c) => submitWith(c),
      expect: () => [
        // First emit (field errors reset) equals the initial state by value
        // but is still emitted: Cubit only de-duplicates after the first emit.
        const LoginState(),
        const LoginState(isSubmitting: true),
        const LoginState(),
      ],
      verify: (_) {
        verify(
          () => general.setToken(AuthFixtures.token, rememberMe: false),
        ).called(1);
        verify(
          () => general.setUserName(AuthFixtures.username, rememberMe: false),
        ).called(1);
        verify(
          () => router.pushReplacementNamed<Object?>(AppRouteNames.home),
        ).called(1);
      },
    );

    blocTest<LoginCubit, LoginState>(
      'success with remember me passes the flag to the session writes',
      build: build,
      setUp: () => when(
        () => useCase.login(any(), any()),
      ).thenAnswer((_) async => Right(AuthFixtures.authEntity)),
      act: (c) {
        c.toggleRememberMe();
        return submitWith(c);
      },
      verify: (_) {
        verify(
          () => general.setToken(AuthFixtures.token, rememberMe: true),
        ).called(1);
        verify(
          () => general.setUserName(AuthFixtures.username, rememberMe: true),
        ).called(1);
      },
    );

    blocTest<LoginCubit, LoginState>(
      'an unexpected exception becomes a network AppError',
      build: build,
      setUp: () =>
          when(() => useCase.login(any(), any())).thenThrow(StateError('boom')),
      act: (c) => submitWith(c),
      expect: () => [
        // First emit (field errors reset) equals the initial state by value
        // but is still emitted: Cubit only de-duplicates after the first emit.
        const LoginState(),
        const LoginState(isSubmitting: true),
        const LoginState(error: AppError(isNetwork: true)),
      ],
    );

    blocTest<LoginCubit, LoginState>(
      'a session-write failure is reported and does not navigate',
      build: build,
      setUp: () {
        when(
          () => useCase.login(any(), any()),
        ).thenAnswer((_) async => Right(AuthFixtures.authEntity));
        when(
          () => general.setToken(any(), rememberMe: any(named: 'rememberMe')),
        ).thenThrow(StateError('storage down'));
      },
      act: (c) => submitWith(c),
      expect: () => [
        // First emit (field errors reset) equals the initial state by value
        // but is still emitted: Cubit only de-duplicates after the first emit.
        const LoginState(),
        const LoginState(isSubmitting: true),
        const LoginState(error: AppError(isNetwork: true)),
      ],
      verify: (_) =>
          verifyNever(() => router.pushReplacementNamed<Object?>(any())),
    );
  });

  test('close disposes the text controllers', () async {
    final c = build();
    final email = c.emailController;
    await c.close();
    // A disposed ChangeNotifier asserts when used.
    expect(() => email.addListener(() {}), throwsFlutterError);
  });
}
