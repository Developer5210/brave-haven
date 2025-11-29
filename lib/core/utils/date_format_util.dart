// lib/core/utils/date_format_util.dart

import 'package:intl/intl.dart';

class FormateDate {
  // ========== EXISTING METHODS (Keep these) ==========

  static String formatDate(DateTime date) {
    return DateFormat('MMM dd, yyyy').format(date);
  }

  static String formatTime(DateTime date) {
    return DateFormat('hh:mm a').format(date);
  }

  static String formatDateString(String dateString) {
    try {
      final date = DateTime.parse(dateString);
      return formatDate(date);
    } catch (e) {
      return dateString;
    }
  }

  static String formatTimeString(String dateString) {
    try {
      final date = DateTime.parse(dateString);
      return formatTime(date);
    } catch (e) {
      return dateString;
    }
  }

  // ========== NEW METHODS (Add these) ==========

  /// Format DateTime to a readable date and time string
  /// Example: "Nov 18, 2025 10:30 AM"
  static String formatDateTime(DateTime dateTime) {
    return DateFormat('MMM dd, yyyy hh:mm a').format(dateTime);
  }

  /// Format DateTime string to a readable date and time string
  /// Example: "Nov 18, 2025 10:30 AM"
  static String formatDateTimeString(String dateTimeString) {
    try {
      final dateTime = DateTime.parse(dateTimeString);
      return formatDateTime(dateTime);
    } catch (e) {
      return dateTimeString;
    }
  }

  /// Format DateTime to a short date and time
  /// Example: "11/18/25 10:30 AM"
  static String formatDateTimeShort(DateTime dateTime) {
    return DateFormat('MM/dd/yy hh:mm a').format(dateTime);
  }

  /// Format DateTime to include seconds
  /// Example: "Nov 18, 2025 10:30:45 AM"
  static String formatDateTimeWithSeconds(DateTime dateTime) {
    return DateFormat('MMM dd, yyyy hh:mm:ss a').format(dateTime);
  }

  /// Format to relative time (Today, Yesterday, etc.)
  static String formatRelative(DateTime dateTime) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final dateToCheck = DateTime(dateTime.year, dateTime.month, dateTime.day);

    if (dateToCheck == today) {
      return 'Today ${formatTime(dateTime)}';
    } else if (dateToCheck == yesterday) {
      return 'Yesterday ${formatTime(dateTime)}';
    } else if (now.difference(dateTime).inDays < 7) {
      return '${DateFormat('EEEE').format(dateTime)} ${formatTime(dateTime)}';
    } else {
      return formatDateTime(dateTime);
    }
  }

  /// Format to "Just now", "5 minutes ago", etc.
  static String formatTimeAgo(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inSeconds < 60) {
      return 'Just now';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes} ${difference.inMinutes == 1 ? 'minute' : 'minutes'} ago';
    } else if (difference.inHours < 24) {
      return '${difference.inHours} ${difference.inHours == 1 ? 'hour' : 'hours'} ago';
    } else if (difference.inDays < 7) {
      return '${difference.inDays} ${difference.inDays == 1 ? 'day' : 'days'} ago';
    } else {
      return formatDate(dateTime);
    }
  }

  /// Format to ISO 8601 string
  static String toIso8601(DateTime dateTime) {
    return dateTime.toIso8601String();
  }

  /// Parse ISO 8601 string to DateTime
  static DateTime? fromIso8601(String dateString) {
    try {
      return DateTime.parse(dateString);
    } catch (e) {
      return null;
    }
  }
}
