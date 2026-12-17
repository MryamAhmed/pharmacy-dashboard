/// Unit tests for [BlockDoctorUseCase] (mocked [DoctorRepository]).
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pharmacy_app/features/home/domain/usecases/block_doctor_usecase.dart';
import 'package:pharmacy_app/shared/domain/entities/app_error.dart';

import '../../../../helpers/mocks/home_data_mocks.dart';

void main() {
  late MockDoctorRepository repository;
  late BlockDoctorUseCase useCase;

  setUp(() {
    repository = MockDoctorRepository();
    useCase = BlockDoctorUseCase(repository);
  });

  test('forwards the doctor id and returns Right(unit)', () async {
    when(
      () => repository.blockDoctor('doc-1'),
    ).thenAnswer((_) async => const Right(unit));

    final result = await useCase('doc-1');

    expect(result.isRight(), isTrue);
    verify(() => repository.blockDoctor('doc-1')).called(1);
  });

  test('propagates the repository error', () async {
    const error = AppError(statusCode: 405, message: 'nope');
    when(
      () => repository.blockDoctor('doc-1'),
    ).thenAnswer((_) async => const Left(error));

    final result = await useCase('doc-1');

    result.fold((e) => expect(e, same(error)), (_) => fail('expected Left'));
  });
}
