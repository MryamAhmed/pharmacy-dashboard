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

  /// Lowercases [status] and drops spaces, `_` and `-`, so "Not Verified",
  /// "not_verified" and "NotVerified" all compare equal.
  static String? normalize(String? status) =>
      status?.toLowerCase().replaceAll(RegExp(r'[\s_\-]'), '');

  /// True when [status] (raw API text, any case) is one of [statuses].
  static bool isAnyOf(String? status, List<PharmacyStatus> statuses) {
    final normalized = normalize(status);
    return statuses.any((s) => s.name == normalized);
  }
}
