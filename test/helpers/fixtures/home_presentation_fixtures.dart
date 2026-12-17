// Project imports:
import 'package:pharmacy_app/features/home/domain/entities/doctor_entity.dart';
import 'package:pharmacy_app/features/home/domain/entities/home_summary_entity.dart';
import 'package:pharmacy_app/features/home/domain/entities/pharmacy_entity.dart';
import 'package:pharmacy_app/features/home/domain/entities/rate_entity.dart';
import 'package:pharmacy_app/features/home/domain/entities/recent_activity_entity.dart';
import 'package:pharmacy_app/shared/domain/entities/app_error.dart';

/// Domain entities used by the home PRESENTATION tests. Everything is built
/// directly from the entity constructors (no JSON, no data layer).
///
/// [PharmacyEntity] is mutable, so pharmacies are factory methods — every
/// call returns a fresh instance a test can safely mutate.
class HomePresentationFixtures {
  HomePresentationFixtures._();

  // ---------- Errors ----------

  /// A generic backend failure with a readable message.
  static const AppError error = AppError(message: 'Server exploded');

  /// A second, distinct error instance (errors compare by identity, so a
  /// repeated failure is a *different* object).
  static const AppError otherError = AppError(message: 'Another failure');

  /// A connectivity failure (localized to the network message).
  static const AppError networkError = AppError(isNetwork: true);

  // ---------- Pharmacies ----------

  /// A pending pharmacy with every list/detail field filled.
  static PharmacyEntity pharmacy({
    String? id = 'p1',
    String? name = 'Al Shifa Pharmacy',
    String? owner = 'Hassan Ali',
    String? address = '12 Nile Street, Cairo',
    String? status = 'Pending',
    String? logo,
    String? taxCard,
    String? ownerNationalId,
  }) => PharmacyEntity(
    id: id,
    pharmacyName: name,
    pharmacyPhoneNumber: '0100000001',
    website: 'https://alshifa.example',
    logo: logo,
    taxCard: taxCard,
    status: status,
    address: address,
    industry: 'Retail',
    ownerName: owner,
    ownerPhoneNumber: '0100000002',
    ownerUniversity: 'Cairo University',
    ownerFaculty: 'Pharmacy',
    ownerSpecification: 'Clinical',
    ownerDateOfBirth: '1990-05-17',
    ownerGender: 'male',
    ownerNationalId: ownerNationalId,
  );

  /// Three pharmacies, one per status bucket: Pending, Approved, Rejected.
  static List<PharmacyEntity> get pharmacies => [
    pharmacy(
      id: 'p1',
      name: 'Yara Pharmacy',
      owner: 'Hassan',
      status: 'Pending',
    ),
    pharmacy(
      id: 'p2',
      name: 'Egy Pharmacy',
      owner: 'Yara M',
      status: 'Approved',
    ),
    pharmacy(id: 'p3', name: 'Test Pharmacy', owner: 'Aya', status: 'Rejected'),
  ];

  // ---------- Doctors ----------

  /// A doctor with every About-tab field and two reviews.
  static DoctorEntity doctor({
    String? id = 'd1',
    String? username = 'Maryam Ahmed',
    String? city = 'Giza',
    String? status = '0',
    List<RateEntity>? ratings,
  }) => DoctorEntity(
    id: id,
    username: username,
    phoneNumber: '0111111111',
    idNumber: '29001010101010',
    dateOfBirth: '1992-03-04',
    gender: 'female',
    nationality: 'Egyptian',
    city: city,
    preferredWorkArea: 'Cairo',
    status: status,
    education: 'BSc Pharmacy',
    languages: const ['Arabic', 'English'],
    workExperience: const ['Pharmacist at Nile Pharmacy', 'Intern at Care'],
    skills: const ['Dispensing', 'Inventory'],
    ratings: ratings ?? [rate(id: 'r1'), rate(id: 'r2', rate: 3)],
  );

  /// Three doctors for the Users list.
  static List<DoctorEntity> get doctors => [
    doctor(id: 'd1', username: 'Maryam Ahmed', city: 'Giza'),
    doctor(id: 'd2', username: 'Aya Hassan', city: 'Cairo'),
    doctor(id: 'd3', username: 'Omar Khaled', city: null),
  ];

  // ---------- Rates ----------

  /// A pending review. [createdAt] defaults to ~3 hours ago so the relative
  /// time label is stable ("3 h ago").
  static RateEntity rate({
    String? id = 'r1',
    int? rate = 4,
    String? reviewer = 'Sara Reviewer',
    String? reviewee = 'Dr Maryam',
    String? comment = 'Great and punctual pharmacist',
    String? createdAt,
    String? exp = '5 years',
    String? address = 'Maadi',
    String? position = 'Branch manager',
  }) => RateEntity(
    id: id,
    comment: comment,
    profilePicture: null,
    reviewerName: reviewer,
    reviewerPosition: position,
    reviewerId: 'u-$id',
    rate: rate,
    revieweeId: 'e-$id',
    revieweeName: reviewee,
    revieweeAddress: address,
    exp: exp,
    createdAt:
        createdAt ??
        DateTime.now()
            .subtract(const Duration(hours: 3, minutes: 5))
            .toIso8601String(),
  );

  /// Reviews covering every star bucket: 5, 4, 3, 2, 1.
  static List<RateEntity> get rates => [
    rate(id: 'r5', rate: 5),
    rate(id: 'r4', rate: 4),
    rate(id: 'r3', rate: 3),
    rate(id: 'r2', rate: 2),
    rate(id: 'r1', rate: 1),
  ];

  // ---------- Home tab ----------

  /// Dashboard counters with a distinct value per card.
  static const HomeSummaryEntity summary = HomeSummaryEntity(
    totalDoctors: 11,
    totalPharmacies: 22,
    totalActiveJobs: 33,
    totalApplications: 44,
    totalReviews: 55,
    totalClosedJobs: 66,
    totalApprovedApplications: 77,
  );

  /// A different set of counters, for "refresh returned new data" tests.
  static const HomeSummaryEntity updatedSummary = HomeSummaryEntity(
    totalDoctors: 12,
    totalPharmacies: 23,
  );

  /// One activity of each kind the Home tab words differently.
  static List<RecentActivityEntity> get activities => [
    RecentActivityEntity(
      userName: 'Aya',
      activityType: 'Registered',
      createdAt: DateTime.now()
          .subtract(const Duration(hours: 3, minutes: 5))
          .toIso8601String(),
    ),
    RecentActivityEntity(
      userName: 'Nile Pharmacy',
      activityType: 'JobPosted',
      createdAt: DateTime.now()
          .subtract(const Duration(minutes: 20))
          .toIso8601String(),
    ),
    const RecentActivityEntity(
      userName: 'Care Pharmacy',
      activityType: 'JobClosed',
    ),
    const RecentActivityEntity(userName: 'Omar', activityType: 'SomethingNew'),
  ];
}
