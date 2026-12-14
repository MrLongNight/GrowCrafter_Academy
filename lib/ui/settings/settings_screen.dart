import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:growcrafter_academy/core/time/time_controller.dart';
import 'package:growcrafter_academy/l10n/generated/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// Settings screen with an immediate German/English locale switch.
class SettingsScreen extends StatelessWidget {
  /// Creates the settings screen.
  const new({
    required this.selectedLocale,
    required this.onLocaleChanged,
    required this.examsEnabled,
    required this.onExamsEnabledChanged,
    required this.timeFactor,
    required this.onTimeFactorChanged,
    super.key,
  });

  /// Current application locale; null means follow the device locale.
  final ValueListenable<Locale?> selectedLocale;

  /// Applies a locale. Pass null to follow the device locale again.
  final ValueChanged<Locale?> onLocaleChanged;

  /// Whether course-part and final exams are enabled.
  final ValueListenable<bool> examsEnabled;

  /// Persists a changed exam preference.
  final ValueChanged<bool> onExamsEnabledChanged;

  /// Current permanent simulation speed.
  final ValueListenable<SpeedFactor> timeFactor;

  /// Persists a changed permanent simulation speed.
  final ValueChanged<SpeedFactor> onTimeFactorChanged;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Locale?>(
      valueListenable: selectedLocale,
      builder: (context, locale, _) {
        final localizations = AppLocalizations.of(context)!;

        return Scaffold(
          appBar: AppBar(title: Text(localizations.settings_screen_title)),
          body: SafeArea(
            child: Center(
              child: ConstrainedBox(
                key: const Key('settings-content-constraints'),
                constraints: const BoxConstraints(maxWidth: 720),
                child: ListView(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
                      child: Text(
                        localizations.settings_screen_language_label,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                    _LocaleTile(
                      title: localizations.settings_screen_language_system,
                      isSelected: locale == null,
                      onTap: () => onLocaleChanged(null),
                    ),
                    _LocaleTile(
                      title: localizations.settings_screen_language_german,
                      isSelected: locale == const Locale('de'),
                      onTap: () => onLocaleChanged(const Locale('de')),
                    ),
                    _LocaleTile(
                      title: localizations.settings_screen_language_english,
                      isSelected: locale == const Locale('en'),
                      onTap: () => onLocaleChanged(const Locale('en')),
                    ),
                    const Divider(),
                    ValueListenableBuilder<SpeedFactor>(
                      valueListenable: timeFactor,
                      builder: (context, factor, _) => ListTile(
                        title: Text(
                          localizations.settings_screen_time_factor_label,
                        ),
                        trailing: DropdownButton<SpeedFactor>(
                          key: const Key('settings-time-factor'),
                          value: factor,
                          items: [
                            DropdownMenuItem(
                              value: SpeedFactor.x1,
                              child: Text(
                                localizations.settings_screen_time_factor_x1,
                              ),
                            ),
                            DropdownMenuItem(
                              value: SpeedFactor.x2,
                              child: Text(
                                localizations.settings_screen_time_factor_x2,
                              ),
                            ),
                          ],
                          onChanged: (next) {
                            if (next != null) onTimeFactorChanged(next);
                          },
                        ),
                      ),
                    ),
                    const Divider(),
                    ValueListenableBuilder<bool>(
                      valueListenable: examsEnabled,
                      builder: (context, isEnabled, _) => ListTile(
                        title: Text(
                          localizations.settings_screen_exams_enabled,
                        ),
                        subtitle: isEnabled
                            ? null
                            : Text(
                                localizations
                                    .settings_screen_exams_disabled_hint,
                              ),
                        trailing: Switch(
                          key: const Key('settings-exams-enabled'),
                          value: isEnabled,
                          onChanged: onExamsEnabledChanged,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _LocaleTile extends StatelessWidget {
  const new({
    required this.title,
    required this.isSelected,
    required this.onTap,
  });

  final String title;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(title),
      trailing: isSelected ? const Icon(Icons.check) : null,
      onTap: onTap,
    );
  }
}
