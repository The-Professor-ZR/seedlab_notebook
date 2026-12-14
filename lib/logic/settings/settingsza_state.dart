
import '../../core/constants/enums.dart';
import '../../data/model/app_user.dart';

enum SettingsStatus { loading, loaded, failure }

class SettingsState {
  const SettingsState({
    this.status = SettingsStatus.loading,
    this.user,
    this.tempUnit = TempUnit.celsius,
    this.appVersion = '',
    this.message,
    this.messageTick = 0,
  });

  final SettingsStatus status;
  final AppUser? user;
  final TempUnit tempUnit;
  final String appVersion;
  final String? message;
  final int messageTick;

  String get displayName => user?.displayName ?? '';

  String get email => user?.email ?? '';

  String get initials {
    final parts = displayName
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return (parts.first[0] + parts.last[0]).toUpperCase();
  }

  SettingsState copyWith({
    SettingsStatus? status,
    AppUser? user,
    TempUnit? tempUnit,
    String? appVersion,
    String? message,
    int? messageTick,
  }) {
    return SettingsState(
      status: status ?? this.status,
      user: user ?? this.user,
      tempUnit: tempUnit ?? this.tempUnit,
      appVersion: appVersion ?? this.appVersion,
      message: message ?? this.message,
      messageTick: messageTick ?? this.messageTick,
    );
  }
}