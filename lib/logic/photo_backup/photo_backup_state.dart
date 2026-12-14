
class PhotoBackupState {
  const PhotoBackupState({
    this.enabled = false,
    this.onPhone = 0,
    this.backedUp = 0,
    this.waiting = 0,
    this.isUploading = false,
    this.showProgress = false,
    this.done = 0,
    this.total = 0,
    this.message,
    this.messageTick = 0,
  });

  final bool enabled;
  final int onPhone;
  final int backedUp;
  final int waiting;
  final bool isUploading;
  final bool showProgress;
  final int done;
  final int total;
  final String? message;
  final int messageTick;

  double get progress => total == 0 ? 0 : done / total;

  bool get isFinished => showProgress && !isUploading;

  PhotoBackupState copyWith({
    bool? enabled,
    int? onPhone,
    int? backedUp,
    int? waiting,
    bool? isUploading,
    bool? showProgress,
    int? done,
    int? total,
    String? message,
    int? messageTick,
  }) {
    return PhotoBackupState(
      enabled: enabled ?? this.enabled,
      onPhone: onPhone ?? this.onPhone,
      backedUp: backedUp ?? this.backedUp,
      waiting: waiting ?? this.waiting,
      isUploading: isUploading ?? this.isUploading,
      showProgress: showProgress ?? this.showProgress,
      done: done ?? this.done,
      total: total ?? this.total,
      message: message ?? this.message,
      messageTick: messageTick ?? this.messageTick,
    );
  }
}