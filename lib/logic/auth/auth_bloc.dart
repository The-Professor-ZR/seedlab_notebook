import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import '../../core/errors/failures.dart';
import '../../data/model/app_user.dart';
import '../../data/reoistory/auth_repo.dart';

part 'auth_event.dart';
part 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc(this._repo) : super(const AuthInitial()) {
    on<AuthSessionChecked>(_onSessionChecked, transformer: restartable());
    on<LoginSubmitted>(_onLogin, transformer: droppable());
    on<SignUpSubmitted>(_onSignUp, transformer: droppable());
    on<PasswordResetRequested>(_onPasswordReset, transformer: droppable());
    on<LogoutPressed>(_onLogout, transformer: droppable());
    on<DeleteAccountConfirmed>(_onDeleteAccount, transformer: droppable());
  }

  final AuthRepo _repo;

  AppUser? _currentUser() {
    final current = state;
    if (current is Authenticated) return current.user;
    return _repo.currentUser;
  }

  AuthState _failureState(Failure failure) {
    final current = state;
    final user = _currentUser();
    if (user == null) return AuthError(failure.message);
    final tick = current is Authenticated ? current.messageTick : 0;
    return Authenticated(user, message: failure.message, messageTick: tick + 1);
  }

  Future<void> _onSessionChecked(
      AuthSessionChecked event,
      Emitter<AuthState> emit,
      ) async {
    await emit.forEach<AppUser?>(
      _repo.userChanges(),
      onData: (user) =>
      user == null ? const Unauthenticated() : Authenticated(user),
      onError: (_, __) => const Unauthenticated(),
    );
  }

  Future<void> _onLogin(LoginSubmitted event, Emitter<AuthState> emit) async {
    emit(const AuthLoading());
    try {
      final user = await _repo.login(
        email: event.email,
        password: event.password,
      );
      emit(Authenticated(user));
    } on Failure catch (f) {
      emit(AuthError(f.message));
    }
  }

  Future<void> _onSignUp(SignUpSubmitted event, Emitter<AuthState> emit) async {
    emit(const AuthLoading());
    try {
      final user = await _repo.signUp(
        name: event.name,
        email: event.email,
        password: event.password,
      );
      emit(Authenticated(user));
    } on Failure catch (f) {
      emit(AuthError(f.message));
    }
  }

  Future<void> _onPasswordReset(
      PasswordResetRequested event,
      Emitter<AuthState> emit,
      ) async {
    emit(const AuthLoading());
    try {
      await _repo.sendPasswordReset(event.email);
      emit(PasswordResetSent(event.email.trim()));
    } on Failure catch (f) {
      emit(AuthError(f.message));
    }
  }

  Future<void> _onLogout(LogoutPressed event, Emitter<AuthState> emit) async {
    try {
      await _repo.logout();
      emit(const Unauthenticated());
    } on Failure catch (f) {
      emit(_failureState(f));
    }
  }

  Future<void> _onDeleteAccount(
      DeleteAccountConfirmed event,
      Emitter<AuthState> emit,
      ) async {
    final user = _currentUser();
    if (user != null) emit(Authenticated(user, isBusy: true));
    try {
      await _repo.deleteAccount(password: event.password);
      emit(const Unauthenticated());
    } on Failure catch (f) {
      emit(_failureState(f));
    }
  }
}