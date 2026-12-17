/// Unit tests for [GeneralCubit] (session token, user name, locale, theme).
/// Storage utils and the Dio client are mocked.
library;

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pharmacy_app/shared/presentation/cubit/general_cubit.dart';
import 'package:pharmacy_app/shared/presentation/cubit/general_state.dart';

import '../../../helpers/mocks/core_shared_mocks.dart';

void main() {
  late MockDioClientService dio;
  late MockSecureStorageUtil secure;
  late MockLocaleStorageUtil localeStorage;

  setUp(() {
    dio = MockDioClientService();
    secure = MockSecureStorageUtil();
    localeStorage = MockLocaleStorageUtil();

    // Default stubs: every storage call succeeds.
    when(() => secure.setJWTAccessToken(any())).thenAnswer((_) async {});
    when(() => secure.deleteJWTAccessToken()).thenAnswer((_) async {});
    when(() => secure.setUserName(any())).thenAnswer((_) async {});
    when(() => secure.deleteUserName()).thenAnswer((_) async {});
    when(() => localeStorage.saveLocale(any())).thenAnswer((_) async {});
    when(() => localeStorage.saveThemeMode(any())).thenAnswer((_) async {});
  });

  GeneralCubit build() => GeneralCubit(dio, secure, localeStorage);

  setUpAll(() {
    registerFallbackValue(const Locale('en'));
    registerFallbackValue(ThemeMode.system);
  });

  test('initial state is the default GeneralState', () {
    expect(build().state, const GeneralState());
  });

  test('registers itself as the 401 handler on the Dio client', () async {
    final cubit = build();
    final captured =
        verify(() => dio.onUnauthorized = captureAny()).captured.single
            as void Function()?;
    expect(captured, isNotNull);

    // Seed a session, then simulate a 401: the handler must log out.
    await cubit.setToken('t', rememberMe: true);
    captured!();
    await pumpEventQueue();

    expect(cubit.state.token, isNull);
    verify(() => dio.clearAuthToken()).called(1);
    verify(() => secure.deleteJWTAccessToken()).called(1);
  });

  group('setToken', () {
    blocTest<GeneralCubit, GeneralState>(
      'remember me: sets Dio token, emits it and persists it',
      build: build,
      act: (c) => c.setToken('abc', rememberMe: true),
      expect: () => [const GeneralState(token: 'abc')],
      verify: (_) {
        verify(() => dio.setAuthToken('abc')).called(1);
        verify(() => secure.setJWTAccessToken('abc')).called(1);
      },
    );

    blocTest<GeneralCubit, GeneralState>(
      'not remembered: token kept in memory only, storage cleared',
      build: build,
      act: (c) => c.setToken('abc', rememberMe: false),
      expect: () => [const GeneralState(token: 'abc')],
      verify: (_) {
        verify(() => dio.setAuthToken('abc')).called(1);
        verify(() => secure.setJWTAccessToken(null)).called(1);
        verifyNever(() => secure.setJWTAccessToken('abc'));
      },
    );
  });

  group('setUserName', () {
    blocTest<GeneralCubit, GeneralState>(
      'remember me: persists the name',
      build: build,
      act: (c) => c.setUserName('Aya', rememberMe: true),
      expect: () => [const GeneralState(userName: 'Aya')],
      verify: (_) => verify(() => secure.setUserName('Aya')).called(1),
    );

    blocTest<GeneralCubit, GeneralState>(
      'not remembered: stores null',
      build: build,
      act: (c) => c.setUserName('Aya', rememberMe: false),
      expect: () => [const GeneralState(userName: 'Aya')],
      verify: (_) => verify(() => secure.setUserName(null)).called(1),
    );
  });

  blocTest<GeneralCubit, GeneralState>(
    'logout clears Dio token, state and secure storage',
    build: build,
    seed: () => const GeneralState(token: 't', userName: 'Aya'),
    act: (c) => c.logout(),
    expect: () => [const GeneralState()],
    verify: (_) {
      verify(() => dio.clearAuthToken()).called(1);
      verify(() => secure.deleteJWTAccessToken()).called(1);
      verify(() => secure.deleteUserName()).called(1);
    },
  );

  group('setLocale', () {
    blocTest<GeneralCubit, GeneralState>(
      'emits and persists by default',
      build: build,
      act: (c) => c.setLocale(const Locale('ar')),
      expect: () => [const GeneralState(locale: Locale('ar'))],
      verify: (_) =>
          verify(() => localeStorage.saveLocale(const Locale('ar'))).called(1),
    );

    blocTest<GeneralCubit, GeneralState>(
      'persist:false emits without touching storage',
      build: build,
      act: (c) => c.setLocale(const Locale('ar'), persist: false),
      expect: () => [const GeneralState(locale: Locale('ar'))],
      verify: (_) => verifyNever(() => localeStorage.saveLocale(any())),
    );
  });

  group('setThemeMode', () {
    blocTest<GeneralCubit, GeneralState>(
      'emits and persists by default',
      build: build,
      act: (c) => c.setThemeMode(ThemeMode.dark),
      expect: () => [const GeneralState(themeMode: ThemeMode.dark)],
      verify: (_) =>
          verify(() => localeStorage.saveThemeMode(ThemeMode.dark)).called(1),
    );

    blocTest<GeneralCubit, GeneralState>(
      'persist:false emits without touching storage',
      build: build,
      act: (c) => c.setThemeMode(ThemeMode.light, persist: false),
      expect: () => [const GeneralState(themeMode: ThemeMode.light)],
      verify: (_) => verifyNever(() => localeStorage.saveThemeMode(any())),
    );
  });

  group('restoreToken', () {
    test(
      'returns false and leaves the state alone when nothing is stored',
      () async {
        when(() => secure.getJWTAccessToken()).thenAnswer((_) async => null);
        final cubit = build();

        expect(await cubit.restoreToken(), isFalse);
        expect(cubit.state, const GeneralState());
        verifyNever(() => dio.setAuthToken(any()));
      },
    );

    test('an empty stored token counts as signed out', () async {
      when(() => secure.getJWTAccessToken()).thenAnswer((_) async => '');
      expect(await build().restoreToken(), isFalse);
    });

    test(
      'a stored token is applied to Dio and state with the saved name',
      () async {
        when(() => secure.getJWTAccessToken()).thenAnswer((_) async => 'tok');
        when(() => secure.getUserName()).thenAnswer((_) async => 'Aya');
        final cubit = build();

        expect(await cubit.restoreToken(), isTrue);
        expect(cubit.state.token, 'tok');
        expect(cubit.state.userName, 'Aya');
        verify(() => dio.setAuthToken('tok')).called(1);
      },
    );
  });

  test(
    'every emit notifies ChangeNotifier listeners (router refresh)',
    () async {
      final cubit = build();
      var notifications = 0;
      cubit.addListener(() => notifications++);

      await cubit.setLocale(const Locale('ar'));
      await cubit.setThemeMode(ThemeMode.dark);

      expect(notifications, 2);
    },
  );
}
