/// Tests for `callApi` (single object) and `callApiList` (list payload):
/// wrapped vs direct shapes, error status, malformed bodies and mapper errors.
/// (`callApiNoData` is covered in call_api_test.dart.)
library;

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pharmacy_app/shared/data/network/call_api.dart';

void main() {
  Response<dynamic> reply(dynamic body, {int status = 200}) => Response(
    requestOptions: RequestOptions(path: '/x'),
    statusCode: status,
    data: body,
  );

  group('callApi', () {
    Future<String?> run(dynamic body, {int status = 200}) async {
      final result = await callApi<String>(
        request: () async => reply(body, status: status),
        mapSuccess: (data) => data['name'] as String,
      );
      return result.fold((l) => 'ERR:${l.message ?? l.statusCode}', (r) => r);
    }

    test('wrapped envelope maps the inner data object', () async {
      expect(
        await run({
          'success': true,
          'data': {'name': 'wrapped'},
        }),
        'wrapped',
      );
    });

    test('direct object maps the body itself', () async {
      expect(await run({'name': 'direct'}), 'direct');
    });

    test(
      'success:true with a non-map data falls back to the direct shape',
      () async {
        expect(await run({'success': true, 'data': 'x', 'name': 'top'}), 'top');
      },
    );

    test('non-2xx is a Left carrying the status code', () async {
      expect(await run({'message': 'x'}, status: 500), 'ERR:500');
    });

    test('2xx with a non-map body is a Left', () async {
      expect(await run('oops'), 'ERR:oops');
      expect(await run(null), startsWith('ERR:'));
    });

    test('an exception from the request becomes the generic Left', () async {
      final result = await callApi<String>(
        request: () async => throw StateError('boom'),
        mapSuccess: (_) => 'never',
      );
      expect(result.isLeft(), isTrue);
      result.mapLeft((f) {
        expect(f.isNetwork, isFalse);
        expect(f.message, isNull);
      });
    });

    test('an exception thrown by the mapper becomes a Left', () async {
      final result = await callApi<String>(
        request: () async => reply({'other': 1}),
        mapSuccess: (data) => data['name'] as String, // null cast throws
      );
      expect(result.isLeft(), isTrue);
    });

    test('a DioException with a response keeps the server message', () async {
      final result = await callApi<String>(
        request: () async => throw DioException(
          requestOptions: RequestOptions(path: '/x'),
          response: reply({
            'success': false,
            'message': 'Bad creds',
          }, status: 401),
        ),
        mapSuccess: (_) => 'never',
      );
      result.fold((l) {
        expect(l.message, 'Bad creds');
        expect(l.statusCode, 401);
      }, (_) => fail('expected Left'));
    });
  });

  group('callApiList', () {
    Future<List<String>?> run(dynamic body, {int status = 200}) async {
      final result = await callApiList<String>(
        request: () async => reply(body, status: status),
        mapItem: (m) => m['n'] as String,
      );
      return result.fold((_) => null, (r) => r);
    }

    test('wrapped envelope maps each item', () async {
      expect(
        await run({
          'success': true,
          'data': [
            {'n': 'a'},
            {'n': 'b'},
          ],
        }),
        ['a', 'b'],
      );
    });

    test('direct list maps each item', () async {
      expect(
        await run([
          {'n': 'a'},
        ]),
        ['a'],
      );
    });

    test('non-map items are skipped', () async {
      expect(
        await run([
          {'n': 'a'},
          'junk',
          5,
          null,
        ]),
        ['a'],
      );
    });

    test('an empty list is a successful empty result', () async {
      expect(await run(<dynamic>[]), isEmpty);
    });

    test('non-2xx is a Left', () async {
      expect(await run([], status: 500), isNull);
    });

    test('a body that is neither list nor wrapped list is a Left', () async {
      expect(await run({'success': true, 'data': 'x'}), isNull);
      expect(await run({'success': false, 'data': []}), isNull);
      expect(await run('nope'), isNull);
    });

    test('an exception from the request becomes a Left', () async {
      final result = await callApiList<String>(
        request: () async => throw StateError('boom'),
        mapItem: (_) => 'never',
      );
      expect(result.isLeft(), isTrue);
    });
  });
}
