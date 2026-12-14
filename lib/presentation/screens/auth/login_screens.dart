import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:seedlab_notebook/presentation/screens/auth/widgets/auth_card.dart';
import 'package:seedlab_notebook/presentation/screens/auth/widgets/auth_header.dart';
import 'package:seedlab_notebook/presentation/screens/auth/widgets/password_field.dart';

import '../../../app/app_router.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../core/validators/auth_validators.dart';
import '../../../logic/auth/auth_bloc.dart';
import '../../widgets/common/app_button.dart';
import '../../widgets/common/app_text_field.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();

  String? _emailError;
  String? _passwordError;
  String? _serverError;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _submit() {
    final emailError = AuthValidators.email(_email.text);
    final passwordError = AuthValidators.loginPassword(_password.text);
    setState(() {
      _emailError = emailError;
      _passwordError = passwordError;
      _serverError = null;
    });
    if (emailError != null || passwordError != null) return;

    FocusScope.of(context).unfocus();
    context.read<AuthBloc>().add(
      LoginSubmitted(email: _email.text.trim(), password: _password.text),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is AuthLoading) {
          setState(() => _serverError = null);
        } else if (state is AuthError) {
          setState(() => _serverError = state.message);
        }
      },
      builder: (context, state) {
        final loading = state is AuthLoading;
        return Scaffold(
          body: SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 440),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const AuthHeader(tagline: 'Your seed testing notebook'),
                      const SizedBox(height: 24),
                      AuthCard(
                        title: 'Welcome back',
                        subtitle: 'Log in to continue to your records.',
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            AppTextField(
                              label: 'Email',
                              controller: _email,
                              errorText: _emailError,
                              keyboardType: TextInputType.emailAddress,
                              textInputAction: TextInputAction.next,
                              prefixIcon: Icons.mail_outline,
                              onChanged: (v) => setState(() {
                                _emailError = v.isEmpty
                                    ? null
                                    : AuthValidators.email(v);
                              }),
                            ),
                            const SizedBox(height: 14),
                            PasswordField(
                              label: 'Password',
                              controller: _password,
                              errorText: _passwordError,
                              textInputAction: TextInputAction.done,
                              onChanged: (_) {
                                if (_passwordError != null) {
                                  setState(() => _passwordError = null);
                                }
                              },
                              onSubmitted: (_) => _submit(),
                            ),
                            Align(
                              alignment: Alignment.centerRight,
                              child: TextButton(
                                onPressed: loading
                                    ? null
                                    : () =>
                                    context.push(AppRoutes.forgotPassword),
                                child: const Text('Forgot password?'),
                              ),
                            ),
                            if (_serverError != null) ...[
                              AuthMessage(message: _serverError!),
                              const SizedBox(height: 12),
                            ],
                            AppButton(
                              label: 'Log in',
                              isLoading: loading,
                              onPressed: _submit,
                            ),
                            const SizedBox(height: 8),
                            Center(
                              child: Wrap(
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  Text(
                                    'New to SeedLab?',
                                    style: AppTextStyles.bodyMuted,
                                  ),
                                  TextButton(
                                    onPressed: loading
                                        ? null
                                        : () => context.go(AppRoutes.signUp),
                                    child: const Text('Sign up'),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}