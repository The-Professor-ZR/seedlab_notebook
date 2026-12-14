import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:seedlab_notebook/presentation/screens/auth/widgets/auth_card.dart';
import 'package:seedlab_notebook/presentation/screens/auth/widgets/auth_header.dart';

import '../../../app/app_router.dart';
import '../../../core/validators/auth_validators.dart';
import '../../../logic/auth/auth_bloc.dart';
import '../../widgets/common/app_button.dart';
import '../../widgets/common/app_text_field.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _email = TextEditingController();

  String? _emailError;
  String? _serverError;
  String? _sentTo;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  void _submit() {
    final error = AuthValidators.email(_email.text);
    setState(() {
      _emailError = error;
      _serverError = null;
      _sentTo = null;
    });
    if (error != null) return;

    FocusScope.of(context).unfocus();
    context.read<AuthBloc>().add(PasswordResetRequested(_email.text.trim()));
  }

  void _backToLogin() => context.go(AppRoutes.login);

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is AuthLoading) {
          setState(() {
            _serverError = null;
            _sentTo = null;
          });
        } else if (state is AuthError) {
          setState(() => _serverError = state.message);
        } else if (state is PasswordResetSent) {
          setState(() => _sentTo = state.email);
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
                      const AuthHeader(tagline: 'Reset your password'),
                      const SizedBox(height: 24),
                      AuthCard(
                        title: 'Forgot password',
                        subtitle: "We'll send a reset link to your email.",
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            AppTextField(
                              label: 'Email',
                              controller: _email,
                              errorText: _emailError,
                              keyboardType: TextInputType.emailAddress,
                              textInputAction: TextInputAction.done,
                              prefixIcon: Icons.mail_outline,
                              onChanged: (v) => setState(() {
                                _emailError = v.isEmpty
                                    ? null
                                    : AuthValidators.email(v);
                              }),
                              onSubmitted: (_) => _submit(),
                            ),
                            const SizedBox(height: 16),
                            if (_serverError != null) ...[
                              AuthMessage(message: _serverError!),
                              const SizedBox(height: 12),
                            ],
                            if (_sentTo != null) ...[
                              AuthMessage(
                                message:
                                'Reset email sent to $_sentTo. Check your inbox.',
                                isError: false,
                              ),
                              const SizedBox(height: 12),
                            ],
                            AppButton(
                              label: 'Send reset email',
                              isLoading: loading,
                              onPressed: _submit,
                            ),
                            const SizedBox(height: 4),
                            Center(
                              child: TextButton.icon(
                                onPressed: loading ? null : _backToLogin,
                                icon: const Icon(Icons.chevron_left),
                                label: const Text('Back to login'),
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