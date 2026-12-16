import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';

import '../../../../../../core/constants/app_values.dart';
import '../../../../../../core/constants/test_keys.dart';
import '../../../../../../core/enums/doctor_details_tab.dart';
import '../../../../../../core/extensions/build_context_localizations.dart';
import '../../../../../../core/themes/app_colors.dart';
import '../../../pharmacy_management_tab/pharmacy_details/widgets/information_tab_item_widget.dart';
import '../cubit/doctor_details_cubit.dart';
import '../cubit/doctor_details_state.dart';

/// Segmented "About | Rating" bar on the doctor details screen — same look
/// as the pharmacy details "Pharmacy | Owner" bar (reuses its pill widget).
class DoctorDetailsTabBarWidget extends StatelessWidget {
  const DoctorDetailsTabBarWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<DoctorDetailsCubit, DoctorDetailsState>(
      // Only the selection affects this bar.
      buildWhen: (previous, current) =>
          previous.selectedTab != current.selectedTab,
      builder: (context, state) {
        final cubit = context.read<DoctorDetailsCubit>();
        return Container(
          height: 36.h,
          padding: const EdgeInsets.symmetric(horizontal: AppPaddings.p4),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20.r),
            color: AppColors.textLightGray,
          ),
          child: Row(
            children: [
              Expanded(
                child: InformationTabItemWidget(
                  key: const Key(TestKeys.doctorDetailsAboutTab),
                  label: context.l10n.doctorDetailsAboutTab,
                  isSelected: state.selectedTab == DoctorDetailsTab.about,
                  onTap: () => cubit.changeTab(DoctorDetailsTab.about),
                ),
              ),
              const Gap(AppSpace.s4),
              Expanded(
                child: InformationTabItemWidget(
                  key: const Key(TestKeys.doctorDetailsRatingTab),
                  label: context.l10n.doctorDetailsRatingTab,
                  isSelected: state.selectedTab == DoctorDetailsTab.rating,
                  onTap: () => cubit.changeTab(DoctorDetailsTab.rating),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
