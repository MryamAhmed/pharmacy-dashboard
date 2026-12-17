/// Unit tests for [DoctorRepositoryImpl] with a mocked data source.
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pharmacy_app/features/home/data/models/doctor_data_model.dart';
import 'package:pharmacy_app/features/home/data/repositories/doctor_repository_impl.dart';
import 'package:pharmacy_app/shared/data/models/failure.dart';

import '../../../../helpers/fixtures/home_fixtures.dart';
import '../../../../helpers/mocks/home_data_mocks.dart';

void main() {
  late MockDoctorRemoteDataSource dataSource;
  late DoctorRepositoryImpl repository;

  setUp(() {
    dataSource = MockDoctorRemoteDataSource();
    repository = DoctorRepositoryImpl(dataSource);
  });

  group('getDoctors', () {
    test(
      'maps models to DoctorEntity (blocked ones are NOT filtered)',
      () async {
        // Filtering blocked doctors is the use case's job, not the repository's.
        when(() => dataSource.getDoctors()).thenAnswer(
          (_) async => Right([
            DoctorDataModel.fromJson(HomeFixtures.doctorItemJson),
            DoctorDataModel.fromJson(
              HomeFixtures.doctorItemWithStatus('b', 'Blocked'),
            ),
          ]),
        );

        final result = await repository.getDoctors();

        final list = result.getOrElse(
          (_) => throw StateError('expected Right'),
        );
        expect(list, hasLength(2));
        expect(list.first.id, HomeFixtures.doctorId);
        expect(list.first.ratings, hasLength(1));
        expect(list.last.isBlocked, isTrue);
      },
    );

    test('maps a Failure to an AppError on Left', () async {
      when(() => dataSource.getDoctors()).thenAnswer(
        (_) async => const Left(Failure(statusCode: 500, message: 'oops')),
      );

      final result = await repository.getDoctors();

      result.fold((error) {
        expect(error.statusCode, 500);
        expect(error.message, 'oops');
      }, (_) => fail('expected Left'));
    });
  });

  group('blockDoctor', () {
    test('forwards the id and returns Right(unit)', () async {
      when(
        () => dataSource.blockDoctor('doc-1'),
      ).thenAnswer((_) async => const Right(unit));

      final result = await repository.blockDoctor('doc-1');

      expect(result, const Right<dynamic, Unit>(unit));
      verify(() => dataSource.blockDoctor('doc-1')).called(1);
    });

    test('maps a Failure to an AppError on Left', () async {
      when(
        () => dataSource.blockDoctor('doc-1'),
      ).thenAnswer((_) async => const Left(Failure(statusCode: 405)));

      final result = await repository.blockDoctor('doc-1');

      result.fold(
        (error) => expect(error.statusCode, 405),
        (_) => fail('expected Left'),
      );
    });
  });
}
