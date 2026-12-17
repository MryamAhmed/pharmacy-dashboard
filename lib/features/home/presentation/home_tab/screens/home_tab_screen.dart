// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:pharmacy_app/core/constants/app_values.dart';
import 'package:pharmacy_app/core/themes/app_colors.dart';
import 'package:pharmacy_app/core/themes/app_text_style.dart';

// Project imports:
import '../../../../../core/constants/test_keys.dart';
import '../../../../../core/enums/home_shell_tab.dart';
import '../../../../../core/extensions/build_context_localizations.dart';
import '../../../../../shared/presentation/widgets/app_scaffold.dart';
import '../../../../../shared/presentation/widgets/app_skeleton.dart';
import '../../../../../shared/presentation/cubit/general_cubit.dart';
import '../../../../../shared/presentation/widgets/app_error_snack_bar.dart';
import '../../../../../shared/presentation/widgets/app_error_view.dart';
import '../../../domain/entities/home_summary_entity.dart';
import '../cubit/home_tab_cubit.dart';
import '../cubit/home_tab_state.dart';
import '../widgets/home_dashboard_items_widget.dart';
import '../widgets/quick_actions_widget.dart';
import '../widgets/home_tab_skeleton_widget.dart';
import '../widgets/recent_activity_skeleton_widget.dart';
import '../widgets/recent_activity_widget.dart';

/// "Home" bottom-nav tab.
///
/// Loads its greeting from [HomeTabCubit] (backed by the home module's own
/// data/domain layers — currently a dummy data source). The rest of the
/// dashboard is a placeholder until the real design lands.
class HomeTabScreen extends StatelessWidget {
  const HomeTabScreen({required Key key, required this.onOpenTab})
    : super(key: key);

  /// Switches the home shell to another tab; used by the quick actions.
  final ValueChanged<HomeShellTab> onOpenTab;

  @override
  Widget build(BuildContext context) {
    final userName = context.select((GeneralCubit c) => c.state.userName);
    return AppScaffold(
      key: const Key(TestKeys.homeTabScaffold),
      backgroundColor: AppColors.screenBackground,
      showAppBar: true,
      // Signed-in user's name; plain "Hello" when it isn't known yet.
      appBarTitle: userName == null || userName.trim().isEmpty
          ? context.l10n.homeGreetingNoName
          : context.l10n.homeGreeting(userName.trim()),
      appBarTitleStyle: AppTextStyles.bold22,
      showBackButton: false,
      mobileBody: BlocConsumer<HomeTabCubit, HomeTabState>(
        // A failed pull-to-refresh keeps the old data and says so once.
        listenWhen: (previous, current) =>
            previous.refreshError != current.refreshError &&
            current.refreshError != null,
        listener: (context, state) =>
            showAppErrorSnackBar(context, state.refreshError!),
        builder: (context, state) {
          // Summary failed and nothing to show → say so (with Retry) instead
          // of showing all-zero counters. While retrying, show the skeleton.
          final failed =
              state.error != null && state.homeSummaryEntity == null;
          if (state.isLoading || (failed && state.isRefreshing)) {
            return const HomeTabSkeletonWidget();
          }
          if (failed) {
            return AppErrorView(
              error: state.error!,
              onRetry: context.read<HomeTabCubit>().refresh,
            );
          }
          // Scrollable: 7 counter cards + quick actions + recent activity
          // no longer fit on short screens.
          return RefreshIndicator(
            onRefresh: context.read<HomeTabCubit>().refresh,
            // Shimmer the content while a pull-to-refresh is in flight.
            child: AppSkeleton(
              enabled: state.isRefreshing,
              child: SingleChildScrollView(
                // Always scrollable so pull-to-refresh works on short content.
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.symmetric(
                  horizontal: AppPaddings.p24,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    HomeDashboardItemsWidget(
                      homeSummaryEntity:
                          state.homeSummaryEntity ?? const HomeSummaryEntity(),
                    ),
                    const Gap(AppSpace.s24),
                    QuickActionsWidget(onOpenTab: onOpenTab),
                    const Gap(AppSpace.s24),
                    // Counters can arrive before the activity list — keep a
                    // skeleton there instead of flashing "No recent activity".
                    if (state.isActivitiesLoading)
                      const RecentActivitySkeletonWidget()
                    else
                      RecentActivityWidget(activities: state.recentActivities),
                    const Gap(AppSpace.s24),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
