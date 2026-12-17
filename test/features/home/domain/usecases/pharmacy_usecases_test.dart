/// Unit tests for [PharmacyUseCase], [VerifyPharmacyUseCase] and
/// [UnverifyPharmacyUseCase] (mocked [PharmacyRepository]).
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pharmacy_app/features/home/domain/entities/pharmacy_entity.dart';
import 'package:pharmacy_app/features/home/domain/usecases/pharmacy_use_case.dart';
import 'package:pharmacy_app/features/home/domain/usecases/unverify_pharmacy_usecase.dart';
import 'package:pharmacy_app/features/home/domain/usecases/verify_pharmacy_usecase.dart';
import 'package:pharmacy_app/shared/domain/entities/app_error.dart';

import '../../../../helpers/fixtures/home_fixtures.dart';
import '../../../../helpers/mocks/home_data_mocks.dart';

void main() {
  late MockPharmacyRepository repository;

  setUp(() => repository = MockPharmacyRepository());

  const error = AppError(statusCode: 500, message: 'down');

  group('PharmacyUseCase', () {
    test('returns the pharmacies from the repository', () async {
      when(
        () => repository.getPharmacyData(),
      ).thenAnswer((_) async => Right([HomeFixtures.pharmacy]));

      final result = await PharmacyUseCase(pharmacyRepository: repository)();

      final list = result.getOrElse((_) => throw StateError('expected Right'));
      expect(list, [HomeFixtures.pharmacy]);
      verify(() => repository.getPharmacyData()).called(1);
    });

    test('an empty list stays empty', () async {
      when(
        () => repository.getPharmacyData(),
      ).thenAnswer((_) async => const Right(<PharmacyEntity>[]));

      final result = await PharmacyUseCase(pharmacyRepository: repository)();

      expect(result.getOrElse((_) => throw StateError('x')), isEmpty);
    });

    test('propagates the repository error', () async {
      when(
        () => repository.getPharmacyData(),
      ).thenAnswer((_) async => const Left(error));

      final result = await PharmacyUseCase(pharmacyRepository: repository)();

      result.fold((e) => expect(e, same(error)), (_) => fail('expected Left'));
    });
  });

  group('VerifyPharmacyUseCase', () {
    test('forwards the id to verifyPharmacy and returns Right(unit)', () async {
      when(
        () => repository.verifyPharmacy('p1'),
      ).thenAnswer((_) async => const Right(unit));

      final result = await VerifyPharmacyUseCase(repository)('p1');

      expect(result.isRight(), isTrue);
      verify(() => repository.verifyPharmacy('p1')).called(1);
      verifyNever(() => repository.unverifyPharmacy(any()));
    });

    test('propagates the repository error', () async {
      when(
        () => repository.verifyPharmacy('p1'),
      ).thenAnswer((_) async => const Left(error));

      final result = await VerifyPharmacyUseCase(repository)('p1');

      result.fold((e) => expect(e, same(error)), (_) => fail('expected Left'));
    });
  });

  group('UnverifyPharmacyUseCase', () {
    test(
      'forwards the id to unverifyPharmacy and returns Right(unit)',
      () async {
        when(
          () => repository.unverifyPharmacy('p1'),
        ).thenAnswer((_) async => const Right(unit));

        final result = await UnverifyPharmacyUseCase(repository)('p1');

        expect(result.isRight(), isTrue);
        verify(() => repository.unverifyPharmacy('p1')).called(1);
        verifyNever(() => repository.verifyPharmacy(any()));
      },
    );

    test('propagates the repository error', () async {
      when(
        () => repository.unverifyPharmacy('p1'),
      ).thenAnswer((_) async => const Left(error));

      final result = await UnverifyPharmacyUseCase(repository)('p1');

      result.fold((e) => expect(e, same(error)), (_) => fail('expected Left'));
    });
  });
}
