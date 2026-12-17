import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

import '../../../../../../core/extensions/string_x.dart';
import '../../../../../../core/constants/app_values.dart';
import '../../../../../../core/constants/test_keys.dart';
import '../../../../../../core/themes/app_text_style.dart';
import '../../../../../../shared/presentation/widgets/app_text.dart';
import '../../../../domain/entities/doctor_entity.dart';
import '../../doctors/widgets/doctor_avatar_widget.dart';

/// Top of the doctor details screen: avatar, name, and city.
class DoctorDetailsHeaderWidget extends StatelessWidget {
  const DoctorDetailsHeaderWidget({super.key, required this.doctor});

  final DoctorEntity doctor;

  @override
  Widget build(BuildContext context) {
    final city = doctor.city;
    return Column(
      children: [
        DoctorAvatarWidget(doctor: doctor, size: 44),
        const Gap(AppSpace.s4),
        AppText(
          key: const Key(TestKeys.doctorDetailsName),
          text: doctor.username.orUnnamed(context),
          style: AppTextStyles.bold16,
          textAlign: TextAlign.center,
        ),
        if (city != null && city.isNotEmpty)
          AppText(
            key: const Key(TestKeys.doctorDetailsCity),
            text: city,
            style: AppTextStyles.regular12Hintstyle,
            textAlign: TextAlign.center,
          ),
      ],
    );
  }
}
