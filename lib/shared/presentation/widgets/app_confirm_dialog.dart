// Flutter imports:
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

// Project imports:
import '../../../core/constants/app_values.dart';
import '../../../core/constants/test_keys.dart';
import '../../../core/extensions/build_context_localizations.dart';
import '../../../core/themes/app_colors.dart';
import '../../../core/themes/app_text_style.dart';
import 'app_button_widget.dart';
import 'app_text.dart';

/// "Are you sure?" dialog for actions that can't be undone (block a user,
/// delete a review, remove a pharmacy's verification).
///
/// Use [AppConfirmDialog.show] — it resolves to `true` only when the user
/// taps the confirm button; Cancel, tapping outside and the back button all
/// resolve to `false`.
class AppConfirmDialog extends StatelessWidget {
  const AppConfirmDialog({
    super.key,
    required this.title,
    required this.message,
    required this.confirmText,
  });

  final String title;
  final String message;

  /// Label of the confirm button, e.g. "Delete".
  final String confirmText;

  /// Shows the dialog and returns whether the user confirmed.
  static Future<bool> show(
    BuildContext context, {
    required String title,
    required String message,
    required String confirmText,
  }) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AppConfirmDialog(
        title: title,
        message: message,
        confirmText: confirmText,
      ),
    );
    return confirmed ?? false;
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      key: const Key(TestKeys.confirmDialog),
      backgroundColor: AppColors.textWhite,
      child: Padding(
        padding: const EdgeInsets.all(AppPaddings.p24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppText(
              text: title,
              style: AppTextStyles.bold16,
              textAlign: TextAlign.center,
            ),
            const Gap(AppSpace.s8),
            AppText(
              text: message,
              style: AppTextStyles.regular12Hintstyle,
              textAlign: TextAlign.center,
            ),
            const Gap(AppSpace.s24),
            Row(
              children: [
                Expanded(
                  child: AppButtonWidget(
                    key: const Key(TestKeys.confirmDialogCancelButton),
                    text: context.l10n.confirmCancelButton,
                    backgroundColor: AppColors.disabledButtonColor,
                    style: AppTextStyles.bold12,
                    onPressed: () => Navigator.of(context).pop(false),
                  ),
                ),
                const Gap(AppSpace.s12),
                Expanded(
                  child: AppButtonWidget(
                    key: const Key(TestKeys.confirmDialogConfirmButton),
                    text: confirmText,
                    backgroundColor: AppColors.rateRejectBackgroundColor,
                    style: AppTextStyles.bold12RateRejectTextColor,
                    onPressed: () => Navigator.of(context).pop(true),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
