/// Unit tests for [HomeRepositoryImpl] with a mocked data source: models are
/// mapped to entities, failures to [AppError].
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pharmacy_app/features/home/data/models/data_home_summary_model.dart';
import 'package:pharmacy_app/features/home/data/models/recent_activity_model.dart';
import 'package:pharmacy_app/features/home/data/repositories/home_repository_impl.dart';
import 'package:pharmacy_app/shared/data/models/failure.dart';

import '../../../../helpers/fixtures/home_fixtures.dart';
import '../../../../helpers/mocks/home_data_mocks.dart';

void main() {
  late MockHomeRemoteDataSource dataSource;
  late HomeRepositoryImpl repository;

  setUp(() {
    dataSource = MockHomeRemoteDataSource();
    repository = HomeRepositoryImpl(dataSource);
  });

  group('getHomeSummary', () {
    test('maps the model to a HomeSummaryEntity on Right', () async {
      when(() => dataSource.getHomeSummary()).thenAnswer(
        (_) async =>
            Right(DataHomeSummaryModel.fromJson(HomeFixtures.statsJson)),
      );

      final result = await repository.getHomeSummary();

      final entity = result.getOrElse(
        (_) => throw StateError('expected Right'),
      );
      expect(entity.totalDoctors, HomeFixtures.homeSummary.totalDoctors);
      expect(entity.totalPharmacies, HomeFixtures.homeSummary.totalPharmacies);
      expect(entity.totalClosedJobs, HomeFixtures.homeSummary.totalClosedJobs);
      verify(() => dataSource.getHomeSummary()).called(1);
    });

    test('maps a Failure to an AppError on Left', () async {
      when(() => dataSource.getHomeSummary()).thenAnswer(
        (_) async =>
            const Left(Failure(statusCode: 500, message: 'down', code: 'E1')),
      );

      final result = await repository.getHomeSummary();

      result.fold((error) {
        expect(error.statusCode, 500);
        expect(error.message, 'down');
        expect(error.code, 'E1');
        expect(error.isNetwork, isFalse);
      }, (_) => fail('expected Left'));
    });

    test('keeps the network flag on a connectivity failure', () async {
      when(
        () => dataSource.getHomeSummary(),
      ).thenAnswer((_) async => const Left(Failure(isNetwork: true)));

      final result = await repository.getHomeSummary();

      result.fold(
        (error) => expect(error.isNetwork, isTrue),
        (_) => fail('expected Left'),
      );
    });
  });

  group('getRecentActivities', () {
    test('maps every model to a RecentActivityEntity on Right', () async {
      when(() => dataSource.getRecentActivities()).thenAnswer(
        (_) async => Right(
          HomeFixtures.activitiesJson
              .map(RecentActivityModel.fromJson)
              .toList(),
        ),
      );

      final result = await repository.getRecentActivities();

      final list = result.getOrElse((_) => throw StateError('expected Right'));
      expect(list, hasLength(3));
      expect(list.first.userName, HomeFixtures.activityRegistered.userName);
      expect(list.first.isRegistration, isTrue);
      expect(list[1].isJobPosted, isTrue);
      expect(list[2].isJobClosed, isTrue);
    });

    test('an empty list stays an empty Right', () async {
      when(
        () => dataSource.getRecentActivities(),
      ).thenAnswer((_) async => const Right(<RecentActivityModel>[]));

      final result = await repository.getRecentActivities();

      expect(result.getOrElse((_) => throw StateError('x')), isEmpty);
    });

    test('maps a Failure to an AppError on Left', () async {
      when(() => dataSource.getRecentActivities()).thenAnswer(
        (_) async => const Left(Failure(statusCode: 401, message: 'nope')),
      );

      final result = await repository.getRecentActivities();

      result.fold((error) {
        expect(error.statusCode, 401);
        expect(error.message, 'nope');
      }, (_) => fail('expected Left'));
    });
  });
}
