import 'package:growcrafter_academy/game/scene_manager.dart';
import 'package:material_ui/material_ui.dart';

/// Interactive preview of the imported city-map artwork.
///
/// The master image is intentionally loaded from the import area, not marked
/// as runtime-approved. Hotspot positions remain subject to visual calibration.
final class CityMapScreen extends StatelessWidget {
  const CityMapScreen({
    required this.sceneLabels,
    this.disabledReasons = const {},
    required this.currentScene,
    required this.title,
    required this.backLabel,
    required this.onBack,
    required this.onSelect,
    super.key,
  });

  final Map<SceneId, String> sceneLabels;
  final Map<SceneId, String> disabledReasons;
  final SceneId currentScene;
  final String title;
  final String backLabel;
  final VoidCallback onBack;
  final ValueChanged<SceneId> onSelect;

  static const _mapAsset =
      'game_assets/scenes/city_map/l1_base/city_master.webp';

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: const Color(0xFFF2D9B3),
    body: SafeArea(
      child: LayoutBuilder(
        builder: (context, _) {
          return Stack(
            fit: StackFit.expand,
            children: [
              Center(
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
                              const ColoredBox(
                                color: Color(0xFFE6C9A4),
                                child: Center(
                                  child: Icon(Icons.map_outlined, size: 72),
                                ),
                              ),
                        ),
                        _point(
                          context,
                          SceneId.s03Wohnzimmer,
                          left: mapConstraints.maxWidth * .17,
                          top: mapConstraints.maxHeight * .35,
                          icon: Icons.home_outlined,
                        ),
                        _point(
                          context,
                          SceneId.s01Growshop,
                          left: mapConstraints.maxWidth * .67,
                          top: mapConstraints.maxHeight * .42,
                          icon: Icons.storefront_outlined,
                        ),
                        _point(
                          context,
                          SceneId.s02Seedshop,
                          left: mapConstraints.maxWidth * .79,
                          top: mapConstraints.maxHeight * .56,
                          icon: Icons.local_florist_outlined,
                        ),
                        // Provisional positions remain subject to visual
                        // calibration after the city-map artwork is approved.
                        _point(
                          context,
                          SceneId.s05Stadtstrasse01,
                          left: mapConstraints.maxWidth * .25,
                          top: mapConstraints.maxHeight * .54,
                          icon: Icons.route_outlined,
                          disabledReason:
                              disabledReasons[SceneId.s05Stadtstrasse01],
                        ),
                        _point(
                          context,
                          SceneId.s06Stadtstrasse02,
                          left: mapConstraints.maxWidth * .53,
                          top: mapConstraints.maxHeight * .30,
                          icon: Icons.shopping_bag_outlined,
                          disabledReason:
                              disabledReasons[SceneId.s06Stadtstrasse02],
                        ),
                        _point(
                          context,
                          SceneId.s07Balkon,
                          left: mapConstraints.maxWidth * .16,
                          top: mapConstraints.maxHeight * .13,
                          icon: Icons.deck_outlined,
                          disabledReason:
                              disabledReasons[SceneId.s07Balkon],
                        ),
                        _point(
                          context,
                          SceneId.s08Stadtpark,
                          left: mapConstraints.maxWidth * .51,
                          top: mapConstraints.maxHeight * .62,
                          icon: Icons.nature_people_outlined,
                          disabledReason:
                              disabledReasons[SceneId.s08Stadtpark],
                        ),
                        _point(
                          context,
                          SceneId.s09JobLager,
                          left: mapConstraints.maxWidth * .76,
                          top: mapConstraints.maxHeight * .79,
                          icon: Icons.warehouse_outlined,
                          disabledReason:
                              disabledReasons[SceneId.s09JobLager],
                        ),
                        _point(
                          context,
                          SceneId.s10Entsorgung,
                          left: mapConstraints.maxWidth * .43,
                          top: mapConstraints.maxHeight * .79,
                          icon: Icons.recycling_outlined,
                          disabledReason:
                              disabledReasons[SceneId.s10Entsorgung],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Positioned(
                left: 12,
                top: 8,
                child: Material(
                  color: const Color(0xFFF2D9B3).withValues(alpha: .94),
                  borderRadius: BorderRadius.circular(14),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        key: const Key('city-map-back'),
                        tooltip: backLabel,
                        onPressed: onBack,
                        icon: const Icon(Icons.arrow_back),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(right: 16),
                        child: Text(
                          title,
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    ),
  );

  Widget _point(
    BuildContext context,
    SceneId scene, {
    required double left,
    required double top,
    required IconData icon,
    String? disabledReason,
  }) {
    final label = sceneLabels[scene] ?? scene.folderName;
    final enabled = disabledReason == null;
    final semanticLabel = enabled ? label : '$label. $disabledReason';
    final selected = enabled &&
        (currentScene == scene ||
            (scene == SceneId.s03Wohnzimmer &&
                currentScene == SceneId.s04SchlafzimmerGrowzelt));
    return Positioned(
      left: left,
      top: top,
      child: Tooltip(
        message: semanticLabel,
        child: Semantics(
          button: true,
          enabled: enabled,
          selected: selected,
          label: semanticLabel,
          child: Material(
            color: selected
                ? const Color(0xFF5FAE4B)
                : enabled
                ? const Color(0xFFFFF5E1)
                : const Color(0xFFD8C9B7),
            elevation: 5,
            borderRadius: BorderRadius.circular(12),
            child: InkWell(
              key: Key('city-map-destination-${scene.name}'),
              onTap: enabled ? () => onSelect(scene) : null,
              borderRadius: BorderRadius.circular(12),
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  minWidth: 52,
                  minHeight: 52,
                  maxWidth: 164,
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 8,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        enabled ? icon : Icons.lock_outline,
                        color: const Color(0xFF3B2A20),
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          label,
                          maxLines: 2,
                          softWrap: true,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Color(0xFF3B2A20),
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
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
