// Project imports:
import '../../../../core/constants/api_param_constatnts.dart';
import '../../domain/entities/home_summary_entity.dart';

/// Data-layer shape of `GET Dashboard/stats` → `data`.
class DataHomeSummaryModel {
  const DataHomeSummaryModel({
    required this.totalDoctors,
    required this.totalPharmacies,
    required this.totalActiveJobs,
    required this.totalApplications,
    required this.totalReviews,
    required this.totalClosedJobs,
    required this.totalApprovedApplications,
  });
  final int totalDoctors;
  final int totalPharmacies;
  final int totalActiveJobs;
  final int totalApplications;
  final int totalReviews;
  final int totalClosedJobs;
  final int totalApprovedApplications;

  /// Every counter goes through [_count]: assigning a missing key (null) or
  /// a decimal straight to `int` throws, which would fail the whole
  /// dashboard — the closed-jobs / approved-applications keys aren't
  /// confirmed yet, so they must be allowed to be absent.
  factory DataHomeSummaryModel.fromJson(Map<String, dynamic> json) =>
      DataHomeSummaryModel(
        totalDoctors: _count(json[ApiParamConstants.totalDoctors]),
        totalPharmacies: _count(json[ApiParamConstants.totalPharmacies]),
        totalActiveJobs: _count(json[ApiParamConstants.totalActiveJobs]),
        totalApplications: _count(json[ApiParamConstants.totalApplications]),
        totalReviews: _count(json[ApiParamConstants.totalReviews]),
        totalClosedJobs: _count(json[ApiParamConstants.totalClosedJobs]),
        totalApprovedApplications: _count(
          json[ApiParamConstants.totalApprovedApplications],
        ),
      );

  /// Any number → int; missing or non-numeric → 0.
  static int _count(dynamic value) => value is num ? value.toInt() : 0;

  HomeSummaryEntity toDomain() => HomeSummaryEntity(
    totalDoctors: totalDoctors,
    totalPharmacies: totalPharmacies,
    totalActiveJobs: totalActiveJobs,
    totalApplications: totalApplications,
    totalReviews: totalReviews,
    totalClosedJobs: totalClosedJobs,
    totalApprovedApplications: totalApprovedApplications,
  );
}
