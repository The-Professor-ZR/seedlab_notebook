import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:seedlab_notebook/presentation/screens/settings/widgets/danger_actions.dart';
import 'package:seedlab_notebook/presentation/screens/settings/widgets/privacy_note.dart';
import 'package:seedlab_notebook/presentation/screens/settings/widgets/profile_card.dart';
import 'package:seedlab_notebook/presentation/screens/settings/widgets/time_unit_selector.dart';

import '../../../app/theme/app_text_styles.dart';
import '../../../logic/auth/auth_bloc.dart';
import '../../../logic/connectivity/connectivity_bloc.dart';
import '../../../logic/photo_backup/photo_backup_bloc.dart';
import '../../../logic/photo_backup/photo_backup_event.dart';
import '../../../logic/photo_backup/photo_backup_state.dart';
import '../../../logic/settings/settings_bloc.dart';
import '../../../logic/settings/settings_event.dart';
import '../../../logic/settings/settingsza_state.dart';
import '../../widgets/common/app_snackbar.dart';
import '../../widgets/common/confirm_dialog.dart';
import '../../widgets/common/text_input_dialog.dart';
import '../../widgets/photo/backup_firsttime_dialog.dart';
import '../../widgets/photo/backup_turrn_off_dailog.dart';
import '../../widgets/photo/photo_backup_card.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  @override
  void initState() {
    super.initState();
    context.read<SettingsBloc>().add(const SettingsStarted());
    context.read<PhotoBackupBloc>().add(const BackupCountsRefreshed());
  }

  Future<void> _editName(String current) async {
    final name = await showTextInputDialog(
      context,
      title: 'Edit name',
      label: 'Name',
      confirmLabel: 'Save',
      initialValue: current,
    );
    if (name != null && mounted) {
      context.read<SettingsBloc>().add(NameEdited(name));
    }
  }

  Future<void> _logout() async {
    final ok = await showConfirmDialog(
      context,
      title: 'Log out?',
      message: 'Your data stays on this phone until you log in again.',
      confirmLabel: 'Log out',
    );
    if (ok && mounted) context.read<AuthBloc>().add(const LogoutPressed());
  }

  Future<void> _deleteAccount() async {
    final ok = await showConfirmDialog(
      context,
      title: 'Delete account?',
      message:
      'This deletes your account, batches, experiments, observations and '
          'photos on this phone. This cannot be undone.',
      confirmLabel: 'Continue',
      destructive: true,
    );
    if (!ok || !mounted) return;

    final password = await showTextInputDialog(
      context,
      title: 'Confirm your password',
      label: 'Password',
      confirmLabel: 'Delete account',
      obscure: true,
      destructive: true,
    );
    if (password != null && mounted) {
      context.read<AuthBloc>().add(DeleteAccountConfirmed(password));
    }
  }

  Future<void> _toggleBackup(bool value) async {
    final ok = value
        ? await showBackupFirstTimeDialog(context)
        : await showBackupTurnOffDialog(context);
    if (ok && mounted) {
      context.read<PhotoBackupBloc>().add(BackupToggled(value));
    }
  }

  @override
  Widget build(BuildContext context) {
    final isOnline = context.watch<ConnectivityBloc>().state.isOnline;
    final auth = context.watch<AuthBloc>().state;
    final busy = auth is Authenticated && auth.isBusy;

    return MultiBlocListener(
      listeners: [
        BlocListener<SettingsBloc, SettingsState>(
          listenWhen: (a, b) =>
          a.messageTick != b.messageTick && b.message != null,
          listener: (context, state) => AppSnackbar.show(
            context,
            state.message!,
            isError: state.message != 'Name updated',
          ),
        ),
        BlocListener<PhotoBackupBloc, PhotoBackupState>(
          listenWhen: (a, b) =>
          a.messageTick != b.messageTick && b.message != null,
          listener: (context, state) => AppSnackbar.show(
            context,
            state.message!,
            isError: state.message != 'Photo backed up',
          ),
        ),
        BlocListener<AuthBloc, AuthState>(
          listenWhen: (a, b) =>
          b is Authenticated &&
              b.message != null &&
              (a is! Authenticated || a.messageTick != b.messageTick),
          listener: (context, state) => AppSnackbar.show(
            context,
            (state as Authenticated).message!,
            isError: true,
          ),
        ),
      ],
      child: Scaffold(
        appBar: AppBar(title: const Text('Settings')),
        body: Stack(
          children: [
            BlocBuilder<SettingsBloc, SettingsState>(
              builder: (context, settings) {
                final name = settings.displayName.isNotEmpty
                    ? settings.displayName
                    : (auth is Authenticated ? auth.user.displayName : '');
                final email = settings.email.isNotEmpty
                    ? settings.email
                    : (auth is Authenticated ? auth.user.email : '');

                return ListView(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                  children: [
                    ProfileCard(
                      name: name,
                      email: email,
                      onEditName: () => _editName(name),
                    ),
                    const SizedBox(height: 12),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            TempUnitSelector(
                              value: settings.tempUnit,
                              onChanged: (u) => context
                                  .read<SettingsBloc>()
                                  .add(TempUnitChanged(u)),
                            ),
                            const SizedBox(height: 16),
                            Text('App version', style: AppTextStyles.caption),
                            Text(settings.appVersion,
                                style: AppTextStyles.label),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    const PrivacyNote(),
                    const SizedBox(height: 12),
                    BlocBuilder<PhotoBackupBloc, PhotoBackupState>(
                      builder: (context, backup) {
                        return PhotoBackupCard(
                          enabled: backup.enabled,
                          onPhone: backup.onPhone,
                          backedUp: backup.backedUp,
                          waiting: backup.waiting,
                          isUploading: backup.isUploading,
                          isOffline: !isOnline,
                          onToggle: _toggleBackup,
                          onBackUpNow: () => context
                              .read<PhotoBackupBloc>()
                              .add(const BackupNowPressed()),
                        );
                      },
                    ),
                    const SizedBox(height: 16),
                    DangerActions(
                      onEditName: () => _editName(name),
                      onLogout: _logout,
                      onDeleteAccount: _deleteAccount,
                    ),
                  ],
                );
              },
            ),
            if (busy)
              const Positioned.fill(
                child: ColoredBox(
                  color: Color(0x66FFFFFF),
                  child: Center(child: CircularProgressIndicator()),
                ),
              ),
          ],
        ),
      ),
    );
  }
}