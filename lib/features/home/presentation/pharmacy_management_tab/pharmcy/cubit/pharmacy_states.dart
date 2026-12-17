// Package imports:
import 'package:freezed_annotation/freezed_annotation.dart';

// Project imports:
import '../../../../../../core/enums/pharmacy_filter.dart';
import '../../../../../../shared/domain/entities/app_error.dart';
import '../../../../domain/entities/pharmacy_entity.dart';

part 'pharmacy_states.freezed.dart';

/// State for the Pharmacy Management tab: the pharmacy list, the selected
/// filter, and the status of a card's Verify action.
@freezed
abstract class PharmacyState with _$PharmacyState {
  const PharmacyState._();

  const factory PharmacyState({
    @Default(true) bool isLoading,

    /// True while a pull-to-refresh refetch runs — the content shimmers.
    @Default(false) bool isRefreshing,
    @Default([]) List<PharmacyEntity> pharmacies,
    @Default(PharmacyFilter.all) PharmacyFilter selectedFilter,

    /// Current search-box text; narrows the list by pharmacy or owner name.
    @Default('') String query,

    /// Error from loading the list.
    AppError? error,

    /// Id of the pharmacy whose Verify request is in flight — only that
    /// card's button shows a loader.
    String? verifyingId,

    /// Error from a Verify tap — shown in a SnackBar, kept separate from
    /// [error] so a failed verify doesn't replace the whole list.
    AppError? actionError,

    /// Ids verified from a card in this session. Their button shows the
    /// done mark right away, even if the refetched status uses a word
    /// [PharmacyEntity.isVerified] doesn't know.
    @Default(<String>{}) Set<String> verifiedIds,
  }) = _PharmacyState;

  /// Pharmacies under the selected chip whose pharmacy or owner name contains
  /// [query] (case-insensitive). The API has no search parameter, so both
  /// filters run on the loaded list.
  List<PharmacyEntity> get filteredPharmacy {
    final q = query.trim().toLowerCase();
    return pharmacies.where((p) {
      if (!selectedFilter.matches(p.status)) return false;
      if (q.isEmpty) return true;
      return (p.pharmacyName ?? '').toLowerCase().contains(q) ||
          (p.ownerName ?? '').toLowerCase().contains(q);
    }).toList();
  }

  /// True when [pharmacy]'s Verify button should show the done mark.
  bool isDone(PharmacyEntity pharmacy) =>
      pharmacy.isVerified || verifiedIds.contains(pharmacy.id);
}
