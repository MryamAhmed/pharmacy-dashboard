import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../core/constants/app_values.dart';
import '../../../../../../core/constants/test_keys.dart';
import '../../../../../../core/extensions/build_context_localizations.dart';
import '../../../../../../core/themes/app_colors.dart';

/// Green done mark that replaces a pharmacy card's Verify button once the
/// pharmacy is verified. It has no tap action: there is nothing left to do.
class PharmacyVerifiedMarkWidget extends StatelessWidget {
  const PharmacyVerifiedMarkWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Icon(
      key: const ValueKey(TestKeys.pharmacyVerifiedDoneMark),
      Icons.check_circle,
      size: PharmacyCardDimens.doneIconSize.spMin,
      color: AppColors.successGreenColor,
      // Screen readers announce "Verified" instead of nothing.
      semanticLabel: context.l10n.pharmacyVerifiedLabel,
    );
  }
}
