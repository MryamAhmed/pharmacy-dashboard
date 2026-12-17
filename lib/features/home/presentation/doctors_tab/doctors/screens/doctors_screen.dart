import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../core/constants/app_values.dart';
import '../../../../../../core/constants/test_keys.dart';
import '../../../../../../core/extensions/build_context_localizations.dart';
import '../../../../../../core/themes/app_colors.dart';
import '../../../../../../core/themes/app_text_style.dart';
import '../../../../../../shared/presentation/widgets/app_scaffold.dart';
import '../../../../../../shared/presentation/widgets/app_error_snack_bar.dart';
import '../../../../../../shared/presentation/widgets/app_error_view.dart';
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
      key: const Key(TestKeys.doctorsScaffold),
      backgroundColor: AppColors.screenBackground,
      showAppBar: true,
      appBarTitle: context.l10n.doctorsTitle,
      appBarTitleStyle: AppTextStyles.bold16,
      showBackButton: false,
      mobileBody: BlocConsumer<DoctorsCubit, DoctorsState>(
        // A failed pull-to-refresh keeps the old data and says so once.
        listenWhen: (previous, current) =>
            previous.refreshError != current.refreshError &&
            current.refreshError != null,
        listener: (context, state) =>
            showAppErrorSnackBar(context, state.refreshError!),
        builder: (context, state) {
          // Load failed with nothing to show → show why (with Retry) instead
          // of an empty list, which looked like "no doctors".
          final failed = state.error != null && state.doctors.isEmpty;
          if (state.isLoading || (failed && state.isRefreshing)) {
            return const DoctorsListSkeletonWidget();
          }
          if (failed) {
            return AppErrorView(
              error: state.error!,
              onRetry: context.read<DoctorsCubit>().refresh,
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
