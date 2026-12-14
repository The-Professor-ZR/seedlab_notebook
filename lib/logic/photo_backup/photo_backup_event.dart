
sealed class PhotoBackupEvent {
  const PhotoBackupEvent();
}

final class BackupStarted extends PhotoBackupEvent {
  const BackupStarted();
}

final class BackupCountsRefreshed extends PhotoBackupEvent {
  const BackupCountsRefreshed();
}

final class BackupToggled extends PhotoBackupEvent {
  const BackupToggled(this.enabled);

  final bool enabled;
}

final class BackupNowPressed extends PhotoBackupEvent {
  const BackupNowPressed();
}

final class BackupRetryPressed extends PhotoBackupEvent {
  const BackupRetryPressed({
    required this.experimentId,
    required this.observationId,
    required this.photoId,
  });

  final String experimentId;
  final String observationId;
  final String photoId;
}

final class BackupProgressUpdated extends PhotoBackupEvent {
  const BackupProgressUpdated(this.done, this.total);

  final int done;
  final int total;
}

final class BackupProgressClosed extends PhotoBackupEvent {
  const BackupProgressClosed();
}