import 'package:growcrafter_academy/game/scene_manager.dart';
import 'package:material_ui/material_ui.dart';

/// Central game hub and primary start page for GrowCrafter Academy.
///
/// The city map connects world destinations with the academy, journal,
/// inventory, GrowLink, work and settings. Hotspot positions remain subject
/// to visual calibration against the final approved artwork.
final class CityMapScreen extends StatelessWidget {
  const CityMapScreen({
    required this.sceneLabels,
    required this.currentScene,
    required this.title,
    required this.onSelect,
    this.disabledReasons = const {},
    this.sceneStatuses = const {},
    this.backLabel = '',
    this.onBack,
    this.academyLabel,
    this.onOpenAcademy,
    this.journalLabel,
    this.onOpenJournal,
    this.inventoryLabel,
    this.onOpenInventory,
    this.growLinkLabel,
    this.onOpenGrowLink,
    this.workLabel,
    this.onOpenWork,
    this.settingsLabel,
    this.onOpenSettings,
    this.characterLabel,
    this.onOpenCharacterDesigner,
    super.key,
  });

  final Map<SceneId, String> sceneLabels;
  final Map<SceneId, String> disabledReasons;
  final Map<SceneId, SceneRuntimeStatus> sceneStatuses;
  final SceneId currentScene;
  final String title;
  final String backLabel;
  final VoidCallback? onBack;
  final ValueChanged<SceneId> onSelect;
  final String? academyLabel;
  final VoidCallback? onOpenAcademy;
  final String? journalLabel;
  final VoidCallback? onOpenJournal;
  final String? inventoryLabel;
  final VoidCallback? onOpenInventory;
  final String? growLinkLabel;
  final VoidCallback? onOpenGrowLink;
  final String? workLabel;
  final VoidCallback? onOpenWork;
  final String? settingsLabel;
  final VoidCallback? onOpenSettings;
  final String? characterLabel;
  final VoidCallback? onOpenCharacterDesigner;

  static const _mapAsset =
      'game_assets/scenes/city_map/l1_base/city_master.webp';

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: Theme.of(context).scaffoldBackgroundColor,
    body: SafeArea(
      child: Stack(
        fit: StackFit.expand,
        children: [
          Center(
            child: InteractiveViewer(
              key: const Key('city-map-interactive-viewer'),
              minScale: 1,
              maxScale: 2.25,
              child: AspectRatio(
                aspectRatio: 16 / 9,
                child: LayoutBuilder(
                  builder: (context, mapConstraints) => Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.asset(
                        _mapAsset,
                        key: const Key('city-map-artwork'),
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) =>
                            ColoredBox(
                              color: Theme.of(context).colorScheme.surface,
                              child: const Center(
                                child: Icon(Icons.map_outlined, size: 72),
                              ),
                            ),
                      ),
                      _point(
                        context,
                        SceneId.s03Wohnzimmer,
                        left: mapConstraints.maxWidth * 0.19,
                        top: mapConstraints.maxHeight * 0.44,
                        icon: Icons.home_outlined,
                      ),
                      _point(
                        context,
                        SceneId.s01Growshop,
                        left: mapConstraints.maxWidth * 0.54,
                        top: mapConstraints.maxHeight * 0.50,
                        icon: Icons.storefront_outlined,
                      ),
                      _point(
                        context,
                        SceneId.s02Seedshop,
                        left: mapConstraints.maxWidth * 0.70,
                        top: mapConstraints.maxHeight * 0.62,
                        icon: Icons.local_florist_outlined,
                      ),
                      _point(
                        context,
                        SceneId.s08Stadtpark,
                        left: mapConstraints.maxWidth * 0.24,
                        top: mapConstraints.maxHeight * 0.18,
                        icon: Icons.nature_people_outlined,
                        disabledReason: disabledReasons[SceneId.s08Stadtpark],
                      ),
                      _point(
                        context,
                        SceneId.s09JobLager,
                        left: mapConstraints.maxWidth * 0.74,
                        top: mapConstraints.maxHeight * 0.20,
                        icon: Icons.warehouse_outlined,
                        disabledReason: disabledReasons[SceneId.s09JobLager],
                      ),
                      _point(
                        context,
                        SceneId.s10Entsorgung,
                        left: mapConstraints.maxWidth * 0.55,
                        top: mapConstraints.maxHeight * 0.29,
                        icon: Icons.recycling_outlined,
                        disabledReason: disabledReasons[SceneId.s10Entsorgung],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            left: 12,
            right: 12,
            top: 8,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final titlePill = Material(
                  color: Theme.of(context).colorScheme.surface
                      .withValues(alpha: 0.90),
                  borderRadius: BorderRadius.circular(14),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (onBack != null)
                        IconButton(
                          key: const Key('city-map-back'),
                          tooltip: backLabel,
                          onPressed: onBack,
                          icon: const Icon(Icons.arrow_back),
                        ),
                      Flexible(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 10,
                          ),
                          child: Text(
                            title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
                final actionPill = Material(
                  color: Theme.of(context).colorScheme.surface
                      .withValues(alpha: 0.90),
                  borderRadius: BorderRadius.circular(14),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _actionButton(
                          'academy',
                          Icons.school_outlined,
                          academyLabel,
                          onOpenAcademy,
                        ),
                        _actionButton(
                          'journal',
                          Icons.menu_book_outlined,
                          journalLabel,
                          onOpenJournal,
                        ),
                        _actionButton(
                          'inventory',
                          Icons.backpack_outlined,
                          inventoryLabel,
                          onOpenInventory,
                        ),
                        _actionButton(
                          'growlink',
                          Icons.phone_iphone_outlined,
                          growLinkLabel,
                          onOpenGrowLink,
                        ),
                        _actionButton(
                          'work',
                          Icons.work_outline,
                          workLabel,
                          onOpenWork,
                        ),
                        _actionButton(
                          'character',
                          Icons.person_outline,
                          characterLabel,
                          onOpenCharacterDesigner,
                        ),
                        _actionButton(
                          'settings',
                          Icons.settings_outlined,
                          settingsLabel,
                          onOpenSettings,
                        ),
                      ],
                    ),
                  ),
                );
                final hasActions =
                    (academyLabel != null && onOpenAcademy != null) ||
                    (journalLabel != null && onOpenJournal != null) ||
                    (inventoryLabel != null && onOpenInventory != null) ||
                    (growLinkLabel != null && onOpenGrowLink != null) ||
                    (workLabel != null && onOpenWork != null) ||
                    (characterLabel != null &&
                        onOpenCharacterDesigner != null) ||
                    (settingsLabel != null && onOpenSettings != null);
                if (!hasActions) {
                  return Align(
                    alignment: Alignment.centerLeft,
                    child: titlePill,
                  );
                }
                if (constraints.maxWidth < 580) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Align(alignment: Alignment.centerLeft, child: titlePill),
                      const SizedBox(height: 6),
                      Align(
                        alignment: Alignment.centerRight,
                        child: SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: actionPill,
                        ),
                      ),
                    ],
                  );
                }
                return Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(child: titlePill),
                    const SizedBox(width: 8),
                    actionPill,
                  ],
                );
              },
            ),
          ),
        ],
      ),
    ),
  );

  Widget _actionButton(
    String name,
    IconData icon,
    String? label,
    VoidCallback? onPressed,
  ) {
    if (label == null || onPressed == null) return const SizedBox.shrink();
    return IconButton(
      key: Key('city-map-$name'),
      tooltip: label,
      onPressed: onPressed,
      icon: Icon(icon),
    );
  }

  Widget _point(
    BuildContext context,
    SceneId scene, {
    required double left,
    required double top,
    required IconData icon,
    String? disabledReason,
  }) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final label = sceneLabels[scene] ?? scene.folderName;
    final status = sceneStatuses[scene] ?? SceneManager.defaultStatusFor(scene);
    final enabled =
        disabledReason == null && status == SceneRuntimeStatus.playable;
    if (!enabled) {
      return const SizedBox.shrink();
    }
    final semanticLabel = enabled || disabledReason == null
        ? label
        : '$label. $disabledReason';
    final selected =
        enabled &&
        (currentScene == scene ||
            (scene == SceneId.s03Wohnzimmer &&
                currentScene == SceneId.s04SchlafzimmerGrowzelt));
    final markerColor = selected
        ? scheme.primary
        : enabled
        ? scheme.surface.withValues(alpha: 0.90)
        : scheme.surface.withValues(alpha: 0.58);
    final foregroundColor = selected ? scheme.onPrimary : scheme.onSurface;
    return Positioned(
      left: left,
      top: top,
      child: Tooltip(
        triggerMode: enabled
            ? TooltipTriggerMode.longPress
            : TooltipTriggerMode.tap,
        message: semanticLabel,
        child: Semantics(
          button: true,
          enabled: enabled,
          selected: selected,
          label: semanticLabel,
          child: Material(
            color: markerColor,
            elevation: selected ? 3 : 1,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
              side: BorderSide(
                color: scheme.outline.withValues(alpha: enabled ? 1 : 0.48),
                width: 1.5,
              ),
            ),
            child: InkWell(
              key: Key('city-map-destination-${scene.name}'),
              onTap: enabled ? () => onSelect(scene) : null,
              borderRadius: BorderRadius.circular(18),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minWidth: enabled ? 58 : 48,
                  minHeight: 48,
                  maxWidth: enabled ? 150 : 48,
                ),
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: enabled ? 7 : 5,
                    vertical: 5,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        enabled ? icon : Icons.lock_outline,
                        size: 17,
                        color: foregroundColor.withValues(
                          alpha: enabled ? 1 : 0.72,
                        ),
                      ),
                      if (enabled) ...[
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            label,
                            maxLines: 1,
                            softWrap: false,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: foregroundColor,
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                            ),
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
      ),
    );
  }
}
