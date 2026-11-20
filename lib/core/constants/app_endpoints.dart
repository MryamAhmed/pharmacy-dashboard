class AppEndPoints {
  static const String login = '/Auth/login';
  static const String homeSummary = '/Dashboard/stats';

  /// Home tab "Recent Activity" list.
  static const String recentActivities = '/Dashboard/GetRecent';
  static const String reviews = '/Dashboard/reviews';
  static const String pharmacies = '/Dashboard/pharmacies';

  /// Marks a pharmacy verified (`?pharmacyId=`) → `{ "data": true }`.
  static const String verifyPharmacy = '/Dashboard/verify';

  /// Removes a pharmacy's verification (`?pharmacyId=`) → `{ "data": false }`.
  static const String unverifyPharmacy = '/Dashboard/unverify';

  /// Doctors list; each item already holds the doctor's full details.
  static const String doctors = '/Dashboard/Doctors';

  /// Blocks a doctor (`?doctorId=`) — the Delete button on doctor details.
  static const String blockDoctor = '/Dashboard/block';

  /// DELETE — removes a single review by its id.
  static String deleteReview(String id) => '/Dashboard/review/$id';
}
