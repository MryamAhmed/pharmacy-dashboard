/// Unit tests for [UrlLauncherUtil]. The `url_launcher` method channel is
/// faked, so nothing is actually opened.
library;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pharmacy_app/core/utils/url_launcher_util.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const channel = MethodChannel('plugins.flutter.io/url_launcher');
  late List<MethodCall> calls;
  late bool launchResult;

  setUp(() {
    calls = [];
    launchResult = true;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
          calls.add(call);
          return call.method == 'launch' ? launchResult : null;
        });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
  });

  test('openExternal launches a valid url and returns true', () async {
    final ok = await UrlLauncherUtil().openExternal('https://example.com/a');

    expect(ok, isTrue);
    final launch = calls.firstWhere((c) => c.method == 'launch');
    expect((launch.arguments as Map)['url'], 'https://example.com/a');
  });

  test('openExternal returns false when the platform cannot launch', () async {
    launchResult = false;
    expect(
      await UrlLauncherUtil().openExternal('https://example.com'),
      isFalse,
    );
  });

  test(
    'an unparsable url returns false without calling the platform',
    () async {
      // "http://[" is not a valid URI (Uri.tryParse returns null).
      expect(await UrlLauncherUtil().openExternal('http://['), isFalse);
      expect(calls, isEmpty);
    },
  );
}
