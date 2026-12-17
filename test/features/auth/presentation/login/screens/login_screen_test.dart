/// Widget tests for [LoginScreen]. Uses a real [LoginCubit] wired to mocked
/// collaborators (use case, router, GeneralCubit) so the screen <-> cubit
/// interaction is exercised end to end without any network.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pharmacy_app/core/constants/app_constants.dart';
import 'package:pharmacy_app/core/constants/app_error_codes.dart';
import 'package:pharmacy_app/core/constants/test_keys.dart';
import 'package:pharmacy_app/core/router/app_routes.dart';
import 'package:pharmacy_app/features/auth/domian/entities/login_entity.dart';
import 'package:pharmacy_app/features/auth/presentation/login/cubit/login_cubit.dart';
import 'package:pharmacy_app/features/auth/presentation/login/screens/login_screen.dart';
import 'package:pharmacy_app/l10n/app_localizations_en.dart';
import 'package:pharmacy_app/shared/domain/entities/app_error.dart';

import '../../../../../helpers/fixtures/auth_fixtures.dart';
import '../../../../../helpers/mocks/auth_mocks.dart';
import '../../../../../helpers/mocks/core_shared_mocks.dart';
import '../../../../../helpers/mocks/mock_cubits.dart';
import '../../../../../helpers/test_host.dart';

void main() {
  final en = AppLocalizationsEn();

  late MockAppRouter router;
  late MockLoginUseCase useCase;
  late MockGeneralCubit general;
  late LoginCubit cubit;

  setUp(() {
    router = MockAppRouter();
    useCase = MockLoginUseCase();
    general = MockGeneralCubit();
    when(() => router.canPop()).thenReturn(false);
    when(
      () => router.pushReplacementNamed<Object?>(any()),
    ).thenAnswer((_) async => null);
    when(
      () => general.setToken(any(), rememberMe: any(named: 'rememberMe')),
    ).thenAnswer((_) async {});
    when(
      () => general.setUserName(any(), rememberMe: any(named: 'rememberMe')),
    ).thenAnswer((_) async {});
    cubit = LoginCubit(router, useCase, general);
  });

  setUpAll(() {
    registerFallbackValue('');
  });

  tearDown(() => cubit.close());

  /// Mounts the screen on a tall surface so everything fits on screen. It is
  /// wider than a phone because the test font (Ahem) is much wider than the
  /// real one and would overflow the "remember me / forgot password" row.
  Future<void> pumpScreen(WidgetTester tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(800, 812);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      testHost(
        BlocProvider<LoginCubit>.value(
          value: cubit,
          child: const LoginScreen(key: Key(TestKeys.loginPage)),
        ),
      ),
    );
  }

  Finder byKey(String key) => find.byKey(Key(key));

  Future<void> fillAndSubmit(
    WidgetTester tester, {
    String email = AuthFixtures.email,
    String password = AuthFixtures.password,
  }) async {
    await tester.enterText(byKey(TestKeys.loginEmailField), email);
    await tester.enterText(byKey(TestKeys.loginPasswordField), password);
    await tester.tap(byKey(TestKeys.loginSubmitButton));
    await tester.pump();
  }

  testWidgets(
    'renders the welcome title, both fields, remember me and submit',
    (tester) async {
      await pumpScreen(tester);

      // AppScaffold forwards its key to the inner Scaffold, so two match.
      expect(byKey(TestKeys.loginScaffold), findsWidgets);
      expect(
        find.text(en.loginWelcomeTitle(AppConstants.loginPlaceholderUserName)),
        findsOneWidget,
      );
      expect(byKey(TestKeys.loginEmailField), findsOneWidget);
      expect(byKey(TestKeys.loginPasswordField), findsOneWidget);
      expect(byKey(TestKeys.loginRememberMeCheckbox), findsOneWidget);
      expect(byKey(TestKeys.loginForgotPasswordButton), findsOneWidget);
      expect(find.text(en.loginSubmitButton), findsOneWidget);
      // No error shown before the user does anything.
      expect(byKey(TestKeys.loginGeneralError), findsNothing);
    },
  );

  testWidgets('submitting an empty form shows the required-field errors', (
    tester,
  ) async {
    await pumpScreen(tester);

    await tester.tap(byKey(TestKeys.loginSubmitButton));
    await tester.pump();

    expect(find.text(en.validationFieldRequired), findsNWidgets(2));
    verifyNever(() => useCase.login(any(), any()));
  });

  testWidgets('an invalid email shows the invalid-email error only', (
    tester,
  ) async {
    await pumpScreen(tester);

    await fillAndSubmit(tester, email: 'nope');

    expect(find.text(en.validationInvalidEmail), findsOneWidget);
    expect(find.text(en.validationFieldRequired), findsNothing);
  });

  testWidgets('editing a field clears its error', (tester) async {
    await pumpScreen(tester);
    await tester.tap(byKey(TestKeys.loginSubmitButton));
    await tester.pump();
    expect(find.text(en.validationFieldRequired), findsNWidgets(2));

    await tester.enterText(byKey(TestKeys.loginEmailField), 'a');
    await tester.pump();

    expect(find.text(en.validationFieldRequired), findsOneWidget);
  });

  testWidgets('the visibility toggle reveals and hides the password', (
    tester,
  ) async {
    await pumpScreen(tester);
    EditableText passwordText() => tester.widget<EditableText>(
      find.descendant(
        of: byKey(TestKeys.loginPasswordField),
        matching: find.byType(EditableText),
      ),
    );

    expect(passwordText().obscureText, isTrue);
    expect(find.byIcon(Icons.visibility_off_outlined), findsOneWidget);

    await tester.tap(byKey(TestKeys.loginPasswordVisibilityToggle));
    await tester.pump();
    expect(passwordText().obscureText, isFalse);
    expect(find.byIcon(Icons.visibility_outlined), findsOneWidget);

    await tester.tap(byKey(TestKeys.loginPasswordVisibilityToggle));
    await tester.pump();
    expect(passwordText().obscureText, isTrue);
  });

  testWidgets('tapping the remember-me checkbox updates the cubit', (
    tester,
  ) async {
    await pumpScreen(tester);
    expect(cubit.state.rememberMe, isFalse);

    await tester.tap(byKey(TestKeys.loginRememberMeCheckbox));
    await tester.pump();

    expect(cubit.state.rememberMe, isTrue);
    expect(tester.widget<Checkbox>(find.byType(Checkbox)).value, isTrue);
  });

  testWidgets('the button shows a spinner and ignores taps while submitting', (
    tester,
  ) async {
    final pending = Completer<Either<AppError, AuthEntity>>();
    when(() => useCase.login(any(), any())).thenAnswer((_) => pending.future);
    await pumpScreen(tester);

    await fillAndSubmit(tester);
    // Loader animates forever: single pumps only.
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(cubit.state.isSubmitting, isTrue);

    // A second tap while loading must not trigger a second request.
    await tester.tap(byKey(TestKeys.loginSubmitButton), warnIfMissed: false);
    await tester.pump();
    verify(() => useCase.login(any(), any())).called(1);

    pending.complete(Right(AuthFixtures.authEntity));
    await tester.pump();
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });

  testWidgets('a failed login shows the localized general error', (
    tester,
  ) async {
    when(() => useCase.login(any(), any())).thenAnswer(
      (_) async => const Left(
        AppError(code: AppErrorCodes.invalidCredentials, statusCode: 401),
      ),
    );
    await pumpScreen(tester);

    await fillAndSubmit(tester);
    await tester.pump();

    expect(byKey(TestKeys.loginGeneralError), findsOneWidget);
    expect(find.text(en.errorInvalidCredentials), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });

  testWidgets('a network failure shows the network message', (tester) async {
    when(
      () => useCase.login(any(), any()),
    ).thenAnswer((_) async => const Left(AppError(isNetwork: true)));
    await pumpScreen(tester);

    await fillAndSubmit(tester);
    await tester.pump();

    expect(find.text(en.errorNetwork), findsOneWidget);
  });

  testWidgets('a successful login stores the session and navigates home', (
    tester,
  ) async {
    when(
      () => useCase.login(AuthFixtures.email, AuthFixtures.password),
    ).thenAnswer((_) async => Right(AuthFixtures.authEntity));
    await pumpScreen(tester);

    await fillAndSubmit(tester);
    await tester.pump();

    verify(
      () => general.setToken(AuthFixtures.token, rememberMe: false),
    ).called(1);
    verify(
      () => router.pushReplacementNamed<Object?>(AppRouteNames.home),
    ).called(1);
    expect(byKey(TestKeys.loginGeneralError), findsNothing);
  });
}
