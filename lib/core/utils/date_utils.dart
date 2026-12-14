import 'package:intl/intl.dart';

class AppDateUtils {
  AppDateUtils._();

  static final DateFormat _display = DateFormat('d MMM yyyy');
  static final DateFormat _key = DateFormat('yyyy-MM-dd');

  static DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

  static DateTime today() => dateOnly(DateTime.now());

  static bool isFuture(DateTime d) => dateOnly(d).isAfter(today());

  static bool isSameDay(DateTime a, DateTime b) => dateOnly(a) == dateOnly(b);

  static int daysBetween(DateTime from, DateTime to) {
    final a = DateTime.utc(from.year, from.month, from.day);
    final b = DateTime.utc(to.year, to.month, to.day);
    return b.difference(a).inDays;
  }

  static String format(DateTime d) => _display.format(d);

  static String toKey(DateTime d) => _key.format(d);

  static DateTime? fromKey(String? key) {
    if (key == null || key.isEmpty) return null;
    try {
      return dateOnly(_key.parseStrict(key));
    } on FormatException {
      return null;
    }
  }

  static String timeAgo(DateTime d, {DateTime? now}) {
    final days = daysBetween(d, now ?? DateTime.now());
    if (days <= 0) return 'today';
    if (days == 1) return 'yesterday';
    if (days < 30) return '$days days ago';
    final months = days ~/ 30;
    if (months < 12) return months == 1 ? '1 month ago' : '$months months ago';
    final years = days ~/ 365;
    return years == 1 ? '1 year ago' : '$years years ago';
  }

  static String greeting({DateTime? now}) {
    final hour = (now ?? DateTime.now()).hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }
}