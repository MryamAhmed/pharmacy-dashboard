// Flutter imports:
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

// Package imports:
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

// Project imports:
import 'package:pharmacy_app/features/home/domain/usecases/block_doctor_usecase.dart';
import 'package:pharmacy_app/features/home/domain/usecases/delete_rate_usecase.dart';
import 'package:pharmacy_app/features/home/domain/usecases/get_doctors_usecase.dart';
import 'package:pharmacy_app/features/home/domain/usecases/get_home_summary_usecase.dart';
import 'package:pharmacy_app/features/home/domain/usecases/get_rates_usecase.dart';
import 'package:pharmacy_app/features/home/domain/usecases/get_recent_activities_usecase.dart';
import 'package:pharmacy_app/features/home/domain/usecases/pharmacy_use_case.dart';
import 'package:pharmacy_app/features/home/domain/usecases/unverify_pharmacy_usecase.dart';
import 'package:pharmacy_app/features/home/domain/usecases/verify_pharmacy_usecase.dart';
import 'package:pharmacy_app/features/home/presentation/doctors_tab/doctor_details/cubit/doctor_details_cubit.dart';
import 'package:pharmacy_app/features/home/presentation/doctors_tab/doctor_details/cubit/doctor_details_state.dart';
import 'package:pharmacy_app/features/home/presentation/doctors_tab/doctors/cubit/doctors_cubit.dart';
import 'package:pharmacy_app/features/home/presentation/doctors_tab/doctors/cubit/doctors_state.dart';
import 'package:pharmacy_app/features/home/presentation/home_tab/cubit/home_tab_cubit.dart';
import 'package:pharmacy_app/features/home/presentation/home_tab/cubit/home_tab_state.dart';
import 'package:pharmacy_app/features/home/presentation/pharmacy_management_tab/pharmacy_details/cubit/pharmacy_datails_cubit.dart';
import 'package:pharmacy_app/features/home/presentation/pharmacy_management_tab/pharmacy_details/cubit/pharmacy_details_states.dart';
import 'package:pharmacy_app/features/home/presentation/pharmacy_management_tab/pharmcy/cubit/pharmacy_cubit.dart';
import 'package:pharmacy_app/features/home/presentation/pharmacy_management_tab/pharmcy/cubit/pharmacy_states.dart';
import 'package:pharmacy_app/features/home/presentation/rate_modules_tab/rate/cubit/rate_cubit.dart';
import 'package:pharmacy_app/features/home/presentation/rate_modules_tab/rate/cubit/rate_state.dart';
import 'package:pharmacy_app/features/home/presentation/rate_modules_tab/rate_details/presentation/rate_details/cubit/rate_details_cubit.dart';
import 'package:pharmacy_app/features/home/presentation/rate_modules_tab/rate_details/presentation/rate_details/cubit/rate_details_state.dart';
import 'package:pharmacy_app/shared/presentation/cubit/general_cubit.dart';
import 'package:pharmacy_app/shared/presentation/cubit/general_state.dart';

import 'package:pharmacy_app/shared/presentation/widgets/app_text.dart';

import '../test_host.dart';

/// Mocks used by the home PRESENTATION tests: the use cases the home cubits
/// depend on, the router they navigate with, and mock cubits for widget
/// tests (provided through `BlocProvider.value`).

// ---------- Use cases ----------

/// Stand-in for [GetHomeSummaryUseCase].
class MockGetHomeSummaryUseCase extends Mock implements GetHomeSummaryUseCase {}

/// Stand-in for [GetRecentActivitiesUseCase].
class MockGetRecentActivitiesUseCase extends Mock
    implements GetRecentActivitiesUseCase {}

/// Stand-in for [GetDoctorsUseCase].
class MockGetDoctorsUseCase extends Mock implements GetDoctorsUseCase {}

/// Stand-in for [BlockDoctorUseCase].
class MockBlockDoctorUseCase extends Mock implements BlockDoctorUseCase {}

/// Stand-in for [PharmacyUseCase] (the "get pharmacies" use case).
class MockPharmacyUseCase extends Mock implements PharmacyUseCase {}

/// Stand-in for [VerifyPharmacyUseCase].
class MockVerifyPharmacyUseCase extends Mock implements VerifyPharmacyUseCase {}

/// Stand-in for [UnverifyPharmacyUseCase].
class MockUnverifyPharmacyUseCase extends Mock
    implements UnverifyPharmacyUseCase {}

/// Stand-in for [GetRatesUseCase].
class MockGetRatesUseCase extends Mock implements GetRatesUseCase {}

/// Stand-in for [DeleteRateUseCase].
class MockDeleteRateUseCase extends Mock implements DeleteRateUseCase {}

// ---------- Router ----------

/// Stand-in for the app router; the cubits only call `pushNamed` and `pop`.
class MockHomeGoRouter extends Mock implements GoRouter {}

// ---------- Cubits (for widget tests) ----------

/// Mock [HomeTabCubit] whose state is driven by `stubCubit`.
class MockHomeTabCubit extends MockCubit<HomeTabState>
    implements HomeTabCubit {}

/// Mock [DoctorsCubit].
class MockDoctorsCubit extends MockCubit<DoctorsState>
    implements DoctorsCubit {}

/// Mock [DoctorDetailsCubit].
class MockDoctorDetailsCubit extends MockCubit<DoctorDetailsState>
    implements DoctorDetailsCubit {}

/// Mock [PharmacyCubit].
class MockPharmacyCubit extends MockCubit<PharmacyState>
    implements PharmacyCubit {}

/// Mock [PharmacyDetailsCubit].
class MockPharmacyDetailsCubit extends MockCubit<PharmacyDetailsState>
    implements PharmacyDetailsCubit {}

/// Mock [RateCubit].
class MockRateCubit extends MockCubit<RateState> implements RateCubit {}

/// Mock [RateDetailsCubit].
class MockRateDetailsCubit extends MockCubit<RateDetailsState>
    implements RateDetailsCubit {}

/// Mock of the app-wide [GeneralCubit] with a real stream/state (a plain
/// `Mock` has no `stream`, which `context.select` needs).
class MockHomeGeneralCubit extends MockCubit<GeneralState>
    implements GeneralCubit {}

/// Gives [cubit] a fixed [state] (and an empty stream) — enough for screens
/// that only render the state. Pass [stream] to push further states later.
void stubCubit<S>(MockCubit<S> cubit, S state, {Stream<S>? stream}) {
  whenListen(cubit, stream ?? const Stream<Never>.empty(), initialState: state);
}

/// Wraps [child] in the app shell (`testHost`: l10n + ScreenUtil) with
/// [providers] (usually `BlocProvider<MockXCubit>.value`) above it.
Widget homeHost(Widget child, {List<BlocProvider> providers = const []}) =>
    testHost(
      providers.isEmpty
          ? child
          : MultiBlocProvider(providers: providers, child: child),
    );

/// Gives the test a tall 360x800 logical phone (1080x2400 @ 3x) so lists and
/// forms are not clipped; restored automatically when the test ends.
void useTallPhone(WidgetTester tester) {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
}

/// `flutter test` draws every glyph as a full-width square (the Ahem test
/// font), so dense cards report overflows a real device never has. Call this
/// from `setUpAll` to register the app's own DM Sans files under the
/// families the widgets resolve (`Roboto` is the default Android family
/// used by the test `MaterialApp`), giving realistic text widths.
Future<void> loadTestFonts() async {
  const files = [
    'assets/font/DMSans-Regular.ttf',
    'assets/font/DMSans-Medium.ttf',
    'assets/font/DMSans-SemiBold.ttf',
    'assets/font/DMSans-Bold.ttf',
  ];
  for (final family in const ['Roboto', 'DMSans']) {
    final loader = FontLoader(family);
    for (final file in files) {
      loader.addFont(rootBundle.load(file));
    }
    await loader.load();
  }
}

/// The text of the single `AppText` carrying [key] (a `TestKeys` constant,
/// or a composed string key such as `'<constant>_<id>'` — `Key(string)` and
/// `ValueKey(string)` are the same key).
String appTextOf(WidgetTester tester, String key) =>
    tester.widget<AppText>(find.byKey(Key(key))).text;
