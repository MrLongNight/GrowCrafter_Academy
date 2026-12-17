import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:growcrafter_academy/app/game_session.dart';
import 'package:growcrafter_academy/core/journal/grow_journal.dart';
import 'package:growcrafter_academy/core/journal/journal_sample.dart';
import 'package:growcrafter_academy/l10n/generated/app_localizations.dart';
import 'package:growcrafter_academy/ui/comic/comic_device_frames.dart';
import 'package:material_ui/material_ui.dart';

/// Displays recorded environment samples and player actions from `GrowJournal`.
class JournalScreen extends ConsumerWidget {
  /// Creates the Grow Journal screen.
  const new({required this.onBack, super.key});

  /// Returns to the dashboard.
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final game = ref.watch(gameSessionProvider);
    final samples = <JournalSample>[];
    final actionEntries = <Map<String, Object?>>[];
    if (game != null) {
      for (final raw in game.journal) {
        if (raw is! Map<String, Object?>) continue;
        if (raw['recordType'] == 'growJournal' ||
            raw['kind'] == 'growJournal') {
          try {
            final parsed = GrowJournal.fromJson(raw);
            samples.addAll(parsed.samples);
          } on Object {
            // Skip malformed legacy journal records safely.
          }
        } else if (raw.containsKey('actionType')) {
          actionEntries.add(raw);
        }
      }
    }

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          key: const Key('journal-back'),
          tooltip: MaterialLocalizations.of(context).backButtonTooltip,
          onPressed: onBack,
          icon: const Icon(Icons.arrow_back),
        ),
        title: Text(AppLocalizations.of(context)!.journal_grow_journal),
      ),
      body: LayoutBuilder(
        builder: (context, constraints) => ComicNotebookFrame(
          child: SizedBox(
            height: constraints.maxHeight - 42,
            child: SafeArea(
              child: samples.isEmpty && actionEntries.isEmpty
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Text(
                          AppLocalizations.of(context)!
                              .journal_no_journal_entries_yet_start,
                          key: const Key('journal-empty-state'),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    )
                  : ListView(
                      padding: const EdgeInsets.all(16),
                      children: [
                        if (samples.isNotEmpty) ...[
                          Text(
                            AppLocalizations.of(context)!
                                .journal_climate_plant_timeline(samples.length),
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 8),
                          for (final sample in samples.reversed.take(20))
                            Card(
                              margin: const EdgeInsets.only(bottom: 8),
                              child: ListTile(
                                leading: const Icon(Icons.thermostat_outlined),
                                // l10n-ignore: numeric telemetry reading
                                title: Text(
                                  '${sample.temperatureCelsius.toStringAsFixed(1)} °C · '
                                  '${sample.humidityPercent.toStringAsFixed(0)} % RH',
                                ),
                                subtitle: Text(
                                  AppLocalizations.of(
                                    context,
                                  )!.journal_moisture_stress(
                                    sample.moisturePercent.toStringAsFixed(0),
                                    sample.stressPercent.toStringAsFixed(0),
                                  ),
                                ),
                              ),
                            ),
                          const SizedBox(height: 16),
                        ],
                        if (actionEntries.isNotEmpty) ...[
                          Text(
                            AppLocalizations.of(context)!
                                .journal_recent_actions(actionEntries.length),
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 8),
                          for (final entry in actionEntries.reversed.take(30))
                            Card(
                              margin: const EdgeInsets.only(bottom: 8),
                              child: ListTile(
                                leading: const Icon(Icons.history),
                                // l10n-ignore: raw action type identifier from journal
                                title: Text('${entry['actionType'] ?? ''}'),
                                // l10n-ignore: ISO-8601 UTC timestamp from journal
                                subtitle: Text('${entry['atUtc'] ?? ''}'),
                              ),
                            ),
                        ],
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
