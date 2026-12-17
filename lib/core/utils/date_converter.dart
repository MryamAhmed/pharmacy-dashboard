import '../../l10n/app_localizations.dart';

/// Formats an ISO-8601 date string as a localized relative "time ago" label.
///
/// - Empty / unparseable input (e.g. the API sent a null `createdAt`) returns
///   an empty string, so callers never crash while building UI.
/// - A timestamp slightly in the future (server clock ahead of the phone)
///   counts as "just now" instead of printing a negative number.
String timeAgo(AppLocalizations l10n, String dateString) {
  // `tryParse` avoids the FormatException that `parse` throws on bad input.
  final date = DateTime.tryParse(dateString);
  if (date == null) return '';
  final difference = DateTime.now().difference(date);

  if (difference.isNegative) return l10n.timeAgoJustNow;

  if (difference.inSeconds < 60) {
    return l10n.timeAgoSeconds(difference.inSeconds);
  }

  if (difference.inMinutes < 60) {
    return l10n.timeAgoMinutes(difference.inMinutes);
  }

  if (difference.inHours < 24) {
    return l10n.timeAgoHours(difference.inHours);
  }

  if (difference.inDays < 30) {
    return l10n.timeAgoDays(difference.inDays);
  }

  if (difference.inDays < 365) {
    return l10n.timeAgoMonths(difference.inDays ~/ 30);
  }

  return l10n.timeAgoYears(difference.inDays ~/ 365);
}
