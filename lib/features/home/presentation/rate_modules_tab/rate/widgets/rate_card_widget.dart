// Flutter imports:
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';

// Project imports:
import '../../../../../../core/constants/app_values.dart';
import '../../../../../../core/constants/test_keys.dart';
import '../../../../../../core/extensions/string_x.dart';
import '../../../../../../core/extensions/build_context_localizations.dart';
import '../../../../../../core/themes/app_colors.dart';
import '../../../../../../core/themes/app_text_style.dart';
import '../../../../../../core/utils/date_converter.dart';
import '../../../../../../shared/presentation/widgets/app_cached_image.dart';
import '../../../../../../shared/presentation/widgets/app_text.dart';
import '../../../../domain/entities/rate_entity.dart';
import '../../../../../../shared/presentation/widgets/app_rating_stars.dart';
import '../cubit/rate_cubit.dart';

/// A single pending review shown in the Rate tab's list.
///
/// Tapping anywhere on the card opens the review's details via
/// [RateCubit.openRateDetails] (navigation is owned by the cubit, not this
/// widget, matching [LoginCubit]'s pattern elsewhere in the app).
class RateCardWidget extends StatelessWidget {
  const RateCardWidget({super.key, required this.rate});

  final RateEntity rate;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      key: ValueKey('${TestKeys.rateCardItem}_${rate.id}'),
      onTap: () => context.read<RateCubit>().openRateDetails(rate),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(AppPaddings.p12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8.r),
          color: AppColors.textWhite,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: double.infinity,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Expanded: a long reviewer name ellipsizes instead of
                  // overflowing and pushing the time off the card.
                  Expanded(
                    child: Row(
                      children: [
                        // profilePicture is a base64 data URI, not a URL —
                        // AppCachedImage handles both (Image.network crashed).
                        AppCachedImage(
                          imageUrl: rate.profilePicture,
                          width: 40.spMin,
                          height: 40.spMin,
                        ),
                        const Gap(AppSpace.s12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Flexible(
                                    child: AppText(
                                      key: ValueKey(
                                        '${TestKeys.pharmacyRateLabel}_${rate.id}',
                                      ),
                                      text: rate.reviewerName.orUnnamed(context),
                                      style: AppTextStyles.bold12,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  const Gap(AppSpace.s8),
                                  Flexible(
                                    child: AppText(
                                      key: ValueKey(
                                        '${TestKeys.userRateLabel}_${rate.id}',
                                      ),
                                      // "for {reviewee}" — the person being rated,
                                      // not the reviewer again.
                                      text: context.l10n.rateForUser(
                                        rate.revieweeName ?? '',
                                      ),
                                      style: AppTextStyles.regular10Hintstyle,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                              AppRatingStars(
                                key: ValueKey(
                                  '${TestKeys.rateStarsLabel}_${rate.id}',
                                ),
                                rate: rate.rate,
                                style: AppTextStyles.regular14RateStarsColor,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Gap(AppSpace.s8),
                  AppText(
                    key: ValueKey('${TestKeys.rateDurationLabel}_${rate.id}'),
                    text: timeAgo(context.l10n, rate.createdAt ?? ''),
                    style: AppTextStyles.regular10Hintstyle,
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
            const Gap(AppSpace.s12),
            SizedBox(
              width: double.infinity,
              child: AppText(
                key: ValueKey('${TestKeys.rateDescriptionLabel}_${rate.id}'),
                text: rate.comment ?? '',
                style: AppTextStyles.regular12,
                textAlign: TextAlign.start,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const Gap(AppSpace.s12),
          ],
        ),
      ),
    );
  }
}
