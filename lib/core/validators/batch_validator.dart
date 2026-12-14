import '../constants/app_constants.dart';
import '../constants/enums.dart';
import '../constants/strings.dart';

class BatchValidators {
  BatchValidators._();

  static String? species(String? value) {
    final v = value?.trim() ?? '';
    if (v.length < AppConstants.minSpeciesLength ||
        v.length > AppConstants.maxSpeciesLength) {
      return AppStrings.chooseSpecies;
    }
    return null;
  }

  static String? optionalText(String? value) {
    final v = value?.trim() ?? '';
    if (v.length > AppConstants.maxOptionalTextLength) {
      return AppStrings.textTooLong;
    }
    return null;
  }

  static String? acquiredDate(DateTime? value, {DateTime? today}) {
    if (value == null) return AppStrings.requiredField;
    final now = today ?? DateTime.now();
    final todayOnly = DateTime(now.year, now.month, now.day);
    final dateOnly = DateTime(value.year, value.month, value.day);
    if (dateOnly.isAfter(todayOnly)) return AppStrings.dateInFuture;
    return null;
  }

  static String? storageCondition(String? value) {
    if (value == null || StorageCondition.tryParse(value) == null) {
      return AppStrings.chooseStorage;
    }
    return null;
  }

  static String? quantity(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return null;
    final n = int.tryParse(v);
    if (n == null || n < AppConstants.minStock || n > AppConstants.maxStock) {
      return AppStrings.enterWholeNumber;
    }
    return null;
  }
}