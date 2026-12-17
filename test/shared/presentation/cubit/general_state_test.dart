/// Unit tests for the freezed [GeneralState] (defaults, copyWith, equality).
library;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pharmacy_app/shared/presentation/cubit/general_state.dart';

void main() {
  test('defaults: signed out, English, system theme', () {
    const s = GeneralState();
    expect(s.token, isNull);
    expect(s.userName, isNull);
    expect(s.locale, const Locale('en'));
    expect(s.themeMode, ThemeMode.system);
  });

  test('copyWith replaces only the given fields', () {
    const s = GeneralState(token: 't', userName: 'u');
    final next = s.copyWith(locale: const Locale('ar'));
    expect(next.locale, const Locale('ar'));
    expect(next.token, 't');
    expect(next.userName, 'u');
  });

  test('copyWith(token: null) clears a nullable field', () {
    const s = GeneralState(token: 't', userName: 'u');
    final next = s.copyWith(token: null, userName: null);
    expect(next.token, isNull);
    expect(next.userName, isNull);
  });

  test('value equality', () {
    expect(const GeneralState(token: 'a'), const GeneralState(token: 'a'));
    expect(
      const GeneralState(token: 'a'),
      isNot(const GeneralState(token: 'b')),
    );
  });
}
