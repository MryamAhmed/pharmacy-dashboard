import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';

import '../../../../../../core/extensions/string_x.dart';
import '../../../../../../core/constants/app_values.dart';
import '../../../../../../core/constants/test_keys.dart';
import '../../../../../../core/themes/app_colors.dart';
import '../../../../../../core/themes/app_text_style.dart';
import '../../../../../../shared/presentation/widgets/app_text.dart';
import '../../../../domain/entities/doctor_entity.dart';
import '../cubit/doctors_cubit.dart';
import 'doctor_avatar_widget.dart';

/// One doctor in the Users list: avatar, name and city. Tapping it opens the
/// doctor's details.
///
/// The design's status badge, years of experience and rating are not shown:
/// the API's status is a raw code ("0") with no documented meaning, and it
/// sends no years or rating.
class DoctorCardWidget extends StatelessWidget {
  const DoctorCardWidget({super.key, required this.doctor});

  final DoctorEntity doctor;

  @override
  Widget build(BuildContext context) {
    final city = doctor.city;
    return GestureDetector(
      key: ValueKey('${TestKeys.doctorCardItem}_${doctor.id}'),
      onTap: () => context.read<DoctorsCubit>().openDoctorDetails(doctor),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(AppPaddings.p12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8.r),
          color: AppColors.textWhite,
        ),
        child: Row(
          children: [
            DoctorAvatarWidget(doctor: doctor),
            const Gap(AppSpace.s12),
            // Expanded so a long name ellipsizes instead of overflowing.
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppText(
                    key: ValueKey('${TestKeys.doctorCardName}_${doctor.id}'),
                    text: doctor.username.orUnnamed(context),
                    style: AppTextStyles.bold12,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (city != null && city.isNotEmpty)
                    AppText(
                      key: ValueKey(
                        '${TestKeys.doctorCardSubtitle}_${doctor.id}',
                      ),
                      text: city,
                      style: AppTextStyles.regular10Hintstyle,
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
