import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:growcrafter_academy/core/legal/cang_rules.dart';
import 'package:growcrafter_academy/core/time/time_controller.dart';
import 'package:growcrafter_academy/l10n/generated/app_localizations.dart';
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
    this.onExportSave,
    this.onImportSave,
    this.onPickImportJson,
    this.onExportLogs,
    this.onOpenDebugMenu,
    this.debugMenuEnabled = false,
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

  /// Displayed application version string (for example `1.0.0+1`).
  final String appVersion;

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
      final label = _t(context, 'Log-Export erstellt', 'Log export saved');
      final msg = '$label: $path';
      ScaffoldMessenger.maybeOf(context)
          ?.showSnackBar(SnackBar(content: Text(msg)));
    } on Object catch (error) {
      if (!context.mounted) return;
      final label = _t(
        context,
        'Log-Export fehlgeschlagen',
        'Log export failed',
      );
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
          appBar: AppBar(title: Text(l10n.settings_screen_title)),
          body: SafeArea(
            child: Center(
              child: ConstrainedBox(
                key: const Key('settings-content-constraints'),
                constraints: const BoxConstraints(maxWidth: 720),
                child: SingleChildScrollView(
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
                      const Divider(),
                      ValueListenableBuilder<SpeedFactor>(
                        valueListenable: timeFactor,
                        builder: (context, factor, _) => ListTile(
                          title: Text(l10n.settings_screen_time_factor_label),
                          trailing: DropdownButton<SpeedFactor>(
                            key: const Key('settings-time-factor'),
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
                      const Divider(),
                      ListTile(
                        key: const Key('settings-legal-status'),
                        title: Text(l10n.settings_screen_legal_status),
                        subtitle: const Text(legalStatusDate),
                        onTap: () => _showLegalDialog(context, l10n),
                      ),
                      const Divider(),
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        child: Card(
                          key: const Key('settings-backup-card'),
                          child: ListTile(
                            key: const Key('settings-backup-open'),
                            leading: const Icon(Icons.backup_outlined),
                            title: Text(
                              _t(
                                context,
                                'Sicherung & Import',
                                'Backup & Import',
                              ),
                            ),
                            subtitle: Text(
                              _t(
                                context,
                                'Android Auto Backup aktivierbar · Spielstand '
                                    'manuell exportieren oder importieren',
                                'Supports Android Auto Backup · Manually '
                                    'export or import your savegame',
                              ),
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
                        const Divider(),
                        ListTile(
                          key: const Key('settings-export-logs'),
                          leading: const Icon(Icons.description_outlined),
                          title: Text(
                            _t(context, 'Logs exportieren', 'Export logs'),
                          ),
                          subtitle: Text(
                            _t(
                              context,
                              'Diagnose-Logs lokal exportieren. Es werden '
                                  'keine personenbezogenen Daten erhoben.',
                              'Export local diagnostic logs. No personal data '
                                  'is collected.',
                            ),
                            key: const Key('settings-export-logs-note'),
                          ),
                          onTap: () => _handleExportLogs(context),
                        ),
                      ],
                      const Divider(),
                      ListTile(
                        key: const Key('settings-delete-save'),
                        title: Text(l10n.settings_screen_delete_save),
                        subtitle: Text(l10n.settings_screen_delete_save_hint),
                        textColor: Theme.of(context).colorScheme.error,
                        onTap: () => _confirmDeleteSave(context, l10n),
                      ),
                      const Divider(),
                      ValueListenableBuilder<bool>(
                        valueListenable: examsEnabled,
                        builder: (context, isEnabled, _) => ListTile(
                          title: Text(l10n.settings_screen_exams_enabled),
                          subtitle: isEnabled
                              ? null
                              : Text(l10n.settings_screen_exams_disabled_hint),
                          trailing: Switch(
                            key: const Key('settings-exams-enabled'),
                            value: isEnabled,
                            onChanged: onExamsEnabledChanged,
                          ),
                        ),
                      ),
                      const Divider(),
                      ListTile(
                        key: const Key('settings-app-version'),
                        title: Text(_t(context, 'App-Version', 'App version')),
                        trailing: Text(appVersion),
                      ),
                      if (debugMenuEnabled && onOpenDebugMenu != null) ...[
                        const Divider(),
                        ListTile(
                          key: const Key('settings-debug-menu'),
                          leading: const Icon(Icons.bug_report_outlined),
                          title: Text(_t(context, 'Debug-Menü', 'Debug menu')),
                          subtitle: Text(
                            _t(
                              context,
                              'Nur im Debug-Build verfügbar',
                              'Available in debug builds only',
                            ),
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
        );
      },
    );
  }

  Widget _localeTile(String title, bool selected, VoidCallback onTap) =>
      ListTile(
        title: Text(title),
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

String _t(BuildContext context, String de, String en) =>
    Localizations.localeOf(context).languageCode == 'de' ? de : en;
