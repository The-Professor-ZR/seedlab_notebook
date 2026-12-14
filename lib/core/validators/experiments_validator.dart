import '../constants/app_constants.dart';
import '../constants/strings.dart';

class ExperimentValidators {
  ExperimentValidators._();

  static String? sampleSize(String? value, {int? stock}) {
    final v = value?.trim() ?? '';
    final n = int.tryParse(v);
    if (n == null ||
        n < AppConstants.minSampleSize ||
        n > AppConstants.maxSampleSize) {
      return AppStrings.sampleSizeRange;
    }
    if (stock != null && n > stock) return AppStrings.onlyInStock(stock);
    return null;
  }

  static String? temperature(String? value) {
    final v = value?.trim().replaceAll(',', '.') ?? '';
    final n = double.tryParse(v);
    if (n == null ||
        n < AppConstants.minTemperatureC ||
        n > AppConstants.maxTemperatureC) {
      return AppStrings.temperatureRange;
    }
    return null;
  }

  static String? startDate(
      DateTime? value, {
        required DateTime acquiredDate,
        DateTime? today,
      }) {
    if (value == null) return AppStrings.requiredField;
    final now = today ?? DateTime.now();
    final todayOnly = DateTime(now.year, now.month, now.day);
    final start = DateTime(value.year, value.month, value.day);
    final acquired =
    DateTime(acquiredDate.year, acquiredDate.month, acquiredDate.day);
    if (start.isAfter(todayOnly)) return AppStrings.dateInFuture;
    if (start.isBefore(acquired)) return AppStrings.startBeforeAcquired;
    return null;
  }

  static String? medium(String? value) {
    if (value == null || value.isEmpty) return AppStrings.requiredField;
    return null;
  }
}