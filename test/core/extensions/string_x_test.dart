// Flutter imports:
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

// Project imports:
import 'package:pharmacy_app/core/extensions/string_x.dart';
import '../../helpers/test_host.dart';

void main() {
  // Pumps a probe widget and captures the extension results with a real
  // BuildContext (they read the active localizations).
  Future<List<String>> run(
    WidgetTester tester,
    List<String? Function(BuildContext)> fns,
  ) async {
    late List<String> out;
    await tester.pumpWidget(
      testHost(
        Builder(
          builder: (context) {
            out = [for (final f in fns) f(context) ?? '<null>'];
            return const SizedBox();
          },
        ),
      ),
    );
    return out;
  }

  testWidgets('orUnnamed keeps real names and replaces blank/null', (t) async {
    final out = await run(t, [
      (c) => 'Ali'.orUnnamed(c),
      (c) => (null as String?).orUnnamed(c),
      (c) => '   '.orUnnamed(c),
    ]);
    expect(out[0], 'Ali');
    expect(out[1], isNotEmpty);
    expect(out[1], out[2]);
    expect(out[1], isNot('Ali'));
  });

  testWidgets('genderLabel localizes male/female, passes others through', (
    t,
  ) async {
    final out = await run(t, [
      (c) => 'male'.genderLabel(c),
      (c) => 'FEMALE'.genderLabel(c),
      (c) => 'other'.genderLabel(c),
      (c) => (null as String?).genderLabel(c),
    ]);
    expect(out[0], 'Male');
    expect(out[1], 'Female');
    expect(out[2], 'other');
    expect(out[3], '<null>');
  });

  group('StringX.isArabic', () {
    test('true when the text starts with an Arabic letter', () {
      expect('مرحبا'.isArabic, isTrue);
      expect('أحمد Ali'.isArabic, isTrue);
    });

    test('false for Latin, digits, empty, or Arabic not at the start', () {
      expect('Hello'.isArabic, isFalse);
      expect('1 مرحبا'.isArabic, isFalse);
      expect(''.isArabic, isFalse);
    });
  });

  group('StringX.initials', () {
    test('two words give the first letter of each, uppercased', () {
      expect('ahmed ibrahim'.initials, 'AI');
    });

    test('only the first two words count', () {
      expect('Ahmed Ibrahim Hassan'.initials, 'AI');
    });

    test('a single word gives one letter', () {
      expect('ahmed'.initials, 'A');
    });

    test('blank input gives an empty string; extra spaces are ignored', () {
      expect(''.initials, '');
      expect('   '.initials, '');
      expect('  Ahmed    Ibrahim '.initials, 'AI');
    });
  });
}
