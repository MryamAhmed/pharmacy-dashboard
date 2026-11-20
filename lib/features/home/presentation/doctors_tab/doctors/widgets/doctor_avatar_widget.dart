import 'package:flutter/widgets.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../core/extensions/string_x.dart';
import '../../../../../../shared/presentation/widgets/app_cached_image.dart';
import '../../../../domain/entities/doctor_entity.dart';
import '../../../rate_modules_tab/rate/widgets/text_avatar_widget.dart';

/// Round doctor avatar used on the Users list card and the details header:
/// the profile picture when the API sends one (URL or base64), otherwise the
/// name's initials.
class DoctorAvatarWidget extends StatelessWidget {
  const DoctorAvatarWidget({super.key, required this.doctor, this.size});

  final DoctorEntity doctor;

  /// Diameter before ScreenUtil scaling; defaults to 40.
  final double? size;

  @override
  Widget build(BuildContext context) {
    final diameter = (size ?? 40).spMin;
    final picture = doctor.profilePicture;
    if (picture != null && picture.isNotEmpty) {
      return AppCachedImage(
        imageUrl: picture,
        width: diameter,
        height: diameter,
        borderRadius: BorderRadius.circular(diameter / 2),
      );
    }
    return TextAvatarWidget(size: size, title: (doctor.username ?? '').initials);
  }
}
