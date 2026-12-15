import 'package:material_ui/material_ui.dart';
import 'package:growcrafter_academy/core/events/game_event.dart';
import 'package:growcrafter_academy/ui/events/game_event_mapper.dart';
import 'package:growcrafter_academy/l10n/generated/app_localizations.dart';

/// Presents the real-time and simulation results of an offline catch-up.
class OfflineSummaryDialog extends StatelessWidget {
  /// Creates the offline summary dialog.
  const OfflineSummaryDialog({required this.summary, super.key});

  /// Aggregated offline result.
  final OfflineSummary summary;

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    return AlertDialog(
      key: const Key('offline-summary-dialog'),
      title: Text(_t(context, 'Während du weg warst', 'While you were away')),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(localizeGameEvent(localizations, summary)),
            const SizedBox(height: 16),
            _summaryRow(
              context,
              _t(context, 'Echtzeit vergangen', 'Real time elapsed'),
              _duration(summary.realTime),
            ),
            _summaryRow(
              context,
              _t(context, 'Simulationszeit', 'Simulation time'),
              _duration(summary.simulatedTime),
            ),
            _summaryRow(
              context,
              _t(context, 'Phasenwechsel', 'Stage changes'),
              summary.phaseChanges.toString(),
            ),
            _summaryRow(
              context,
              _t(context, 'Verdienst', 'Coins earned'),
              summary.coinsEarned.toString() + ' Coins',
            ),
            _summaryRow(
              context,
              _t(context, 'Pflanzenverluste', 'Plant losses'),
              summary.deaths.length.toString(),
            ),
            if (summary.warnings.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(
                _t(context, 'Hinweise', 'Warnings'),
                style: Theme.of(context).textTheme.titleSmall,
              ),
              for (final warning in summary.warnings)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.warning_amber, size: 18),
                      const SizedBox(width: 8),
                      Expanded(child: Text(_warningLabel(context, warning))),
                    ],
                  ),
                ),
            ],
          ],
        ),
      ),
      actions: [
        FilledButton(
          key: const Key('offline-summary-continue'),
          onPressed: () => Navigator.of(context).pop(),
          child: Text(_t(context, 'Weiter', 'Continue')),
        ),
      ],
    );
  }

  Widget _summaryRow(BuildContext context, String label, String value) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(
      children: [
        Expanded(child: Text(label)),
        const SizedBox(width: 12),
        Text(value, style: const TextStyle(fontWeight: FontWeight.w700)),
      ],
    ),
  );

  String _duration(Duration duration) {
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);
    if (hours > 0) {
      return hours.toString() + ' h ' + minutes.toString() + ' min';
    }
    return duration.inMinutes.toString() + ' min';
  }

  String _warningLabel(BuildContext context, CatchUpWarningReason warning) =>
      switch (warning) {
        CatchUpWarningReason.clockMovedBackwards => _t(
          context,
          'Die Geräteuhr lag vor dem letzten Spielstand. Die Zeit wurde nicht zurückgerechnet.',
          'The device clock was earlier than the last save. Time was not reversed.',
        ),
        CatchUpWarningReason.catchUpCapped => _t(
          context,
          'Die Offline-Simulation wurde auf die zulässige Höchstdauer begrenzt.',
          'Offline simulation was limited to the maximum allowed duration.',
        ),
      };
}

String _t(BuildContext context, String de, String en) =>
    Localizations.localeOf(context).languageCode == 'de' ? de : en;
