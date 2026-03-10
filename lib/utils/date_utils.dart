import 'package:intl/intl.dart';
import 'package:uuid/v4.dart';

const uuid = UuidV4();

class DateUtils {
  static String formatListDate(DateTime date) {
    return DateFormat.yMMMd().format(date);
  }

  static String formatRelativeDate(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final aDate = DateTime(date.year, date.month, date.day);

    final difference = aDate.difference(today).inDays;

    if (difference == 0) {
      return 'Today';
    } else if (difference == -1) {
      return 'Yesterday';
    }
    // else if (difference == 1) {
    // return 'Tomorrow';
    // } else if (difference > 1 && difference < 7) {
    //   // Optional: "In 3 days"
    //   return 'In $difference days';
    // }
    else if (difference < 1) {
      return '${difference.abs()} days ago';
    } else {
      // Fallback to standard intl formatting
      return DateFormat.yMMMd().format(date); // e.g., "Jan 24, 2025"
    }
  }

  static String getTodayListName() {
    return formatListDate(DateTime.now());
  }

  static bool isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  static String generateListId() {
    // return DateTime.now().millisecondsSinceEpoch.toString();

    // better way to generate unique id
    return uuid.generate();
  }

  static bool isAfterToday(DateTime date) {
    final now = DateTime.now();
    // Normalize to midnight to ignore time
    final today = DateTime(now.year, now.month, now.day);
    final comparisonDate = DateTime(date.year, date.month, date.day);

    return comparisonDate.isAfter(today);
  }

  static bool isBeforeToday(DateTime date) {
    final now = DateTime.now();
    // Normalize to midnight to ignore time
    final today = DateTime(now.year, now.month, now.day);
    final comparisonDate = DateTime(date.year, date.month, date.day);

    return comparisonDate.isBefore(today);
  }
}
