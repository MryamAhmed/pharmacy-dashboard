import '../../../../core/constants/api_param_constatnts.dart';
import '../../domain/entities/recent_activity_entity.dart';

/// One item of `GET Dashboard/GetRecent` → `data[]`.
///
/// The only sample was `"data": []`, so the item's keys are unknown. The
/// text is read from the first present of `message` / `title` /
/// `description`, and the time from `createdAt` / `date`. Fix these in
/// [ApiParamConstants] once a non-empty response is available.
class RecentActivityModel {
  const RecentActivityModel({required this.text, this.createdAt});

  factory RecentActivityModel.fromJson(Map<String, dynamic> json) {
    String? firstText(List<String> keys) {
      for (final key in keys) {
        final value = json[key]?.toString();
        if (value != null && value.isNotEmpty) return value;
      }
      return null;
    }

    return RecentActivityModel(
      text:
          firstText([
            ApiParamConstants.message,
            ApiParamConstants.title,
            ApiParamConstants.description,
          ]) ??
          '',
      createdAt: firstText([
        ApiParamConstants.createdAt,
        ApiParamConstants.date,
      ]),
    );
  }

  final String text;
  final String? createdAt;

  RecentActivityEntity toDomain() =>
      RecentActivityEntity(text: text, createdAt: createdAt);
}
