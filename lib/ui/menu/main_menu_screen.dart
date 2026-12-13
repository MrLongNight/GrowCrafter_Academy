import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:growcrafter_academy/app/game_session.dart';
import 'package:growcrafter_academy/l10n/generated/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// Main entry point. Only implemented destinations are actionable.
class MainMenuScreen extends ConsumerWidget {
  const MainMenuScreen({
    required this.sessionReady,
    required this.canExit,
    required this.onContinue,
    required this.onNewGame,
    required this.onOpenGrowRoom,
    required this.onOpenSettings,
    required this.onExit,
    super.key,
  });

  final bool sessionReady;
  final bool canExit;
  final ValueChanged<BuildContext> onContinue;
  final ValueChanged<BuildContext> onNewGame;
  final ValueChanged<BuildContext> onOpenGrowRoom;
  final ValueChanged<BuildContext> onOpenSettings;
  final VoidCallback onExit;

  Future<void> _confirmNewGame(BuildContext context, bool hasSave) async {
    final l10n = AppLocalizations.of(context)!;
    if (hasSave) {
      final accepted = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: Text(l10n.menu_new_game_confirm_title),
          content: Text(l10n.menu_new_game_confirm_body),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(l10n.menu_cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(l10n.menu_confirm),
            ),
          ],
        ),
      );
      if (accepted != true || !context.mounted) return;
    }
    onNewGame(context);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final game = ref.watch(gameSessionProvider);
    final hasSave = game != null;
    final canContinue = sessionReady && hasSave;
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: const Color(0xFF101A18),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final wide = constraints.maxWidth >= 760;
            final brand = ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 88,
                    height: 88,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: colors.primary, width: 2),
                      color: const Color(0xFF1D302A),
                    ),
                    child: Icon(
                      Icons.eco_rounded,
                      size: 48,
                      color: colors.primary,
                    ),
                  ),
                  const SizedBox(height: 28),
                  Text(
                    l10n.app_shell_title,
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    l10n.menu_subtitle,
                    style: Theme.of(context).textTheme.titleMedium
                        ?.copyWith(color: Colors.white70),
                  ),
                ],
              ),
            );
            final actions = ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  FilledButton.icon(
                    key: const Key('menu-continue'),
                    onPressed: canContinue ? () => onContinue(context) : null,
                    icon: const Icon(Icons.play_arrow_rounded),
                    label: Text(l10n.menu_continue),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    key: const Key('menu-new-game'),
                    onPressed: sessionReady
                        ? () => _confirmNewGame(context, hasSave)
                        : null,
                    icon: const Icon(Icons.add_rounded),
                    label: Text(l10n.menu_new_game),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    key: const Key('menu-grow-room'),
                    onPressed: canContinue
                        ? () => onOpenGrowRoom(context)
                        : null,
                    icon: const Icon(Icons.spa_outlined),
                    label: Text(l10n.menu_grow_room),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    key: const Key('menu-settings'),
                    onPressed: () => onOpenSettings(context),
                    icon: const Icon(Icons.settings_outlined),
                    label: Text(l10n.home_screen_settings_action),
                  ),
                  if (!sessionReady) ...[
                    const SizedBox(height: 16),
                    Text(
                      l10n.menu_waiting,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodySmall
                          ?.copyWith(color: Colors.white70),
                    ),
                  ],
                  if (canExit) ...[
                    const SizedBox(height: 24),
                    TextButton.icon(
                      key: const Key('menu-exit'),
                      onPressed: onExit,
                      icon: const Icon(Icons.exit_to_app_rounded),
                      label: Text(l10n.menu_exit),
                    ),
                  ],
                ],
              ),
            );

            return Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: wide
                    ? Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Flexible(child: brand),
                          const SizedBox(width: 56),
                          actions,
                        ],
                      )
                    : Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [brand, const SizedBox(height: 36), actions],
                      ),
              ),
            );
          },
        ),
      ),
    );
  }
}
