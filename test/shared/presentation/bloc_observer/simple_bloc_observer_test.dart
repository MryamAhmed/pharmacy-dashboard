/// [MyBlocObserver] must never throw or change cubit behaviour, in any flavor.
library;

import 'package:bloc/bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pharmacy_app/flavors.dart';
import 'package:pharmacy_app/shared/presentation/bloc_observer/simple_bloc_observer.dart';

class _CounterCubit extends Cubit<int> {
  _CounterCubit() : super(0);
  void increment() => emit(state + 1);
  void fail() => addError(StateError('boom'), StackTrace.current);
}

void main() {
  late BlocObserver previousObserver;
  late AppFlavor previousFlavor;

  setUp(() {
    previousObserver = Bloc.observer;
    previousFlavor = Flavor.appFlavor;
    Bloc.observer = MyBlocObserver();
  });

  tearDown(() {
    Bloc.observer = previousObserver;
    Flavor.appFlavor = previousFlavor;
  });

  for (final flavor in AppFlavor.values) {
    test('onChange / onError are safe in the ${flavor.name} flavor', () async {
      Flavor.appFlavor = flavor;
      final cubit = _CounterCubit();

      cubit.increment();
      expect(cubit.state, 1);

      // addError routes through the observer's onError, which must not throw.
      cubit.fail();
      expect(cubit.state, 1);
      await cubit.close();
    });
  }
}
