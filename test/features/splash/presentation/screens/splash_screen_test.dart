/// Widget tests for [SplashScreen]: it draws the branded background + logo
/// and starts the cubit's splash timer exactly once.
library;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pharmacy_app/core/constants/test_keys.dart';
import 'package:pharmacy_app/features/splash/presentation/cubit/splash_cubit.dart';
import 'package:pharmacy_app/features/splash/presentation/cubit/splash_state.dart';
import 'package:pharmacy_app/features/splash/presentation/screens/splash_screen.dart';

import '../../../../helpers/mocks/core_shared_mocks.dart';
import '../../../../helpers/test_host.dart';

void main() {
  late MockSplashCubit cubit;

  setUp(() {
    cubit = MockSplashCubit();
    when(() => cubit.state).thenReturn(const SplashState());
    when(() => cubit.start()).thenReturn(null);
  });

  Future<void> pumpScreen(WidgetTester tester) => tester.pumpWidget(
    testHost(
      BlocProvider<SplashCubit>.value(
        value: cubit,
        child: const SplashScreen(key: Key(TestKeys.splashPage)),
      ),
    ),
  );

  testWidgets('shows the full-screen background and the centered logo', (
    tester,
  ) async {
    await pumpScreen(tester);

    expect(find.byKey(const Key(TestKeys.splashLogo)), findsOneWidget);
    // Background + logo.
    expect(find.byType(Image), findsNWidgets(2));
    // The logo is centered on the screen.
    final logoCenter = tester.getCenter(
      find.byKey(const Key(TestKeys.splashLogo)),
    );
    final screenCenter = tester.getCenter(find.byType(Stack).first);
    expect(logoCenter.dx, closeTo(screenCenter.dx, 1));
  });

  testWidgets('starts the splash timer once on first build', (tester) async {
    await pumpScreen(tester);
    verify(() => cubit.start()).called(1);
    clearInteractions(cubit);

    // A rebuild must not restart the timer (it lives in initState).
    await tester.pumpWidget(
      testHost(
        BlocProvider<SplashCubit>.value(
          value: cubit,
          child: const SplashScreen(key: Key(TestKeys.splashPage)),
        ),
      ),
    );
    await tester.pump();
    verifyNever(() => cubit.start());
    // The screen never decides navigation itself.
    verifyNever(() => cubit.checkToken());
  });
}
