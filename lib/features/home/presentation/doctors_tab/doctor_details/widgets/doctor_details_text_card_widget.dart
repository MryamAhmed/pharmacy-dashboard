import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../core/constants/app_values.dart';
import '../../../../../../core/themes/app_colors.dart';
import '../../../../../../core/themes/app_text_style.dart';
import '../../../../../../shared/presentation/widgets/app_text.dart';

/// White rounded card holding one line of free text — used for each work
/// experience entry and for the joined skills under their section titles.
class DoctorDetailsTextCardWidget extends StatelessWidget {
  const DoctorDetailsTextCardWidget({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: AppMargins.m8),
      padding: const EdgeInsets.all(AppPaddings.p12),
      decoration: BoxDecoration(
        color: AppColors.textWhite,
        borderRadius: BorderRadius.circular(8.r),
      ),
      child: AppText(text: text, style: AppTextStyles.regular12Hintstyle),
    );
  }
}
