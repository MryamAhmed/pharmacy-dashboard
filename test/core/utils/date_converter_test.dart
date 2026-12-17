// Flutter imports:
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

// Project imports:
import 'package:pharmacy_app/core/utils/date_converter.dart';
import 'package:pharmacy_app/l10n/app_localizations.dart';
import 'package:pharmacy_app/l10n/app_localizations_ar.dart';
import 'package:pharmacy_app/l10n/app_localizations_en.dart';

/// ISO string for "[ago] before now".
String _iso(Duration ago) => DateTime.now().subtract(ago).toIso8601String();

void main() {
  final AppLocalizations en = AppLocalizationsEn();

  group('timeAgo', () {
    test('empty or malformed input returns an empty string (no crash)', () {
      expect(timeAgo(en, ''), '');
      expect(timeAgo(en, 'not-a-date'), '');
    });

    test('a future timestamp is treated as just now', () {
      final future = DateTime.now().add(const Duration(minutes: 5));
      expect(timeAgo(en, future.toIso8601String()), en.timeAgoJustNow);
    });

    test('picks the right unit for each range', () {
      expect(timeAgo(en, _iso(const Duration(seconds: 30))), contains('30'));
      expect(
        timeAgo(en, _iso(const Duration(minutes: 5, seconds: 1))),
        en.timeAgoMinutes(5),
      );
      expect(timeAgo(en, _iso(const Duration(hours: 3))), en.timeAgoHours(3));
      expect(timeAgo(en, _iso(const Duration(days: 4))), en.timeAgoDays(4));
      expect(timeAgo(en, _iso(const Duration(days: 65))), en.timeAgoMonths(2));
      expect(timeAgo(en, _iso(const Duration(days: 800))), en.timeAgoYears(2));
    });

    test('is localized (Arabic differs from English)', () {
      final ar = AppLocalizationsAr();
      final value = _iso(const Duration(hours: 3));
      expect(timeAgo(ar, value), isNot(timeAgo(en, value)));
    });
  });

  // Keeps the Material import used (Locale type sanity for supported locales).
  test('both app locales are supported', () {
    expect(
      AppLocalizations.supportedLocales,
      containsAll(const [Locale('en'), Locale('ar')]),
    );
  });
}
