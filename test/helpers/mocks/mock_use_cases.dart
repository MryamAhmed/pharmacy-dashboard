// Package imports:
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

// Project imports:
import 'package:pharmacy_app/features/home/domain/usecases/get_rates_usecase.dart';

/// Stand-in for [GetRatesUseCase] so Rate cubit tests never hit the network.
class MockGetRatesUseCase extends Mock implements GetRatesUseCase {}

/// Stand-in for the app router; cubits only call `pushNamed` on it.
class MockGoRouter extends Mock implements GoRouter {}
