import 'dart:convert';

import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:growcrafter_academy/core/state/game_state.dart';
import 'package:growcrafter_academy/core/time/sim_clock.dart';
import 'package:growcrafter_academy/l10n/generated/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// Developer debug menu restricted strictly to debug builds.
class DebugMenuScreen extends StatefulWidget {
  /// Creates the debug menu screen.
  ///
  /// When [isDebugBuild] is false, all debug controls and state snapshots are
  /// omitted and only a neutral unavailable placeholder is rendered.
  const new({
    this.isDebugBuild = kDebugMode,
    this.state,
    this.onAdvanceTime,
    this.onAddCoins,
    this.onUnlockMvpCore,
    this.onAdvancePlantStage,
    this.onOpenCharacterEditor,
    this.readRecentLogs,
    super.key,
  });

  /// Release guard flag; defaults to `kDebugMode`.
  final bool isDebugBuild;

  /// Current game state snapshot to inspect.
  final GameState? state;

  /// Advances simulation time by the chosen duration.
  final ValueChanged<Duration>? onAdvanceTime;

  /// Grants the chosen amount of test coins.
  final ValueChanged<int>? onAddCoins;

  /// Unlocks the MVP core progression for instant playtesting.
  final VoidCallback? onUnlockMvpCore;

  /// Advances active plants to the next growth stage.
  final VoidCallback? onAdvancePlantStage;

  /// Opens character selection so the C01 editor can be used in a saved game.
  final VoidCallback? onOpenCharacterEditor;

  /// Reads recent diagnostic log lines for display.
  final List<String> Function()? readRecentLogs;

  @override
  State<DebugMenuScreen> createState() => _DebugMenuScreenState();
}

class _DebugMenuScreenState extends State<DebugMenuScreen> {
  String _formatSimClock(GameState? state) {
    if (state == null) return '—';
    try {
      return SimClock.fromState(state.sim).simNow.toIso8601String();
    } on Object {
      return '—';
    }
  }

  String _formatSeed(GameState? state) {
    final raw = state?.rng['rootSeed'];
    if (raw is! String || raw.isEmpty) return '—';
    final numeric = BigInt.tryParse(raw, radix: 16);
    return numeric == null ? '0x$raw' : '0x$raw ($numeric)';
  }

  String _formatSaveJson(GameState? state) {
    if (state == null) {
      return AppLocalizations.of(context)!.debug_menu_no_savegame_loaded;
    }
    return const JsonEncoder.withIndent('  ').convert(state.toJson());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    if (!widget.isDebugBuild) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.academy_nav_unavailable)),
        body: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text(
                l10n.academy_nav_unavailable,
                key: const Key('debug-unavailable-placeholder'),
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ),
      );
    }

    final state = widget.state;
    final logs = widget.readRecentLogs?.call() ?? const <String>[];
    final textTheme = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocalizations.of(context)!.settings_extra_debug_menu),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildStateCard(context, state, textTheme),
                  const SizedBox(height: 12),
                  _buildActionsCard(context, textTheme),
                  const SizedBox(height: 12),
                  Card(
                    child: ExpansionTile(
                      key: const Key('debug-save-json-tile'),
                      title: Text(
                        AppLocalizations.of(context)!
                            .debug_menu_save_json_snapshot,
                      ),
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                          child: _monoContainer(
                            context,
                            scheme,
                            textTheme,
                            const Key('debug-save-json-content'),
                            _formatSaveJson(state),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  _buildLogsCard(context, logs, scheme, textTheme),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStateCard(
    BuildContext context,
    GameState? state,
    TextTheme textTheme,
  ) => Card(
    key: const Key('debug-state-card'),
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            AppLocalizations.of(context)!.debug_menu_game_state,
            style: textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          _metricRow(
            context,
            const Key('debug-rng-seed'),
            AppLocalizations.of(context)!.debug_menu_rng_seed,
            _formatSeed(state),
          ),
          _metricRow(
            context,
            const Key('debug-sim-clock'),
            AppLocalizations.of(context)!.debug_menu_sim_clock,
            _formatSimClock(state),
          ),
          _metricRow(
            context,
            const Key('debug-coins'),
            AppLocalizations.of(context)!.debug_menu_coins,
            state == null ? '—' : '${state.wallet.coins}',
          ),
          _metricRow(
            context,
            const Key('debug-plant-count'),
            AppLocalizations.of(context)!.debug_menu_plants,
            state == null ? '—' : '${state.plants.length}',
          ),
        ],
      ),
    ),
  );

  Widget _buildActionsCard(BuildContext context, TextTheme textTheme) => Card(
    key: const Key('debug-actions-card'),
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            AppLocalizations.of(context)!.debug_menu_time_actions,
            style: textTheme.titleMedium,
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _timeBtn('debug-advance-1h', '+1h', const Duration(hours: 1)),
              _timeBtn('debug-advance-1d', '+1d', const Duration(days: 1)),
              _timeBtn('debug-advance-7d', '+7d', const Duration(days: 7)),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _actionBtn(
                'debug-add-coins-500',
                AppLocalizations.of(context)!.debug_menu_k_500_coins,
                widget.onAddCoins == null
                    ? null
                    : () => widget.onAddCoins!(500),
              ),
              _actionBtn(
                'debug-unlock-mvp-core',
                AppLocalizations.of(context)!.debug_menu_unlock_mvp_core,
                widget.onUnlockMvpCore,
              ),
              _actionBtn(
                'debug-advance-plant-stage',
                AppLocalizations.of(context)!.debug_menu_advance_plant_stage,
                widget.onAdvancePlantStage,
              ),
              _actionBtn(
                'debug-open-c01-editor',
                'C01-CHARAKTEREDITOR',
                widget.onOpenCharacterEditor,
              ),
            ],
          ),
        ],
      ),
    ),
  );

  Widget _buildLogsCard(
    BuildContext context,
    List<String> logs,
    ColorScheme scheme,
    TextTheme textTheme,
  ) => Card(
    key: const Key('debug-logs-card'),
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  AppLocalizations.of(context)!.debug_menu_recent_logs,
                  style: textTheme.titleMedium,
                ),
              ),
              IconButton(
                key: const Key('debug-refresh-logs'),
                tooltip: AppLocalizations.of(context)!.debug_menu_refresh_logs,
                onPressed: () => setState(() {}),
                icon: const Icon(Icons.refresh),
              ),
            ],
          ),
          const SizedBox(height: 8),
          _monoContainer(
            context,
            scheme,
            textTheme,
            const Key('debug-recent-logs'),
            logs.isEmpty
                ? AppLocalizations.of(context)!
                      .debug_menu_no_log_entries_available
                : logs.join('\n'),
          ),
        ],
      ),
    ),
  );

  Widget _timeBtn(String id, String label, Duration delta) => OutlinedButton(
    key: Key(id),
    onPressed: widget.onAdvanceTime == null
        ? null
        : () => widget.onAdvanceTime!(delta),
    child: Text(label),
  );

  Widget _actionBtn(String id, String label, VoidCallback? onPressed) =>
      FilledButton.tonal(
        key: Key(id),
        onPressed: onPressed,
        child: Text(label),
      );

  Widget _metricRow(BuildContext context, Key k, String label, String value) =>
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 110,
              child: Text(label, style: Theme.of(context).textTheme.bodyMedium),
            ),
            Expanded(
              child: SelectableText(
                value,
                key: k,
                style: Theme.of(context).textTheme.bodyMedium
                    ?.copyWith(fontFamily: 'monospace'),
              ),
            ),
          ],
        ),
      );

  Widget _monoContainer(
    BuildContext context,
    ColorScheme scheme,
    TextTheme textTheme,
    Key key,
    String text,
  ) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(10),
    decoration: BoxDecoration(
      color: scheme.surfaceContainerHighest,
      borderRadius: BorderRadius.circular(10),
    ),
    child: SelectableText(
      text,
      key: key,
      style: textTheme.bodySmall?.copyWith(fontFamily: 'monospace'),
    ),
  );
}
