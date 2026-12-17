import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';

import '../../../../../../core/constants/app_values.dart';
import '../../../../../../core/constants/test_keys.dart';
import '../../../../../../core/extensions/build_context_localizations.dart';
import '../../../../../../core/themes/app_colors.dart';
import '../../../../../../core/themes/app_text_style.dart';
import '../../../../../../shared/presentation/widgets/app_button_widget.dart';
import '../../../../../../shared/presentation/widgets/app_confirm_dialog.dart';
import '../cubit/pharmacy_datails_cubit.dart';
import '../cubit/pharmacy_details_states.dart';
import 'pharmacy_details_verified_mark_widget.dart';

/// Bottom bar of the pharmacy details screen: Verify (`Dashboard/verify`)
/// and Reject (`Dashboard/unverify`).
///
/// Replaces the reused `RateDetailsBottomNavigatorsWidget`, which now depends
/// on `RateDetailsCubit` and would throw here.
class PharmacyDetailsActionsWidget extends StatelessWidget {
  const PharmacyDetailsActionsWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: AppColors.textWhite,
      padding: const EdgeInsets.fromLTRB(
        AppPaddings.p24,
        AppPaddings.p14,
        AppPaddings.p24,
        AppPaddings.p24,
      ),
      // Rebuild only when a request starts/ends or the pharmacy changes.
      child: BlocBuilder<PharmacyDetailsCubit, PharmacyDetailsState>(
        buildWhen: (previous, current) =>
            previous.isVerifying != current.isVerifying ||
            previous.isRejecting != current.isRejecting ||
            previous.isVerifyDone != current.isVerifyDone ||
            previous.pharmacy != current.pharmacy,
        builder: (context, state) {
          final cubit = context.read<PharmacyDetailsCubit>();
          return Row(
            children: [
              Expanded(
                // Verified (already, or just now) → done mark in place of
                // the Verify button.
                child: state.showVerifiedMark
                    ? const PharmacyDetailsVerifiedMarkWidget()
                    : AppButtonWidget(
                        key: const Key(TestKeys.pharmacyDetailsVerifyButton),
                        height: PharmacyDetailsDimens.actionButtonHeight.h,
                        radius: PharmacyDetailsDimens.actionButtonRadius.r,
                        text: context.l10n.pharmacyVerifyButton,
                        isEnabled: !state.isRejecting,
                        isLoading: state.isVerifying,
                        onPressed: cubit.verify,
                        backgroundColor: AppColors.dashboardItem2Color,
                        style: AppTextStyles.bold12White,
                      ),
              ),
              const Gap(AppSpace.s12),
              Expanded(
                child: AppButtonWidget(
                  key: const Key(TestKeys.pharmacyDetailsRejectButton),
                  height: PharmacyDetailsDimens.actionButtonHeight.h,
                  radius: PharmacyDetailsDimens.actionButtonRadius.r,
                  text: context.l10n.pharmacyRejectButton,
                  // Off while Verify runs and while the done mark shows
                  // before the screen closes.
                  isEnabled: !state.isVerifying && !state.isVerifyDone,
                  isLoading: state.isRejecting,
                  // Removing the verification is a big step — ask first.
                  onPressed: () async {
                    final l10n = context.l10n;
                    final confirmed = await AppConfirmDialog.show(
                      context,
                      title: l10n.confirmPharmacyRejectTitle,
                      message: l10n.confirmPharmacyRejectMessage,
                      confirmText: l10n.pharmacyRejectButton,
                    );
                    if (confirmed) cubit.reject();
                  },
                  backgroundColor: AppColors.rateRejectBackgroundColor,
                  style: AppTextStyles.bold12RateRejectTextColor,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
