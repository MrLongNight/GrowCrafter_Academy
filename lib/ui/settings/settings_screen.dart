import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:growcrafter_academy/core/config/feature_flags.dart';
import 'package:growcrafter_academy/core/legal/cang_rules.dart';
import 'package:growcrafter_academy/core/state/game_state_models.dart';
import 'package:growcrafter_academy/core/time/time_controller.dart';
import 'package:growcrafter_academy/game/character/character_wardrobe_models.dart'
    show PlayerControlMode;
import 'package:growcrafter_academy/l10n/generated/app_localizations.dart';
import 'package:growcrafter_academy/ui/comic/comic_palette.dart';
import 'package:growcrafter_academy/ui/comic/comic_panel.dart';
import 'package:growcrafter_academy/ui/settings/backup_dialog.dart';
import 'package:material_ui/material_ui.dart';

/// Settings screen with locale, simulation, backup, log export, and debug.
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
    this.appVersion = '1.0.0+1',
    this.showCosmeticIap = kEnableCosmeticIap,
    this.onExportSave,
    this.onImportSave,
    this.onPickImportJson,
    this.onExportLogs,
    this.onOpenDebugMenu,
    this.onOpenCharacterDesigner,
    this.debugMenuEnabled = false,
    this.musicVolume,
    this.sfxVolume,
    this.onMusicVolumeChanged,
    this.onSfxVolumeChanged,
    this.remindersEnabled,
    this.onRemindersEnabledChanged,
    this.reminderIntervalHours,
    this.onReminderIntervalHoursChanged,
    this.playerControlMode = PlayerControlMode.hybridTap,
    this.onPlayerControlModeChanged,
    this.themePreference = AppThemePreference.system,
    this.onThemePreferenceChanged,
    super.key,
  });

  /// Music volume (0..1); the slider is hidden when null.
  final ValueListenable<double>? musicVolume;

  /// Sound-effect volume (0..1); the slider is hidden when null.
  final ValueListenable<double>? sfxVolume;

  /// Persists a changed music volume.
  final ValueChanged<double>? onMusicVolumeChanged;

  /// Persists a changed sound-effect volume.
  final ValueChanged<double>? onSfxVolumeChanged;

  /// Whether reminder notifications are enabled; hidden when null.
  final ValueListenable<bool>? remindersEnabled;

  /// Handles the reminder toggle (may request permission).
  final ValueChanged<bool>? onRemindersEnabledChanged;

  /// Configured reminder interval in hours (defaults to 24 when null).
  final ValueListenable<int?>? reminderIntervalHours;

  /// Persists a changed reminder interval in hours.
  final ValueChanged<int>? onReminderIntervalHoursChanged;

  /// Currently selected player movement mode.
  final PlayerControlMode playerControlMode;

  /// Persists a changed player movement mode.
  final ValueChanged<PlayerControlMode>? onPlayerControlModeChanged;

  /// Selected system/light/dark app appearance.
  final AppThemePreference themePreference;

  /// Updates the selected app appearance when provided.
  final ValueChanged<AppThemePreference>? onThemePreferenceChanged;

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

  /// Displayed application version string (for example `1.0.0+1`).
  final String appVersion;

  /// Whether the cosmetic IAP settings section is visible.
  final bool showCosmeticIap;

  /// Optional callback returning exported save JSON or shareable file path.
  final Future<String> Function()? onExportSave;

  /// Optional callback importing raw save JSON and returning an error or null.
  final Future<String?> Function(String rawJson)? onImportSave;

  /// Optional callback picking save JSON from storage before import.
  final Future<String?> Function()? onPickImportJson;

  /// Optional callback exporting diagnostic logs and returning the file path.
  final Future<String> Function()? onExportLogs;

  /// Optional callback opening the debug menu in debug builds.
  final VoidCallback? onOpenDebugMenu;

  /// Opens the character designer from settings.
  final VoidCallback? onOpenCharacterDesigner;

  /// Whether the debug menu entry is allowed (pass `kDebugMode`).
  final bool debugMenuEnabled;

  Future<void> _confirmDeleteSave(
    BuildContext context,
    AppLocalizations l10n,
  ) async {
    final first = await _confirm(
      context,
      l10n.settings_screen_delete_save,
      l10n.settings_screen_delete_save_first,
      l10n.menu_cancel,
      l10n.menu_confirm,
    );
    if (first != true || !context.mounted) return;
    final second = await _confirm(
      context,
      l10n.settings_screen_delete_save_final_title,
      l10n.settings_screen_delete_save_final_body,
      l10n.menu_cancel,
      l10n.settings_screen_delete_save_final_action,
      destructive: true,
    );
    if (second == true) await onDeleteSave();
  }

  Future<bool?> _confirm(
    BuildContext context,
    String title,
    String body,
    String cancel,
    String confirm, {
    bool destructive = false,
  }) => showDialog<bool>(
    context: context,
    builder: (dc) => AlertDialog(
      title: Text(title),
      content: Text(body),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dc, false),
          child: Text(cancel),
        ),
        FilledButton(
          style: destructive
              ? FilledButton.styleFrom(
                  backgroundColor: Theme.of(dc).colorScheme.error,
                  foregroundColor: Theme.of(dc).colorScheme.onError,
                )
              : null,
          onPressed: () => Navigator.pop(dc, true),
          child: Text(confirm),
        ),
      ],
    ),
  );

  Future<void> _handleExportLogs(BuildContext context) async {
    final exportLogs = onExportLogs;
    if (exportLogs == null) return;
    try {
      final path = await exportLogs();
      if (!context.mounted) return;
      final label = AppLocalizations.of(context)!
          .settings_extra_log_export_saved;
      final msg = '$label: $path';
      ScaffoldMessenger.maybeOf(context)
          ?.showSnackBar(SnackBar(content: Text(msg)));
    } on Object catch (error) {
      if (!context.mounted) return;
      final label = AppLocalizations.of(context)!
          .settings_extra_log_export_failed;
      final msg = '$label: $error';
      ScaffoldMessenger.maybeOf(context)
          ?.showSnackBar(SnackBar(content: Text(msg)));
    }
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Locale?>(
      valueListenable: selectedLocale,
      builder: (context, locale, _) {
        final l10n = AppLocalizations.of(context)!;
        return Scaffold(
          backgroundColor: Theme.of(context).scaffoldBackgroundColor,
          appBar: AppBar(title: Text(l10n.settings_screen_title)),
          body: SafeArea(
            child: Center(
              child: ConstrainedBox(
                key: const Key('settings-content-constraints'),
                constraints: const BoxConstraints(maxWidth: 720),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(12),
                  child: ComicPanel(
                    padding: EdgeInsets.zero,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
                          child: Text(
                            l10n.settings_screen_language_label,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        ),
                        _localeTile(
                          l10n.settings_screen_language_system,
                          locale == null,
                          () => onLocaleChanged(null),
                        ),
                        _localeTile(
                          l10n.settings_screen_language_german,
                          locale == const Locale('de'),
                          () => onLocaleChanged(const Locale('de')),
                        ),
                        _localeTile(
                          l10n.settings_screen_language_english,
                          locale == const Locale('en'),
                          () => onLocaleChanged(const Locale('en')),
                        ),
                        if (onPlayerControlModeChanged != null) ...[
                          const Divider(
                            color: ComicPalette.ink,
                            thickness: 1.2,
                            height: 20,
                          ),
                          ListTile(
                            title: Text(
                              locale?.languageCode == 'en'
                                  ? 'Character controls'
                                  : 'Charaktersteuerung',
                            ),
                            trailing: DropdownButton<PlayerControlMode>(
                              key: const Key('settings-player-control-mode'),
                              underline: Container(
                                height: ComicPalette.outlineWidth,
                                color: ComicPalette.ink,
                              ),
                              value: playerControlMode,
                              onChanged: (value) {
                                if (value != null) {
                                  onPlayerControlModeChanged!(value);
                                }
                              },
                              items: [
                                DropdownMenuItem(
                                  value: PlayerControlMode.clickToActionOnly,
                                  child: Text(
                                    locale?.languageCode == 'en'
                                        ? 'Hotspots only'
                                        : 'Nur Hotspots',
                                  ),
                                ),
                                DropdownMenuItem(
                                  value: PlayerControlMode.hybridTap,
                                  child: Text(
                                    locale?.languageCode == 'en'
                                        ? 'Hybrid tap'
                                        : 'Hybrid-Tippen',
                                  ),
                                ),
                                DropdownMenuItem(
                                  value: PlayerControlMode.floatingJoystick,
                                  child: Text(
                                    locale?.languageCode == 'en'
                                        ? 'Floating joystick'
                                        : 'Schwebender Joystick',
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                        if (onThemePreferenceChanged != null) ...[
                          const Divider(
                            color: ComicPalette.ink,
                            thickness: 1.2,
                            height: 20,
                          ),
                          ListTile(
                            title: Text(
                              locale?.languageCode == 'en'
                                  ? 'App appearance'
                                  : 'App-Design',
                            ),
                            trailing: DropdownButton<AppThemePreference>(
                              key: const Key('settings-theme-preference'),
                              underline: Container(
                                height: ComicPalette.outlineWidth,
                                color: ComicPalette.ink,
                              ),
                              value: themePreference,
                              onChanged: (value) {
                                if (value != null) {
                                  onThemePreferenceChanged!(value);
                                }
                              },
                              items: [
                                const DropdownMenuItem(
                                  value: AppThemePreference.system,
                                  child:
                                      // l10n-ignore: Settings label pending ARB extraction
                                      Text('System'),
                                ),
                                DropdownMenuItem(
                                  value: AppThemePreference.light,
                                  child: Text(
                                    locale?.languageCode == 'en'
                                        ? 'Light'
                                        : 'Hell',
                                  ),
                                ),
                                DropdownMenuItem(
                                  value: AppThemePreference.dark,
                                  child: Text(
                                    locale?.languageCode == 'en'
                                        ? 'Dark'
                                        : 'Dunkel',
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                        if (onOpenCharacterDesigner != null) ...[
                          const Divider(
                            color: ComicPalette.ink,
                            thickness: 1.2,
                            height: 20,
                          ),
                          ListTile(
                            key: const Key('settings-open-character-designer'),
                            leading: const Icon(Icons.checkroom_outlined),
                            title:
                                // l10n-ignore: Settings label pending ARB extraction
                                const Text(
                                  'Kleiderschrank / Charakter anpassen',
                                ),
                            trailing: const Icon(Icons.chevron_right),
                            onTap: onOpenCharacterDesigner,
                          ),
                        ],
                        const Divider(
                          color: ComicPalette.ink,
                          thickness: 1.2,
                          height: 20,
                        ),
                        ValueListenableBuilder<SpeedFactor>(
                          valueListenable: timeFactor,
                          builder: (context, factor, _) => ListTile(
                            title: Text(l10n.settings_screen_time_factor_label),
                            trailing: DropdownButton<SpeedFactor>(
                              key: const Key('settings-time-factor'),
                              underline: Container(
                                height: ComicPalette.outlineWidth,
                                color: ComicPalette.ink,
                              ),
                              value: factor,
                              items: [
                                DropdownMenuItem(
                                  value: SpeedFactor.x1,
                                  child: Text(
                                    l10n.settings_screen_time_factor_x1,
                                  ),
                                ),
                                DropdownMenuItem(
                                  value: SpeedFactor.x2,
                                  child: Text(
                                    l10n.settings_screen_time_factor_x2,
                                  ),
                                ),
                              ],
                              onChanged: (next) {
                                if (next != null) onTimeFactorChanged(next);
                              },
                            ),
                          ),
                        ),
                        const Divider(
                          color: ComicPalette.ink,
                          thickness: 1.2,
                          height: 20,
                        ),
                        ListTile(
                          key: const Key('settings-legal-status'),
                          title: Text(l10n.settings_screen_legal_status),
                          subtitle: const Text(legalStatusDate),
                          onTap: () => _showLegalDialog(context, l10n),
                        ),
                        const Divider(
                          color: ComicPalette.ink,
                          thickness: 1.2,
                          height: 20,
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          child: Card(
                            key: const Key('settings-backup-card'),
                            margin: EdgeInsets.zero,
                            elevation: 0,
                            clipBehavior: Clip.antiAlias,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(
                                ComicPalette.panelRadius,
                              ),
                              side: const BorderSide(
                                color: ComicPalette.ink,
                                width: ComicPalette.outlineWidth,
                              ),
                            ),
                            child: ListTile(
                              key: const Key('settings-backup-open'),
                              leading: const Icon(Icons.backup_outlined),
                              title: Text(
                                AppLocalizations.of(context)!
                                    .settings_extra_backup_import,
                              ),
                              subtitle: Text(
                                AppLocalizations.of(
                                  context,
                                )!.settings_extra_supports_android_auto_backup_manually,
                              ),
                              trailing: const Icon(Icons.chevron_right),
                              onTap: () => BackupDialog.show(
                                context,
                                onExportSave: onExportSave,
                                onImportSave: onImportSave,
                                onPickImportJson: onPickImportJson,
                              ),
                            ),
                          ),
                        ),
                        if (onExportLogs != null) ...[
                          const Divider(
                            color: ComicPalette.ink,
                            thickness: 1.2,
                            height: 20,
                          ),
                          ListTile(
                            key: const Key('settings-export-logs'),
                            leading: const Icon(Icons.description_outlined),
                            title: Text(
                              AppLocalizations.of(context)!
                                  .settings_extra_export_logs,
                            ),
                            subtitle: Text(
                              AppLocalizations.of(
                                context,
                              )!.settings_extra_export_local_diagnostic_logs_no,
                              key: const Key('settings-export-logs-note'),
                            ),
                            onTap: () => _handleExportLogs(context),
                          ),
                        ],
                        const Divider(
                          color: ComicPalette.ink,
                          thickness: 1.2,
                          height: 20,
                        ),
                        ListTile(
                          key: const Key('settings-delete-save'),
                          title: Text(l10n.settings_screen_delete_save),
                          subtitle: Text(l10n.settings_screen_delete_save_hint),
                          textColor: Theme.of(context).colorScheme.error,
                          onTap: () => _confirmDeleteSave(context, l10n),
                        ),
                        const Divider(
                          color: ComicPalette.ink,
                          thickness: 1.2,
                          height: 20,
                        ),
                        ValueListenableBuilder<bool>(
                          valueListenable: examsEnabled,
                          builder: (context, isEnabled, _) => ListTile(
                            title: Text(l10n.settings_screen_exams_enabled),
                            subtitle: isEnabled
                                ? null
                                : Text(
                                    l10n.settings_screen_exams_disabled_hint,
                                  ),
                            trailing: Switch(
                              key: const Key('settings-exams-enabled'),
                              value: isEnabled,
                              onChanged: onExamsEnabledChanged,
                            ),
                          ),
                        ),
                        if (musicVolume != null && onMusicVolumeChanged != null)
                          _volumeTile(
                            l10n.settings_audio_music,
                            'settings-music-volume',
                            musicVolume!,
                            onMusicVolumeChanged!,
                          ),
                        if (sfxVolume != null && onSfxVolumeChanged != null)
                          _volumeTile(
                            l10n.settings_audio_sfx,
                            'settings-sfx-volume',
                            sfxVolume!,
                            onSfxVolumeChanged!,
                          ),
                        if (remindersEnabled != null &&
                            onRemindersEnabledChanged != null)
                          ValueListenableBuilder<bool>(
                            valueListenable: remindersEnabled!,
                            builder: (context, on, _) => Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                SwitchListTile(
                                  key: const Key('settings-reminders-enabled'),
                                  title: Text(l10n.settings_reminders_title),
                                  subtitle: Text(l10n.settings_reminders_hint),
                                  value: on,
                                  onChanged: onRemindersEnabledChanged,
                                ),
                                if (on &&
                                    reminderIntervalHours != null &&
                                    onReminderIntervalHoursChanged != null)
                                  ValueListenableBuilder<int?>(
                                    valueListenable: reminderIntervalHours!,
                                    builder: (context, hours, _) => ListTile(
                                      title: Text(
                                        l10n.settings_reminders_interval_label,
                                      ),
                                      trailing: DropdownButton<int>(
                                        key: const Key(
                                          'settings-reminders-interval',
                                        ),
                                        value:
                                            const [12, 24, 48].contains(hours)
                                            ? hours
                                            : 24,
                                        onChanged: (next) {
                                          if (next != null) {
                                            onReminderIntervalHoursChanged!(
                                              next,
                                            );
                                          }
                                        },
                                        items: [
                                          for (final h in const [12, 24, 48])
                                            DropdownMenuItem<int>(
                                              value: h,
                                              child: Text(
                                                l10n.settings_reminders_interval_hours(
                                                  h,
                                                ),
                                              ),
                                            ),
                                        ],
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        const Divider(
                          color: ComicPalette.ink,
                          thickness: 1.2,
                          height: 20,
                        ),
                        ListTile(
                          key: const Key('settings-app-version'),
                          title: Text(
                            AppLocalizations.of(context)!
                                .settings_extra_app_version,
                          ),
                          trailing: Text(appVersion),
                        ),
                        if (showCosmeticIap) ...[
                          const Divider(
                            color: ComicPalette.ink,
                            thickness: 1.2,
                            height: 20,
                          ),
                          ListTile(
                            key: const Key('settings-cosmetic-iap-section'),
                            leading: const Icon(Icons.palette_outlined),
                            title: Text(
                              locale?.languageCode == 'en'
                                  ? 'Cosmetics'
                                  : 'Kosmetik',
                            ),
                          ),
                        ],
                        if (debugMenuEnabled && onOpenDebugMenu != null) ...[
                          const Divider(
                            color: ComicPalette.ink,
                            thickness: 1.2,
                            height: 20,
                          ),
                          ListTile(
                            key: const Key('settings-debug-menu'),
                            leading: const Icon(Icons.bug_report_outlined),
                            title: Text(
                              AppLocalizations.of(context)!
                                  .settings_extra_debug_menu,
                            ),
                            subtitle: Text(
                              AppLocalizations.of(
                                context,
                              )!.settings_extra_available_in_debug_builds_only,
                            ),
                            trailing: const Icon(Icons.chevron_right),
                            onTap: onOpenDebugMenu,
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _volumeTile(
    String label,
    String keyName,
    ValueListenable<double> value,
    ValueChanged<double> onChanged,
  ) => ValueListenableBuilder<double>(
    valueListenable: value,
    builder: (context, v, _) => ListTile(
      title: Text(label),
      subtitle: Slider(
        key: Key(keyName),
        value: v,
        divisions: 10,
        label: '${(v * 100).round()} %',
        semanticFormatterCallback: (x) => '${(x * 100).round()} %',
        onChanged: onChanged,
      ),
    ),
  );

  Widget _localeTile(String title, bool selected, VoidCallback onTap) =>
      ListTile(
        title: Text(title),
        minVerticalPadding: 12,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: ComicPalette.ink, width: 1.2),
        ),
        selected: selected,
        trailing: selected
            ? const ExcludeSemantics(child: Icon(Icons.check))
            : null,
        onTap: onTap,
      );

  void _showLegalDialog(BuildContext context, AppLocalizations l10n) {
    showDialog<void>(
      context: context,
      builder: (dc) => AlertDialog(
        title: Text(l10n.settings_screen_legal_status),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                l10n.settings_screen_legal_status_reviewed_on(legalStatusDate),
              ),
              const SizedBox(height: 12),
              Text(l10n.settings_screen_legal_status_disclaimer),
              const SizedBox(height: 12),
              const SelectableText('https://www.gesetze-im-internet.de/kcang/'),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dc),
            child: Text(l10n.menu_cancel),
          ),
        ],
      ),
    );
  }
}
