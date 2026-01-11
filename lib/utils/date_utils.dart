import 'package:intl/intl.dart';

class DateUtils {
  static String formatListDate(DateTime date) {
    return DateFormat('MMM d, y').format(date);
  }

  static String getTodayListName() {
    return formatListDate(DateTime.now());
  }

  static bool isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  static String generateListId() {
    return DateTime.now().millisecondsSinceEpoch.toString();
  }
}
