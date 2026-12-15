import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:growcrafter_academy/core/legal/cang_rules.dart';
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
    required this.onDeleteSave,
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

  /// Deletes the active save after two explicit confirmations.
  final Future<void> Function() onDeleteSave;

  Future<void> _confirmDeleteSave(
    BuildContext context,
    AppLocalizations localizations,
  ) async {
    final first = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(localizations.settings_screen_delete_save),
        content: Text(localizations.settings_screen_delete_save_first),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(localizations.menu_cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(localizations.menu_confirm),
          ),
        ],
      ),
    );
    if (first != true || !context.mounted) return;
    final second = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(localizations.settings_screen_delete_save_final_title),
        content: Text(localizations.settings_screen_delete_save_final_body),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(localizations.menu_cancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(dialogContext).colorScheme.error,
              foregroundColor: Theme.of(dialogContext).colorScheme.onError,
            ),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(localizations.settings_screen_delete_save_final_action),
          ),
        ],
      ),
    );
    if (second == true) await onDeleteSave();
  }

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
                    ListTile(
                      key: const Key('settings-legal-status'),
                      title: Text(localizations.settings_screen_legal_status),
                      subtitle: Text(legalStatusDate),
                      onTap: () => showDialog<void>(
                        context: context,
                        builder: (dialogContext) => AlertDialog(
                          title: Text(
                            localizations.settings_screen_legal_status,
                          ),
                          content: SingleChildScrollView(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  localizations
                                      .settings_screen_legal_status_reviewed_on(
                                        legalStatusDate,
                                      ),
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  localizations
                                      .settings_screen_legal_status_disclaimer,
                                ),
                                const SizedBox(height: 12),
                                const SelectableText(
                                  'https://www.gesetze-im-internet.de/kcang/',
                                ),
                              ],
                            ),
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(dialogContext),
                              child: Text(localizations.menu_cancel),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const Divider(),
                    ListTile(
                      key: const Key('settings-delete-save'),
                      title: Text(localizations.settings_screen_delete_save),
                      subtitle: Text(
                        localizations.settings_screen_delete_save_hint,
                      ),
                      textColor: Theme.of(context).colorScheme.error,
                      onTap: () => _confirmDeleteSave(context, localizations),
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
      selected: isSelected,
      trailing: isSelected
          ? const ExcludeSemantics(child: Icon(Icons.check))
          : null,
      onTap: onTap,
    );
  }
}
