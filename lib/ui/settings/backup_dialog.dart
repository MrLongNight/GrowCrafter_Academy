import 'package:flutter/services.dart';
import 'package:growcrafter_academy/l10n/generated/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// Active tab displayed inside [BackupDialog].
enum BackupDialogTab {
  /// Export the current savegame.
  export,

  /// Import a savegame JSON payload after overwrite confirmation.
  import,
}

/// Modal dialog for manual savegame export and import.
class BackupDialog extends StatefulWidget {
  /// Creates a savegame backup and restore dialog.
  const new({
    this.onExportSave,
    this.onImportSave,
    this.onPickImportJson,
    this.initialTab = BackupDialogTab.export,
    super.key,
  });

  /// Opens [BackupDialog] as a modal dialog.
  static Future<void> show(
    BuildContext context, {
    Future<String> Function()? onExportSave,
    Future<String?> Function(String rawJson)? onImportSave,
    Future<String?> Function()? onPickImportJson,
    BackupDialogTab initialTab = BackupDialogTab.export,
  }) => showDialog<void>(
    context: context,
    builder: (_) => BackupDialog(
      onExportSave: onExportSave,
      onImportSave: onImportSave,
      onPickImportJson: onPickImportJson,
      initialTab: initialTab,
    ),
  );

  /// Exports the active savegame as a JSON string or shareable file path.
  final Future<String> Function()? onExportSave;

  /// Validates and imports raw JSON, returning null or a localized error.
  final Future<String?> Function(String rawJson)? onImportSave;

  /// Optional picker supplying a savegame JSON string for import.
  final Future<String?> Function()? onPickImportJson;

  /// Initial tab displayed when the dialog opens.
  final BackupDialogTab initialTab;

  @override
  State<BackupDialog> createState() => _BackupDialogState();
}

class _BackupDialogState extends State<BackupDialog> {
  late BackupDialogTab _tab = widget.initialTab;
  final _importController = TextEditingController();
  bool _busy = false;
  bool _copied = false;
  bool _awaitingConfirm = false;
  String? _exportedResult;
  String? _exportError;
  String? _importStatus;
  bool _importIsError = false;

  @override
  void dispose() {
    _importController.dispose();
    super.dispose();
  }

  bool _looksLikeJson(String v) =>
      v.trimLeft().startsWith('{') || v.trimLeft().startsWith('[');

  Future<void> _handleExport() async {
    final onExport = widget.onExportSave;
    if (onExport == null || _busy) return;
    setState(() {
      _busy = true;
      _exportError = null;
      _copied = false;
    });
    try {
      final result = await onExport();
      if (mounted) setState(() => _exportedResult = result);
    } on Object catch (error) {
      if (mounted) setState(() => _exportError = '$error');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _handleCopyExport() async {
    final value = _exportedResult;
    if (value == null || value.isEmpty) return;
    await Clipboard.setData(ClipboardData(text: value));
    if (mounted) setState(() => _copied = true);
  }

  Future<void> _handlePickImport() async {
    final onPick = widget.onPickImportJson;
    if (onPick == null || _busy) return;
    try {
      final picked = await onPick();
      if (!mounted || picked == null || picked.isEmpty) return;
      setState(() {
        _importController.text = picked;
        _awaitingConfirm = false;
        _importStatus = null;
      });
    } on Object catch (error) {
      if (mounted) _setImportFeedback('$error', isError: true);
    }
  }

  void _setImportFeedback(String? msg, {required bool isError}) => setState(() {
    _awaitingConfirm = false;
    _importIsError = isError;
    _importStatus = msg;
  });

  void _requestImportConfirm() {
    if (widget.onImportSave == null || _busy) return;
    if (_importController.text.trim().isEmpty) {
      _setImportFeedback(
        _t(
          context,
          'Bitte füge zuerst einen Spielstand-JSON-Text ein.',
          'Please paste a savegame JSON string first.',
        ),
        isError: true,
      );
      return;
    }
    setState(() {
      _awaitingConfirm = true;
      _importStatus = null;
    });
  }

  Future<void> _confirmImport() async {
    final onImport = widget.onImportSave;
    if (onImport == null || _busy) return;
    setState(() {
      _busy = true;
      _importStatus = null;
    });
    try {
      final error = await onImport(_importController.text);
      if (!mounted) return;
      final ok = _t(
        context,
        'Spielstand erfolgreich importiert.',
        'Savegame imported successfully.',
      );
      _setImportFeedback(error ?? ok, isError: error != null);
    } on Object catch (error) {
      if (mounted) _setImportFeedback('$error', isError: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return AlertDialog(
      title: Text(_t(context, 'Sicherung & Import', 'Backup & Import')),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              _noticeBox(
                context,
                const Key('backup-android-auto-backup-note'),
                Icons.cloud_done_outlined,
                scheme.surfaceContainerHighest,
                scheme.onSurface,
                _t(
                  context,
                  'Android Auto Backup sichert den lokalen Spielstand '
                      'automatisch (bis 25 MB), sofern auf dem Gerät aktiviert.',
                  'Android Auto Backup automatically backs up your local '
                      'savegame (up to 25 MB) when enabled on your device.',
                ),
              ),
              const SizedBox(height: 8),
              _noticeBox(
                context,
                const Key('backup-coins-warning'),
                Icons.warning_amber_rounded,
                scheme.tertiaryContainer,
                scheme.onTertiaryContainer,
                _t(
                  context,
                  'Hinweis: Alle Coins sind ausschließlich im lokalen '
                      'Spielstand gespeichert. Ein Import überschreibt deinen '
                      'aktuellen Spielstand inklusive Coins.',
                  'Notice: All coins are stored only inside the local '
                      'savegame. Importing overwrites your current savegame '
                      'including coins.',
                ),
              ),
              const SizedBox(height: 12),
              SegmentedButton<BackupDialogTab>(
                segments: [
                  ButtonSegment(
                    value: BackupDialogTab.export,
                    icon: const Icon(Icons.upload_file_outlined),
                    label: Text(_t(context, 'Export', 'Export')),
                  ),
                  ButtonSegment(
                    value: BackupDialogTab.import,
                    icon: const Icon(Icons.download_outlined),
                    label: Text(_t(context, 'Import', 'Import')),
                  ),
                ],
                selected: {_tab},
                onSelectionChanged: (s) => setState(() {
                  _tab = s.first;
                  _awaitingConfirm = false;
                }),
              ),
              const SizedBox(height: 12),
              ...(_tab == BackupDialogTab.export
                  ? _exportWidgets(context, scheme, textTheme)
                  : _importWidgets(context, scheme, textTheme, l10n)),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.menu_cancel),
        ),
      ],
    );
  }

  List<Widget> _exportWidgets(
    BuildContext context,
    ColorScheme scheme,
    TextTheme textTheme,
  ) {
    final exported = _exportedResult;
    final statusLabel = exported != null && _looksLikeJson(exported)
        ? _t(context, 'Exportierte JSON-Daten:', 'Exported JSON:')
        : _t(context, 'Freigebbarer Dateipfad:', 'Shareable file path:');
    final copyLabel = _copied
        ? _t(context, 'In Zwischenablage kopiert', 'Copied')
        : _t(context, 'In Zwischenablage kopieren', 'Copy');
    return [
      FilledButton.icon(
        key: const Key('backup-export-trigger'),
        onPressed: widget.onExportSave == null || _busy ? null : _handleExport,
        icon: Icon(_busy ? Icons.hourglass_top_outlined : Icons.save_alt),
        label: Text(_t(context, 'Spielstand exportieren', 'Export savegame')),
      ),
      if (_exportError != null) ...[
        const SizedBox(height: 10),
        Text(
          _exportError!,
          key: const Key('backup-export-error'),
          style: textTheme.bodyMedium?.copyWith(color: scheme.error),
        ),
      ],
      if (exported != null) ...[
        const SizedBox(height: 10),
        Text(
          statusLabel,
          key: const Key('backup-export-status'),
          style: textTheme.labelLarge?.copyWith(color: scheme.primary),
        ),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: scheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(10),
          ),
          child: SelectableText(
            exported,
            key: const Key('backup-export-output'),
            maxLines: 6,
            style: textTheme.bodySmall?.copyWith(fontFamily: 'monospace'),
          ),
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          key: const Key('backup-export-copy'),
          onPressed: _handleCopyExport,
          icon: Icon(_copied ? Icons.check : Icons.copy_outlined),
          label: Text(copyLabel),
        ),
      ],
    ];
  }

  List<Widget> _importWidgets(
    BuildContext context,
    ColorScheme scheme,
    TextTheme textTheme,
    AppLocalizations l10n,
  ) => [
    if (widget.onPickImportJson != null) ...[
      OutlinedButton.icon(
        key: const Key('backup-pick-file-button'),
        onPressed: _busy ? null : _handlePickImport,
        icon: const Icon(Icons.folder_open_outlined),
        label: Text(_t(context, 'JSON-Datei wählen', 'Pick JSON file')),
      ),
      const SizedBox(height: 8),
    ],
    TextField(
      key: const Key('backup-import-input'),
      controller: _importController,
      minLines: 4,
      maxLines: 6,
      onChanged: (_) {
        if (_awaitingConfirm || _importStatus != null) {
          _setImportFeedback(null, isError: false);
        }
      },
      decoration: InputDecoration(
        border: const OutlineInputBorder(),
        labelText: _t(context, 'Spielstand-JSON', 'Savegame JSON'),
        hintText: _t(context, 'JSON hier einfügen …', 'Paste JSON here …'),
      ),
    ),
    const SizedBox(height: 10),
    if (!_awaitingConfirm)
      FilledButton.icon(
        key: const Key('backup-import-submit'),
        onPressed: widget.onImportSave == null || _busy
            ? null
            : _requestImportConfirm,
        icon: const Icon(Icons.restore_outlined),
        label: Text(_t(context, 'Spielstand importieren', 'Import savegame')),
      )
    else
      _noticeBox(
        context,
        const Key('backup-import-confirm-box'),
        Icons.warning_outlined,
        scheme.errorContainer,
        scheme.onErrorContainer,
        _t(
          context,
          'Aktuellen Spielstand wirklich überschreiben? Dieser Schritt '
              'ersetzt auch deinen gespeicherten Coin-Stand.',
          'Overwrite your current savegame? This also replaces your '
              'saved coin balance.',
        ),
        actions: [
          TextButton(
            key: const Key('backup-import-confirm-cancel'),
            onPressed: _busy
                ? null
                : () => setState(() => _awaitingConfirm = false),
            child: Text(l10n.menu_cancel),
          ),
          FilledButton(
            key: const Key('backup-import-confirm-action'),
            style: FilledButton.styleFrom(
              backgroundColor: scheme.error,
              foregroundColor: scheme.onError,
            ),
            onPressed: _busy ? null : _confirmImport,
            child: Text(
              _t(context, 'Überschreiben bestätigen', 'Confirm overwrite'),
            ),
          ),
        ],
      ),
    if (_importStatus != null) ...[
      const SizedBox(height: 10),
      Text(
        _importStatus!,
        key: const Key('backup-import-status'),
        style: textTheme.bodyMedium?.copyWith(
          color: _importIsError ? scheme.error : scheme.primary,
        ),
      ),
    ],
  ];

  Widget _noticeBox(
    BuildContext context,
    Key key,
    IconData icon,
    Color bg,
    Color fg,
    String text, {
    List<Widget> actions = const [],
  }) => Container(
    key: key,
    padding: const EdgeInsets.all(10),
    decoration: BoxDecoration(
      color: bg,
      borderRadius: BorderRadius.circular(12),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 20, color: fg),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                text,
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(color: fg),
              ),
            ),
          ],
        ),
        if (actions.isNotEmpty) ...[
          const SizedBox(height: 8),
          Wrap(alignment: WrapAlignment.end, spacing: 8, children: actions),
        ],
      ],
    ),
  );
}

String _t(BuildContext context, String de, String en) =>
    Localizations.localeOf(context).languageCode == 'de' ? de : en;
