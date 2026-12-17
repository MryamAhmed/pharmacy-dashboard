/// Unit tests for [SplashCubit]: the 2s splash timer and the token-based
/// routing (home when a session is restored, login otherwise).
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pharmacy_app/core/router/app_routes.dart';
import 'package:pharmacy_app/features/splash/presentation/cubit/splash_cubit.dart';
import 'package:pharmacy_app/features/splash/presentation/cubit/splash_state.dart';

import '../../../../helpers/mocks/core_shared_mocks.dart';
import '../../../../helpers/mocks/mock_cubits.dart';

void main() {
  late MockAppRouter router;
  late MockGeneralCubit general;
  late SplashCubit cubit;

  setUp(() {
    router = MockAppRouter();
    general = MockGeneralCubit();
    cubit = SplashCubit(router, general);
  });

  test('initial state is the marker SplashState', () {
    expect(cubit.state, const SplashState());
    expect(const SplashState(), const SplashState());
  });

  group('checkToken', () {
    test('goes home when a stored session is restored', () async {
      when(() => general.restoreToken()).thenAnswer((_) async => true);

      cubit.checkToken();
      await pumpEventQueue();

      verify(() => router.goNamed(AppRouteNames.home)).called(1);
      verifyNever(() => router.goNamed(AppRouteNames.login));
    });

    test('goes to login when there is no stored session', () async {
      when(() => general.restoreToken()).thenAnswer((_) async => false);

      cubit.checkToken();
      await pumpEventQueue();

      verify(() => router.goNamed(AppRouteNames.login)).called(1);
      verifyNever(() => router.goNamed(AppRouteNames.home));
    });

    test('does not navigate if the cubit was closed meanwhile', () async {
      when(() => general.restoreToken()).thenAnswer((_) async => true);

      cubit.checkToken();
      await cubit.close(); // closed before restoreToken resolves
      await pumpEventQueue();

      verifyNever(() => router.goNamed(any()));
    });
  });

  // testWidgets gives a fake clock, so the 2s Timer can be advanced with pump.
  group('start (2 second splash delay)', () {
    testWidgets('checks the token only after 2 seconds', (tester) async {
      when(() => general.restoreToken()).thenAnswer((_) async => false);

      cubit.start();

      await tester.pump(const Duration(milliseconds: 1999));
      verifyNever(() => general.restoreToken());

      await tester.pump(const Duration(milliseconds: 1));
      await tester.pump(); // let the async checkToken finish
      verify(() => general.restoreToken()).called(1);
      verify(() => router.goNamed(AppRouteNames.login)).called(1);
    });

    testWidgets(
      'calling start twice restarts the timer instead of doubling it',
      (tester) async {
        when(() => general.restoreToken()).thenAnswer((_) async => true);

        cubit.start();
        await tester.pump(const Duration(seconds: 1));
        cubit.start(); // restart: the first timer is cancelled
        await tester.pump(const Duration(seconds: 2));
        await tester.pump();

        verify(() => general.restoreToken()).called(1);
        verify(() => router.goNamed(AppRouteNames.home)).called(1);
      },
    );

    testWidgets('closing the cubit cancels the pending timer', (tester) async {
      when(() => general.restoreToken()).thenAnswer((_) async => true);

      cubit.start();
      await cubit.close();
      await tester.pump(const Duration(seconds: 5));
      await tester.pump();

      verifyNever(() => general.restoreToken());
      verifyNever(() => router.goNamed(any()));
    });
  });
}
