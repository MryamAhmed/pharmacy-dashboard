/// Unit tests for [AppError] and its `resolveMessage` extension.
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:pharmacy_app/l10n/app_localizations.dart';
import 'package:pharmacy_app/l10n/app_localizations_ar.dart';
import 'package:pharmacy_app/l10n/app_localizations_en.dart';
import 'package:pharmacy_app/shared/domain/entities/app_error.dart';
import 'package:pharmacy_app/shared/domain/entities/app_error_x.dart';

void main() {
  group('AppError', () {
    test('defaults: not local, not network, no data', () {
      const e = AppError();
      expect(e.code, isNull);
      expect(e.message, isNull);
      expect(e.statusCode, isNull);
      expect(e.isLocal, isFalse);
      expect(e.isNetwork, isFalse);
      expect(e.fieldErrors, isNull);
    });

    test('AppError.local sets the code and the local flag', () {
      final e = AppError.local('FIELD_REQUIRED');
      expect(e.code, 'FIELD_REQUIRED');
      expect(e.isLocal, isTrue);
    });

    test('toString lists the key fields', () {
      const e = AppError(code: 'X', message: 'm', statusCode: 500);
      expect(e.toString(), contains('code: X'));
      expect(e.toString(), contains('message: m'));
      expect(e.toString(), contains('statusCode: 500'));
    });
  });

  group('AppErrorX.resolveMessage', () {
    final AppLocalizations en = AppLocalizationsEn();

    test('a message is returned verbatim', () {
      expect(
        const AppError(message: 'Server says no').resolveMessage(en),
        'Server says no',
      );
    });

    test('message wins over the network flag', () {
      expect(
        const AppError(message: 'm', isNetwork: true).resolveMessage(en),
        'm',
      );
    });

    test('network without a message uses the network text', () {
      expect(
        const AppError(isNetwork: true).resolveMessage(en),
        en.errorNetwork,
      );
    });

    test('otherwise the generic text, localized', () {
      expect(const AppError().resolveMessage(en), en.errorGeneric);
      final ar = AppLocalizationsAr();
      expect(const AppError().resolveMessage(ar), ar.errorGeneric);
      expect(ar.errorGeneric, isNot(en.errorGeneric));
    });
  });
}
