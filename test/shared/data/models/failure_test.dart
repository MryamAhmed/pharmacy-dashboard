/// Unit tests for [Failure]: parsing every supported error-body shape and the
/// mapping to the domain [AppError].
library;

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pharmacy_app/core/constants/app_error_codes.dart';
import 'package:pharmacy_app/shared/data/models/failure.dart';

void main() {
  Response<dynamic> reply(dynamic body, {int status = 400}) => Response(
    requestOptions: RequestOptions(path: '/x'),
    statusCode: status,
    data: body,
  );

  group('Failure.local', () {
    test('carries only the code', () {
      final f = Failure.local(AppErrorCodes.invalidEmail);
      expect(f.code, AppErrorCodes.invalidEmail);
      expect(f.message, isNull);
      expect(f.isNetwork, isFalse);
    });
  });

  group('Failure.fromResponse', () {
    test('bare string body becomes the trimmed message', () {
      final f = Failure.fromResponse(reply('  Invalid email  '));
      expect(f.message, 'Invalid email');
      expect(f.code, isNull);
      expect(f.statusCode, 400);
      expect(f.fieldErrors, isNull);
    });

    test('blank string body yields no message', () {
      final f = Failure.fromResponse(reply('   '));
      expect(f.message, isNull);
    });

    test('success:false with a string data is both code and message', () {
      final f = Failure.fromResponse(
        reply({'success': false, 'data': 'INVALID_CREDENTIALS'}, status: 401),
      );
      expect(f.code, 'INVALID_CREDENTIALS');
      expect(f.message, 'INVALID_CREDENTIALS');
      expect(f.statusCode, 401);
    });

    test('success:false with a message key uses it as message only', () {
      final f = Failure.fromResponse(
        reply({'success': false, 'message': 'Already verified'}, status: 200),
      );
      expect(f.message, 'Already verified');
      expect(f.code, isNull);
    });

    test('400 flat map becomes field errors + joined message', () {
      final f = Failure.fromResponse(
        reply({'username': 'Required', 'email': 'Invalid email'}),
      );
      expect(f.fieldErrors, {'username': 'Required', 'email': 'Invalid email'});
      expect(f.message, 'Required\nInvalid email');
    });

    test('422 is treated like 400 for field errors', () {
      final f = Failure.fromResponse(reply({'a': 'bad'}, status: 422));
      expect(f.fieldErrors, {'a': 'bad'});
    });

    test('list values are joined with newlines; non-strings are dropped', () {
      final f = Failure.fromResponse(
        reply({
          'password': ['Too short', 'Needs a digit', 7],
          'empty': <String>[],
          'num': 5,
        }),
      );
      expect(f.fieldErrors, {'password': 'Too short\nNeeds a digit'});
    });

    test('a map with no usable values yields no field errors', () {
      final f = Failure.fromResponse(reply({'num': 5}));
      expect(f.fieldErrors, isNull);
      expect(f.message, isNull);
    });

    test('flat maps are ignored for other status codes', () {
      final f = Failure.fromResponse(reply({'a': 'bad'}, status: 500));
      expect(f.fieldErrors, isNull);
      expect(f.message, isNull);
      expect(f.statusCode, 500);
    });

    test('409 always means email already registered', () {
      final f = Failure.fromResponse(reply(null, status: 409));
      expect(f.code, AppErrorCodes.emailAlreadyRegistered);
    });

    test('unknown body type is tolerated', () {
      final f = Failure.fromResponse(reply(<int>[1, 2], status: 500));
      expect(f.code, isNull);
      expect(f.message, isNull);
      expect(f.statusCode, 500);
    });
  });

  group('Failure.fromException', () {
    test('DioException with a response parses that response', () async {
      final response = reply({'message': 'x', 'success': false}, status: 400);
      final f = await Failure.fromException(
        DioException(
          requestOptions: response.requestOptions,
          response: response,
        ),
      );
      expect(f.message, 'x');
      expect(f.statusCode, 400);
    });

    test('a non-Dio error becomes the generic failure', () async {
      final f = await Failure.fromException(StateError('boom'));
      expect(f.isNetwork, isFalse);
      expect(f.code, isNull);
      expect(f.message, isNull);
      expect(f.statusCode, isNull);
    });
  });

  group('Failure.toAppError', () {
    test('copies every field', () {
      const failure = Failure(
        code: 'C',
        message: 'M',
        statusCode: 422,
        isNetwork: true,
        fieldErrors: {'a': 'b'},
      );
      final error = failure.toAppError();
      expect(error.code, 'C');
      expect(error.message, 'M');
      expect(error.statusCode, 422);
      expect(error.isNetwork, isTrue);
      expect(error.fieldErrors, {'a': 'b'});
      // A Failure never crosses into the domain as a "local" error.
      expect(error.isLocal, isFalse);
    });
  });
}
