part of 'auth_bloc.dart';

sealed class AuthEvent {
  const AuthEvent();
}

final class AuthSessionChecked extends AuthEvent {
  const AuthSessionChecked();
}

final class LoginSubmitted extends AuthEvent {
  const LoginSubmitted({required this.email, required this.password});

  final String email;
  final String password;
}

final class SignUpSubmitted extends AuthEvent {
  const SignUpSubmitted({
    required this.name,
    required this.email,
    required this.password,
  });

  final String name;
  final String email;
  final String password;
}

final class PasswordResetRequested extends AuthEvent {
  const PasswordResetRequested(this.email);

  final String email;
}

final class LogoutPressed extends AuthEvent {
  const LogoutPressed();
}

final class DeleteAccountConfirmed extends AuthEvent {
  const DeleteAccountConfirmed(this.password);

  final String password;
}