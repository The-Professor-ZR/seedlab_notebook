
import '../../core/constants/enums.dart';

sealed class SettingsEvent {
  const SettingsEvent();
}

final class SettingsStarted extends SettingsEvent {
  const SettingsStarted();
}

final class NameEdited extends SettingsEvent {
  const NameEdited(this.name);

  final String name;
}

final class TempUnitChanged extends SettingsEvent {
  const TempUnitChanged(this.unit);

  final TempUnit unit;
}