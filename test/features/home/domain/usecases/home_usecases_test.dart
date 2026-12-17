/// Unit tests for the pass-through home use cases: [GetHomeSummaryUseCase] and
/// [GetRecentActivitiesUseCase] (mocked [HomeRepository]).
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pharmacy_app/features/home/domain/entities/recent_activity_entity.dart';
import 'package:pharmacy_app/features/home/domain/usecases/get_home_summary_usecase.dart';
import 'package:pharmacy_app/features/home/domain/usecases/get_recent_activities_usecase.dart';
import 'package:pharmacy_app/shared/domain/entities/app_error.dart';

import '../../../../helpers/fixtures/home_fixtures.dart';
import '../../../../helpers/mocks/home_data_mocks.dart';

void main() {
  late MockHomeRepository repository;

  setUp(() => repository = MockHomeRepository());

  const error = AppError(statusCode: 500, message: 'down');

  group('GetHomeSummaryUseCase', () {
    test('returns the summary from the repository', () async {
      when(
        () => repository.getHomeSummary(),
      ).thenAnswer((_) async => const Right(HomeFixtures.homeSummary));

      final result = await GetHomeSummaryUseCase(repository)();

      expect(
        result.getOrElse((_) => throw StateError('expected Right')),
        same(HomeFixtures.homeSummary),
      );
      verify(() => repository.getHomeSummary()).called(1);
    });

    test('propagates the repository error', () async {
      when(
        () => repository.getHomeSummary(),
      ).thenAnswer((_) async => const Left(error));

      final result = await GetHomeSummaryUseCase(repository)();

      result.fold((e) => expect(e, same(error)), (_) => fail('expected Left'));
    });
  });

  group('GetRecentActivitiesUseCase', () {
    test('returns the activities from the repository', () async {
      when(
        () => repository.getRecentActivities(),
      ).thenAnswer((_) async => const Right([HomeFixtures.activityRegistered]));

      final result = await GetRecentActivitiesUseCase(repository)();

      final list = result.getOrElse((_) => throw StateError('expected Right'));
      expect(list, [HomeFixtures.activityRegistered]);
      verify(() => repository.getRecentActivities()).called(1);
    });

    test('an empty list stays empty', () async {
      when(
        () => repository.getRecentActivities(),
      ).thenAnswer((_) async => const Right(<RecentActivityEntity>[]));

      final result = await GetRecentActivitiesUseCase(repository)();

      expect(result.getOrElse((_) => throw StateError('x')), isEmpty);
    });

    test('propagates the repository error', () async {
      when(
        () => repository.getRecentActivities(),
      ).thenAnswer((_) async => const Left(error));

      final result = await GetRecentActivitiesUseCase(repository)();

      result.fold((e) => expect(e, same(error)), (_) => fail('expected Left'));
    });
  });
}
