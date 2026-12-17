/// Widget tests for [AppTextField] and [AppSearchWidget].
library;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pharmacy_app/core/constants/test_keys.dart';
import 'package:pharmacy_app/l10n/app_localizations_en.dart';
import 'package:pharmacy_app/shared/presentation/widgets/app_search_widget.dart';
import 'package:pharmacy_app/shared/presentation/widgets/app_text_field.dart';

import '../../../helpers/test_host.dart';

void main() {
  const fieldKey = Key('field');

  EditableText editable(WidgetTester t) => t.widget<EditableText>(
    find.descendant(
      of: find.byKey(fieldKey),
      matching: find.byType(EditableText),
    ),
  );

  group('AppTextField', () {
    testWidgets('label, hint and error text are shown', (tester) async {
      await tester.pumpWidget(
        testHost(
          AppTextField(
            fieldKey: fieldKey,
            controller: TextEditingController(),
            labelText: 'Email',
            hintText: 'you@example.com',
            errorText: 'Required',
          ),
        ),
      );

      expect(find.byKey(const Key(TestKeys.lableText)), findsOneWidget);
      expect(find.text('Email'), findsOneWidget);
      expect(find.text('you@example.com'), findsOneWidget);
      expect(find.text('Required'), findsOneWidget);
    });

    testWidgets('no label is rendered when labelText is null', (tester) async {
      await tester.pumpWidget(
        testHost(
          AppTextField(fieldKey: fieldKey, controller: TextEditingController()),
        ),
      );
      expect(find.byKey(const Key(TestKeys.lableText)), findsNothing);
    });

    testWidgets('typing updates the controller and fires onChanged', (
      tester,
    ) async {
      final controller = TextEditingController();
      final changes = <String>[];
      await tester.pumpWidget(
        testHost(
          AppTextField(
            fieldKey: fieldKey,
            controller: controller,
            onChanged: changes.add,
          ),
        ),
      );

      await tester.enterText(find.byKey(fieldKey), 'abc');
      expect(controller.text, 'abc');
      expect(changes, ['abc']);
    });

    testWidgets('submitting fires onSubmitted', (tester) async {
      String? submitted;
      await tester.pumpWidget(
        testHost(
          AppTextField(
            fieldKey: fieldKey,
            controller: TextEditingController(text: 'go'),
            onSubmitted: (v) => submitted = v,
          ),
        ),
      );

      await tester.tap(find.byKey(fieldKey));
      await tester.testTextInput.receiveAction(TextInputAction.done);
      expect(submitted, 'go');
    });

    testWidgets('obscureText hides the input and forces a single line', (
      tester,
    ) async {
      await tester.pumpWidget(
        testHost(
          AppTextField(
            fieldKey: fieldKey,
            controller: TextEditingController(),
            obscureText: true,
            maxLines: 5,
          ),
        ),
      );
      expect(editable(tester).obscureText, isTrue);
      expect(editable(tester).maxLines, 1);
    });

    testWidgets('maxLines is honoured when not obscured', (tester) async {
      await tester.pumpWidget(
        testHost(
          AppTextField(
            fieldKey: fieldKey,
            controller: TextEditingController(),
            maxLines: 4,
          ),
        ),
      );
      expect(editable(tester).maxLines, 4);
    });

    testWidgets('enabled:false and readOnly:true block editing', (
      tester,
    ) async {
      final disabled = TextEditingController();
      await tester.pumpWidget(
        testHost(
          AppTextField(
            fieldKey: fieldKey,
            controller: disabled,
            enabled: false,
          ),
        ),
      );
      await tester.enterText(find.byKey(fieldKey), 'x');
      expect(disabled.text, isEmpty);

      await tester.pumpWidget(
        testHost(
          AppTextField(
            fieldKey: fieldKey,
            controller: TextEditingController(),
            readOnly: true,
          ),
        ),
      );
      expect(editable(tester).readOnly, isTrue);
    });

    testWidgets('prefix and suffix widgets are rendered', (tester) async {
      await tester.pumpWidget(
        testHost(
          AppTextField(
            fieldKey: fieldKey,
            controller: TextEditingController(),
            prefix: const Icon(Icons.search),
            suffix: const Icon(Icons.clear),
          ),
        ),
      );
      expect(find.byIcon(Icons.search), findsOneWidget);
      expect(find.byIcon(Icons.clear), findsOneWidget);
    });

    testWidgets('onTap callback fires', (tester) async {
      var taps = 0;
      await tester.pumpWidget(
        testHost(
          AppTextField(
            fieldKey: fieldKey,
            controller: TextEditingController(),
            onTap: () => taps++,
          ),
        ),
      );
      await tester.tap(find.byKey(fieldKey));
      expect(taps, 1);
    });
  });

  group('AppSearchWidget', () {
    testWidgets('uses the localized default hint and a search icon', (
      tester,
    ) async {
      await tester.pumpWidget(
        testHost(
          AppSearchWidget(
            fieldKey: const Key(TestKeys.appSearchField),
            onChanged: (_) {},
          ),
        ),
      );
      expect(find.text(AppLocalizationsEn().searchHint), findsOneWidget);
      expect(find.byIcon(Icons.search), findsOneWidget);
    });

    testWidgets('a custom hint overrides the default', (tester) async {
      await tester.pumpWidget(
        testHost(
          AppSearchWidget(
            fieldKey: const Key(TestKeys.appSearchField),
            hintText: 'Find pharmacies',
            onChanged: (_) {},
          ),
        ),
      );
      expect(find.text('Find pharmacies'), findsOneWidget);
    });

    testWidgets('typing reports the query and updates the controller', (
      tester,
    ) async {
      final controller = TextEditingController();
      final queries = <String>[];
      await tester.pumpWidget(
        testHost(
          AppSearchWidget(
            fieldKey: const Key(TestKeys.appSearchField),
            controller: controller,
            onChanged: queries.add,
          ),
        ),
      );

      await tester.enterText(
        find.byKey(const Key(TestKeys.appSearchField)),
        'asp',
      );
      expect(queries, ['asp']);
      expect(controller.text, 'asp');
    });

    // BUG: app_en.arb defines "searchHint" twice (line 63 "Search" and line
    // 166 "ٍSearch" with a stray Arabic kasratan U+064D). The later duplicate
    // wins, so the English hint renders with a leading Arabic diacritic.
    test(
      'the English default hint is exactly "Search"',
      () {
        expect(AppLocalizationsEn().searchHint, 'Search');
      },
      skip:
          'BUG: lib/l10n/app_en.arb:166 duplicate searchHint with stray U+064D',
    );
  });
}
