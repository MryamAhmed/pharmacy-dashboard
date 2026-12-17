// Package imports:
import 'package:mocktail/mocktail.dart';

// Project imports:
import 'package:pharmacy_app/features/auth/data/datasources/login_remote_data_source.dart';
import 'package:pharmacy_app/features/auth/domian/repositories/login_repository.dart';
import 'package:pharmacy_app/features/auth/domian/usecases/login_use_case.dart';

/// Mocks for the auth feature's layers.

/// Stand-in for the login data source (used by the repository tests).
class MockLoginRemoteDataSource extends Mock implements LoginRemoteDataSource {}

/// Stand-in for the login repository (used by the use case tests).
class MockLoginRepository extends Mock implements LoginRepository {}

/// Stand-in for the login use case (used by the cubit / screen tests).
class MockLoginUseCase extends Mock implements LoginUseCase {}
