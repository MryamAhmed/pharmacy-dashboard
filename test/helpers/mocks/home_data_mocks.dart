// Package imports:
import 'package:mocktail/mocktail.dart';

// Project imports:
import 'package:pharmacy_app/features/home/data/datasources/doctor_remote_data_source.dart';
import 'package:pharmacy_app/features/home/data/datasources/home_remote_data_source.dart';
import 'package:pharmacy_app/features/home/data/datasources/pharmasy_remote_data_source.dart';
import 'package:pharmacy_app/features/home/data/datasources/rate_remote_data_source.dart';
import 'package:pharmacy_app/features/home/domain/repositories/doctor_repository.dart';
import 'package:pharmacy_app/features/home/domain/repositories/home_repository.dart';
import 'package:pharmacy_app/features/home/domain/repositories/pharmacy_repo.dart';
import 'package:pharmacy_app/features/home/domain/repositories/rate_repository.dart';
import 'package:pharmacy_app/shared/data/network/dio_client_service.dart';

/// Stand-in for the shared HTTP client so data sources never touch the network.
class MockDioClientService extends Mock implements DioClientService {}

/// Stand-in for [HomeRemoteDataSource] (stats + recent activity).
class MockHomeRemoteDataSource extends Mock implements HomeRemoteDataSource {}

/// Stand-in for [DoctorRemoteDataSource] (doctors list + block).
class MockDoctorRemoteDataSource extends Mock
    implements DoctorRemoteDataSource {}

/// Stand-in for [RateRemoteDataSource] (reviews list + delete).
class MockRateRemoteDataSource extends Mock implements RateRemoteDataSource {}

/// Stand-in for [PharmasyRemoteDataSource] (pharmacies + verify / unverify).
class MockPharmasyRemoteDataSource extends Mock
    implements PharmasyRemoteDataSource {}

/// Stand-in for [HomeRepository].
class MockHomeRepository extends Mock implements HomeRepository {}

/// Stand-in for [DoctorRepository].
class MockDoctorRepository extends Mock implements DoctorRepository {}

/// Stand-in for [RateRepository].
class MockRateRepository extends Mock implements RateRepository {}

/// Stand-in for [PharmacyRepository].
class MockPharmacyRepository extends Mock implements PharmacyRepository {}
