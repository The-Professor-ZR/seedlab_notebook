class AppStrings {
  AppStrings._();

  static const resultsNotice =
      'Germination results depend on seed age, sample size, and test '
      'conditions. These are recorded test results, not a promise about '
      'field results.';

  static const offlineBanner = 'You are offline. Changes will update later.';
  static const waitingForInternet = 'Waiting for internet';
  static const noInternetLogin =
      'No internet connection. Please connect to log in.';

  static const enterValidEmail = 'Enter a valid email';
  static const passwordTooShort = 'Use at least 8 characters';
  static const passwordsDontMatch = 'Passwords do not match';
  static const requiredField = 'This field is required';
  static const enterName = 'Enter your name';

  static const chooseSpecies = 'Choose or enter a species';
  static const dateInFuture = 'Date cannot be in the future';
  static const enterWholeNumber = 'Enter a whole number';
  static const chooseStorage = 'Choose how the seeds are kept';
  static const textTooLong = 'Use 100 characters or fewer';

  static const sampleSizeRange = 'Enter a number from 1 to 1000';
  static const temperatureRange = 'Enter a temperature between 0 and 45';
  static const startBeforeAcquired =
      'Start date cannot be before the date the seeds were got';
  static const dateBeforeStart = 'Date cannot be before the start date';
  static const duplicateObservationDate =
      'There is already an observation for this date';
  static const needCountOrNote =
      'Enter a count, or add a note or photo';

  static String onlyInStock(int n) => 'Only $n seeds in stock';
  static String onlySeedsRemain(int n) => 'Only $n seeds remain';

  static const batchSaved = 'Batch saved';
  static const observationSaved = 'Observation saved';
  static const experimentStarted = 'Experiment started';
  static const photoDeleted = 'Photo deleted';
  static const saveFailed = 'Could not save. Your changes are still here.';
  static const reportFailed = 'Could not create the report';
  static const noAccess = 'You do not have access to this item';

  static const speciesServiceDown = 'Species service is not available';
  static const noSpeciesFound = 'No species found for this text';
  static const noSpeciesHint = 'Check the spelling or enter the name by hand.';
  static const notChecked = 'Not checked';

  static const noBatchesTitle = 'No batches yet';
  static const noBatchesAction = 'Add your first batch';
  static const noExperimentsTitle = 'No experiments yet';
  static const noExperimentsAction = 'Start your first experiment';
  static const noCompletedExperiments =
      'You need at least two completed experiments of the same species';
  static const noPhotos = 'No photos yet';

  static const conditionsDifferTitle = 'Conditions differ';
  static const conditionsDifferBody =
      'Storage and temperature differ between these experiments.';

  static const discardChangesTitle = 'Discard changes?';
  static const photographSeedsOnly = 'Photograph seeds only.';
  static const photoNotFound = 'Photo not found';
  static const notAvailable = 'Not available';

  static const photoBackupOffStrip =
      'Photos are saved on this phone. Backup is off.';
  static const cameraPermissionTitle =
      'Camera or storage access is needed to add photos.';
  static const cameraPermissionBody =
      'You can still save the observation without a photo.';
  static const completeSuggestion =
      'All seeds are accounted for. Complete the experiment?';

  static String deleteBatchBlocked =
      'This batch has experiments. Archive it instead.';
  static String deleteExperimentBody(int observations, int photos) =>
      'This will delete $observations observations and $photos photos.';
  static String lastCounted(String when) => 'Last counted $when';
  static String backingUp(int total) => 'Backing up $total photos...';
  static String backupProgress(int done, int total) => '$done of $total done';
  static String photosOnPhone(int phone, int backedUp, int waiting) =>
      'Photos on phone: $phone | Backed up: $backedUp | Waiting: $waiting';
  static String photosInReport(int n) => 'Photos in report: $n (from this phone)';
}