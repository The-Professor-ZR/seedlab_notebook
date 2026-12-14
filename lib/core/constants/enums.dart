enum ExperimentStatus {
  running('Running'),
  completed('Completed'),
  cancelled('Cancelled');

  const ExperimentStatus(this.label);
  final String label;

  static ExperimentStatus fromName(String? value) {
    return ExperimentStatus.values.firstWhere(
          (e) => e.name == value,
      orElse: () => ExperimentStatus.running,
    );
  }
}

enum StorageCondition {
  room('Room'),
  coolCupboard('Cool cupboard'),
  fridge('Fridge'),
  freezer('Freezer'),
  other('Other');

  const StorageCondition(this.label);
  final String label;

  static StorageCondition? tryParse(String? value) {
    for (final e in StorageCondition.values) {
      if (e.name == value || e.label == value) return e;
    }
    return null;
  }
}

enum Medium {
  paperTowel('Paper towel'),
  soil('Soil'),
  vermiculite('Vermiculite'),
  sand('Sand'),
  other('Other');

  const Medium(this.label);
  final String label;

  static Medium fromName(String? value) {
    return Medium.values.firstWhere(
          (e) => e.name == value || e.label == value,
      orElse: () => Medium.other,
    );
  }
}

enum AcquiredType {
  bought('Bought'),
  collected('Collected');

  const AcquiredType(this.label);
  final String label;

  static AcquiredType fromName(String? value) {
    return AcquiredType.values.firstWhere(
          (e) => e.name == value,
      orElse: () => AcquiredType.bought,
    );
  }
}

enum PhotoBackupStatus {
  onPhone('On phone'),
  uploading('Uploading'),
  backedUp('Backed up'),
  uploadFailed('Upload failed');

  const PhotoBackupStatus(this.label);
  final String label;

  static PhotoBackupStatus fromName(String? value) {
    return PhotoBackupStatus.values.firstWhere(
          (e) => e.name == value,
      orElse: () => PhotoBackupStatus.onPhone,
    );
  }
}

enum TempUnit {
  celsius('Celsius', '°C'),
  fahrenheit('Fahrenheit', '°F');

  const TempUnit(this.label, this.symbol);
  final String label;
  final String symbol;

  static TempUnit fromName(String? value) {
    return TempUnit.values.firstWhere(
          (e) => e.name == value,
      orElse: () => TempUnit.celsius,
    );
  }
}

enum BatchFilter {
  all('All'),
  fridge('Fridge'),
  shelf('Shelf'),
  archived('Archived');

  const BatchFilter(this.label);
  final String label;
}

enum ExperimentFilter {
  all('All'),
  running('Running'),
  completed('Completed'),
  cancelled('Cancelled');

  const ExperimentFilter(this.label);
  final String label;
}