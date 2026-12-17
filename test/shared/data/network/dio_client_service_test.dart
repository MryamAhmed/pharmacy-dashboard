/// Tests for [DioClientService] using a fake [HttpClientAdapter], so the real
/// interceptor chain runs but nothing touches the network.
library;

import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pharmacy_app/flavors.dart';
import 'package:pharmacy_app/shared/data/network/dio_client_service.dart';

/// Records every request and answers with a canned status/body.
class _FakeAdapter implements HttpClientAdapter {
  final List<RequestOptions> requests = [];
  int status = 200;
  Object body = {'ok': true};

  /// When set, requests hang until cancelled (to test cancelAllRequests).
  bool hang = false;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    if (hang) {
      await cancelFuture;
      throw DioException.requestCancelled(
        requestOptions: options,
        reason: 'cancelled',
      );
    }
    return ResponseBody.fromString(
      jsonEncode(body),
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  late AppFlavor previousFlavor;
  late DioClientService client;
  late _FakeAdapter adapter;

  setUp(() {
    // Prod flavor = no PrettyDioLogger noise in test output.
    previousFlavor = Flavor.appFlavor;
    Flavor.appFlavor = AppFlavor.prod;
    adapter = _FakeAdapter();
    client = DioClientService();
    client.dio.httpClientAdapter = adapter;
  });

  tearDown(() => Flavor.appFlavor = previousFlavor);

  group('configuration', () {
    test('uses the flavor base url and 30s timeouts', () {
      expect(client.dio.options.baseUrl, Flavor.baseUrl);
      expect(client.dio.options.connectTimeout, const Duration(seconds: 30));
      expect(client.dio.options.receiveTimeout, const Duration(seconds: 30));
    });
  });

  group('headers', () {
    test(
      'always sends JSON content type, no Authorization by default',
      () async {
        await client.get(url: '/a');
        final headers = adapter.requests.single.headers;
        expect(headers['Content-Type'], 'application/json');
        expect(headers.containsKey('Authorization'), isFalse);
      },
    );

    test(
      'setAuthToken adds the Bearer header; clearAuthToken removes it',
      () async {
        client.setAuthToken('tok');
        await client.get(url: '/a');
        expect(adapter.requests.last.headers['Authorization'], 'Bearer tok');

        client.clearAuthToken();
        await client.get(url: '/a');
        expect(
          adapter.requests.last.headers.containsKey('Authorization'),
          isFalse,
        );
      },
    );
  });

  group('verbs', () {
    test('get passes query parameters', () async {
      final res = await client.get(url: '/a', queryParameters: {'q': '1'});
      expect(res.data, {'ok': true});
      expect(adapter.requests.single.method, 'GET');
      expect(adapter.requests.single.queryParameters, {'q': '1'});
    });

    test('post sends the body', () async {
      await client.post(url: '/a', data: {'x': 1});
      final req = adapter.requests.single;
      expect(req.method, 'POST');
      expect(req.data, {'x': 1});
    });

    test('put, patch and delete use the matching verbs', () async {
      await client.put(url: '/a', data: {'x': 1});
      await client.patch(url: '/a', data: {'x': 1});
      await client.delete(url: '/a', queryParameters: {'id': '9'});
      expect(adapter.requests.map((r) => r.method), ['PUT', 'PATCH', 'DELETE']);
      expect(adapter.requests.last.queryParameters, {'id': '9'});
    });
  });

  group('401 handling', () {
    test('a 401 notifies onUnauthorized and still throws', () async {
      adapter.status = 401;
      var notified = 0;
      client.onUnauthorized = () => notified++;

      await expectLater(client.get(url: '/a'), throwsA(isA<DioException>()));
      expect(notified, 1);
    });

    test('a 401 without a listener just throws', () async {
      adapter.status = 401;
      await expectLater(client.get(url: '/a'), throwsA(isA<DioException>()));
    });

    test('other error statuses do not log the user out', () async {
      adapter.status = 500;
      var notified = 0;
      client.onUnauthorized = () => notified++;

      await expectLater(client.get(url: '/a'), throwsA(isA<DioException>()));
      expect(notified, 0);
    });
  });

  group('cancelAllRequests', () {
    test('cancels in-flight requests', () async {
      adapter.hang = true;
      final pending = client.get(url: '/slow');
      // Attach the expectation first so the error is never unhandled.
      final check = expectLater(
        pending,
        throwsA(
          isA<DioException>().having(
            (e) => e.type,
            'type',
            DioExceptionType.cancel,
          ),
        ),
      );
      await Future<void>.delayed(Duration.zero);

      client.cancelAllRequests(reason: 'logout');
      await check;
    });

    test(
      'later requests work again (a fresh token replaces the used one)',
      () async {
        client.cancelAllRequests();
        final res = await client.get(url: '/a');
        expect(res.statusCode, 200);
      },
    );
  });
}
