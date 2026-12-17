/// Unit tests for [GetDoctorsUseCase]: blocked doctors are hidden, errors are
/// passed through.
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pharmacy_app/features/home/domain/entities/doctor_entity.dart';
import 'package:pharmacy_app/features/home/domain/usecases/get_doctors_usecase.dart';
import 'package:pharmacy_app/shared/domain/entities/app_error.dart';

import '../../../../helpers/fixtures/home_fixtures.dart';
import '../../../../helpers/mocks/home_data_mocks.dart';

void main() {
  late MockDoctorRepository repository;
  late GetDoctorsUseCase useCase;

  setUp(() {
    repository = MockDoctorRepository();
    useCase = GetDoctorsUseCase(repository);
  });

  test('removes blocked doctors and keeps the rest in order', () async {
    when(() => repository.getDoctors()).thenAnswer(
      (_) async => const Right([
        HomeFixtures.activeDoctor,
        HomeFixtures.blockedDoctor,
        HomeFixtures.doctor,
      ]),
    );

    final result = await useCase();

    final doctors = result.getOrElse((_) => throw StateError('expected Right'));
    expect(doctors.map((d) => d.id), ['doc-active', HomeFixtures.doctorId]);
    expect(doctors.any((d) => d.isBlocked), isFalse);
  });

  test('hides blocked doctors regardless of the status casing', () async {
    when(() => repository.getDoctors()).thenAnswer(
      (_) async => const Right([
        DoctorEntity(id: '1', status: 'blocked'),
        DoctorEntity(id: '2', status: 'BLOCKED'),
        DoctorEntity(id: '3', status: 'Blocked'),
        DoctorEntity(id: '4', status: '0'),
        DoctorEntity(id: '5'),
      ]),
    );

    final result = await useCase();

    expect(result.getOrElse((_) => throw StateError('x')).map((d) => d.id), [
      '4',
      '5',
    ]);
  });

  test('returns an empty list when every doctor is blocked', () async {
    when(
      () => repository.getDoctors(),
    ).thenAnswer((_) async => const Right([HomeFixtures.blockedDoctor]));

    final result = await useCase();

    expect(result.getOrElse((_) => throw StateError('x')), isEmpty);
  });

  test('returns an empty list when the repository returns none', () async {
    when(
      () => repository.getDoctors(),
    ).thenAnswer((_) async => const Right(<DoctorEntity>[]));

    final result = await useCase();

    expect(result.getOrElse((_) => throw StateError('x')), isEmpty);
  });

  test('propagates the repository error unchanged', () async {
    const error = AppError(statusCode: 500, message: 'down');
    when(
      () => repository.getDoctors(),
    ).thenAnswer((_) async => const Left(error));

    final result = await useCase();

    result.fold((e) {
      expect(identical(e, error), isTrue);
    }, (_) => fail('expected Left'));
    verify(() => repository.getDoctors()).called(1);
  });
}
