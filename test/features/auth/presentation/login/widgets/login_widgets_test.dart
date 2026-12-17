/// Widget tests for [LoginFieldsWidget] and [LoginRememberWidget] in
/// isolation: they render from a given [LoginState] and call the cubit.
library;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pharmacy_app/core/constants/app_error_codes.dart';
import 'package:pharmacy_app/core/constants/test_keys.dart';
import 'package:pharmacy_app/features/auth/presentation/login/cubit/login_cubit.dart';
import 'package:pharmacy_app/features/auth/presentation/login/cubit/login_state.dart';
import 'package:pharmacy_app/features/auth/presentation/login/widgets/login_fields_widget.dart';
import 'package:pharmacy_app/features/auth/presentation/login/widgets/login_remember_widget.dart';
import 'package:pharmacy_app/l10n/app_localizations_en.dart';

import '../../../../../helpers/mocks/auth_mocks.dart';
import '../../../../../helpers/mocks/core_shared_mocks.dart';
import '../../../../../helpers/mocks/mock_cubits.dart';
import '../../../../../helpers/test_host.dart';

void main() {
  final en = AppLocalizationsEn();
  late LoginCubit cubit;

  setUp(() {
    cubit = LoginCubit(MockAppRouter(), MockLoginUseCase(), MockGeneralCubit());
  });
  tearDown(() => cubit.close());

  Finder byKey(String key) => find.byKey(Key(key));

  group('LoginFieldsWidget', () {
    Future<void> pump(WidgetTester tester, LoginState state) =>
        tester.pumpWidget(
          testHost(
            SingleChildScrollView(
              child: LoginFieldsWidget(cubit: cubit, state: state),
            ),
          ),
        );

    testWidgets('shows both labels and no errors for a clean state', (
      tester,
    ) async {
      await pump(tester, const LoginState());
      expect(find.text(en.loginEmailLabel), findsOneWidget);
      expect(find.text(en.loginPasswordLabel), findsOneWidget);
      expect(find.text(en.validationFieldRequired), findsNothing);
    });

    testWidgets('renders the field error codes as localized text', (
      tester,
    ) async {
      await pump(
        tester,
        const LoginState(
          emailFieldError: AppErrorCodes.invalidEmail,
          passwordFieldError: AppErrorCodes.fieldRequired,
        ),
      );
      expect(find.text(en.validationInvalidEmail), findsOneWidget);
      expect(find.text(en.validationFieldRequired), findsOneWidget);
    });

    testWidgets('fields are bound to the cubit controllers', (tester) async {
      await pump(tester, const LoginState());

      await tester.enterText(byKey(TestKeys.loginEmailField), 'x@y.co');
      await tester.enterText(byKey(TestKeys.loginPasswordField), 'pw');

      expect(cubit.emailController.text, 'x@y.co');
      expect(cubit.passwordController.text, 'pw');
    });

    testWidgets('password obscuring and icon follow state.obscurePassword', (
      tester,
    ) async {
      EditableText pw() => tester.widget<EditableText>(
        find.descendant(
          of: byKey(TestKeys.loginPasswordField),
          matching: find.byType(EditableText),
        ),
      );

      await pump(tester, const LoginState(obscurePassword: true));
      expect(pw().obscureText, isTrue);
      expect(find.byIcon(Icons.visibility_off_outlined), findsOneWidget);

      await pump(tester, const LoginState(obscurePassword: false));
      expect(pw().obscureText, isFalse);
      expect(find.byIcon(Icons.visibility_outlined), findsOneWidget);
    });

    testWidgets('the toggle button flips the cubit flag', (tester) async {
      await pump(tester, const LoginState());
      await tester.tap(byKey(TestKeys.loginPasswordVisibilityToggle));
      expect(cubit.state.obscurePassword, isFalse);
    });

    testWidgets('typing clears existing errors via the cubit', (tester) async {
      cubit.emit(
        const LoginState(
          emailFieldError: AppErrorCodes.invalidEmail,
          passwordFieldError: AppErrorCodes.fieldRequired,
        ),
      );
      await pump(tester, cubit.state);

      await tester.enterText(byKey(TestKeys.loginEmailField), 'a');
      expect(cubit.state.emailFieldError, isNull);
      expect(cubit.state.passwordFieldError, AppErrorCodes.fieldRequired);

      await tester.enterText(byKey(TestKeys.loginPasswordField), 'b');
      expect(cubit.state.passwordFieldError, isNull);
    });
  });

  group('LoginRememberWidget', () {
    Future<void> pump(WidgetTester tester, LoginState state) => tester
        .pumpWidget(testHost(LoginRememberWidget(cubit: cubit, state: state)));

    testWidgets(
      'shows the label, forgot-password text and the checkbox value',
      (tester) async {
        await pump(tester, const LoginState(rememberMe: true));
        expect(find.text(en.loginRememberMe), findsOneWidget);
        expect(find.text(en.loginForgotPassword), findsOneWidget);
        expect(tester.widget<Checkbox>(find.byType(Checkbox)).value, isTrue);
      },
    );

    testWidgets('tapping the checkbox toggles remember me on the cubit', (
      tester,
    ) async {
      await pump(tester, const LoginState());
      expect(cubit.state.rememberMe, isFalse);

      await tester.tap(byKey(TestKeys.loginRememberMeCheckbox));
      expect(cubit.state.rememberMe, isTrue);
    });
  });
}
