import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:seedlab_notebook/logic/photo_backup/photo_backup_event.dart';
import 'package:seedlab_notebook/logic/photo_backup/photo_backup_state.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import '../../core/constants/strings.dart';
import '../../core/errors/failures.dart';
import '../../data/reoistory/photo_repo.dart';
import '../../data/reoistory/settings_repo.dart';

class PhotoBackupBloc extends Bloc<PhotoBackupEvent, PhotoBackupState> {
  PhotoBackupBloc(this._photos, this._settings)
      : super(const PhotoBackupState()) {
    on<BackupStarted>(_onStarted, transformer: restartable());
    on<BackupCountsRefreshed>(_onCountsRefreshed, transformer: restartable());
    on<BackupToggled>(_onToggled, transformer: sequential());
    on<BackupNowPressed>(_onBackupNow, transformer: droppable());
    on<BackupRetryPressed>(_onRetry, transformer: droppable());
    on<BackupProgressUpdated>(_onProgressUpdated);
    on<BackupProgressClosed>(_onProgressClosed);
  }

  final PhotoRepo _photos;
  final SettingsRepo _settings;

  Future<void> _onStarted(
      BackupStarted event,
      Emitter<PhotoBackupState> emit,
      ) async {
    final enabled = await _settings.isPhotoBackupEnabled();
    emit(state.copyWith(enabled: enabled));
    await _refreshCounts(emit);
  }

  Future<void> _onCountsRefreshed(
      BackupCountsRefreshed event,
      Emitter<PhotoBackupState> emit,
      ) async {
    await _refreshCounts(emit);
  }

  Future<void> _refreshCounts(Emitter<PhotoBackupState> emit) async {
    try {
      final counts = await _photos.loadCounts();
      if (emit.isDone) return;
      emit(state.copyWith(
        onPhone: counts.onPhone,
        backedUp: counts.backedUp,
        waiting: counts.waiting,
      ));
    } on Failure {
      return;
    }
  }

  Future<void> _onToggled(
      BackupToggled event,
      Emitter<PhotoBackupState> emit,
      ) async {
    try {
      await _settings.setPhotoBackupEnabled(event.enabled);
    } catch (_) {}
    emit(state.copyWith(enabled: event.enabled));
    await _refreshCounts(emit);
    if (event.enabled) add(const BackupNowPressed());
  }

  Future<void> _onBackupNow(
      BackupNowPressed event,
      Emitter<PhotoBackupState> emit,
      ) async {
    if (!state.enabled) return;

    emit(state.copyWith(
      isUploading: true,
      showProgress: false,
      done: 0,
      total: 0,
    ));

    try {
      final result = await _photos.backUpPending(
        onProgress: (done, total) {
          if (!isClosed) add(BackupProgressUpdated(done, total));
        },
      );
      await _refreshCounts(emit);
      emit(state.copyWith(
        isUploading: false,
        message: result.failed > 0
            ? '${result.failed} photos could not be uploaded'
            : null,
        messageTick:
        result.failed > 0 ? state.messageTick + 1 : state.messageTick,
      ));
    } on Failure catch (f) {
      await _refreshCounts(emit);
      emit(state.copyWith(
        isUploading: false,
        showProgress: false,
        message: f is NetworkFailure ? AppStrings.waitingForInternet : f.message,
        messageTick: state.messageTick + 1,
      ));
    }
  }

  Future<void> _onRetry(
      BackupRetryPressed event,
      Emitter<PhotoBackupState> emit,
      ) async {
    try {
      final ok = await _photos.retryPhoto(
        experimentId: event.experimentId,
        observationId: event.observationId,
        photoId: event.photoId,
      );
      await _refreshCounts(emit);
      emit(state.copyWith(
        message: ok ? 'Photo backed up' : 'Upload failed',
        messageTick: state.messageTick + 1,
      ));
    } on Failure catch (f) {
      emit(state.copyWith(
        message: f is NetworkFailure ? AppStrings.waitingForInternet : f.message,
        messageTick: state.messageTick + 1,
      ));
    }
  }

  void _onProgressUpdated(
      BackupProgressUpdated event,
      Emitter<PhotoBackupState> emit,
      ) {
    emit(state.copyWith(
      done: event.done,
      total: event.total,
      showProgress: event.total > 0,
    ));
  }

  void _onProgressClosed(
      BackupProgressClosed event,
      Emitter<PhotoBackupState> emit,
      ) {
    emit(state.copyWith(showProgress: false));
  }
}