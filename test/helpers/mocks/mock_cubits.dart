// Package imports:
import 'package:mocktail/mocktail.dart';

// Project imports:
import 'package:pharmacy_app/shared/presentation/cubit/general_cubit.dart';

/// Stand-in for the app-wide [GeneralCubit] in widget/cubit tests, so tests
/// never build the real one (it needs storage and the Dio client).

class MockGeneralCubit extends Mock implements GeneralCubit {}
