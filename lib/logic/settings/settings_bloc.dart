import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:seedlab_notebook/logic/settings/settings_event.dart';
import 'package:seedlab_notebook/logic/settings/settingsza_state.dart';

import '../../core/errors/error_mapper.dart';
import '../../core/errors/failures.dart';
import '../../data/model/app_user.dart';
import '../../data/reoistory/settings_repo.dart';

class SettingsBloc extends Bloc<SettingsEvent, SettingsState> {
  SettingsBloc(SettingsRepo repo)
      : _repo = repo,
        super(SettingsState(appVersion: repo.appVersion)) {
    on<SettingsStarted>(_onStarted, transformer: restartable());
    on<NameEdited>(_onNameEdited, transformer: droppable());
    on<TempUnitChanged>(_onTempUnitChanged, transformer: sequential());
  }

  final SettingsRepo _repo;

  Future<void> _onStarted(
      SettingsStarted event,
      Emitter<SettingsState> emit,
      ) async {
    try {
      final unit = await _repo.getTempUnit();
      emit(state.copyWith(tempUnit: unit));
    } catch (_) {}

    await emit.forEach<AppUser?>(
      _repo.watchProfile(),
      onData: (user) =>
          state.copyWith(status: SettingsStatus.loaded, user: user),
      onError: (e, _) => state.copyWith(
        status: SettingsStatus.failure,
        message: ErrorMapper.map(e).message,
      ),
    );
  }

  Future<void> _onNameEdited(
      NameEdited event,
      Emitter<SettingsState> emit,
      ) async {
    try {
      await _repo.updateName(event.name);
      emit(state.copyWith(
        message: 'Name updated',
        messageTick: state.messageTick + 1,
      ));
    } on Failure catch (f) {
      emit(state.copyWith(message: f.message, messageTick: state.messageTick + 1));
    }
  }

  Future<void> _onTempUnitChanged(
      TempUnitChanged event,
      Emitter<SettingsState> emit,
      ) async {
    emit(state.copyWith(tempUnit: event.unit));
    try {
      await _repo.setTempUnit(event.unit);
    } catch (_) {}
  }
}