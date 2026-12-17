/// Unit tests for [RateRemoteDataSourceImpl] with a mocked [DioClientService]:
/// reviews list + delete, success and failure paths.
library;

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pharmacy_app/core/constants/app_endpoints.dart';
import 'package:pharmacy_app/features/home/data/datasources/rate_remote_data_source_impl.dart';

import '../../../../helpers/fixtures/home_fixtures.dart';
import '../../../../helpers/mocks/home_data_mocks.dart';

void main() {
  late MockDioClientService dio;
  late RateRemoteDataSourceImpl dataSource;

  setUp(() {
    dio = MockDioClientService();
    dataSource = RateRemoteDataSourceImpl(dioClientService: dio);
  });

  group('getRates', () {
    test('calls GET /Dashboard/reviews and maps each review', () async {
      when(() => dio.get(url: AppEndPoints.reviews)).thenAnswer(
        (_) async => HomeFixtures.response(
          HomeFixtures.envelope([HomeFixtures.rateJson]),
        ),
      );

      final result = await dataSource.getRates();

      verify(() => dio.get(url: AppEndPoints.reviews)).called(1);
      final rates = result.getOrElse((_) => throw StateError('expected Right'));
      expect(rates, hasLength(1));
      expect(rates.single.id, 'r1');
      // Decimal 4.0 from the API must not drop the list.
      expect(rates.single.rate, 4);
    });

    test('returns Right([]) when there are no reviews', () async {
      when(() => dio.get(url: AppEndPoints.reviews)).thenAnswer(
        (_) async => HomeFixtures.response(HomeFixtures.envelope([])),
      );

      final result = await dataSource.getRates();

      expect(result.getOrElse((_) => throw StateError('x')), isEmpty);
    });

    test('an item with a wrongly typed field turns into Left', () async {
      // `rate` as a string makes DataRateModel.fromJson throw, which
      // callApiList converts into a failure for the whole list.
      when(() => dio.get(url: AppEndPoints.reviews)).thenAnswer(
        (_) async => HomeFixtures.response(
          HomeFixtures.envelope([
            {...HomeFixtures.rateJson, 'rate': 'five'},
          ]),
        ),
      );

      final result = await dataSource.getRates();

      expect(result.isLeft(), isTrue);
    });

    test('non-2xx response returns Left', () async {
      when(() => dio.get(url: AppEndPoints.reviews)).thenAnswer(
        (_) async => HomeFixtures.response({
          'success': false,
          'message': 'Server error',
        }, status: 500),
      );

      final result = await dataSource.getRates();

      result.fold((failure) {
        expect(failure.statusCode, 500);
        expect(failure.message, 'Server error');
      }, (_) => fail('expected Left'));
    });

    test('DioException with a response returns Left', () async {
      when(() => dio.get(url: AppEndPoints.reviews)).thenThrow(
        DioException(
          requestOptions: RequestOptions(path: AppEndPoints.reviews),
          response: HomeFixtures.response(null, status: 401),
        ),
      );

      final result = await dataSource.getRates();

      expect(result.isLeft(), isTrue);
    });
  });

  group('deleteRate', () {
    test('DELETEs /Dashboard/review/{id} and returns Right(unit)', () async {
      final url = AppEndPoints.deleteReview('r1');
      when(() => dio.delete(url: url)).thenAnswer(
        (_) async => HomeFixtures.response({'success': true, 'data': true}),
      );

      final result = await dataSource.deleteRate('r1');

      verify(() => dio.delete(url: '/Dashboard/review/r1')).called(1);
      expect(result.isRight(), isTrue);
    });

    test('an empty 204 body is a success', () async {
      when(
        () => dio.delete(url: AppEndPoints.deleteReview('r1')),
      ).thenAnswer((_) async => HomeFixtures.response(null, status: 204));

      expect((await dataSource.deleteRate('r1')).isRight(), isTrue);
    });

    test('success:false returns Left with the server message', () async {
      when(() => dio.delete(url: AppEndPoints.deleteReview('r1'))).thenAnswer(
        (_) async => HomeFixtures.response({
          'success': false,
          'message': 'Review not found',
        }),
      );

      final result = await dataSource.deleteRate('r1');

      result.fold(
        (failure) => expect(failure.message, 'Review not found'),
        (_) => fail('expected Left'),
      );
    });

    test('404 returns Left with the status code', () async {
      when(
        () => dio.delete(url: AppEndPoints.deleteReview('r1')),
      ).thenAnswer((_) async => HomeFixtures.response(null, status: 404));

      final result = await dataSource.deleteRate('r1');

      result.fold(
        (failure) => expect(failure.statusCode, 404),
        (_) => fail('expected Left'),
      );
    });

    test('a thrown exception returns Left', () async {
      when(
        () => dio.delete(url: AppEndPoints.deleteReview('r1')),
      ).thenThrow(Exception('boom'));

      expect((await dataSource.deleteRate('r1')).isLeft(), isTrue);
    });
  });
}
