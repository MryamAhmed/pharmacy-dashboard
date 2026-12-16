/// Home tab dashboard counters from `GET Dashboard/stats`.
class HomeSummaryEntity {
  const HomeSummaryEntity({
    this.totalDoctors = 0,
    this.totalPharmacies = 0,
    this.totalActiveJobs = 0,
    this.totalApplications = 0,
    this.totalReviews = 0,
    this.totalClosedJobs = 0,
    this.totalApprovedApplications = 0,
  });
  final int totalDoctors;
  final int totalPharmacies;
  final int totalActiveJobs;
  final int totalApplications;
  final int totalReviews;

  /// Not in the stats response seen so far — 0 until the API sends it.
  final int totalClosedJobs;

  /// Not in the stats response seen so far — 0 until the API sends it.
  final int totalApprovedApplications;
}
