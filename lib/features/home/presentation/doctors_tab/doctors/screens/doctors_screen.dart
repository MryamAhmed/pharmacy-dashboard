import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';

import '../../../../../../core/constants/app_values.dart';
import '../../../../../../core/constants/test_keys.dart';
import '../../../../../../core/extensions/app_error_localization.dart';
import '../../../../../../core/extensions/build_context_localizations.dart';
import '../../../../../../core/themes/app_colors.dart';
import '../../../../../../core/themes/app_text_style.dart';
import '../../../../../../shared/presentation/widgets/app_scaffold.dart';
import '../../../../../../shared/presentation/widgets/app_text.dart';
import '../cubit/doctors_cubit.dart';
import '../cubit/doctors_state.dart';
import '../widgets/doctors_list_skeleton_widget.dart';
import '../widgets/doctors_list_widget.dart';

/// "Users" bottom-nav tab: the doctors from `GET Dashboard/Doctors`.
/// [DoctorsCubit] is provided by the `home` route.
class DoctorsScreen extends StatelessWidget {
  const DoctorsScreen({required Key key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      key: const Key(TestKeys.doctorsPage),
      backgroundColor: AppColors.screenBackground,
      showAppBar: true,
      appBarTitle: context.l10n.doctorsTitle,
      appBarTitleStyle: AppTextStyles.bold16,
      showBackButton: false,
      mobileBody: BlocBuilder<DoctorsCubit, DoctorsState>(
        builder: (context, state) {
          if (state.isLoading) return const DoctorsListSkeletonWidget();
          // Load failed with nothing to show → show why instead of an
          // empty list (an empty list looked like "no doctors").
          if (state.error != null && state.doctors.isEmpty) {
            // Scrollable so pulling down retries the request.
            return RefreshIndicator(
              onRefresh: context.read<DoctorsCubit>().refresh,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: [
                  const Gap(AppSpace.s24),
                  Center(
                    child: AppText(
                      text: state.error!.localized(context),
                      style: AppTextStyles.regular12Hintstyle,
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
              ),
            );
          }
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppPaddings.p24),
            child: DoctorsListWidget(state: state),
          );
        },
      ),
    );
  }
}
