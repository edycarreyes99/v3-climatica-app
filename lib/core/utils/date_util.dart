import 'package:intl/intl.dart';
import 'package:v3_climatica_app/l10n/app_localizations.dart';

class DateUtil {
  static String formatTimeAgo(DateTime date, AppLocalizations l10n) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inSeconds < 60) {
      return l10n.dateUtilTimeAgoSeconds;
    } else if (difference.inMinutes < 60) {
      final minutes = difference.inMinutes;
      return minutes == 1
          ? l10n.dateUtilTimeAgoMinute(minutes)
          : l10n.dateUtilTimeAgoMinutes(minutes);
    } else if (difference.inHours < 24) {
      final hours = difference.inHours;
      return hours == 1
          ? l10n.dateUtilTimeAgoHour(hours)
          : l10n.dateUtilTimeAgoHours(hours);
    } else if (difference.inDays < 30) {
      final days = difference.inDays;
      return days == 1
          ? l10n.dateUtilTimeAgoDay(days)
          : l10n.dateUtilTimeAgoDays(days);
    } else if (difference.inDays < 365) {
      final months = (difference.inDays / 30).floor();
      return months == 1
          ? l10n.dateUtilTimeAgoMonth(months)
          : l10n.dateUtilTimeAgoMonths(months);
    } else {
      final years = (difference.inDays / 365).floor();
      return years == 1
          ? l10n.dateUtilTimeAgoYear(years)
          : l10n.dateUtilTimeAgoYears(years);
    }
  }
  
  static String formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    final year = date.year.toString();
    return '$day/$month/$year';
  }

  static String formatLongDate(DateTime date, String locale) {
    return DateFormat("EEEE, d 'de' MMMM yyyy", locale).format(date);
  }

  static String formatShortDate(DateTime date) {
    return DateFormat('dd/MM/yyyy').format(date);
  }

  static String getMonthName(DateTime date, String locale) {
    return DateFormat.MMMM(locale).format(date);
  }

  static List<String> getWeekdayLabels(String locale) {
    final weekdays = DateFormat.E(locale).dateSymbols.SHORTWEEKDAYS;
    return [
      weekdays[1],
      weekdays[2],
      weekdays[3],
      weekdays[4],
      weekdays[5],
      weekdays[6],
      weekdays[0],
    ];
  }

  static bool isSameDay(DateTime? a, DateTime? b) {
    if (a == null || b == null) return false;
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }
}
