class SeedAge {
  SeedAge._();

  static DateTime _utcDay(DateTime d) => DateTime.utc(d.year, d.month, d.day);

  static int days({required DateTime from, required DateTime to}) {
    final diff = _utcDay(to).difference(_utcDay(from)).inDays;
    return diff < 0 ? 0 : diff;
  }

  static String label({
    required DateTime acquiredDate,
    required DateTime asOf,
    required bool isCollected,
  }) {
    final d = days(from: acquiredDate, to: asOf);
    final text = _format(d);
    return isCollected ? 'Seed age: $text' : 'Up to $text old';
  }

  static String _format(int days) {
    if (days < 30) return days == 1 ? '1 day' : '$days days';
    if (days < 365) {
      final months = days ~/ 30;
      return months == 1 ? '1 month' : '$months months';
    }
    final years = days ~/ 365;
    final remMonths = (days % 365) ~/ 30;
    final y = years == 1 ? '1 year' : '$years years';
    if (remMonths == 0) return y;
    return remMonths == 1 ? '$y 1 month' : '$y $remMonths months';
  }
}