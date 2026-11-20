import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';

import '../../../../../../core/constants/app_values.dart';
import '../../../../../../core/constants/test_keys.dart';
import '../../../../../../core/enums/doctor_details_tab.dart';
import '../../../../../../core/extensions/app_error_localization.dart';
import '../../../../../../core/themes/app_colors.dart';
import '../../../../../../core/themes/app_text_style.dart';
import '../../../../../../shared/presentation/widgets/app_scaffold.dart';
import '../../../../../../shared/presentation/widgets/app_text.dart';
import '../cubit/doctor_details_cubit.dart';
import '../cubit/doctor_details_state.dart';
import '../widgets/doctor_details_about_widget.dart';
import '../widgets/doctor_details_actions_widget.dart';
import '../widgets/doctor_details_header_widget.dart';
import '../widgets/doctor_details_rating_widget.dart';
import '../widgets/doctor_details_tab_bar_widget.dart';

/// Doctor details page, opened from a Users-tab card. Shows the tapped
/// doctor (no extra API call — the list item already has everything) and a
/// Delete button that blocks the doctor.
///
/// Has About / Rating tabs (driven by [DoctorDetailsCubit.changeTab]); the
/// Delete button stays visible on both.
class DoctorDetailsScreen extends StatelessWidget {
  const DoctorDetailsScreen({required Key key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // The doctor never changes on this page, so it's read once (no builder).
    final doctor = context.read<DoctorDetailsCubit>().state.doctor;
    return BlocListener<DoctorDetailsCubit, DoctorDetailsState>(
      // Show a SnackBar each time Delete fails.
      listenWhen: (previous, current) =>
          previous.error != current.error && current.error != null,
      listener: (context, state) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: AppText(
              text: state.error!.localized(context),
              style: AppTextStyles.medium14White,
            ),
          ),
        );
      },
      child: AppScaffold(
        key: const Key(TestKeys.doctorDetailsPage),
        backgroundColor: AppColors.screenBackground,
        showAppBar: true,
        appBarTitleStyle: AppTextStyles.bold16,
        showBackButton: true,
        mobileBody: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: AppPaddings.p24),
          child: Column(
            children: [
              DoctorDetailsHeaderWidget(doctor: doctor),
              const Gap(AppSpace.s8),
              const DoctorDetailsTabBarWidget(),
              const Gap(AppSpace.s24),
              // Only the section under the tabs swaps on a tab change.
              BlocBuilder<DoctorDetailsCubit, DoctorDetailsState>(
                buildWhen: (previous, current) =>
                    previous.selectedTab != current.selectedTab,
                builder: (context, state) =>
                    state.selectedTab == DoctorDetailsTab.about
                    ? DoctorDetailsAboutWidget(doctor: doctor)
                    : DoctorDetailsRatingWidget(doctor: doctor),
              ),
            ],
          ),
        ),
        bottomNavigationBar: const DoctorDetailsActionsWidget(),
      ),
    );
  }
}
