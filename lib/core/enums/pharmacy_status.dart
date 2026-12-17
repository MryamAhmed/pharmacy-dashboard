/// Words the API can send in a pharmacy's `verificationStatus`, lowercased.
///
/// Only "Pending" has been seen from the server so far. The others are the
/// likely words after Verify (`Dashboard/verify`) or Reject
/// (`Dashboard/unverify`), so [PharmacyFilter] accepts all of them.
enum PharmacyStatus {
  pending,
  verified,
  approved,
  rejected,
  unverified,
  blocked,
  suspended;

  /// True when [status] (raw API text, any case) is one of [statuses].
  static bool isAnyOf(String? status, List<PharmacyStatus> statuses) {
    final normalized = status?.trim().toLowerCase();
    return statuses.any((s) => s.name == normalized);
  }
}
