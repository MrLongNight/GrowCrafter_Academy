import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:growcrafter_academy/app/game_session.dart';
import 'package:growcrafter_academy/core/sim/climate/tent_climate.dart';
import 'package:growcrafter_academy/core/sim/diagnosis/diagnosis.dart';
import 'package:growcrafter_academy/core/state/game_state.dart';
import 'package:growcrafter_academy/l10n/generated/app_localizations.dart';
import 'package:growcrafter_academy/ui/home/home_screen.dart';
import 'package:growcrafter_academy/ui/theme/academy_theme.dart';
import 'package:material_ui/material_ui.dart';

/// Responsive Academy frame around the currently implemented dashboard.
class AcademyShellScreen extends ConsumerWidget {
  const AcademyShellScreen({
    required this.onReturnToMenu,
    required this.onOpenGame,
    required this.onOpenSettings,
    this.onOpenAcademy,
    this.onOpenShop,
    this.onOpenJournal,
    super.key,
  });

  final VoidCallback onReturnToMenu;
  final VoidCallback onOpenGame;
  final VoidCallback onOpenSettings;
  final VoidCallback? onOpenAcademy;
  final VoidCallback? onOpenShop;
  final VoidCallback? onOpenJournal;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final game = ref.watch(gameSessionProvider);
    final scheme = Theme.of(context).colorScheme;
    final needsAttention = _needsPlantAttention(game);

    return Scaffold(
      backgroundColor: scheme.surface,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final useBottomNavigation = constraints.maxWidth < 600;
            final expandedNavigation = constraints.maxWidth >= 900;
            final content = Column(
              children: [
                _AcademyTopBar(
                  showCoins: constraints.maxWidth >= 440 && game != null,
                  coinCount: game?.wallet.coins,
                  showTimeHud: constraints.maxWidth >= 600,
                  realTimeUtc: game?.lastSeenUtc,
                  timeFactorLabel: game?.time.permanentFactor.name,
                  needsAttention: needsAttention,
                  onOpenGame: onOpenGame,
                  onOpenSettings: onOpenSettings,
                ),
                Expanded(
                  child: HomeScreen(
                    showAppBar: false,
                    onOpenSettings: (_) => onOpenSettings(),
                    onOpenGame: (_) => onOpenGame(),
                  ),
                ),
              ],
            );

            if (useBottomNavigation) {
              return Column(
                children: [
                  Expanded(child: content),
                  _AcademyBottomNavigation(
                    onReturnToMenu: onReturnToMenu,
                    unavailableLabel: l10n.academy_nav_unavailable,
                    onOpenAcademy: onOpenAcademy,
                    onOpenShop: onOpenShop,
                    onOpenJournal: onOpenJournal,
                  ),
                ],
              );
            }

            return Row(
              children: [
                _AcademySideNavigation(
                  expanded: expandedNavigation,
                  onReturnToMenu: onReturnToMenu,
                  unavailableLabel: l10n.academy_nav_unavailable,
                  onOpenAcademy: onOpenAcademy,
                  onOpenShop: onOpenShop,
                  onOpenJournal: onOpenJournal,
                ),
                Expanded(child: content),
              ],
            );
          },
        ),
      ),
    );
  }
}

final _navigationShortcuts = <ShortcutActivator, Intent>{
  LogicalKeySet(LogicalKeyboardKey.arrowDown): const NextFocusIntent(),
  LogicalKeySet(LogicalKeyboardKey.arrowRight): const NextFocusIntent(),
  LogicalKeySet(LogicalKeyboardKey.arrowUp): const PreviousFocusIntent(),
  LogicalKeySet(LogicalKeyboardKey.arrowLeft): const PreviousFocusIntent(),
};

class _AcademyTopBar extends StatelessWidget {
  const _AcademyTopBar({
    required this.showCoins,
    required this.coinCount,
    required this.showTimeHud,
    required this.realTimeUtc,
    required this.timeFactorLabel,
    required this.needsAttention,
    required this.onOpenGame,
    required this.onOpenSettings,
  });

  final bool showCoins;
  final int? coinCount;
  final bool showTimeHud;
  final DateTime? realTimeUtc;
  final String? timeFactorLabel;
  final bool needsAttention;
  final VoidCallback onOpenGame;
  final VoidCallback onOpenSettings;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;

    return Container(
      height: 68,
      padding: const EdgeInsets.symmetric(horizontal: AcademySpacing.large),
      decoration: BoxDecoration(
        color: scheme.surface,
        border: Border(bottom: BorderSide(color: scheme.outlineVariant)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              l10n.app_shell_title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.titleLarge
                  ?.copyWith(fontWeight: FontWeight.w800),
            ),
          ),
          if (showCoins && coinCount != null) ...[
            Container(
              constraints: const BoxConstraints(minHeight: 40),
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: scheme.secondaryContainer,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.toll_outlined,
                    size: 18,
                    color: scheme.onSecondaryContainer,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    l10n.academy_shell_coins(coinCount!),
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: scheme.onSecondaryContainer,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AcademySpacing.small),
          ],
          if (showTimeHud && realTimeUtc != null) ...[
            _AcademyHudPill(
              key: const Key('academy-hud-real-time'),
              icon: Icons.schedule_outlined,
              label: _realTimeLabel(context),
              value: MaterialLocalizations.of(
                context,
              ).formatTimeOfDay(TimeOfDay.fromDateTime(realTimeUtc!.toLocal())),
            ),
            const SizedBox(width: AcademySpacing.small),
          ],
          if (showTimeHud && timeFactorLabel != null) ...[
            _AcademyHudPill(
              key: const Key('academy-hud-time-factor'),
              icon: Icons.speed_outlined,
              label: _speedFactorLabel(context),
              value: timeFactorLabel!,
            ),
            const SizedBox(width: AcademySpacing.small),
          ],
          if (needsAttention)
            Padding(
              padding: const EdgeInsets.only(right: AcademySpacing.small),
              child: Semantics(
                label: _attentionLabel(context),
                child: Tooltip(
                  message: _attentionLabel(context),
                  child: Container(
                    key: const Key('academy-hud-attention'),
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: scheme.tertiaryContainer,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Icon(
                      Icons.priority_high_rounded,
                      color: scheme.onTertiaryContainer,
                    ),
                  ),
                ),
              ),
            ),
          IconButton(
            key: const Key('academy-open-grow-room'),
            tooltip: l10n.menu_grow_room,
            onPressed: onOpenGame,
            icon: const Icon(Icons.videogame_asset_outlined),
          ),
          IconButton(
            key: const Key('academy-open-settings'),
            tooltip: l10n.home_screen_settings_action,
            onPressed: onOpenSettings,
            icon: const Icon(Icons.settings_outlined),
          ),
        ],
      ),
    );
  }
}

class _AcademyHudPill extends StatelessWidget {
  const _AcademyHudPill({
    required this.icon,
    required this.label,
    required this.value,
    super.key,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      constraints: const BoxConstraints(minHeight: 40),
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 17, color: scheme.onSurfaceVariant),
          const SizedBox(width: 6),
          Semantics(
            label: '$label: $value',
            child: Text(value, style: Theme.of(context).textTheme.labelLarge),
          ),
        ],
      ),
    );
  }
}

bool _needsPlantAttention(GameState? game) {
  if (game == null) return false;
  final rawClimate = game.room.additionalFields['tentClimate'];
  final climateData = rawClimate is Map<String, Object?> ? rawClimate : null;
  double readClimateValue(String key, double fallback) {
    final value = climateData?[key];
    return value is num && value.toDouble().isFinite
        ? value.toDouble()
        : fallback;
  }

  final climate = TentClimate(
    temperatureCelsius: readClimateValue(
      'temperatureCelsius',
      game.room.environment.temperatureCelsius,
    ),
    relativeHumidityPercent: readClimateValue(
      'relativeHumidityPercent',
      game.room.environment.relativeHumidityPercent,
    ),
    airExchangeEffectiveness: readClimateValue(
      'airExchangeEffectiveness',
      0,
    ).clamp(0, 1).toDouble(),
  );
  return game.plants.any(
    (plant) =>
        plant.health > 0 &&
        plant.rootHealth > 0 &&
        Diagnosis.forPlant(plant, climate).isNotEmpty,
  );
}

// l10n-ignore: HUD accessibility labels are supplied in both supported locales.
String _realTimeLabel(BuildContext context) =>
    Localizations.localeOf(context).languageCode == 'de'
    ? 'Uhrzeit'
    : 'Current time';

// l10n-ignore: HUD accessibility labels are supplied in both supported locales.
String _speedFactorLabel(BuildContext context) =>
    Localizations.localeOf(context).languageCode == 'de'
    ? 'Zeitfaktor'
    : 'Time factor';

// l10n-ignore: HUD accessibility labels are supplied in both supported locales.
String _attentionLabel(BuildContext context) =>
    Localizations.localeOf(context).languageCode == 'de'
    ? 'Pflanze braucht Aufmerksamkeit'
    : 'Plant needs attention';

class _AcademySideNavigation extends StatelessWidget {
  const _AcademySideNavigation({
    required this.expanded,
    required this.onReturnToMenu,
    required this.unavailableLabel,
    this.onOpenAcademy,
    this.onOpenShop,
    this.onOpenJournal,
  });

  final bool expanded;
  final VoidCallback onReturnToMenu;
  final String unavailableLabel;
  final VoidCallback? onOpenAcademy;
  final VoidCallback? onOpenShop;
  final VoidCallback? onOpenJournal;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context)!;

    return Container(
      key: const Key('academy-side-navigation'),
      width: expanded ? 224 : 76,
      color: scheme.surfaceContainerLow,
      padding: const EdgeInsets.symmetric(
        horizontal: AcademySpacing.small,
        vertical: AcademySpacing.medium,
      ),
      child: Shortcuts(
        shortcuts: _navigationShortcuts,
        child: FocusTraversalGroup(
          policy: ReadingOrderTraversalPolicy(),
          child: Column(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: scheme.primaryContainer,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(Icons.eco_rounded, color: scheme.primary, size: 28),
              ),
              const SizedBox(height: AcademySpacing.xLarge),
              _AcademyNavEntry(
                entryKey: const Key('academy-nav-home'),
                focusLabel: 'academy-nav-home',
                label: l10n.academy_nav_home,
                icon: Icons.home_outlined,
                expanded: expanded,
                selected: true,
              ),
              _AcademyNavEntry(
                entryKey: const Key('academy-nav-learning'),
                focusLabel: 'academy-nav-learning',
                label: l10n.academy_nav_learning,
                icon: Icons.menu_book_outlined,
                expanded: expanded,
                onTap: onOpenAcademy,
                unavailableLabel: onOpenAcademy == null
                    ? unavailableLabel
                    : null,
              ),
              _AcademyNavEntry(
                entryKey: const Key('academy-nav-shop'),
                focusLabel: 'academy-nav-shop',
                label: l10n.academy_nav_shop,
                icon: Icons.storefront_outlined,
                expanded: expanded,
                onTap: onOpenShop,
                unavailableLabel: onOpenShop == null ? unavailableLabel : null,
              ),
              _AcademyNavEntry(
                entryKey: const Key('academy-nav-diary'),
                focusLabel: 'academy-nav-diary',
                label: l10n.academy_nav_diary,
                icon: Icons.auto_stories_outlined,
                expanded: expanded,
                onTap: onOpenJournal,
                unavailableLabel: onOpenJournal == null
                    ? unavailableLabel
                    : null,
              ),
              const Spacer(),
              _AcademyNavEntry(
                entryKey: const Key('academy-nav-menu'),
                focusLabel: 'academy-nav-menu',
                label: l10n.academy_nav_menu,
                icon: Icons.menu_rounded,
                expanded: expanded,
                onTap: onReturnToMenu,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AcademyBottomNavigation extends StatelessWidget {
  const _AcademyBottomNavigation({
    required this.onReturnToMenu,
    required this.unavailableLabel,
    this.onOpenAcademy,
    this.onOpenShop,
    this.onOpenJournal,
  });

  final VoidCallback onReturnToMenu;
  final String unavailableLabel;
  final VoidCallback? onOpenAcademy;
  final VoidCallback? onOpenShop;
  final VoidCallback? onOpenJournal;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;

    return Container(
      key: const Key('academy-bottom-navigation'),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        border: Border(top: BorderSide(color: scheme.outlineVariant)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: AcademySpacing.xSmall),
      child: Shortcuts(
        shortcuts: _navigationShortcuts,
        child: FocusTraversalGroup(
          policy: ReadingOrderTraversalPolicy(),
          child: Row(
            children: [
              Expanded(
                child: _AcademyNavEntry(
                  entryKey: const Key('academy-nav-home'),
                  focusLabel: 'academy-nav-home',
                  label: l10n.academy_nav_home,
                  icon: Icons.home_outlined,
                  compactBottom: true,
                  selected: true,
                ),
              ),
              Expanded(
                child: _AcademyNavEntry(
                  entryKey: const Key('academy-nav-learning'),
                  focusLabel: 'academy-nav-learning',
                  label: l10n.academy_nav_learning,
                  icon: Icons.menu_book_outlined,
                  compactBottom: true,
                  onTap: onOpenAcademy,
                  unavailableLabel: onOpenAcademy == null
                      ? unavailableLabel
                      : null,
                ),
              ),
              Expanded(
                child: _AcademyNavEntry(
                  entryKey: const Key('academy-nav-shop'),
                  focusLabel: 'academy-nav-shop',
                  label: l10n.academy_nav_shop,
                  icon: Icons.storefront_outlined,
                  compactBottom: true,
                  onTap: onOpenShop,
                  unavailableLabel: onOpenShop == null
                      ? unavailableLabel
                      : null,
                ),
              ),
              Expanded(
                child: _AcademyNavEntry(
                  entryKey: const Key('academy-nav-diary'),
                  focusLabel: 'academy-nav-diary',
                  label: l10n.academy_nav_diary,
                  icon: Icons.auto_stories_outlined,
                  compactBottom: true,
                  onTap: onOpenJournal,
                  unavailableLabel: onOpenJournal == null
                      ? unavailableLabel
                      : null,
                ),
              ),
              Expanded(
                child: _AcademyNavEntry(
                  entryKey: const Key('academy-nav-menu'),
                  focusLabel: 'academy-nav-menu',
                  label: l10n.academy_nav_menu,
                  icon: Icons.menu_rounded,
                  compactBottom: true,
                  onTap: onReturnToMenu,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AcademyNavEntry extends StatefulWidget {
  const _AcademyNavEntry({
    required this.entryKey,
    required this.focusLabel,
    required this.label,
    required this.icon,
    this.expanded = false,
    this.compactBottom = false,
    this.selected = false,
    this.unavailableLabel,
    this.onTap,
  });

  final Key entryKey;
  final String focusLabel;
  final String label;
  final IconData icon;
  final bool expanded;
  final bool compactBottom;
  final bool selected;
  final String? unavailableLabel;
  final VoidCallback? onTap;

  @override
  State<_AcademyNavEntry> createState() => _AcademyNavEntryState();
}

class _AcademyNavEntryState extends State<_AcademyNavEntry> {
  late final FocusNode _focusNode;

  @override
  void initState() {
    super.initState();
    _focusNode = FocusNode(debugLabel: widget.focusLabel);
    if (widget.selected) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _focusNode.requestFocus();
      });
    }
  }

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final enabled = widget.onTap != null;
    final background = widget.selected
        ? scheme.primaryContainer
        : Colors.transparent;
    final foreground = widget.selected
        ? scheme.onPrimaryContainer
        : enabled
        ? scheme.onSurface
        : scheme.onSurface.withValues(alpha: 0.48);

    return Tooltip(
      message: enabled ? widget.label : widget.unavailableLabel ?? widget.label,
      child: Semantics(
        label: enabled || widget.selected
            ? widget.label
            : '${widget.label}. ${widget.unavailableLabel}',
        button: enabled,
        enabled: enabled,
        selected: widget.selected,
        child: Focus(
          focusNode: _focusNode,
          autofocus: widget.selected,
          canRequestFocus: enabled || widget.selected,
          child: Material(
            color: background,
            borderRadius: BorderRadius.circular(14),
            child: InkWell(
              key: widget.entryKey,
              onTap: widget.onTap,
              canRequestFocus: false,
              borderRadius: BorderRadius.circular(14),
              child: SizedBox(
                width: widget.compactBottom
                    ? double.infinity
                    : widget.expanded
                    ? 204
                    : 56,
                height: widget.compactBottom ? 64 : 56,
                child: widget.compactBottom
                    ? Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(widget.icon, size: 21, color: foreground),
                          const SizedBox(height: 2),
                          Text(
                            widget.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.labelSmall
                                ?.copyWith(color: foreground),
                          ),
                        ],
                      )
                    : Row(
                        mainAxisAlignment: widget.expanded
                            ? MainAxisAlignment.start
                            : MainAxisAlignment.center,
                        children: [
                          const SizedBox(width: 12),
                          Icon(widget.icon, size: 22, color: foreground),
                          if (widget.expanded) ...[
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                widget.label,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context).textTheme.labelLarge
                                    ?.copyWith(color: foreground),
                              ),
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
  }
}
