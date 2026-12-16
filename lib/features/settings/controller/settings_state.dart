abstract class SettingsState {}

class SettingsInitial extends SettingsState {}

class SettingsUpdated extends SettingsState {}

class SettingsMonetizationFeedback extends SettingsState {
  final String message;
  final bool success;

  SettingsMonetizationFeedback({required this.message, required this.success});
}
