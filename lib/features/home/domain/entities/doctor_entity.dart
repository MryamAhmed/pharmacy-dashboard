import 'rate_entity.dart';

/// A single doctor from `GET Dashboard/Doctors`. The list item already holds
/// the full profile, so the details screen shows this same object (passed via
/// the route's `extra`) — there is no separate details call.
///
/// Nested API objects whose shape isn't known yet (education, work
/// experience, skills, languages) arrive pre-flattened to display strings by
/// `DoctorDataModel`.
class DoctorEntity {
  const DoctorEntity({
    this.id,
    this.username,
    this.profilePicture,
    this.phoneNumber,
    this.idNumber,
    this.dateOfBirth,
    this.gender,
    this.nationality,
    this.city,
    this.preferredWorkArea,
    this.status,
    this.education,
    this.languages = const [],
    this.workExperience = const [],
    this.skills = const [],
    this.ratings = const [],
  });

  /// `doctor.userId` — also the `doctorId` sent to `Dashboard/block`.
  final String? id;
  final String? username;
  final String? profilePicture;
  final String? phoneNumber;
  final String? idNumber;
  final String? dateOfBirth;
  final String? gender;
  final String? nationality;
  final String? city;
  final String? preferredWorkArea;

  /// API status as text (seen: "0", "Blocked").
  final String? status;

  /// True once the doctor was deleted via `Dashboard/block`. The backend
  /// keeps blocked doctors in `GET Dashboard/Doctors` (it only flips the
  /// status), so the app filters them out itself.
  bool get isBlocked => status?.toLowerCase() == 'blocked';
  final String? education;
  final List<String> languages;

  /// One display line per work-experience entry.
  final List<String> workExperience;
  final List<String> skills;

  /// Reviews for the Rating tab, from this same `Dashboard/Doctors` item.
  final List<RateEntity> ratings;

  /// Readable output in logs (BlocObserver would print `Instance of ...`).
  @override
  String toString() =>
      'DoctorEntity(id: $id, username: $username, status: $status, '
      'city: $city, phone: $phoneNumber)';
}
