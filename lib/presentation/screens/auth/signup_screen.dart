import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../app/app_router.dart';
import '../../../app/theme/app_text_styles.dart';
import 'package:seedlab_notebook/presentation/screens/auth/widgets/auth_card.dart';
import 'package:seedlab_notebook/presentation/screens/auth/widgets/auth_header.dart';
import 'package:seedlab_notebook/presentation/screens/auth/widgets/password_field.dart';



import '../../../core/validators/auth_validators.dart';
import '../../../logic/auth/auth_bloc.dart';
import '../../widgets/common/app_button.dart';
import '../../widgets/common/app_text_field.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();

  String? _nameError;
  String? _emailError;
  String? _passwordError;
  String? _confirmError;
  String? _serverError;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  void _submit() {
    final nameError = AuthValidators.name(_name.text);
    final emailError = AuthValidators.email(_email.text);
    final passwordError = AuthValidators.password(_password.text);
    final confirmError =
    AuthValidators.confirmPassword(_confirm.text, _password.text);

    setState(() {
      _nameError = nameError;
      _emailError = emailError;
      _passwordError = passwordError;
      _confirmError = confirmError;
      _serverError = null;
    });
    if (nameError != null ||
        emailError != null ||
        passwordError != null ||
        confirmError != null) {
      return;
    }

    FocusScope.of(context).unfocus();
    context.read<AuthBloc>().add(
      SignUpSubmitted(
        name: _name.text.trim(),
        email: _email.text.trim(),
        password: _password.text,
      ),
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
                      const AuthHeader(tagline: 'Create your private notebook'),
                      const SizedBox(height: 24),
                      AuthCard(
                        title: 'Sign up',
                        subtitle: 'Every account is a private notebook.',
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            AppTextField(
                              label: 'Name',
                              controller: _name,
                              errorText: _nameError,
                              textInputAction: TextInputAction.next,
                              prefixIcon: Icons.person_outline,
                              onChanged: (v) => setState(() {
                                _nameError = v.isEmpty
                                    ? null
                                    : AuthValidators.name(v);
                              }),
                            ),
                            const SizedBox(height: 14),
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
                              onChanged: (v) => setState(() {
                                _passwordError = v.isEmpty
                                    ? null
                                    : AuthValidators.password(v);
                                if (_confirm.text.isNotEmpty) {
                                  _confirmError =
                                      AuthValidators.confirmPassword(
                                        _confirm.text,
                                        v,
                                      );
                                }
                              }),
                            ),
                            const SizedBox(height: 14),
                            PasswordField(
                              label: 'Confirm password',
                              controller: _confirm,
                              errorText: _confirmError,
                              textInputAction: TextInputAction.done,
                              onChanged: (v) => setState(() {
                                _confirmError = v.isEmpty
                                    ? null
                                    : AuthValidators.confirmPassword(
                                  v,
                                  _password.text,
                                );
                              }),
                              onSubmitted: (_) => _submit(),
                            ),
                            const SizedBox(height: 16),
                            if (_serverError != null) ...[
                              AuthMessage(message: _serverError!),
                              const SizedBox(height: 12),
                            ],
                            AppButton(
                              label: 'Create account',
                              isLoading: loading,
                              onPressed: _submit,
                            ),
                            const SizedBox(height: 8),
                            Center(
                              child: Wrap(
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  Text(
                                    'Already have an account?',
                                    style: AppTextStyles.bodyMuted,
                                  ),
                                  TextButton(
                                    onPressed: loading
                                        ? null
                                        : () => context.go(AppRoutes.login),
                                    child: const Text('Log in'),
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