/// Tests for `DateTimeX.relativeTime` — the coarse "Xd/Xh/Xm ago" label.
library;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pharmacy_app/core/extensions/date_time_x.dart';
import 'package:pharmacy_app/l10n/app_localizations.dart';
import 'package:pharmacy_app/l10n/app_localizations_en.dart';

import '../../helpers/test_host.dart';

void main() {
  final AppLocalizations en = AppLocalizationsEn();

  Future<String> label(WidgetTester tester, Duration ago) async {
    // A little extra time keeps the value just past the unit boundary even
    // if the clock ticks between creating the date and computing the label.
    final when = DateTime.now().subtract(ago + const Duration(seconds: 1));
    late String out;
    await tester.pumpWidget(
      testHost(
        Builder(
          builder: (context) {
            out = when.relativeTime(context);
            return const SizedBox();
          },
        ),
      ),
    );
    return out;
  }

  testWidgets('under a minute is "just now"', (tester) async {
    expect(await label(tester, Duration.zero), en.relativeTimeJustNow);
    expect(
      await label(tester, const Duration(seconds: 30)),
      en.relativeTimeJustNow,
    );
  });

  testWidgets('minutes', (tester) async {
    expect(
      await label(tester, const Duration(minutes: 5)),
      en.relativeTimeMinutesAgo(5),
    );
  });

  testWidgets('hours', (tester) async {
    expect(
      await label(tester, const Duration(hours: 3)),
      en.relativeTimeHoursAgo(3),
    );
  });

  testWidgets('days', (tester) async {
    expect(
      await label(tester, const Duration(days: 2)),
      en.relativeTimeDaysAgo(2),
    );
  });

  testWidgets('a future date counts as just now (no crash, no negatives)', (
    tester,
  ) async {
    late String out;
    final future = DateTime.now().add(const Duration(hours: 2));
    await tester.pumpWidget(
      testHost(
        Builder(
          builder: (context) {
            out = future.relativeTime(context);
            return const SizedBox();
          },
        ),
      ),
    );
    expect(out, en.relativeTimeJustNow);
  });
}
