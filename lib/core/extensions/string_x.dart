import 'package:flutter/widgets.dart';

import 'build_context_localizations.dart';

extension StringX on String {
  bool get isArabic => this.startsWith(RegExp(r'[\u0600-\u06FF]'));

  /// Avatar initials: first letter of the first two words (e.g. "Ahmed
  /// Ibrahim" \u2192 "AI"), or just the first letter for a single-word name.
  String get initials {
    final parts = trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return '';
    if (parts.length == 1) return parts[0][0].toUpperCase();
    return (parts[0][0] + parts[1][0]).toUpperCase();
  }
}

/// Display helpers for API text that may be null or empty.
extension NullableStringX on String? {
  /// The text, or the localized "Unnamed" when the API sent none — so a card
  /// title is never blank.
  String orUnnamed(BuildContext context) {
    final text = this?.trim() ?? '';
    return text.isEmpty ? context.l10n.unnamedLabel : text;
  }

  /// Localized gender for "male" / "female" (any case); anything else is
  /// shown as the API sent it. Null / empty stays as-is (the caller shows "-").
  String? genderLabel(BuildContext context) {
    final value = this?.trim();
    if (value == null || value.isEmpty) return value;
    switch (value.toLowerCase()) {
      case 'male':
        return context.l10n.genderMale;
      case 'female':
        return context.l10n.genderFemale;
    }
    return value;
  }
}

