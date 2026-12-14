import '../constants/app_constants.dart';
import '../constants/strings.dart';

class AuthValidators {
  AuthValidators._();

  static final RegExp _emailRegex = RegExp(
    r'^[A-Za-z0-9._%+\-]+@[A-Za-z0-9.\-]+\.[A-Za-z]{2,}$',
  );

  static String? email(String? value) {
    final v = value?.trim() ?? '';
    if (!_emailRegex.hasMatch(v)) return AppStrings.enterValidEmail;
    return null;
  }

  static String? password(String? value) {
    if (value == null || value.length < AppConstants.minPasswordLength) {
      return AppStrings.passwordTooShort;
    }
    return null;
  }

  static String? loginPassword(String? value) {
    if (value == null || value.isEmpty) return AppStrings.requiredField;
    return null;
  }

  static String? confirmPassword(String? value, String? original) {
    if (value == null || value.isEmpty) return AppStrings.requiredField;
    if (value != original) return AppStrings.passwordsDontMatch;
    return null;
  }

  static String? name(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return AppStrings.enterName;
    if (v.length > AppConstants.maxNameLength) return AppStrings.textTooLong;
    return null;
  }
}