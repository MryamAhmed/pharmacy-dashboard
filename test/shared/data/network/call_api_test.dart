import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pharmacy_app/shared/data/network/call_api.dart';

/// `callApiNoData` must not report success when the server refused the change.
void main() {
  Response<dynamic> reply(dynamic body, {int status = 200}) => Response(
    requestOptions: RequestOptions(path: '/x'),
    statusCode: status,
    data: body,
  );

  Future<bool> succeeded(
    dynamic body, {
    bool? expectedData,
    int status = 200,
  }) async {
    final result = await callApiNoData(
      request: () async => reply(body, status: status),
      expectedData: expectedData,
    );
    return result.isRight();
  }

  test('2xx with success:true is a success', () async {
    expect(await succeeded({'success': true, 'data': true}), isTrue);
  });

  test(
    '2xx with success:false is a failure carrying the server message',
    () async {
      final result = await callApiNoData(
        request: () async =>
            reply({'success': false, 'message': 'Already verified'}),
      );
      expect(result.isLeft(), isTrue);
      result.mapLeft((f) => expect(f.message, 'Already verified'));
    },
  );

  test(
    'body without a success key (empty / 204) still counts as success',
    () async {
      expect(await succeeded(null, status: 204), isTrue);
      expect(await succeeded(''), isTrue);
      expect(await succeeded({'message': 'Deleted'}), isTrue);
    },
  );

  test('non-2xx is a failure', () async {
    expect(await succeeded({'success': true}, status: 500), isFalse);
  });

  group('expectedData', () {
    test('matching flag is a success', () async {
      expect(
        await succeeded({'success': true, 'data': true}, expectedData: true),
        isTrue,
      );
      expect(
        await succeeded({'success': true, 'data': false}, expectedData: false),
        isTrue,
      );
    });

    test('mismatching flag is a failure (verify refused)', () async {
      expect(
        await succeeded({'success': true, 'data': false}, expectedData: true),
        isFalse,
      );
    });

    test('missing or non-bool data is not treated as a mismatch', () async {
      expect(await succeeded({'success': true}, expectedData: true), isTrue);
      expect(
        await succeeded({'success': true, 'data': 'ok'}, expectedData: true),
        isTrue,
      );
    });
  });
}
