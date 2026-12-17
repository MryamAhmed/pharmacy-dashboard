// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:skeletonizer/skeletonizer.dart';

// Project imports:
import '../../../core/themes/app_colors.dart';

/// Shared loading placeholder: turns [child] (the real widget tree filled with
/// dummy data) into grey shimmering bones while [enabled].
///
/// Use this instead of a spinner for any "waiting for data" state so every
/// screen loads with the same look. Pointer events are ignored while enabled.
class AppSkeleton extends StatelessWidget {
  const AppSkeleton({super.key, required this.child, this.enabled = true});

  final Widget child;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return Skeletonizer(
      enabled: enabled,
      effect: const ShimmerEffect(
        baseColor: AppColors.skeletonBase,
        highlightColor: AppColors.skeletonHighlight,
      ),
      child: child,
    );
  }
}
