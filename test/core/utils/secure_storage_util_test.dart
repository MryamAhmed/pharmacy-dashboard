/// Unit tests for [SecureStorageUtil]. The `flutter_secure_storage` platform
/// channel is replaced by an in-memory fake, so no real keychain is touched.
library;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pharmacy_app/core/constants/secure_storage_constant.dart';
import 'package:pharmacy_app/core/utils/secure_storage_util.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const channel = MethodChannel('plugins.it_nomads.com/flutter_secure_storage');
  late Map<String, String> store;
  late List<String> calls;

  setUp(() {
    store = {};
    calls = [];
    // Minimal in-memory implementation of the plugin's method channel.
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
          calls.add(call.method);
          final args = (call.arguments as Map?) ?? const {};
          switch (call.method) {
            case 'write':
              final value = args['value'] as String?;
              if (value == null) {
                store.remove(args['key']);
              } else {
                store[args['key'] as String] = value;
              }
              return null;
            case 'read':
              return store[args['key']];
            case 'delete':
              store.remove(args['key']);
              return null;
            case 'deleteAll':
              store.clear();
              return null;
          }
          return null;
        });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
  });

  /// Builds the util and lets its constructor's first-run microtask finish.
  Future<SecureStorageUtil> build() async {
    final util = SecureStorageUtil();
    await pumpEventQueue();
    return util;
  }

  group('first-run clean-up', () {
    test('wipes the secure store once, then flags the run as done', () async {
      SharedPreferences.setMockInitialValues({});
      store['stale'] = 'left-over-from-previous-install';

      await build();

      expect(calls, contains('deleteAll'));
      expect(store, isEmpty);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getBool(SecureStorageConstant.firstRun), isFalse);
    });

    test('does not wipe the store on later launches', () async {
      SharedPreferences.setMockInitialValues({
        SecureStorageConstant.firstRun: false,
      });
      store['keep'] = 'me';

      await build();

      expect(calls, isNot(contains('deleteAll')));
      expect(store['keep'], 'me');
    });
  });

  group('after first run', () {
    late SecureStorageUtil util;

    setUp(() async {
      SharedPreferences.setMockInitialValues({
        SecureStorageConstant.firstRun: false,
      });
      util = await build();
    });

    test('JWT token write / read / delete', () async {
      expect(await util.getJWTAccessToken(), isNull);
      await util.setJWTAccessToken('abc');
      expect(store[SecureStorageConstant.kJWTAccessToken], 'abc');
      expect(await util.getJWTAccessToken(), 'abc');
      await util.deleteJWTAccessToken();
      expect(await util.getJWTAccessToken(), isNull);
    });

    test('setJWTAccessToken(null) clears the stored token', () async {
      await util.setJWTAccessToken('abc');
      await util.setJWTAccessToken(null);
      expect(await util.getJWTAccessToken(), isNull);
    });

    test('user name write / read / delete', () async {
      await util.setUserName('Aya');
      expect(await util.getUserName(), 'Aya');
      await util.deleteUserName();
      expect(await util.getUserName(), isNull);
    });

    test('password write / read / delete', () async {
      await util.setPassword('pw');
      expect(await util.getPassword(), 'pw');
      await util.deletePassword();
      expect(await util.getPassword(), isNull);
    });

    test('bool flags live in SharedPreferences and default to false', () async {
      expect(await util.getBool('flag'), isFalse);
      await util.setBool('flag', true);
      expect(await util.getBool('flag'), isTrue);
      // Never written to the secure store.
      expect(store.containsKey('flag'), isFalse);
    });
  });
}
