import 'package:shared_preferences/shared_preferences.dart';

import '../../core/constants/app_constants.dart';
import '../../core/constants/enums.dart';

class PrefsSource {
  Future<SharedPreferences> get _prefs => SharedPreferences.getInstance();

  Future<bool> onboardingSeen() async {
    final prefs = await _prefs;
    return prefs.getBool(AppConstants.prefOnboardingSeen) ?? false;
  }

  Future<void> setOnboardingSeen(bool value) async {
    final prefs = await _prefs;
    await prefs.setBool(AppConstants.prefOnboardingSeen, value);
  }

  Future<TempUnit> tempUnit() async {
    final prefs = await _prefs;
    return TempUnit.fromName(prefs.getString(AppConstants.prefTempUnit));
  }

  Future<void> setTempUnit(TempUnit unit) async {
    final prefs = await _prefs;
    await prefs.setString(AppConstants.prefTempUnit, unit.name);
  }

  Future<bool> photoBackupEnabled() async {
    final prefs = await _prefs;
    return prefs.getBool(AppConstants.prefPhotoBackup) ?? false;
  }

  Future<void> setPhotoBackupEnabled(bool value) async {
    final prefs = await _prefs;
    await prefs.setBool(AppConstants.prefPhotoBackup, value);
  }

  Future<void> clearUserSettings() async {
    final prefs = await _prefs;
    await prefs.remove(AppConstants.prefTempUnit);
    await prefs.remove(AppConstants.prefPhotoBackup);
  }
}