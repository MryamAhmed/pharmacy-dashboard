import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';

import '../../../../../core/constants/app_values.dart';
import '../../../../../core/constants/test_keys.dart';
import '../../../../../core/enums/home_shell_tab.dart';
import '../../../../../core/enums/pharmacy_filter.dart';
import '../../../../../core/extensions/build_context_localizations.dart';
import '../../../../../core/themes/app_colors.dart';
import '../../../../../core/themes/app_text_style.dart';
import '../../../../../shared/presentation/widgets/app_text.dart';
import '../../pharmacy_management_tab/pharmcy/cubit/pharmacy_cubit.dart';
import 'quick_actions_item_widget.dart';

/// "Quick Actions" row on the home tab. Each button switches the shell to
/// the tab where that work is done:
/// - Approve Rating → Rate tab (it lists the reviews waiting for approval).
/// - Verify Users → Users (doctors) tab.
/// - Verify Pharmacies → Pharmacy Management tab, on the Pending filter.
class QuickActionsWidget extends StatelessWidget {
  const QuickActionsWidget({super.key, required this.onOpenTab});

  /// Switches the home shell to a tab. Given by `HomeShellScreen`, which
  /// owns the selected tab index.
  final ValueChanged<HomeShellTab> onOpenTab;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppText(
          key: const Key(TestKeys.homeQuickActions),
          text: context.l10n.quickActionsTitle,
          style: AppTextStyles.bold16,
          textAlign: TextAlign.center,
        ),
        const Gap(AppSpace.s12),
        Row(
          children: [
            Expanded(
              child: QuickActionsItemWidget(
                itemColor: AppColors.primaryColor,
                itemKey: TestKeys.approveRating,
                itemName: context.l10n.quickActionApproveRating,
                onTap: () => onOpenTab(HomeShellTab.rates),
              ),
            ),
            const Gap(AppSpace.s12),
            Expanded(
              child: QuickActionsItemWidget(
                itemColor: AppColors.dashboardItem3Color,
                itemKey: TestKeys.verifyUsers,
                itemName: context.l10n.quickActionVerifyUsers,
                onTap: () => onOpenTab(HomeShellTab.users),
              ),
            ),
            const Gap(AppSpace.s12),
            Expanded(
              child: QuickActionsItemWidget(
                itemColor: AppColors.dashboardItem4Color,
                itemKey: TestKeys.verifyPharmacies,
                itemName: context.l10n.quickActionVerifyPharmacies,
                onTap: () {
                  // Open the list on the pharmacies still waiting for
                  // verification, whatever chip was selected before.
                  context.read<PharmacyCubit>().selectFilter(
                    PharmacyFilter.pending,
                  );
                  onOpenTab(HomeShellTab.pharmacies);
                },
              ),
            ),
          ],
        ),
      ],
    );
  }
}
