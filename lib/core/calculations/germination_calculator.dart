class ObservationCount {
  const ObservationCount({
    required this.dayNumber,
    required this.newGerminated,
    required this.failed,
  });

  final int dayNumber;
  final int newGerminated;
  final int failed;
}

class RunningPoint {
  const RunningPoint({required this.day, required this.totalGerminated});

  final int day;
  final int totalGerminated;
}

class GerminationResult {
  const GerminationResult({
    required this.sampleSize,
    required this.totalGerminated,
    required this.totalFailed,
    required this.seedsLeft,
    required this.germinationPercent,
    required this.meanGerminationDays,
  });

  final int sampleSize;
  final int totalGerminated;
  final int totalFailed;
  final int seedsLeft;
  final double germinationPercent;
  final double? meanGerminationDays;

  bool get isFinished => seedsLeft == 0;
}

class GerminationCalculator {
  GerminationCalculator._();

  static DateTime _utcDay(DateTime d) => DateTime.utc(d.year, d.month, d.day);

  static int dayNumber(DateTime startDate, DateTime countDate) {
    return _utcDay(countDate).difference(_utcDay(startDate)).inDays;
  }

  static int totalGerminated(List<ObservationCount> observations) {
    return observations.fold(0, (sum, o) => sum + o.newGerminated);
  }

  static int totalFailed(List<ObservationCount> observations) {
    return observations.fold(0, (sum, o) => sum + o.failed);
  }

  static int seedsLeft({
    required int sampleSize,
    required int totalGerminated,
    required int totalFailed,
  }) {
    final left = sampleSize - totalGerminated - totalFailed;
    return left < 0 ? 0 : left;
  }

  static double germinationPercent({
    required int sampleSize,
    required int totalGerminated,
  }) {
    if (sampleSize <= 0) return 0.0;
    return _roundOne(totalGerminated / sampleSize * 100);
  }

  static double? meanGerminationDays(List<ObservationCount> observations) {
    final total = totalGerminated(observations);
    if (total == 0) return null;
    final weighted = observations.fold<int>(
      0,
          (sum, o) => sum + o.newGerminated * o.dayNumber,
    );
    return _roundOne(weighted / total);
  }

  static GerminationResult calculate({
    required int sampleSize,
    required List<ObservationCount> observations,
  }) {
    final germinated = totalGerminated(observations);
    final failed = totalFailed(observations);
    return GerminationResult(
      sampleSize: sampleSize,
      totalGerminated: germinated,
      totalFailed: failed,
      seedsLeft: seedsLeft(
        sampleSize: sampleSize,
        totalGerminated: germinated,
        totalFailed: failed,
      ),
      germinationPercent: germinationPercent(
        sampleSize: sampleSize,
        totalGerminated: germinated,
      ),
      meanGerminationDays: meanGerminationDays(observations),
    );
  }

  static List<RunningPoint> runningTotals(List<ObservationCount> observations) {
    final sorted = [...observations]
      ..sort((a, b) => a.dayNumber.compareTo(b.dayNumber));
    final points = <RunningPoint>[];
    var running = 0;
    for (final o in sorted) {
      running += o.newGerminated;
      points.add(RunningPoint(day: o.dayNumber, totalGerminated: running));
    }
    return points;
  }

  static bool totalsAreValid({
    required int sampleSize,
    required List<ObservationCount> observations,
  }) {
    return totalGerminated(observations) + totalFailed(observations) <=
        sampleSize;
  }

  static double _roundOne(double value) => (value * 10).round() / 10;
}