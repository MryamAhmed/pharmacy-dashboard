import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:injectable/injectable.dart';

import '../../../../../../core/constants/app_constants.dart';
import '../../../../../../core/enums/pharmacy_details_tab.dart';
import '../../../../../../core/router/app_routes.dart';
import '../../document_preview/document_preview_args.dart';
import '../../../../../../shared/domain/entities/app_error.dart';
import '../../../../domain/entities/pharmacy_entity.dart';
import '../../../../domain/usecases/unverify_pharmacy_usecase.dart';
import '../../../../domain/usecases/verify_pharmacy_usecase.dart';
import 'pharmacy_details_states.dart';

/// Drives the pharmacy details screen: the Pharmacy/Owner tab bar and the
/// Verify / Reject buttons.
///
/// Created per navigation: the `pharmacyDetails` route builds it with the
/// tapped [PharmacyEntity] (route `extra` → injectable `@factoryParam`), so
/// each opened pharmacy gets its own cubit holding that pharmacy's data.
@injectable
class PharmacyDetailsCubit extends Cubit<PharmacyDetailsState> {
  PharmacyDetailsCubit(
    @factoryParam PharmacyEntity pharmacy,
    this._verifyPharmacyUseCase,
    this._unverifyPharmacyUseCase,
    this._goRouter,
  ) : super(PharmacyDetailsState(pharmacy: pharmacy));

  final VerifyPharmacyUseCase _verifyPharmacyUseCase;
  final UnverifyPharmacyUseCase _unverifyPharmacyUseCase;
  final GoRouter _goRouter;

  /// Switches the visible section to [tab].
  void changeTab(PharmacyDetailsTab tab) {
    // Tapping the already-selected tab is a no-op. Bloc only de-duplicates
    // equal states after its first emit, so guard explicitly.
    if (tab == state.selectedTab) return;
    emit(state.copyWith(selectedTab: tab));
  }

  /// A document's "View" button → opens it in the preview screen.
  ///
  /// [source] is the document the backend sent for this pharmacy (a base64
  /// `data:` URI or a link — see `PharmacyEntity.taxCardDocument`). When the
  /// backend sent none, the row's View button is disabled and this is never
  /// called.
  void openDocument(String title, {required String source}) {
    _goRouter.pushNamed(
      AppRouteNames.documentPreview,
      extra: DocumentPreviewArgs(title: title, source: source),
    );
  }

  /// Verify button → `Dashboard/verify`. On success the button turns into
  /// the done mark for [AppConstants.pharmacyVerifyDoneDelay], then the
  /// screen pops with `true` so the list
  /// ([PharmacyCubit.openPharmacyDetails]) refetches.
  Future<void> verify() async {
    final id = state.pharmacy.id;
    // TEMP DEBUG: a null id means the tap returns without sending anything.
    debugPrint('[PharmacyDebug] details verify tapped: id=$id');
    if (state.isBusy || id == null) return;

    emit(state.copyWith(isVerifying: true, error: null));
    final result = await _verifyPharmacyUseCase(id);
    if (isClosed) return;

    // Awaited so verify() finishes only after the done-mark delay and pop.
    await result.fold<Future<void>>(
      (error) async {
        _logFailure('verify', error);
        emit(state.copyWith(isVerifying: false, error: error));
      },
      (_) async {
        // Show the done mark first; closing at once would hide it.
        emit(state.copyWith(isVerifying: false, isVerifyDone: true));
        await Future<void>.delayed(AppConstants.pharmacyVerifyDoneDelay);
        // The user may have left with the back button during the delay.
        if (!isClosed) _goRouter.pop(true);
      },
    );
  }

  /// Reject button → `Dashboard/unverify`. Same flow as [verify].
  Future<void> reject() async {
    final id = state.pharmacy.id;
    // TEMP DEBUG: a null id means the tap returns without sending anything.
    debugPrint('[PharmacyDebug] details reject tapped: id=$id');
    if (state.isBusy || id == null) return;

    emit(state.copyWith(isRejecting: true, error: null));
    final result = await _unverifyPharmacyUseCase(id);
    if (isClosed) return;

    result.fold(
      (error) {
        _logFailure('reject', error);
        emit(state.copyWith(isRejecting: false, error: error));
      },
      (_) {
        emit(state.copyWith(isRejecting: false));
        _goRouter.pop(true);
      },
    );
  }

  // TEMP DEBUG: prints why a verify/reject request failed.
  void _logFailure(String action, AppError error) => debugPrint(
    '[PharmacyDebug] details $action FAILED: status=${error.statusCode} '
    'code=${error.code} message=${error.message}',
  );
}
