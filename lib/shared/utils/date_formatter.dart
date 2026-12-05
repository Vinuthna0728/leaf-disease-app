/// Lightweight, locale-independent date/time formatting helpers for scan
/// timestamps without adding external package dependencies.
abstract final class DateFormatter {
  static const List<String> _months = <String>[
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  /// Formats a [DateTime] as `Dec 4, 2026 • 2:30 PM` in local time.
  static String formatScanDateTime(DateTime timestamp) {
    final DateTime local = timestamp.toLocal();
    final String month = _months[local.month - 1];
    final int hour12 = local.hour % 12 == 0 ? 12 : local.hour % 12;
    final String minute = local.minute.toString().padLeft(2, '0');
    final String period = local.hour >= 12 ? 'PM' : 'AM';
    return '$month ${local.day}, ${local.year} • $hour12:$minute $period';
  }

  /// Formats a [DateTime] as `Dec 4, 2026` in local time.
  static String formatShortDate(DateTime timestamp) {
    final DateTime local = timestamp.toLocal();
    final String month = _months[local.month - 1];
    return '$month ${local.day}, ${local.year}';
  }
}
