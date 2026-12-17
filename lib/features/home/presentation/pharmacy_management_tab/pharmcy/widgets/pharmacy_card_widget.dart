// Flutter imports:
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:pharmacy_app/features/home/domain/entities/pharmacy_entity.dart';

// Project imports:
import '../../../../../../../core/constants/app_values.dart';
import '../../../../../../core/extensions/string_x.dart';
import '../../../../../../core/extensions/build_context_localizations.dart';
import '../../../../../../../core/themes/app_colors.dart';
import '../../../../../../../core/themes/app_text_style.dart';
import '../../../../../../../shared/presentation/widgets/app_button_widget.dart';
import '../../../../../../../shared/presentation/widgets/app_text.dart';
import '../../../../../../core/constants/test_keys.dart';
import '../../../rate_modules_tab/rate/widgets/text_avatar_widget.dart'
    show TextAvatarWidget;
import '../../../../../../shared/presentation/widgets/app_cached_image.dart';
import '../cubit/pharmacy_cubit.dart';
import 'pharmacy_verified_mark_widget.dart';

/// One pharmacy in the Pharmacy Management list. Tapping the card opens its
/// details; the Verify button verifies it in place.
class PharmacyCardWidget extends StatelessWidget {
  const PharmacyCardWidget({super.key, required this.pharmacy});
  final PharmacyEntity pharmacy;
  @override
  Widget build(BuildContext context) {
    // Only this card rebuilds when its own verify request starts/ends.
    final isVerifying = context.select(
      (PharmacyCubit cubit) => cubit.state.verifyingId == pharmacy.id,
    );
    // Verified (by the server or by a tap in this session) → done mark.
    final isDone = context.select(
      (PharmacyCubit cubit) => cubit.state.isDone(pharmacy),
    );
    return GestureDetector(
      key: const ValueKey(TestKeys.pharmacyCardItem),
      onTap: () => context.read<PharmacyCubit>().openPharmacyDetails(pharmacy),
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
                children: [
                  // Real logo when the API sends one, else the first letter
                  // of the name.
                  if (pharmacy.logo != null && pharmacy.logo!.isNotEmpty)
                    AppCachedImage(
                      imageUrl: pharmacy.logo,
                      width: 40.spMin,
                      height: 40.spMin,
                      borderRadius: BorderRadius.circular(20.r),
                    )
                  else
                    TextAvatarWidget(
                      title: pharmacy.displayName.isEmpty
                          ? ''
                          : pharmacy.displayName[0].toUpperCase(),
                    ),
                  const Gap(AppSpace.s12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              flex: 3,
                              child: AppText(
                                key: const ValueKey(TestKeys.pharmacyName),
                                text: pharmacy.displayName.orUnnamed(context),
                                style: AppTextStyles.bold12,
                                textAlign: TextAlign.start,
                              ),
                            ),
                            Expanded(
                              flex: 1,
                              // Verified → done mark; otherwise "Verify"
                              // calls the API.
                              child: isDone
                                  ? const PharmacyVerifiedMarkWidget()
                                  : AppButtonWidget(
                                      height: 28.h,
                                      width: 44.w,
                                      radius: 11.r,
                                      key: ValueKey(
                                        '${TestKeys.pharmacyVerified}_${pharmacy.id}',
                                      ),
                                      text: context.l10n.pharmacyVerifyButton,
                                      isLoading: isVerifying,
                                      onPressed: () => context
                                          .read<PharmacyCubit>()
                                          .verifyPharmacy(pharmacy),
                                      style: AppTextStyles.bold16PrimaryColor,
                                      backgroundColor:
                                          AppColors.disabledButtonColor,
                                    ),
                            ),
                          ],
                        ),
                        AppText(
                          key: const ValueKey(TestKeys.pharmacyLocation),
                          text: pharmacy.address ?? '',
                          style: AppTextStyles.regular10Hintstyle,
                          textAlign: TextAlign.start,
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: AppText(
                                key: const ValueKey(TestKeys.pharmacyOwner),
                                text: context.l10n.pharmacyOwnerLabel(
                                  pharmacy.ownerName ?? '',
                                ),
                                style: AppTextStyles.regular10Hintstyle,
                                textAlign: TextAlign.start,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            // No time: `Dashboard/pharmacies` sends no created
                            // date, so the old hardcoded "2h ago" was removed.
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const Gap(AppSpace.s12),
          ],
        ),
      ),
    );
  }
}
