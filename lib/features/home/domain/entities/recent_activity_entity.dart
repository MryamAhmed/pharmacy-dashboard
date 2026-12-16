/// One row of the Home tab's "Recent Activity" (`GET Dashboard/GetRecent`),
/// e.g. "Al Nil Pharmacy registered" · 3h.
class RecentActivityEntity {
  const RecentActivityEntity({required this.text, this.createdAt});

  /// The activity sentence shown in the row.
  final String text;

  /// Raw timestamp from the API, turned into "3h ago" by the widget.
  final String? createdAt;

  /// True for "X registered" activities (shown with the NEW icon in the
  /// design); everything else, e.g. "X posted a job", gets the pharmacy
  /// icon. The API sends no activity type yet, so the text decides — switch
  /// to a real type field once the backend adds one.
  bool get isRegistration => text.toLowerCase().contains('register');
}
