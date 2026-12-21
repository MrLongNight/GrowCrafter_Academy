import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:growcrafter_academy/core/state/game_state_models.dart';

/// Exposes the persisted player theme preference to the widget tree.
final appThemePreferenceProvider =
    NotifierProvider<AppThemePreferenceNotifier, AppThemePreference>(
      AppThemePreferenceNotifier.new,
    );

/// Holds the active system/light/dark preference.
final class AppThemePreferenceNotifier extends Notifier<AppThemePreference> {
  @override
  AppThemePreference build() => AppThemePreference.system;

  /// Updates the active theme preference.
  void setPreference(AppThemePreference preference) {
    state = preference;
  }
}
