/// Formats an ISO-8601 date string as a relative "time ago" label.
///
/// Returns an empty string when [dateString] is empty or unparseable (e.g. the
/// API sent a null `createdAt`), so callers never crash while building UI.
String timeAgo(String dateString) {
  // `tryParse` avoids the FormatException that `parse` throws on bad input.
  final date = DateTime.tryParse(dateString);
  if (date == null) return '';
  final difference = DateTime.now().difference(date);

  if (difference.inSeconds < 60) {
    return '${difference.inSeconds} sec ago';
  }

  if (difference.inMinutes < 60) {
    return '${difference.inMinutes} min ago';
  }

  if (difference.inHours < 24) {
    return '${difference.inHours} h ago';
  }

  if (difference.inDays < 30) {
    return '${difference.inDays} d ago';
  }

  if (difference.inDays < 365) {
    final months = difference.inDays ~/ 30;
    return '$months ${months == 1 ? 'month' : 'months'} ago';
  }

  final years = difference.inDays ~/ 365;
  return '$years ${years == 1 ? 'year' : 'years'} ago';
}