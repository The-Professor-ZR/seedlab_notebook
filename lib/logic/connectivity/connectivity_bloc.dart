import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import '../../service/connectivity_service.dart';

part 'connectivity_event.dart';
part 'connectivity_state.dart';

class ConnectivityBloc extends Bloc<ConnectivityEvent, ConnectivityState> {
  ConnectivityBloc(this._service) : super(const ConnectivityState()) {
    on<ConnectivityStarted>(_onStarted, transformer: restartable());
  }

  final ConnectivityService _service;

  Future<void> _onStarted(
      ConnectivityStarted event,
      Emitter<ConnectivityState> emit,
      ) async {
    try {
      final online = await _service.checkOnline();
      emit(ConnectivityState(isOnline: online));
    } catch (_) {}

    await emit.forEach<bool>(
      _service.onlineChanges,
      onData: (online) => ConnectivityState(isOnline: online),
      onError: (_, __) => state,
    );
  }
}