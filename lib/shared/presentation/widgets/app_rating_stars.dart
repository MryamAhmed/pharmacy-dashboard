// Flutter imports:
import 'package:flutter/material.dart';

// Project imports:
import 'app_text.dart';

/// A row of ★ characters for a review's star [rate].
///
/// Shared by the rate card, rate details and doctor ratings. [rate] is clamped
/// to 0–5, so a bad value from the API (e.g. `-1` or `12`) can never throw
/// a `RangeError` while building or draw a absurd number of stars.
class AppRatingStars extends StatelessWidget {
  const AppRatingStars({super.key, required this.rate, required this.style});

  final int? rate;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    final stars = (rate ?? 0).clamp(0, 5);
    return AppText(text: List.filled(stars, '★').join(' '), style: style);
  }
}
