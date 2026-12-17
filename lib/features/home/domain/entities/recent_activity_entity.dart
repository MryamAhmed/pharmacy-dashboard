/// One row of the Home tab's "Recent Activity" (`GET Dashboard/GetRecent`),
/// e.g. "Aya registered" · 3 h ago.
class RecentActivityEntity {
  const RecentActivityEntity({
    required this.userName,
    required this.activityType,
    this.createdAt,
  });

  /// Name of the user who triggered the activity.
  final String userName;

  /// Raw API type: `Registered`, `JobPosted`, `JobClosed`, ...
  final String activityType;

  /// Raw timestamp from the API, turned into "3 h ago" by the widget.
  final String? createdAt;

  /// True for registration activities (shown with the NEW icon in the
  /// design); everything else gets the pharmacy icon.
  bool get isRegistration => activityType.toLowerCase() == 'registered';

  /// True when a manager posted a job.
  bool get isJobPosted => activityType.toLowerCase() == 'jobposted';

  /// True when a manager closed a job.
  bool get isJobClosed => activityType.toLowerCase() == 'jobclosed';
}
