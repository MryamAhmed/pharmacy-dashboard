/// Unit tests for [PharmacyRepositoryImpl] with a mocked data source.
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pharmacy_app/features/home/data/models/pharmasy_data_model.dart';
import 'package:pharmacy_app/features/home/data/repositories/pharmacy_repository_impl.dart';
import 'package:pharmacy_app/shared/data/models/failure.dart';

import '../../../../helpers/fixtures/home_fixtures.dart';
import '../../../../helpers/mocks/home_data_mocks.dart';

void main() {
  late MockPharmasyRemoteDataSource dataSource;
  late PharmacyRepositoryImpl repository;

  setUp(() {
    dataSource = MockPharmasyRemoteDataSource();
    repository = PharmacyRepositoryImpl(dataSource);
  });

  group('getPharmacyData', () {
    test(
      'maps models to PharmacyEntity (verificationStatus -> status)',
      () async {
        when(() => dataSource.getPharmasyData()).thenAnswer(
          (_) async =>
              Right([PharmasyDataModel.fromJson(HomeFixtures.pharmacyJson)]),
        );

        final result = await repository.getPharmacyData();

        final list = result.getOrElse(
          (_) => throw StateError('expected Right'),
        );
        expect(list, hasLength(1));
        expect(list.single.id, HomeFixtures.pharmacy.id);
        expect(list.single.status, 'Pending');
        expect(list.single.displayName, 'yara');
        expect(list.single.isVerified, isFalse);
      },
    );

    test('maps a Failure to an AppError on Left', () async {
      when(() => dataSource.getPharmasyData()).thenAnswer(
        (_) async => const Left(Failure(statusCode: 401, message: 'auth')),
      );

      final result = await repository.getPharmacyData();

      result.fold((error) {
        expect(error.statusCode, 401);
        expect(error.message, 'auth');
      }, (_) => fail('expected Left'));
    });
  });

  group('verifyPharmacy', () {
    test('forwards the id and returns Right(unit)', () async {
      when(
        () => dataSource.verifyPharmacy('p1'),
      ).thenAnswer((_) async => const Right(unit));

      final result = await repository.verifyPharmacy('p1');

      expect(result.isRight(), isTrue);
      verify(() => dataSource.verifyPharmacy('p1')).called(1);
    });

    test('maps a Failure to an AppError on Left', () async {
      when(() => dataSource.verifyPharmacy('p1')).thenAnswer(
        (_) async => const Left(Failure(statusCode: 200, message: 'refused')),
      );

      final result = await repository.verifyPharmacy('p1');

      result.fold(
        (error) => expect(error.message, 'refused'),
        (_) => fail('expected Left'),
      );
    });
  });

  group('unverifyPharmacy', () {
    test('forwards the id and returns Right(unit)', () async {
      when(
        () => dataSource.unverifyPharmacy('p1'),
      ).thenAnswer((_) async => const Right(unit));

      final result = await repository.unverifyPharmacy('p1');

      expect(result.isRight(), isTrue);
      verify(() => dataSource.unverifyPharmacy('p1')).called(1);
    });

    test('maps a Failure to an AppError on Left', () async {
      when(
        () => dataSource.unverifyPharmacy('p1'),
      ).thenAnswer((_) async => const Left(Failure(isNetwork: true)));

      final result = await repository.unverifyPharmacy('p1');

      result.fold(
        (error) => expect(error.isNetwork, isTrue),
        (_) => fail('expected Left'),
      );
    });
  });
}
