// Flutter imports:
import 'package:flutter/material.dart';

// Project imports:
import '../../../core/extensions/app_error_localization.dart';
import '../../../core/themes/app_text_style.dart';
import '../../domain/entities/app_error.dart';
import 'app_text.dart';

/// Shows [error] (localized) in a SnackBar — used for one-off failures such
/// as a pull-to-refresh that failed while old data is still on screen.
void showAppErrorSnackBar(BuildContext context, AppError error) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: AppText(
        text: error.localized(context),
        style: AppTextStyles.medium14White,
      ),
    ),
  );
}
