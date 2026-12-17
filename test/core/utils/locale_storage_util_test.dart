/// Unit tests for [LocaleStorageUtil] against the in-memory
/// [SharedPreferences] mock.
library;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pharmacy_app/core/constants/local_storage_constant.dart';
import 'package:pharmacy_app/core/utils/locale_storage_util.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late LocaleStorageUtil util;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    util = LocaleStorageUtil();
  });

  group('locale', () {
    test('loadLocale is null when nothing is saved', () async {
      expect(await util.loadLocale(), isNull);
    });

    test('loadLocale treats an empty stored code as unset', () async {
      SharedPreferences.setMockInitialValues({
        LocalStorageConstant.appLocale: '',
      });
      expect(await util.loadLocale(), isNull);
    });

    test(
      'saveLocale persists the language code and loadLocale reads it',
      () async {
        await util.saveLocale(const Locale('ar', 'EG'));
        expect(await util.loadLocale(), const Locale('ar'));
      },
    );

    test('clearLocale removes the saved value', () async {
      await util.saveLocale(const Locale('ar'));
      await util.clearLocale();
      expect(await util.loadLocale(), isNull);
    });
  });

  group('theme mode', () {
    test('loadThemeMode is null when nothing is saved', () async {
      expect(await util.loadThemeMode(), isNull);
    });

    test('round-trips every ThemeMode', () async {
      for (final mode in ThemeMode.values) {
        await util.saveThemeMode(mode);
        expect(await util.loadThemeMode(), mode);
      }
    });

    test('an unrecognised stored value loads as null', () async {
      SharedPreferences.setMockInitialValues({
        LocalStorageConstant.appThemeMode: 'sepia',
      });
      expect(await util.loadThemeMode(), isNull);
    });

    test('clearThemeMode removes the saved value', () async {
      await util.saveThemeMode(ThemeMode.dark);
      await util.clearThemeMode();
      expect(await util.loadThemeMode(), isNull);
    });
  });
}
