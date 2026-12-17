// Package imports:
import 'package:dio/dio.dart';

// Project imports:
import 'package:pharmacy_app/core/constants/api_param_constatnts.dart';
import 'package:pharmacy_app/features/home/domain/entities/doctor_entity.dart';
import 'package:pharmacy_app/features/home/domain/entities/home_summary_entity.dart';
import 'package:pharmacy_app/features/home/domain/entities/pharmacy_entity.dart';
import 'package:pharmacy_app/features/home/domain/entities/rate_entity.dart';
import 'package:pharmacy_app/features/home/domain/entities/recent_activity_entity.dart';

/// Raw API payloads (built from [ApiParamConstants] keys) and pre-built domain
/// entities shared by the home feature's data / domain tests.
class HomeFixtures {
  HomeFixtures._();

  // ---------- Response helpers ----------

  /// Fake Dio response with the given [body] and [status].
  static Response<dynamic> response(dynamic body, {int status = 200}) =>
      Response(
        requestOptions: RequestOptions(path: '/x'),
        statusCode: status,
        data: body,
      );

  /// Standard `{ success: true, data: ... }` envelope.
  static Map<String, dynamic> envelope(dynamic data) => {
    'success': true,
    'data': data,
  };

  // ---------- Stats ----------

  static const totalDoctors = 12;
  static const totalPharmacies = 7;
  static const totalActiveJobs = 5;
  static const totalApplications = 40;
  static const totalApprovedApplications = 9;
  static const totalReviews = 21;
  static const totalClosedJobs = 3;

  static final Map<String, dynamic> statsJson = {
    ApiParamConstants.totalDoctors: totalDoctors,
    ApiParamConstants.totalPharmacies: totalPharmacies,
    ApiParamConstants.totalActiveJobs: totalActiveJobs,
    ApiParamConstants.totalApplications: totalApplications,
    ApiParamConstants.totalApprovedApplications: totalApprovedApplications,
    ApiParamConstants.totalReviews: totalReviews,
    ApiParamConstants.totalClosedJobs: totalClosedJobs,
  };

  static const homeSummary = HomeSummaryEntity(
    totalDoctors: totalDoctors,
    totalPharmacies: totalPharmacies,
    totalActiveJobs: totalActiveJobs,
    totalApplications: totalApplications,
    totalReviews: totalReviews,
    totalClosedJobs: totalClosedJobs,
    totalApprovedApplications: totalApprovedApplications,
  );

  // ---------- Recent activity ----------

  static final Map<String, dynamic> activityRegisteredJson = {
    ApiParamConstants.id: 'a1',
    ApiParamConstants.userId: 'u1',
    ApiParamConstants.userName: 'Aya',
    ApiParamConstants.activityType: 'Registered',
    ApiParamConstants.createdDate: '2026-05-01T10:00:00',
  };

  static final Map<String, dynamic> activityJobPostedJson = {
    ApiParamConstants.id: 'a2',
    ApiParamConstants.userId: 'u2',
    ApiParamConstants.userName: 'El Ezaby',
    ApiParamConstants.activityType: 'JobPosted',
    ApiParamConstants.createdDate: '2026-05-02T11:30:00',
  };

  static final Map<String, dynamic> activityJobClosedJson = {
    ApiParamConstants.id: 'a3',
    ApiParamConstants.userId: 'u3',
    ApiParamConstants.userName: 'Seif',
    ApiParamConstants.activityType: 'JobClosed',
    ApiParamConstants.createdDate: '2026-05-03T12:45:00',
  };

  static final List<Map<String, dynamic>> activitiesJson = [
    activityRegisteredJson,
    activityJobPostedJson,
    activityJobClosedJson,
  ];

  static const activityRegistered = RecentActivityEntity(
    userName: 'Aya',
    activityType: 'Registered',
    createdAt: '2026-05-01T10:00:00',
  );

  // ---------- Pharmacies ----------

  static const pharmacyId = '16108981-b7a6-4f6a-9617-c33d368ba1e7';

  static final Map<String, dynamic> pharmacyJson = {
    ApiParamConstants.id: pharmacyId,
    ApiParamConstants.website: 'https://yara.example',
    ApiParamConstants.pharmacyName: 'yara',
    ApiParamConstants.pharmacyPhoneNumber: '0100000000',
    ApiParamConstants.logo: 'data:image/png;base64,AAAA',
    ApiParamConstants.taxCard: 'data:image/png;base64,BBBB',
    ApiParamConstants.verificationStatus: 'Pending',
    ApiParamConstants.pharmacyAddress: 'Al Daqahliya, Shrbeen',
    ApiParamConstants.pharmacyIndustry: 'others',
    ApiParamConstants.pharmacyOwnerName: 'Yara Mohamed',
    ApiParamConstants.pharmacyOwnerPhoneNumber: '0111111111',
    ApiParamConstants.ownerUniversity: 'Mansoura',
    ApiParamConstants.ownerFaculty: 'Pharmacy',
    ApiParamConstants.ownerSpecification: 'Clinical',
    ApiParamConstants.ownerDateOfBirth: '1995-01-01',
    ApiParamConstants.ownerGender: 'female',
    // Real wire key is `ownerIdNumber` (see ApiParamConstants.ownerNationalId).
    ApiParamConstants.ownerNationalId: 'data:application/pdf;base64,CCCC',
  };

  static final PharmacyEntity pharmacy = PharmacyEntity(
    id: pharmacyId,
    pharmacyName: 'yara',
    pharmacyPhoneNumber: '0100000000',
    website: 'https://yara.example',
    logo: 'data:image/png;base64,AAAA',
    taxCard: 'data:image/png;base64,BBBB',
    status: 'Pending',
    address: 'Al Daqahliya, Shrbeen',
    industry: 'others',
    ownerName: 'Yara Mohamed',
    ownerPhoneNumber: '0111111111',
    ownerUniversity: 'Mansoura',
    ownerFaculty: 'Pharmacy',
    ownerSpecification: 'Clinical',
    ownerDateOfBirth: '1995-01-01',
    ownerGender: 'female',
    ownerNationalId: 'data:application/pdf;base64,CCCC',
  );

  // ---------- Reviews ----------

  static final Map<String, dynamic> rateJson = {
    ApiParamConstants.id: 'r1',
    ApiParamConstants.comment: 'Great work',
    ApiParamConstants.profilePicture: 'https://img.example/p.png',
    ApiParamConstants.reviewerName: 'Sara',
    ApiParamConstants.reviewerPosition: 'Manager',
    // The API sends the rating as a decimal.
    ApiParamConstants.rate: 4.0,
    ApiParamConstants.reviewerId: 'rv1',
    ApiParamConstants.revieweeId: 'rw1',
    ApiParamConstants.revieweeName: 'Dr. Omar',
    ApiParamConstants.revieweeAddress: 'Cairo',
    ApiParamConstants.exp: 'test',
    ApiParamConstants.createdAt: '2026-04-01T09:00:00',
  };

  static const rate = RateEntity(
    id: 'r1',
    comment: 'Great work',
    profilePicture: 'https://img.example/p.png',
    reviewerName: 'Sara',
    reviewerPosition: 'Manager',
    reviewerId: 'rv1',
    rate: 4,
    revieweeId: 'rw1',
    revieweeName: 'Dr. Omar',
    createdAt: '2026-04-01T09:00:00',
    revieweeAddress: 'Cairo',
    exp: 'test',
  );

  // ---------- Doctors ----------

  static const doctorId = 'doc-1';

  /// A full `Dashboard/Doctors` item: personal fields nested in `doctor`.
  static final Map<String, dynamic> doctorItemJson = {
    ApiParamConstants.doctor: {
      ApiParamConstants.userId: doctorId,
      ApiParamConstants.username: 'yara',
      ApiParamConstants.profilePicture: 'https://img.example/d.png',
      ApiParamConstants.phoneNumber: '0122222222',
      ApiParamConstants.idNumber: '29901010101010',
      ApiParamConstants.dateOfBirth: '1999-01-01',
      ApiParamConstants.gender: 'female',
      ApiParamConstants.nationality: 'Egyptian',
      ApiParamConstants.city: 'Cairo',
      ApiParamConstants.preferredWorkArea: 'Nasr City',
      ApiParamConstants.status: '0',
      ApiParamConstants.languages: ['Arabic', 'English'],
    },
    ApiParamConstants.education: 'Cairo University',
    ApiParamConstants.workExperience: [
      {'role': 'Manager', 'company': 'El Ezaby'},
    ],
    ApiParamConstants.skills: ['Dispensing', 'Inventory'],
    ApiParamConstants.certificates: null,
    ApiParamConstants.doctorRatings: [rateJson],
  };

  /// Builds a minimal doctor item with the given nested `status`.
  static Map<String, dynamic> doctorItemWithStatus(String id, String? status) =>
      {
        ApiParamConstants.doctor: {
          ApiParamConstants.userId: id,
          ApiParamConstants.username: 'doc-$id',
          ApiParamConstants.status: status,
        },
      };

  static const doctor = DoctorEntity(id: doctorId, username: 'yara');

  static const blockedDoctor = DoctorEntity(
    id: 'doc-blocked',
    username: 'gone',
    status: 'Blocked',
  );

  static const activeDoctor = DoctorEntity(
    id: 'doc-active',
    username: 'here',
    status: '0',
  );
}
