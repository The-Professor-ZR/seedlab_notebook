part of 'auth_bloc.dart';

sealed class AuthState {
  const AuthState();
}

final class AuthInitial extends AuthState {
  const AuthInitial();
}

final class AuthLoading extends AuthState {
  const AuthLoading();
}

final class Authenticated extends AuthState {
  const Authenticated(
      this.user, {
        this.isBusy = false,
        this.message,
        this.messageTick = 0,
      });

  final AppUser user;
  final bool isBusy;
  final String? message;
  final int messageTick;
}

final class Unauthenticated extends AuthState {
  const Unauthenticated();
}

final class PasswordResetSent extends AuthState {
  const PasswordResetSent(this.email);

  final String email;
}

final class AuthError extends AuthState {
  const AuthError(this.message);

  final String message;
}