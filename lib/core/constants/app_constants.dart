class AppConstants {
  AppConstants._();

  static const appName = 'SeedLab Notebook';
  static const appVersion = '1.0.0';

  static const usersCollection = 'users';
  static const batchesCollection = 'batches';
  static const experimentsCollection = 'experiments';
  static const observationsCollection = 'observations';

  static const minSampleSize = 1;
  static const maxSampleSize = 1000;
  static const minTemperatureC = 0.0;
  static const maxTemperatureC = 45.0;
  static const minStock = 0;
  static const maxStock = 100000;

  static const minSpeciesLength = 2;
  static const maxSpeciesLength = 100;
  static const maxOptionalTextLength = 100;
  static const maxNameLength = 50;
  static const minPasswordLength = 8;

  static const speciesMinChars = 3;
  static const speciesResultLimit = 10;
  static const speciesCacheDays = 30;
  static const gbifBaseUrl = 'https://api.gbif.org/v1';
  static const gbifSuggestPath = '/species/suggest';
  static const gbifSearchPath = '/species/search';
  static const gbifMatchPath = '/species/match';

  static const cloudinaryCloudName = 'zaszwouz';
  static const cloudinaryUploadPreset = 'seedlab_unsigned';
  static const cloudinaryUploadTimeout = Duration(seconds: 60);

  static const searchDebounce = Duration(milliseconds: 500);
  static const requestTimeout = Duration(seconds: 10);
  static const snackBarDuration = Duration(seconds: 3);

  static const minTapTarget = 48.0;
  static const minBodyFontSize = 14.0;

  static const maxCompareBatches = 4;
  static const minCompareBatches = 2;
  static const similarSampleRatio = 0.5;

  static const prefOnboardingSeen = 'onboarding_seen';
  static const prefTempUnit = 'tempUnit';
  static const prefPhotoBackup = 'photoBackupEnabled';

  static const speciesCacheDb = 'species_cache.db';
  static const speciesCacheTable = 'species_cache';
  static const photosFolder = 'observation_photos';
}