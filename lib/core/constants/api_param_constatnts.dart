class ApiParamConstants {
  static const String token = 'token';

  /// Query param for `Dashboard/verify` and `Dashboard/unverify`.
  static const String pharmacyId = 'pharmacyId';
  static const String username = 'username';
  static const String email = 'email';
  static const String roles = 'roles';
  static const String expiresOn = 'expiresOn';
  static const String totalDoctors = 'totalDoctors';
  static const String totalPharmacies = 'totalPharmacies';
  static const String totalActiveJobs = 'totalActiveJobs';
  static const String totalApplications = 'totalApplications';
  static const String totalReviews = 'totalReviews';

  /// NOT seen in the `Dashboard/stats` response yet — assumed names. A
  /// missing key shows 0 instead of failing the dashboard.
  static const String totalClosedJobs = 'totalClosedJobs';
  static const String totalApprovedApplications = 'totalApprovedApplications';

  // ---------- Recent activity (GET Dashboard/GetRecent) ----------
  // Item shape unknown (sample `data` was []) — these are the keys tried.
  static const String message = 'message';
  static const String title = 'title';
  static const String description = 'description';
  static const String date = 'date';
  //id
  static const String id = 'id';
  static const String comment = 'comment';
  static const String profilePicture = 'profilePicture';
  static const String reviewerName = 'reviewerName';
  static const String reviewerPosition = 'reviewerPosition';
  static const String rate = 'rate';
  static const String reviewerId = 'reviewerId';
  static const String revieweeId = 'revieweeId';
  static const String revieweeName = 'revieweeName';
  static const String createdAt = 'createdAt';
  // GET Dashboard/GetRecent item keys.
  static const String createdDate = 'createdDate';
  static const String activityType = 'activityType';
  static const String userName = 'userName';
  static const String exp = 'exp';
  static const String revieweeAddress = 'revieweeAddress';

  // ---------- Doctors (GET Dashboard/Doctors, PUT Dashboard/block) ----------
  static const String doctorId = 'doctorId';
  static const String doctor = 'doctor';
  static const String userId = 'userId';
  static const String nationality = 'nationality';
  static const String dateOfBirth = 'dateOfBirth';
  static const String gender = 'gender';
  static const String idNumber = 'idNumber';
  static const String phoneNumber = 'phoneNumber';
  static const String city = 'city';
  static const String preferredWorkArea = 'preferredWorkArea';
  static const String status = 'status';
  static const String languages = 'languages';
  static const String education = 'education';
  static const String workExperience = 'workExperience';
  static const String skills = 'skills';
  static const String certificates = 'certificates';

  /// Ratings list inside a `Dashboard/Doctors` item. NOT confirmed — the
  /// sample response had no ratings field; `reviews` is tried as a fallback.
  static const String doctorRatings = 'ratings';
  static const String doctorReviews = 'reviews';

  // ---------- Pharmacy (GET Dashboard/pharmacies) ----------
  static const String website = 'website';
  static const String pharmacyName = 'pharmacyName';
  static const String pharmacyPhoneNumber = 'pharmacyPhoneNumber';
  static const String logo = 'logo';
  static const String taxCard = 'taxCard';
  static const String verificationStatus = 'verificationStatus';
  static const String pharmacyAddress = 'pharmacyAddress';
  static const String pharmacyIndustry = 'pharmacyIndustry';
  static const String pharmacyOwnerName = 'pharmacyOwnerName';
  static const String pharmacyOwnerPhoneNumber = 'pharmacyOwnerPhoneNumber';
  static const String ownerUniversity = 'ownerUniversity';
  static const String ownerFaculty = 'ownerFaculty';
  static const String ownerSpecification = 'ownerSpecification';
  static const String ownerDateOfBirth = 'ownerDateOfBirth';
  static const String ownerGender = 'ownerGender';
  // The API's key is `ownerIdNumber` (seen in the real response); the old
  // 'ownerNationalId' never existed, so the owner ID document never loaded.
  static const String ownerNationalId = 'ownerIdNumber';
}
