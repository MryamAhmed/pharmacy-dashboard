/// Tests for the `AppError` -> localized message mapping and the bare
/// field-error-code resolver in `app_error_localization.dart`.
library;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pharmacy_app/core/constants/app_error_codes.dart';
import 'package:pharmacy_app/core/extensions/app_error_localization.dart';
import 'package:pharmacy_app/l10n/app_localizations.dart';
import 'package:pharmacy_app/l10n/app_localizations_en.dart';
import 'package:pharmacy_app/shared/domain/entities/app_error.dart';

import '../../helpers/test_host.dart';

void main() {
  final AppLocalizations en = AppLocalizationsEn();

  /// Renders a probe and returns what [read] computes with a real context.
  Future<String?> resolve(
    WidgetTester tester,
    String? Function(BuildContext) read,
  ) async {
    String? out;
    await tester.pumpWidget(
      testHost(
        Builder(
          builder: (context) {
            out = read(context);
            return const SizedBox();
          },
        ),
      ),
    );
    return out;
  }

  group('AppError.localized', () {
    // Every mapped code -> its localized string.
    final mapped = <String, String>{
      AppErrorCodes.fieldRequired: en.validationFieldRequired,
      AppErrorCodes.invalidEmail: en.validationInvalidEmail,
      AppErrorCodes.invalidCredentials: en.errorInvalidCredentials,
      AppErrorCodes.emailNotRegistered: en.forgotPasswordEmailNotRegistered,
      AppErrorCodes.emailAlreadyRegistered: en.errorEmailAlreadyRegistered,
      AppErrorCodes.passwordMismatch: en.validationPasswordMismatch,
      AppErrorCodes.socialSignInFailed: en.errorSocialSignInFailed,
    };

    mapped.forEach((code, text) {
      testWidgets('code $code maps to its translation', (tester) async {
        expect(await resolve(tester, AppError.local(code).localized), text);
      });
    });

    testWidgets('a known code wins over network flag and message', (t) async {
      const error = AppError(
        code: AppErrorCodes.invalidCredentials,
        isNetwork: true,
        message: 'server text',
      );
      expect(await resolve(t, error.localized), en.errorInvalidCredentials);
    });

    testWidgets('network errors use the network message', (tester) async {
      expect(
        await resolve(tester, const AppError(isNetwork: true).localized),
        en.errorNetwork,
      );
    });

    testWidgets('network flag wins over a backend message', (tester) async {
      const error = AppError(isNetwork: true, message: 'ignored');
      expect(await resolve(tester, error.localized), en.errorNetwork);
    });

    testWidgets('an unmapped code falls back to the trimmed backend message', (
      tester,
    ) async {
      const error = AppError(code: 'SOMETHING_NEW', message: '  Boom  ');
      expect(await resolve(tester, error.localized), 'Boom');
    });

    testWidgets('the cancelled-social-sign-in code is deliberately unmapped', (
      tester,
    ) async {
      expect(
        await resolve(
          tester,
          AppError.local(AppErrorCodes.socialSignInCancelled).localized,
        ),
        en.errorGeneric,
      );
    });

    testWidgets('blank or missing message falls back to the generic text', (
      tester,
    ) async {
      expect(
        await resolve(tester, const AppError().localized),
        en.errorGeneric,
      );
      expect(
        await resolve(tester, const AppError(message: '   ').localized),
        en.errorGeneric,
      );
    });
  });

  group('String?.fieldErrorText', () {
    testWidgets('null code means no error text', (tester) async {
      expect(
        await resolve(tester, (c) => (null as String?).fieldErrorText(c)),
        isNull,
      );
    });

    testWidgets('a code resolves to its localized text', (tester) async {
      expect(
        await resolve(tester, AppErrorCodes.fieldRequired.fieldErrorText),
        en.validationFieldRequired,
      );
      expect(
        await resolve(tester, AppErrorCodes.invalidEmail.fieldErrorText),
        en.validationInvalidEmail,
      );
    });

    testWidgets('an unknown code falls back to the generic text', (
      tester,
    ) async {
      expect(await resolve(tester, 'NOPE'.fieldErrorText), en.errorGeneric);
    });
  });
}
