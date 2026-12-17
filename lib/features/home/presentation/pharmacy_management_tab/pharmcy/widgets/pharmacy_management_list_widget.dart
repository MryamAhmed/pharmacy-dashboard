import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:pharmacy_app/features/home/presentation/pharmacy_management_tab/pharmcy/widgets/filters_tab_widget.dart';

import 'package:pharmacy_app/features/home/presentation/pharmacy_management_tab/pharmcy/widgets/pharmacy_card_widget.dart';
import 'package:pharmacy_app/features/home/presentation/pharmacy_management_tab/pharmcy/widgets/search_bar_widget.dart';

import '../../../../../../core/constants/app_values.dart';
import '../../../../../../core/constants/test_keys.dart';
import '../../../../../../core/extensions/build_context_localizations.dart';
import '../../../../../../core/themes/app_text_style.dart';
import '../../../../../../shared/presentation/widgets/app_skeleton.dart';
import '../../../../../../shared/presentation/widgets/app_text.dart';
import '../cubit/pharmacy_cubit.dart';
import '../cubit/pharmacy_states.dart';

class PharmacyManagementListWidget extends StatelessWidget {
  const PharmacyManagementListWidget({super.key, required this.state});
  final PharmacyState state;
  @override
  Widget build(BuildContext context) {
    // The list the selected filter chip (All / Pending / Suspended) leaves
    // visible. Drawing `state.pharmacies` here ignored the filter.
    final pharmacies = state.filteredPharmacy;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Total from the API, not the filtered count.
        AppText(
          key: const Key(TestKeys.numberOfRegistered),
          text: context.l10n.pharmaciesRegistered(state.pharmacies.length),
          style: AppTextStyles.regular12Hintstyle,
          textAlign: TextAlign.center,
        ),
        const Gap(AppSpace.s12),
        FiltersTap(state: state),
        const Gap(AppSpace.s12),
        const SearchBarWidget(),
        const Gap(AppSpace.s12),
        Expanded(
          child: RefreshIndicator(
            onRefresh: context.read<PharmacyCubit>().refresh,
            // Shimmer the content while a pull-to-refresh is in flight.
            child: AppSkeleton(
              enabled: state.isRefreshing,
              child: pharmacies.isEmpty
                  ? // Scrollable even when empty, so pull-to-refresh still works.
                    ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      children: [
                        const Gap(AppSpace.s24),
                        Center(
                          child: AppText(
                            key: const Key(TestKeys.pharmacyEmptyState),
                            text: context.l10n.pharmacyEmptyState,
                            style: AppTextStyles.regular12Hintstyle,
                          ),
                        ),
                      ],
                    )
                  : ListView.separated(
                      // Lets a short list still be pulled down to refresh.
                      physics: const AlwaysScrollableScrollPhysics(),
                      itemCount: pharmacies.length,
                      separatorBuilder: (_, _) => const Gap(AppSpace.s12),
                      itemBuilder: (_, index) =>
                          PharmacyCardWidget(pharmacy: pharmacies[index]),
                    ),
            ),
          ),
        ),
      ],
    );
  }
}
