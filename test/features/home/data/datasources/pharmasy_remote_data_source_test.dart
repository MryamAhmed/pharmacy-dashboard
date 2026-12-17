/// Unit tests for [PharmasyRemoteDataSourceImpl] with a mocked
/// [DioClientService]: pharmacies list, verify and unverify (including the
/// `data` flag check that detects a refused change).
library;

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pharmacy_app/core/constants/api_param_constatnts.dart';
import 'package:pharmacy_app/core/constants/app_endpoints.dart';
import 'package:pharmacy_app/features/home/data/datasources/pharmasy_remote_data_source.dart';

import '../../../../helpers/fixtures/home_fixtures.dart';
import '../../../../helpers/mocks/home_data_mocks.dart';

void main() {
  late MockDioClientService dio;
  late PharmasyRemoteDataSourceImpl dataSource;

  setUp(() {
    dio = MockDioClientService();
    dataSource = PharmasyRemoteDataSourceImpl(dio);
  });

  group('getPharmasyData', () {
    test('calls GET /Dashboard/pharmacies and maps each item', () async {
      when(() => dio.get(url: AppEndPoints.pharmacies)).thenAnswer(
        (_) async => HomeFixtures.response(
          HomeFixtures.envelope([HomeFixtures.pharmacyJson]),
        ),
      );

      final result = await dataSource.getPharmasyData();

      verify(() => dio.get(url: AppEndPoints.pharmacies)).called(1);
      final list = result.getOrElse((_) => throw StateError('expected Right'));
      expect(list, hasLength(1));
      expect(list.single.id, HomeFixtures.pharmacyId);
      expect(list.single.verificationStatus, 'Pending');
    });

    test('returns Right([]) for an empty list', () async {
      when(() => dio.get(url: AppEndPoints.pharmacies)).thenAnswer(
        (_) async => HomeFixtures.response(HomeFixtures.envelope([])),
      );

      final result = await dataSource.getPharmasyData();

      expect(result.getOrElse((_) => throw StateError('x')), isEmpty);
    });

    test('non-2xx response returns Left', () async {
      when(
        () => dio.get(url: AppEndPoints.pharmacies),
      ).thenAnswer((_) async => HomeFixtures.response(null, status: 401));

      final result = await dataSource.getPharmasyData();

      result.fold(
        (failure) => expect(failure.statusCode, 401),
        (_) => fail('expected Left'),
      );
    });

    test('a thrown DioException returns Left', () async {
      when(() => dio.get(url: AppEndPoints.pharmacies)).thenThrow(
        DioException(
          requestOptions: RequestOptions(path: AppEndPoints.pharmacies),
          response: HomeFixtures.response({
            'success': false,
            'message': 'bad',
          }, status: 500),
        ),
      );

      final result = await dataSource.getPharmasyData();

      result.fold(
        (failure) => expect(failure.message, 'bad'),
        (_) => fail('expected Left'),
      );
    });
  });

  group('verifyPharmacy', () {
    void stubPut(String url, Response<dynamic> response) {
      when(
        () => dio.put(
          url: url,
          queryParameters: {ApiParamConstants.pharmacyId: 'p1'},
        ),
      ).thenAnswer((_) async => response);
    }

    test('PUTs /Dashboard/verify?pharmacyId= and accepts data:true', () async {
      stubPut(
        AppEndPoints.verifyPharmacy,
        HomeFixtures.response({'success': true, 'data': true}),
      );

      final result = await dataSource.verifyPharmacy('p1');

      verify(
        () => dio.put(
          url: AppEndPoints.verifyPharmacy,
          queryParameters: {ApiParamConstants.pharmacyId: 'p1'},
        ),
      ).called(1);
      expect(result.isRight(), isTrue);
    });

    test('data:false means the server refused -> Left', () async {
      stubPut(
        AppEndPoints.verifyPharmacy,
        HomeFixtures.response({
          'success': true,
          'data': false,
          'message': 'Already verified',
        }),
      );

      final result = await dataSource.verifyPharmacy('p1');

      result.fold((failure) {
        expect(failure.message, 'Already verified');
        expect(failure.statusCode, 200);
      }, (_) => fail('expected Left'));
    });

    test('success:false returns Left with the server message', () async {
      stubPut(
        AppEndPoints.verifyPharmacy,
        HomeFixtures.response({'success': false, 'message': 'Not found'}),
      );

      final result = await dataSource.verifyPharmacy('p1');

      result.fold(
        (failure) => expect(failure.message, 'Not found'),
        (_) => fail('expected Left'),
      );
    });

    test('405 returns Left', () async {
      stubPut(
        AppEndPoints.verifyPharmacy,
        HomeFixtures.response(null, status: 405),
      );

      expect((await dataSource.verifyPharmacy('p1')).isLeft(), isTrue);
    });

    test('a thrown exception returns Left', () async {
      when(
        () => dio.put(
          url: AppEndPoints.verifyPharmacy,
          queryParameters: any(named: 'queryParameters'),
        ),
      ).thenThrow(Exception('boom'));

      expect((await dataSource.verifyPharmacy('p1')).isLeft(), isTrue);
    });
  });

  group('unverifyPharmacy', () {
    void stubPut(String url, Response<dynamic> response) {
      when(
        () => dio.put(
          url: url,
          queryParameters: {ApiParamConstants.pharmacyId: 'p1'},
        ),
      ).thenAnswer((_) async => response);
    }

    test(
      'PUTs /Dashboard/unverify?pharmacyId= and accepts data:false',
      () async {
        stubPut(
          AppEndPoints.unverifyPharmacy,
          HomeFixtures.response({'success': true, 'data': false}),
        );

        final result = await dataSource.unverifyPharmacy('p1');

        verify(
          () => dio.put(
            url: AppEndPoints.unverifyPharmacy,
            queryParameters: {ApiParamConstants.pharmacyId: 'p1'},
          ),
        ).called(1);
        expect(result.isRight(), isTrue);
      },
    );

    test('data:true means the server refused -> Left', () async {
      stubPut(
        AppEndPoints.unverifyPharmacy,
        HomeFixtures.response({'success': true, 'data': true}),
      );

      expect((await dataSource.unverifyPharmacy('p1')).isLeft(), isTrue);
    });

    test('non-2xx returns Left with the status code', () async {
      stubPut(
        AppEndPoints.unverifyPharmacy,
        HomeFixtures.response({'success': false, 'message': 'x'}, status: 500),
      );

      final result = await dataSource.unverifyPharmacy('p1');

      result.fold(
        (failure) => expect(failure.statusCode, 500),
        (_) => fail('expected Left'),
      );
    });

    test('a thrown exception returns Left', () async {
      when(
        () => dio.put(
          url: AppEndPoints.unverifyPharmacy,
          queryParameters: any(named: 'queryParameters'),
        ),
      ).thenThrow(Exception('boom'));

      expect((await dataSource.unverifyPharmacy('p1')).isLeft(), isTrue);
    });
  });
}
