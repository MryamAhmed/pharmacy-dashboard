import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../core/constants/app_values.dart';
import '../../../../../../core/constants/test_keys.dart';
import '../../../../../../core/extensions/build_context_localizations.dart';
import '../../../../../../core/themes/app_colors.dart';
import '../../../../../../core/themes/app_text_style.dart';
import '../../../../../../shared/presentation/widgets/app_button_widget.dart';
import '../../../../../../shared/presentation/widgets/app_confirm_dialog.dart';
import '../cubit/doctor_details_cubit.dart';
import '../cubit/doctor_details_state.dart';

/// Bottom bar of the doctor details screen. Only Delete is wired (the
/// design's Verify / Suspend aren't requested): it calls
/// [DoctorDetailsCubit.block] → `Dashboard/block?doctorId=`.
class DoctorDetailsActionsWidget extends StatelessWidget {
  const DoctorDetailsActionsWidget({super.key});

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
      // Rebuild only the button when the loading flag flips.
      child: BlocBuilder<DoctorDetailsCubit, DoctorDetailsState>(
        buildWhen: (previous, current) =>
            previous.isBlocking != current.isBlocking,
        builder: (context, state) => AppButtonWidget(
          key: const Key(TestKeys.doctorDetailsDeleteButton),
          height: 50.h,
          radius: 8.r,
          text: context.l10n.doctorDeleteButton,
          isLoading: state.isBlocking,
          // Blocking can't be undone from the app — ask first.
          onPressed: () async {
            final cubit = context.read<DoctorDetailsCubit>();
            final l10n = context.l10n;
            final confirmed = await AppConfirmDialog.show(
              context,
              title: l10n.confirmDoctorBlockTitle,
              message: l10n.confirmDoctorBlockMessage,
              confirmText: l10n.doctorDeleteButton,
            );
            if (confirmed) cubit.block();
          },
          backgroundColor: AppColors.rateRejectBackgroundColor,
          style: AppTextStyles.bold12RateRejectTextColor,
        ),
      ),
    );
  }
}
