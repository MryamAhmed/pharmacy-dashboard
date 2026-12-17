// Flutter imports:
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

// Project imports:
import '../../../../../../core/constants/app_values.dart';
import '../../../../../../core/constants/test_keys.dart';
import '../../../../../../core/extensions/build_context_localizations.dart';
import '../../../../../../core/themes/app_colors.dart';
import '../../../../../../core/themes/app_text_style.dart';
import '../../../../../../shared/presentation/widgets/app_scaffold.dart';
import '../../../../../../shared/presentation/widgets/app_error_snack_bar.dart';
import '../../../../../../shared/presentation/widgets/app_error_view.dart';
import '../cubit/rate_cubit.dart';
import '../cubit/rate_state.dart';
import '../widgets/rate_list_skeleton_widget.dart';
import '../widgets/rate_list_widget.dart';

/// "Rate" bottom-nav tab — the pending-reviews approval queue.
class RateScreen extends StatelessWidget {
  const RateScreen({required Key key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      key: const Key(TestKeys.rateScaffold),
      backgroundColor: AppColors.screenBackground,
      showAppBar: true,
      appBarTitle: context.l10n.ratePendingTitle,
      appBarTitleStyle: AppTextStyles.bold16,
      showBackButton: false,
      mobileBody: BlocConsumer<RateCubit, RateState>(
        // A failed pull-to-refresh keeps the old data and says so once.
        listenWhen: (previous, current) =>
            previous.refreshError != current.refreshError &&
            current.refreshError != null,
        listener: (context, state) =>
            showAppErrorSnackBar(context, state.refreshError!),
        builder: (context, state) {
          final failed = state.error != null && state.rates.isEmpty;
          if (state.isLoading || (failed && state.isRefreshing)) {
            return const RateListSkeletonWidget();
          }
          if (failed) {
            return AppErrorView(
              error: state.error!,
              onRetry: context.read<RateCubit>().refresh,
            );
          }
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppPaddings.p24),
            child: RateListWidget(state: state),
          );
        },
      ),
    );
  }
}
