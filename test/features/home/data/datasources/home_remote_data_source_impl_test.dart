/// Unit tests for [HomeRemoteDataSourceImpl] with a mocked [DioClientService]:
/// endpoint used, success -> Right, failure -> Left.
library;

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pharmacy_app/core/constants/app_endpoints.dart';
import 'package:pharmacy_app/features/home/data/datasources/home_remote_data_source_impl.dart';

import '../../../../helpers/fixtures/home_fixtures.dart';
import '../../../../helpers/mocks/home_data_mocks.dart';

void main() {
  late MockDioClientService dio;
  late HomeRemoteDataSourceImpl dataSource;

  setUp(() {
    dio = MockDioClientService();
    dataSource = HomeRemoteDataSourceImpl(dioClientService: dio);
  });

  /// Stubs `GET url` to return [body] with [status].
  void stubGet(String url, dynamic body, {int status = 200}) {
    when(
      () => dio.get(url: url),
    ).thenAnswer((_) async => HomeFixtures.response(body, status: status));
  }

  group('getHomeSummary', () {
    test('calls GET /Dashboard/stats and returns Right(model)', () async {
      stubGet(
        AppEndPoints.homeSummary,
        HomeFixtures.envelope(HomeFixtures.statsJson),
      );

      final result = await dataSource.getHomeSummary();

      verify(() => dio.get(url: AppEndPoints.homeSummary)).called(1);
      expect(result.isRight(), isTrue);
      final model = result.getOrElse((_) => throw StateError('expected Right'));
      expect(model.totalDoctors, HomeFixtures.totalDoctors);
      expect(model.totalReviews, HomeFixtures.totalReviews);
    });

    test('accepts the direct (unwrapped) response shape', () async {
      stubGet(AppEndPoints.homeSummary, HomeFixtures.statsJson);

      final result = await dataSource.getHomeSummary();

      expect(result.isRight(), isTrue);
    });

    test('non-2xx status returns Left with the status code', () async {
      stubGet(AppEndPoints.homeSummary, {
        'success': false,
        'message': 'Server exploded',
      }, status: 500);

      final result = await dataSource.getHomeSummary();

      result.fold((failure) {
        expect(failure.statusCode, 500);
        expect(failure.message, 'Server exploded');
      }, (_) => fail('expected Left'));
    });

    test('DioException with a response returns Left(Failure)', () async {
      when(() => dio.get(url: AppEndPoints.homeSummary)).thenThrow(
        DioException(
          requestOptions: RequestOptions(path: AppEndPoints.homeSummary),
          response: HomeFixtures.response({
            'success': false,
            'message': 'Unauthorized',
          }, status: 401),
        ),
      );

      final result = await dataSource.getHomeSummary();

      result.fold((failure) {
        expect(failure.statusCode, 401);
        expect(failure.message, 'Unauthorized');
      }, (_) => fail('expected Left'));
    });

    test('an unexpected exception returns a generic Left', () async {
      when(
        () => dio.get(url: AppEndPoints.homeSummary),
      ).thenThrow(StateError('boom'));

      final result = await dataSource.getHomeSummary();

      expect(result.isLeft(), isTrue);
    });
  });

  group('getRecentActivities', () {
    test('calls GET /Dashboard/GetRecent and maps every item', () async {
      stubGet(
        AppEndPoints.recentActivities,
        HomeFixtures.envelope(HomeFixtures.activitiesJson),
      );

      final result = await dataSource.getRecentActivities();

      verify(() => dio.get(url: AppEndPoints.recentActivities)).called(1);
      final list = result.getOrElse((_) => throw StateError('expected Right'));
      expect(list.map((a) => a.activityType), [
        'Registered',
        'JobPosted',
        'JobClosed',
      ]);
      expect(list.first.userName, 'Aya');
    });

    test('an empty data list is a valid Right([])', () async {
      stubGet(AppEndPoints.recentActivities, HomeFixtures.envelope([]));

      final result = await dataSource.getRecentActivities();

      expect(result.getOrElse((_) => throw StateError('x')), isEmpty);
    });

    test('accepts a bare JSON array and skips non-object entries', () async {
      stubGet(AppEndPoints.recentActivities, [
        HomeFixtures.activityRegisteredJson,
        'junk',
        null,
      ]);

      final result = await dataSource.getRecentActivities();

      expect(result.getOrElse((_) => throw StateError('x')), hasLength(1));
    });

    test('a body that is neither list nor envelope returns Left', () async {
      stubGet(AppEndPoints.recentActivities, 'not json');

      final result = await dataSource.getRecentActivities();

      expect(result.isLeft(), isTrue);
    });

    test('non-2xx status returns Left', () async {
      stubGet(AppEndPoints.recentActivities, null, status: 503);

      final result = await dataSource.getRecentActivities();

      result.fold(
        (failure) => expect(failure.statusCode, 503),
        (_) => fail('expected Left'),
      );
    });

    test('a thrown DioException returns Left', () async {
      when(() => dio.get(url: AppEndPoints.recentActivities)).thenThrow(
        DioException(
          requestOptions: RequestOptions(path: AppEndPoints.recentActivities),
          response: HomeFixtures.response(null, status: 500),
        ),
      );

      final result = await dataSource.getRecentActivities();

      expect(result.isLeft(), isTrue);
    });
  });
}
