import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:growcrafter_academy/app/audio_service.dart';
import 'package:growcrafter_academy/app/game_session.dart';
import 'package:growcrafter_academy/core/legal/cang_rules.dart';
import 'package:growcrafter_academy/core/legal/possession_policy.dart';
import 'package:growcrafter_academy/core/sim/harvest/harvest_process.dart';
import 'package:growcrafter_academy/l10n/generated/app_localizations.dart';
import 'package:growcrafter_academy/ui/comic/comic_panel.dart';
import 'package:material_ui/material_ui.dart';

/// Functional S10 fallback while no runtime scene manifest is available.
class DisposalScreen extends ConsumerStatefulWidget {
  const DisposalScreen({required this.onBack, this.onPlayAudio, super.key});
  final VoidCallback onBack;
  final ValueChanged<AudioCue>? onPlayAudio;
  @override
  ConsumerState<DisposalScreen> createState() => _DisposalScreenState();
}

class _DisposalScreenState extends ConsumerState<DisposalScreen> {
  List<StoredHarvest> _stored(List<Object?> entries) {
    final result = <StoredHarvest>[];
    for (final raw in entries) {
      if (raw is! Map ||
          (raw['stage'] != HarvestProcessStage.stored.name &&
              raw['stage'] != HarvestProcessStage.completed.name))
        continue;
      final id = raw['id'];
      final strain = raw['strainId'];
      final weight = raw['storedWeightGrams'] ?? raw['dryWeightGrams'];
      if (id is String && strain is String && weight is num && weight > 0) {
        result.add(
          StoredHarvest(
            id: id,
            strainId: strain,
            dryWeightGrams: weight.toDouble(),
          ),
        );
      }
    }
    return result;
  }

  Map<String, double> _defaults(List<StoredHarvest> items) {
    final total = items.fold<double>(
      0,
      (sum, item) => sum + item.dryWeightGrams,
    );
    var capacity = maximumResidencePossessionGrams;
    final values = <String, double>{};
    for (var i = 0; i < items.length; i++) {
      final item = items[i];
      final keep = i == items.length - 1
          ? capacity.clamp(0, item.dryWeightGrams).toDouble()
          : (item.dryWeightGrams / total * maximumResidencePossessionGrams)
                .clamp(0, capacity)
                .toDouble();
      values[item.id] = keep;
      capacity -= keep;
    }
    return values;
  }

  Future<void> _confirm(List<StoredHarvest> items) async {
    final values = _defaults(items);
    final l10n = AppLocalizations.of(context)!;
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, update) => AlertDialog(
          title: Text(l10n.harvest_screen_disposal_title),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.harvest_screen_disposal_body(
                    maximumResidencePossessionGrams.toStringAsFixed(0),
                  ),
                ),
                for (var i = 0; i < items.length; i++) ...[
                  const SizedBox(height: 12),
                  Text(
                    l10n.harvest_screen_disposal_harvest_amount(
                      (i + 1).toString(),
                      values[items[i].id]!.toStringAsFixed(1),
                    ),
                  ),
                  Slider(
                    value: values[items[i].id]!,
                    min: 0,
                    max: items[i].dryWeightGrams,
                    onChanged: (value) =>
                        update(() => values[items[i].id] = value),
                  ),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text(l10n.menu_cancel),
            ),
            FilledButton(
              key: const Key('disposal-confirm'),
              onPressed: () {
                Navigator.pop(dialogContext);
                _apply(items, values);
              },
              child: Text(l10n.harvest_screen_disposal_confirm),
            ),
          ],
        ),
      ),
    );
  }

  void _apply(List<StoredHarvest> items, Map<String, double> values) {
    final session = ref.read(gameSessionProvider.notifier);
    final state = session.currentState;
    if (state == null) return;
    try {
      final result = disposeSurplus(
        harvests: items,
        gramsToKeepByHarvestId: values,
      );
      final kept = {for (final item in result.remainingHarvests) item.id: item};
      final updated = <Object?>[];
      for (final raw in state.harvests) {
        if (raw is! Map ||
            (raw['stage'] != HarvestProcessStage.stored.name &&
                raw['stage'] != HarvestProcessStage.completed.name)) {
          updated.add(raw);
          continue;
        }
        final entry = Map<String, Object?>.from(raw);
        final id = entry['id'];
        if (id is! String || !values.containsKey(id)) {
          updated.add(entry);
          continue;
        }
        final original = items.firstWhere((item) => item.id == id);
        final remaining = kept[id]?.dryWeightGrams ?? 0.0;
        updated.add({
          ...entry,
          'storedWeightGrams': remaining,
          'surplusDisposed': remaining < original.dryWeightGrams,
        });
      }
      session
        ..currentState = state.copyWith(harvests: updated)
        ..pendingEvents = [if (result.event != null) result.event!]
        ..scheduleSave();
      widget.onPlayAudio?.call(AudioCue.uiConfirm);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppLocalizations.of(context)!.harvest_screen_disposal_result(
              result.disposedGrams.toStringAsFixed(1),
              result.remainingGrams.toStringAsFixed(1),
            ),
          ),
        ),
      );
    } on Object {
      widget.onPlayAudio?.call(AudioCue.uiError);
      if (mounted)
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              AppLocalizations.of(context)!.harvest_screen_disposal_invalid,
            ),
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final game = ref.watch(gameSessionProvider);
    final items = _stored(game?.harvests ?? const []);
    final total = items.fold<double>(
      0,
      (sum, item) => sum + item.dryWeightGrams,
    );
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          key: const Key('disposal-back'),
          tooltip: MaterialLocalizations.of(context).backButtonTooltip,
          onPressed: widget.onBack,
          icon: const Icon(Icons.arrow_back),
        ),
        title: Text(l10n.harvest_screen_disposal_title),
      ),
      body: ComicPanel(
        child: game == null
            ? const Center(child: CircularProgressIndicator())
            : ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Card(
                    key: const Key('disposal-runtime-fallback'),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text(
                        l10n.harvest_screen_disposal_body(
                          maximumResidencePossessionGrams.toStringAsFixed(0),
                        ),
                      ),
                    ),
                  ),
                  Card(
                    child: ListTile(
                      title: Text(
                        l10n.harvest_screen_storage_total(
                          total.toStringAsFixed(1),
                        ),
                      ),
                      subtitle: Text(items.length.toString()),
                    ),
                  ),
                  if (items.isEmpty)
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Text(l10n.harvest_screen_empty),
                      ),
                    ),
                  if (total > maximumResidencePossessionGrams)
                    FilledButton(
                      key: const Key('disposal-open'),
                      onPressed: () => _confirm(items),
                      child: Text(l10n.harvest_screen_dispose_surplus),
                    ),
                  if (total <= maximumResidencePossessionGrams &&
                      items.isNotEmpty)
                    Text(l10n.harvest_screen_storage_legal),
                ],
              ),
      ),
    );
  }
}
