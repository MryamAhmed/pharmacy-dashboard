// Package imports:
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:injectable/injectable.dart';

// Project imports:
import '../../../../../../core/enums/rate_rating_filter.dart';
import '../../../../../../core/router/app_routes.dart';
import '../../../../domain/entities/rate_entity.dart';
import '../../../../domain/usecases/get_rates_usecase.dart';
import 'rate_state.dart';

/// Drives the Rate tab. Loads the (currently dummy) pending ratings from
/// [GetRatesUseCase] the first time the tab is opened ([load]).
@injectable
class RateCubit extends Cubit<RateState> {
  RateCubit(this._getRatesUseCase, this._goRouter) : super(const RateState());

  final GetRatesUseCase _getRatesUseCase;
  final GoRouter _goRouter;

  /// Set once [load] has run, so revisiting the tab never refetches.
  bool _started = false;

  /// Loads this tab's data the first time its tab is opened. The shell calls
  /// it on first visit, so no API runs until the user actually needs it.
  Future<void> load() async {
    if (_started) return;
    _started = true;
    await _load();
  }

  /// Pull-to-refresh: refetches without resetting `isLoading`, so the current
  /// content stays on screen (no skeleton flash) until the new data arrives.
  Future<void> refresh() async {
    // Shimmer the current content while the request runs.
    emit(state.copyWith(isRefreshing: true));
    await _load();
    if (isClosed) return;
    emit(state.copyWith(isRefreshing: false));
  }

  Future<void> _load() async {
    final result = await _getRatesUseCase();
    if (isClosed) return;
    result.fold(
      (error) => emit(state.copyWith(isLoading: false, error: error)),
      (rates) =>
          emit(state.copyWith(isLoading: false, rates: rates, error: null)),
    );
  }

  /// Switches the star-rating bucket highlighted in the tab row.
  void selectFilter(RateRatingFilter filter) =>
      emit(state.copyWith(selectedFilter: filter));

  /// Opens the rate-details screen for a tapped review card.
  ///
  /// The details screen pops with `true` after a successful delete — in that
  /// case the review is removed from the list locally (no refetch needed).
  Future<void> openRateDetails(RateEntity rate) async {
    final deleted = await _goRouter.pushNamed<bool>(
      AppRouteNames.rateDetails,
      extra: rate,
    );
    if (isClosed || deleted != true) return;
    emit(
      state.copyWith(rates: state.rates.where((r) => r.id != rate.id).toList()),
    );
  }
}
