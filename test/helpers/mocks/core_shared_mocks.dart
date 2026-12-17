// Package imports:
import 'package:bloc_test/bloc_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

// Project imports:
import 'package:pharmacy_app/core/utils/locale_storage_util.dart';
import 'package:pharmacy_app/core/utils/secure_storage_util.dart';
import 'package:pharmacy_app/features/splash/presentation/cubit/splash_cubit.dart';
import 'package:pharmacy_app/features/splash/presentation/cubit/splash_state.dart';
import 'package:pharmacy_app/shared/data/network/dio_client_service.dart';

/// Mocks for the `core` + `shared` test areas (kept separate from the other
/// helper files so parallel test authors never edit the same file).

/// Stand-in for the app's Dio wrapper — no real network in unit tests.
class MockDioClientService extends Mock implements DioClientService {}

/// Stand-in for the secure (token / credentials) storage wrapper.
class MockSecureStorageUtil extends Mock implements SecureStorageUtil {}

/// Stand-in for the locale / theme-mode preference storage.
class MockLocaleStorageUtil extends Mock implements LocaleStorageUtil {}

/// Stand-in for [GoRouter]; cubits only call navigation methods on it.
class MockAppRouter extends Mock implements GoRouter {}

/// Stand-in for [SplashCubit] in the splash screen widget test.
class MockSplashCubit extends MockCubit<SplashState> implements SplashCubit {}
