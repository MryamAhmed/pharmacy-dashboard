/// Unit tests for [RateRepositoryImpl] with a mocked data source.
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pharmacy_app/features/home/data/models/data_rate_model.dart';
import 'package:pharmacy_app/features/home/data/repositories/rate_repository_impl.dart';
import 'package:pharmacy_app/shared/data/models/failure.dart';

import '../../../../helpers/fixtures/home_fixtures.dart';
import '../../../../helpers/mocks/home_data_mocks.dart';

void main() {
  late MockRateRemoteDataSource dataSource;
  late RateRepositoryImpl repository;

  setUp(() {
    dataSource = MockRateRemoteDataSource();
    repository = RateRepositoryImpl(dataSource);
  });

  group('getRates', () {
    test('maps every model to a RateEntity on Right', () async {
      when(() => dataSource.getRates()).thenAnswer(
        (_) async => Right([DataRateModel.fromJson(HomeFixtures.rateJson)]),
      );

      final result = await repository.getRates();

      final list = result.getOrElse((_) => throw StateError('expected Right'));
      expect(list, hasLength(1));
      expect(list.single.id, HomeFixtures.rate.id);
      expect(list.single.rate, HomeFixtures.rate.rate);
      expect(list.single.revieweeName, HomeFixtures.rate.revieweeName);
    });

    test('maps a Failure to an AppError on Left', () async {
      when(() => dataSource.getRates()).thenAnswer(
        (_) async => const Left(Failure(statusCode: 500, message: 'bad')),
      );

      final result = await repository.getRates();

      result.fold((error) {
        expect(error.statusCode, 500);
        expect(error.message, 'bad');
      }, (_) => fail('expected Left'));
    });
  });

  group('deleteRate', () {
    test('forwards the id and returns Right(unit)', () async {
      when(
        () => dataSource.deleteRate('r1'),
      ).thenAnswer((_) async => const Right(unit));

      final result = await repository.deleteRate('r1');

      expect(result.isRight(), isTrue);
      verify(() => dataSource.deleteRate('r1')).called(1);
    });

    test('maps a Failure to an AppError on Left', () async {
      when(() => dataSource.deleteRate('r1')).thenAnswer(
        (_) async => const Left(Failure(statusCode: 404, message: 'gone')),
      );

      final result = await repository.deleteRate('r1');

      result.fold((error) {
        expect(error.statusCode, 404);
        expect(error.message, 'gone');
      }, (_) => fail('expected Left'));
    });
  });
}
