// Flutter imports:
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

// Project imports:
import '../../../core/constants/app_values.dart';
import '../../../core/constants/test_keys.dart';
import '../../../core/extensions/app_error_localization.dart';
import '../../../core/extensions/build_context_localizations.dart';
import '../../../core/themes/app_text_style.dart';
import '../../domain/entities/app_error.dart';
import 'app_button_widget.dart';
import 'app_text.dart';

/// Full-screen "the request failed" state: the localized [error] and a Retry
/// button. Used instead of an empty list / zero counters when the first load
/// fails, so a failed request can't be mistaken for "no data".
///
/// Also pull-to-refresh friendly: the content is a [ListView], so a
/// surrounding `RefreshIndicator` can retry too.
class AppErrorView extends StatelessWidget {
  const AppErrorView({super.key, required this.error, required this.onRetry});

  final AppError error;

  /// Called by the Retry button (and by pull-to-refresh when wrapped).
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: onRetry,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(AppPaddings.p24),
        children: [
          const Gap(AppSpace.s24),
          AppText(
            key: const Key(TestKeys.errorViewMessage),
            text: error.localized(context),
            style: AppTextStyles.regular12Hintstyle,
            textAlign: TextAlign.center,
          ),
          const Gap(AppSpace.s16),
          AppButtonWidget(
            key: const Key(TestKeys.errorViewRetryButton),
            text: context.l10n.errorRetryButton,
            onPressed: onRetry,
          ),
        ],
      ),
    );
  }
}
