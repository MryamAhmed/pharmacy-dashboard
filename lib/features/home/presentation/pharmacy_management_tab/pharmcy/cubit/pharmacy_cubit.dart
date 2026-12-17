import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:injectable/injectable.dart';

import '../../../../../../core/enums/pharmacy_filter.dart';
import '../../../../../../core/router/app_routes.dart';
import '../../../../../../shared/domain/entities/app_error.dart';
import '../../../../domain/entities/pharmacy_entity.dart';
import '../../../../domain/usecases/pharmacy_use_case.dart';
import '../../../../domain/usecases/verify_pharmacy_usecase.dart';
import 'pharmacy_states.dart';

/// Drives the Pharmacy Management tab: loads the pharmacy list on first open ([load]), filters it,
/// verifies a pharmacy from its card, and opens the details screen.
@injectable
class PharmacyCubit extends Cubit<PharmacyState> {
  PharmacyCubit(
    this._getPharmaciesUseCase,
    this._verifyPharmacyUseCase,
    this._goRouter,
  ) : super(const PharmacyState());

  final PharmacyUseCase _getPharmaciesUseCase;
  final VerifyPharmacyUseCase _verifyPharmacyUseCase;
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

  /// Fetches the list. Also used to refresh after verify/unverify — it does
  /// not set `isLoading`, so a refresh updates the list without a spinner.
  ///
  /// [keepVerified] is true only for the refetch right after a Verify tap, so
  /// the card keeps its done mark. Every other load (first open, pull to
  /// refresh, returning from details) clears the locally-marked ids, so the
  /// server's status is the only truth — otherwise a pharmacy the server still
  /// reports as Pending kept its done mark until the app restarted.
  Future<void> _load({bool keepVerified = false}) async {
    try {
      final result = await _getPharmaciesUseCase.call();
      if (isClosed) return;
      result.fold(
        (error) => emit(state.copyWith(isLoading: false, error: error)),
        (pharmacies) {
          // TEMP DEBUG: the exact status words the API sends, to verify the
          // filter chips group them correctly.
          debugPrint(
            '[PharmacyDebug] statuses: '
            '${pharmacies.map((p) => p.status).toSet()}',
          );
          emit(
            state.copyWith(
              isLoading: false,
              pharmacies: pharmacies,
              verifiedIds: keepVerified ? state.verifiedIds : const <String>{},
              error: null,
            ),
          );
        },
      );
    } catch (e) {
      if (isClosed) return;
      emit(
        state.copyWith(
          isLoading: false,
          error: AppError(message: e.toString()),
        ),
      );
    }
  }

  /// Selects a filter chip. Also called by the home tab's "Verify
  /// Pharmacies" quick action to open the list on Pending.
  void selectFilter(PharmacyFilter filter) =>
      emit(state.copyWith(selectedFilter: filter));

  /// Search box changed — filters the loaded list by name.
  void search(String query) => emit(state.copyWith(query: query));

  /// Verify button on a pharmacy card.
  Future<void> verifyPharmacy(PharmacyEntity pharmacy) async {
    final id = pharmacy.id;
    // TEMP DEBUG: a null id means the tap returns without sending anything.
    debugPrint(
      '[PharmacyDebug] card verify tapped: id=$id busy=${state.verifyingId}',
    );
    // One verify at a time, and nothing to send without an id.
    if (state.verifyingId != null || id == null) return;

    // Clear the previous error so a repeated failure still reaches the
    // screen's listener.
    emit(state.copyWith(verifyingId: id, actionError: null));
    final result = await _verifyPharmacyUseCase(id);
    if (isClosed) return;

    await result.fold(
      (error) async {
        debugPrint(
          '[PharmacyDebug] card verify FAILED: status=${error.statusCode} '
          'code=${error.code} message=${error.message}',
        );
        emit(state.copyWith(verifyingId: null, actionError: error));
      },
      // Mark the id as done so the button switches to the done mark, then
      // refetch so the card holds the status the server now has.
      (_) async {
        emit(
          state.copyWith(
            verifyingId: null,
            verifiedIds: {...state.verifiedIds, id},
          ),
        );
        await _load(keepVerified: true);
      },
    );
  }

  /// Opens the details screen for a tapped card; the route creates a fresh
  /// [PharmacyDetailsCubit] from [pharmacy].
  ///
  /// The details screen pops with `true` after Verify/Reject succeeds, so the
  /// list is refetched to show the new status.
  Future<void> openPharmacyDetails(PharmacyEntity pharmacy) async {
    final changed = await _goRouter.pushNamed<bool>(
      AppRouteNames.pharmacyDetails,
      extra: pharmacy,
    );
    if (isClosed || changed != true) return;
    await _load();
  }
}
