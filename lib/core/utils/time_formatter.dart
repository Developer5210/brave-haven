// lib/core/utils/time_formatter.dart

import 'package:intl/intl.dart';

class TimeFormatter {
  /// Format timestamp for message display
  /// Converts UTC to local time automatically
  static String formatMessageTime(DateTime utcTimestamp) {
    // Convert UTC to local time
    final localTime = utcTimestamp.toLocal();

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final messageDate = DateTime(
      localTime.year,
      localTime.month,
      localTime.day,
    );

    // If today, show only time
    if (messageDate == today) {
      return DateFormat('h:mm a').format(localTime); // e.g., "2:30 PM"
    }

    // If yesterday
    final yesterday = today.subtract(const Duration(days: 1));
    if (messageDate == yesterday) {
      return 'Yesterday ${DateFormat('h:mm a').format(localTime)}';
    }

    // If this week, show day name
    if (now.difference(localTime).inDays < 7) {
      return DateFormat('EEE h:mm a').format(localTime); // e.g., "Mon 2:30 PM"
    }

    // If this year, show date without year
    if (localTime.year == now.year) {
      return DateFormat(
        'MMM d, h:mm a',
      ).format(localTime); // e.g., "Jan 15, 2:30 PM"
    }

    // Show full date
    return DateFormat(
      'MMM d, y h:mm a',
    ).format(localTime); // e.g., "Jan 15, 2024 2:30 PM"
  }

  /// Format timestamp for detailed view
  static String formatDetailedTime(DateTime utcTimestamp) {
    final localTime = utcTimestamp.toLocal();
    return DateFormat('MMM d, y h:mm a').format(localTime);
  }

  /// Get relative time (e.g., "2 hours ago")
  static String formatRelativeTime(DateTime utcTimestamp) {
    final localTime = utcTimestamp.toLocal();
    final now = DateTime.now();
    final difference = now.difference(localTime);

    if (difference.inSeconds < 60) {
      return 'Just now';
    } else if (difference.inMinutes < 60) {
      final minutes = difference.inMinutes;
      return '$minutes ${minutes == 1 ? 'minute' : 'minutes'} ago';
    } else if (difference.inHours < 24) {
      final hours = difference.inHours;
      return '$hours ${hours == 1 ? 'hour' : 'hours'} ago';
    } else if (difference.inDays < 7) {
      final days = difference.inDays;
      return '$days ${days == 1 ? 'day' : 'days'} ago';
    } else {
      return DateFormat('MMM d').format(localTime);
    }
  }
}
