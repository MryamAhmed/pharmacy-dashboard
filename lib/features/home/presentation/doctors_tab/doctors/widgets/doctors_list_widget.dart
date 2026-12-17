import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';

import '../../../../../../core/constants/app_values.dart';
import '../../../../../../core/constants/test_keys.dart';
import '../../../../../../core/extensions/build_context_localizations.dart';
import '../../../../../../core/themes/app_text_style.dart';
import '../../../../../../shared/presentation/widgets/app_skeleton.dart';
import '../../../../../../shared/presentation/widgets/app_text.dart';
import '../cubit/doctors_cubit.dart';
import '../cubit/doctors_state.dart';
import 'doctor_card_widget.dart';
import 'doctors_search_bar_widget.dart';

/// Body of the Users tab once loaded: "{count} registered", the search box,
/// and the (search-filtered) doctor cards.
class DoctorsListWidget extends StatelessWidget {
  const DoctorsListWidget({super.key, required this.state});

  final DoctorsState state;

  @override
  Widget build(BuildContext context) {
    final doctors = state.visibleDoctors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Total from the API, not the search result count.
        AppText(
          key: const Key(TestKeys.doctorsCount),
          text: context.l10n.doctorsRegistered(state.doctors.length),
          style: AppTextStyles.regular12Hintstyle,
        ),
        const Gap(AppSpace.s12),
        const DoctorsSearchBarWidget(),
        const Gap(AppSpace.s12),
        Expanded(
          child: RefreshIndicator(
            onRefresh: context.read<DoctorsCubit>().refresh,
            // Shimmer the content while a pull-to-refresh is in flight.
            child: AppSkeleton(
              enabled: state.isRefreshing,
              child: doctors.isEmpty
                  ? // Scrollable even when empty, so pull-to-refresh still works.
                    ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      children: [
                        const Gap(AppSpace.s24),
                        Center(
                          child: AppText(
                            key: const Key(TestKeys.doctorsEmptyState),
                            text: context.l10n.doctorsEmptyState,
                            style: AppTextStyles.regular12Hintstyle,
                          ),
                        ),
                      ],
                    )
                  : ListView.separated(
                      // Lets a short list still be pulled down to refresh.
                      physics: const AlwaysScrollableScrollPhysics(),
                      itemCount: doctors.length,
                      separatorBuilder: (_, _) => const Gap(AppSpace.s12),
                      itemBuilder: (_, index) =>
                          DoctorCardWidget(doctor: doctors[index]),
                    ),
            ),
          ),
        ),
      ],
    );
  }
}
