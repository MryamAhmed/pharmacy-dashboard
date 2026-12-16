import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../core/themes/app_text_style.dart';
import '../../../../../shared/presentation/widgets/app_text.dart';

/// One colored tile in the home tab's "Quick Actions" row. Tapping it runs
/// [onTap] (switches to the related tab).
class QuickActionsItemWidget extends StatelessWidget {
  final Color itemColor;
  final String itemName;
  final String itemKey;

  /// Runs when the tile is tapped.
  final VoidCallback onTap;

  const QuickActionsItemWidget({
    super.key,
    required this.itemColor,
    required this.itemKey,
    required this.itemName,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    // GestureDetector (like PharmacyCardWidget) keeps the tile's look:
    // AppButtonWidget limits its label to one line, which would cut the
    // longer action names.
    return GestureDetector(
      key: Key(itemKey),
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        height: 48.h,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8.r),
          color: itemColor,
        ),
        child: Center(
          child: AppText(
            text: itemName,
            style: AppTextStyles.bold10White,
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}
