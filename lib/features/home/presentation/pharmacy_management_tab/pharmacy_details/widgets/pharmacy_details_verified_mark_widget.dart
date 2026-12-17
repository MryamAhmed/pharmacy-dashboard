import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../core/constants/app_values.dart';
import '../../../../../../core/constants/test_keys.dart';
import '../../../../../../core/extensions/build_context_localizations.dart';
import '../../../../../../core/themes/app_colors.dart';

/// Takes the Verify button's place in the pharmacy details bottom bar once
/// the pharmacy is verified: same size and green, with a white check mark.
/// It has no tap action: there is nothing left to do.
class PharmacyDetailsVerifiedMarkWidget extends StatelessWidget {
  const PharmacyDetailsVerifiedMarkWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const ValueKey(TestKeys.pharmacyDetailsVerifiedDoneMark),
      height: PharmacyDetailsDimens.actionButtonHeight.h,
      decoration: BoxDecoration(
        color: AppColors.dashboardItem2Color,
        borderRadius: BorderRadius.circular(
          PharmacyDetailsDimens.actionButtonRadius.r,
        ),
      ),
      alignment: Alignment.center,
      child: Icon(
        Icons.check_circle,
        size: PharmacyCardDimens.doneIconSize.spMin,
        color: AppColors.textWhite,
        // Screen readers announce "Verified" instead of nothing.
        semanticLabel: context.l10n.pharmacyVerifiedLabel,
      ),
    );
  }
}
