import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';

import '../../../../../../core/constants/app_values.dart';
import '../../../../../../core/constants/test_keys.dart';
import '../../../../../../core/extensions/build_context_localizations.dart';
import '../../../../../../core/themes/app_colors.dart';
import '../../../../../../core/themes/app_text_style.dart';
import '../../../../../../core/utils/date_converter.dart';
import '../../../../../../shared/presentation/widgets/app_rating_stars.dart';
import '../../../../../../shared/presentation/widgets/app_text.dart';
import '../../../../domain/entities/rate_entity.dart';

/// One review in the doctor's Rating tab: who wrote it, the stars, when,
/// and the comment.
///
/// A separate, read-only widget instead of the Rate tab's `RateCardWidget`:
/// that card opens rate details through `RateCubit`, which isn't provided on
/// this page, so tapping it here would throw.
class DoctorRatingItemWidget extends StatelessWidget {
  const DoctorRatingItemWidget({super.key, required this.rate});

  final RateEntity rate;

  @override
  Widget build(BuildContext context) {
    return Container(
      key: ValueKey('${TestKeys.doctorRatingItem}_${rate.id}'),
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: AppMargins.m8),
      padding: const EdgeInsets.all(AppPaddings.p12),
      decoration: BoxDecoration(
        color: AppColors.textWhite,
        borderRadius: BorderRadius.circular(8.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: AppText(
                  text: rate.reviewerName ?? '',
                  style: AppTextStyles.bold12,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              AppText(
                text: timeAgo(context.l10n, rate.createdAt ?? ''),
                style: AppTextStyles.regular10Hintstyle,
              ),
            ],
          ),
          AppRatingStars(
            rate: rate.rate,
            style: AppTextStyles.regular14RateStarsColor,
          ),
          if (rate.comment?.isNotEmpty ?? false) ...[
            const Gap(AppSpace.s4),
            AppText(text: rate.comment!, style: AppTextStyles.regular12),
          ],
        ],
      ),
    );
  }
}
