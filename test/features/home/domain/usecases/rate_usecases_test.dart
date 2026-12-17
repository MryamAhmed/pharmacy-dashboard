/// Unit tests for [GetRatesUseCase] and [DeleteRateUseCase] (mocked
/// [RateRepository]).
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pharmacy_app/features/home/domain/entities/rate_entity.dart';
import 'package:pharmacy_app/features/home/domain/usecases/delete_rate_usecase.dart';
import 'package:pharmacy_app/features/home/domain/usecases/get_rates_usecase.dart';
import 'package:pharmacy_app/shared/domain/entities/app_error.dart';

import '../../../../helpers/fixtures/home_fixtures.dart';
import '../../../../helpers/mocks/home_data_mocks.dart';

void main() {
  late MockRateRepository repository;

  setUp(() => repository = MockRateRepository());

  const error = AppError(statusCode: 404, message: 'missing');

  group('GetRatesUseCase', () {
    test('returns the rates from the repository', () async {
      when(
        () => repository.getRates(),
      ).thenAnswer((_) async => const Right([HomeFixtures.rate]));

      final result = await GetRatesUseCase(repository)();

      expect(result.getOrElse((_) => throw StateError('expected Right')), [
        HomeFixtures.rate,
      ]);
      verify(() => repository.getRates()).called(1);
    });

    test('an empty list stays empty', () async {
      when(
        () => repository.getRates(),
      ).thenAnswer((_) async => const Right(<RateEntity>[]));

      final result = await GetRatesUseCase(repository)();

      expect(result.getOrElse((_) => throw StateError('x')), isEmpty);
    });

    test('propagates the repository error', () async {
      when(
        () => repository.getRates(),
      ).thenAnswer((_) async => const Left(error));

      final result = await GetRatesUseCase(repository)();

      result.fold((e) => expect(e, same(error)), (_) => fail('expected Left'));
    });
  });

  group('DeleteRateUseCase', () {
    test('forwards the id and returns Right(unit)', () async {
      when(
        () => repository.deleteRate('r1'),
      ).thenAnswer((_) async => const Right(unit));

      final result = await DeleteRateUseCase(repository)('r1');

      expect(result.isRight(), isTrue);
      verify(() => repository.deleteRate('r1')).called(1);
    });

    test('propagates the repository error', () async {
      when(
        () => repository.deleteRate('r1'),
      ).thenAnswer((_) async => const Left(error));

      final result = await DeleteRateUseCase(repository)('r1');

      result.fold((e) => expect(e, same(error)), (_) => fail('expected Left'));
    });
  });
}
