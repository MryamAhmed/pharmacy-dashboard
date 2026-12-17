import '../../../../core/constants/api_param_constatnts.dart';
import '../../domain/entities/recent_activity_entity.dart';

/// One item of `GET Dashboard/GetRecent` → `data[]`:
/// `{ id, userId, userName, activityType, createdDate }`.
class RecentActivityModel {
  const RecentActivityModel({
    required this.userName,
    required this.activityType,
    this.createdAt,
  });

  factory RecentActivityModel.fromJson(Map<String, dynamic> json) {
    return RecentActivityModel(
      userName: json[ApiParamConstants.userName]?.toString() ?? '',
      activityType: json[ApiParamConstants.activityType]?.toString() ?? '',
      // The API names the timestamp `createdDate` (not `createdAt`).
      createdAt: json[ApiParamConstants.createdDate]?.toString(),
    );
  }

  final String userName;
  final String activityType;
  final String? createdAt;

  RecentActivityEntity toDomain() => RecentActivityEntity(
    userName: userName,
    activityType: activityType,
    createdAt: createdAt,
  );
}
