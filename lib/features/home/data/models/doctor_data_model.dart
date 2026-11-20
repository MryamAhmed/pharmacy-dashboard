import '../../../../core/constants/api_param_constatnts.dart';
import '../../domain/entities/doctor_entity.dart';
import 'data_rate_model.dart';

/// One item of `GET Dashboard/Doctors` → `data[]`:
///
/// ```json
/// { "doctor": { "userId": "...", "username": "yara", ... },
///   "education": null, "workExperience": [], "skills": [], "certificates": null }
/// ```
///
/// The personal fields live in the nested `doctor` object; the rest are
/// siblings of it.
class DoctorDataModel {
  DoctorDataModel({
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

  factory DoctorDataModel.fromJson(Map<String, dynamic> json) {
    // Personal fields are nested under "doctor"; tolerate it being missing.
    final doctor = json[ApiParamConstants.doctor] is Map<String, dynamic>
        ? json[ApiParamConstants.doctor] as Map<String, dynamic>
        : const <String, dynamic>{};

    return DoctorDataModel(
      // `?.toString()` everywhere: most values are null in the sample, so
      // their real types are unknown — a number must not throw and drop the
      // whole list (the reviews `rate: 4.0` bug).
      id: doctor[ApiParamConstants.userId]?.toString(),
      username: doctor[ApiParamConstants.username]?.toString(),
      profilePicture: doctor[ApiParamConstants.profilePicture]?.toString(),
      phoneNumber: doctor[ApiParamConstants.phoneNumber]?.toString(),
      idNumber: doctor[ApiParamConstants.idNumber]?.toString(),
      dateOfBirth: doctor[ApiParamConstants.dateOfBirth]?.toString(),
      gender: doctor[ApiParamConstants.gender]?.toString(),
      nationality: _displayText(doctor[ApiParamConstants.nationality]),
      city: _displayText(doctor[ApiParamConstants.city]),
      preferredWorkArea: _displayText(
        doctor[ApiParamConstants.preferredWorkArea],
      ),
      status: doctor[ApiParamConstants.status]?.toString(),
      languages: _displayList(doctor[ApiParamConstants.languages]),
      education: _displayText(json[ApiParamConstants.education]),
      workExperience: _displayList(json[ApiParamConstants.workExperience]),
      skills: _displayList(json[ApiParamConstants.skills]),
      ratings: _ratings(
        json[ApiParamConstants.doctorRatings] ??
            json[ApiParamConstants.doctorReviews],
      ),
    );
  }

  /// The Rating tab's reviews come from this same Doctors item (no other
  /// API). Each entry is parsed like a `Dashboard/reviews` item. Anything
  /// that isn't a list of objects gives an empty list.
  static List<DataRateModel> _ratings(dynamic value) {
    if (value is! List) return const [];
    return value
        .whereType<Map<String, dynamic>>()
        .map(DataRateModel.fromJson)
        .toList();
  }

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
  final String? status;
  final String? education;
  final List<String> languages;
  final List<String> workExperience;
  final List<String> skills;
  final List<DataRateModel> ratings;

  /// Turns a value of unknown shape into one display string.
  ///
  /// The sample response only had `null` / `[]` for education, work
  /// experience, skills and languages, so their item shape is unknown. A
  /// string is used as-is; an object becomes its non-empty values joined
  /// with " · " (e.g. `{role: Manager, company: El Ezaby}` →
  /// "Manager · El Ezaby"). Replace with real fields once a filled sample
  /// is available.
  static String? _displayText(dynamic value) {
    if (value == null) return null;
    if (value is Map) {
      final parts = value.values
          .where((v) => v != null && v is! Map && v is! List)
          .map((v) => v.toString())
          .where((v) => v.isNotEmpty);
      return parts.isEmpty ? null : parts.join(' · ');
    }
    final text = value.toString();
    return text.isEmpty ? null : text;
  }

  /// [_displayText] for each item of a list; non-lists give an empty list.
  static List<String> _displayList(dynamic value) {
    if (value is! List) return const [];
    return value.map(_displayText).whereType<String>().toList();
  }

  DoctorEntity toDomain() => DoctorEntity(
    id: id,
    username: username,
    profilePicture: profilePicture,
    phoneNumber: phoneNumber,
    idNumber: idNumber,
    dateOfBirth: dateOfBirth,
    gender: gender,
    nationality: nationality,
    city: city,
    preferredWorkArea: preferredWorkArea,
    status: status,
    education: education,
    languages: languages,
    workExperience: workExperience,
    skills: skills,
    ratings: ratings.map((r) => r.toDomain()).toList(),
  );
}
