import 'pharmacy_status.dart';

/// Filter chips on the Pharmacy Management tab: All, Pending, Approved and
/// Rejected/Blocked.
enum PharmacyFilter {
  all,
  pending,
  approved,
  rejected;

  /// The API words grouped under each chip. Verified and approved both mean
  /// approved; rejected, unverified, blocked and suspended all mean the
  /// pharmacy was turned down or stopped. [all] has none: it matches every
  /// pharmacy (see [matches]).
  List<PharmacyStatus> get statuses => switch (this) {
    PharmacyFilter.all => const [],
    PharmacyFilter.pending => const [PharmacyStatus.pending],
    PharmacyFilter.approved => const [
      PharmacyStatus.verified,
      PharmacyStatus.approved,
    ],
    PharmacyFilter.rejected => const [
      PharmacyStatus.rejected,
      PharmacyStatus.unverified,
      PharmacyStatus.blocked,
      PharmacyStatus.suspended,
    ],
  };

  /// True when the pharmacy's raw API [status] belongs under this chip
  /// (case-insensitive). [all] matches everything, even a null status.
  bool matches(String? status) =>
      this == PharmacyFilter.all || PharmacyStatus.isAnyOf(status, statuses);
}
