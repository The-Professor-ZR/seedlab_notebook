import '../constants/strings.dart';

class ObservationValidators {
  ObservationValidators._();

  static String? date(
      DateTime? value, {
        required DateTime startDate,
        required Set<DateTime> existingDates,
        DateTime? editingDate,
        DateTime? today,
      }) {
    if (value == null) return AppStrings.requiredField;
    final now = today ?? DateTime.now();
    final todayOnly = DateTime(now.year, now.month, now.day);
    final d = DateTime(value.year, value.month, value.day);
    final start = DateTime(startDate.year, startDate.month, startDate.day);

    if (d.isBefore(start)) return AppStrings.dateBeforeStart;
    if (d.isAfter(todayOnly)) return AppStrings.dateInFuture;

    final isEditingSameDay = editingDate != null &&
        DateTime(editingDate.year, editingDate.month, editingDate.day) == d;
    if (!isEditingSameDay) {
      final taken = existingDates
          .map((e) => DateTime(e.year, e.month, e.day))
          .contains(d);
      if (taken) return AppStrings.duplicateObservationDate;
    }
    return null;
  }

  static String? count(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return null;
    final n = int.tryParse(v);
    if (n == null || n < 0) return AppStrings.enterWholeNumber;
    return null;
  }

  static String? totals({
    required int newGerminated,
    required int failed,
    required int seedsLeftBefore,
  }) {
    if (newGerminated + failed > seedsLeftBefore) {
      return AppStrings.onlySeedsRemain(seedsLeftBefore);
    }
    return null;
  }

  static String? atLeastOneEntry({
    required int newGerminated,
    required int failed,
    required bool hasNote,
    required bool hasPhoto,
  }) {
    if (newGerminated > 0 || failed > 0 || hasNote || hasPhoto) return null;
    return AppStrings.needCountOrNote;
  }
}