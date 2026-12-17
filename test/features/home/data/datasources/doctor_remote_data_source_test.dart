/// Unit tests for [DoctorRemoteDataSourceImpl] with a mocked
/// [DioClientService]: endpoint, request params, success and failure paths.
library;

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pharmacy_app/core/constants/api_param_constatnts.dart';
import 'package:pharmacy_app/core/constants/app_endpoints.dart';
import 'package:pharmacy_app/features/home/data/datasources/doctor_remote_data_source.dart';

import '../../../../helpers/fixtures/home_fixtures.dart';
import '../../../../helpers/mocks/home_data_mocks.dart';

void main() {
  late MockDioClientService dio;
  late DoctorRemoteDataSourceImpl dataSource;

  setUp(() {
    dio = MockDioClientService();
    dataSource = DoctorRemoteDataSourceImpl(dio);
  });

  group('getDoctors', () {
    test('calls GET /Dashboard/Doctors and maps each item', () async {
      when(() => dio.get(url: AppEndPoints.doctors)).thenAnswer(
        (_) async => HomeFixtures.response(
          HomeFixtures.envelope([HomeFixtures.doctorItemJson]),
        ),
      );

      final result = await dataSource.getDoctors();

      verify(() => dio.get(url: AppEndPoints.doctors)).called(1);
      final doctors = result.getOrElse(
        (_) => throw StateError('expected Right'),
      );
      expect(doctors, hasLength(1));
      expect(doctors.single.id, HomeFixtures.doctorId);
      expect(doctors.single.ratings, hasLength(1));
    });

    test('returns Right([]) for an empty list', () async {
      when(() => dio.get(url: AppEndPoints.doctors)).thenAnswer(
        (_) async => HomeFixtures.response(HomeFixtures.envelope([])),
      );

      final result = await dataSource.getDoctors();

      expect(result.getOrElse((_) => throw StateError('x')), isEmpty);
    });

    test('non-2xx response returns Left with the status code', () async {
      when(() => dio.get(url: AppEndPoints.doctors)).thenAnswer(
        (_) async => HomeFixtures.response({
          'success': false,
          'message': 'Forbidden',
        }, status: 403),
      );

      final result = await dataSource.getDoctors();

      result.fold((failure) {
        expect(failure.statusCode, 403);
        expect(failure.message, 'Forbidden');
      }, (_) => fail('expected Left'));
    });

    test('DioException with a response returns Left', () async {
      when(() => dio.get(url: AppEndPoints.doctors)).thenThrow(
        DioException(
          requestOptions: RequestOptions(path: AppEndPoints.doctors),
          response: HomeFixtures.response('Unauthorized', status: 401),
        ),
      );

      final result = await dataSource.getDoctors();

      result.fold((failure) {
        expect(failure.statusCode, 401);
        // A bare-string body is used as the message.
        expect(failure.message, 'Unauthorized');
      }, (_) => fail('expected Left'));
    });

    test('an unexpected exception returns a generic Left', () async {
      when(() => dio.get(url: AppEndPoints.doctors)).thenThrow(Exception('x'));

      final result = await dataSource.getDoctors();

      expect(result.isLeft(), isTrue);
    });
  });

  group('blockDoctor', () {
    void stubPut(Response<dynamic> response) {
      when(
        () => dio.put(
          url: AppEndPoints.blockDoctor,
          queryParameters: {ApiParamConstants.doctorId: 'doc-1'},
        ),
      ).thenAnswer((_) async => response);
    }

    test('PUTs /Dashboard/block?doctorId= and returns Right(unit)', () async {
      stubPut(HomeFixtures.response({'success': true, 'data': true}));

      final result = await dataSource.blockDoctor('doc-1');

      verify(
        () => dio.put(
          url: AppEndPoints.blockDoctor,
          queryParameters: {ApiParamConstants.doctorId: 'doc-1'},
        ),
      ).called(1);
      expect(result.isRight(), isTrue);
    });

    test('an empty 204 body still counts as success', () async {
      stubPut(HomeFixtures.response(null, status: 204));

      expect((await dataSource.blockDoctor('doc-1')).isRight(), isTrue);
    });

    test('success:false in a 200 body returns Left with the message', () async {
      stubPut(
        HomeFixtures.response({'success': false, 'message': 'Not allowed'}),
      );

      final result = await dataSource.blockDoctor('doc-1');

      result.fold(
        (failure) => expect(failure.message, 'Not allowed'),
        (_) => fail('expected Left'),
      );
    });

    test('405 Method Not Allowed returns Left', () async {
      stubPut(HomeFixtures.response(null, status: 405));

      final result = await dataSource.blockDoctor('doc-1');

      result.fold(
        (failure) => expect(failure.statusCode, 405),
        (_) => fail('expected Left'),
      );
    });

    test('a thrown exception returns Left', () async {
      when(
        () => dio.put(
          url: AppEndPoints.blockDoctor,
          queryParameters: any(named: 'queryParameters'),
        ),
      ).thenThrow(Exception('boom'));

      expect((await dataSource.blockDoctor('doc-1')).isLeft(), isTrue);
    });
  });
}
