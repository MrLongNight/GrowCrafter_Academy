import 'package:flutter/rendering.dart';
import 'package:growcrafter_academy/game/asset_registry.dart';
import 'package:growcrafter_academy/game/scene_manager.dart';
import 'package:growcrafter_academy/ui/comic/comic_palette.dart';
import 'package:growcrafter_academy/ui/comic/comic_panel.dart';
import 'package:material_ui/material_ui.dart';

/// Localized text supplied by AppLocalizations at the application boundary.
final class WorldSceneLabels {
  /// Creates the copy used by the home, warehouse and disposal scenes.
  const WorldSceneLabels({
    required this.livingRoom,
    required this.jobWarehouse,
    required this.disposalStation,
    required this.assetFallback,
    required this.tablet,
    required this.notebook,
    required this.bedroomDoor,
    required this.apartmentDoor,
    required this.startShift,
    required this.disposeSurplus,
    this.sceneTitle = '',
  });

  /// Current scene title supplied by the localized app layer.
  final String sceneTitle;

  /// Living-room scene title.
  final String livingRoom;

  /// Warehouse scene title.
  final String jobWarehouse;

  /// Disposal scene title.
  final String disposalStation;

  /// Notice shown when approved artwork is unavailable.
  final String assetFallback;

  /// Accessible label for the Academy tablet hotspot.
  final String tablet;

  /// Accessible label for the journal hotspot.
  final String notebook;

  /// Accessible label for the bedroom door.
  final String bedroomDoor;

  /// Accessible label for the apartment exit.
  final String apartmentDoor;

  /// Accessible label for the job-shift hotspot.
  final String startShift;

  /// Accessible label for the surplus-disposal hotspot.
  final String disposeSurplus;
}

/// Full 16:9 backgrounds and stage objects for non-shop MVP world scenes.
/// Only approved runtime entries in [AssetRegistry] are displayed. `_NEW` and
/// `_QA` source assets stay outside runtime until approved and synced.
class WorldSceneStages extends StatelessWidget {
  /// Creates a stage for [scene] with time-specific artwork where available.
  const WorldSceneStages({
    required this.registry,
    required this.scene,
    required this.hourOfDay,
    required this.labels,
    super.key,
  });

  /// Approved runtime asset lookup.
  final AssetRegistry registry;

  /// Scene whose background is being displayed.
  final SceneId scene;

  /// Local hour in the range [0..23].
  final int hourOfDay;

  /// Localized scene labels.
  final WorldSceneLabels labels;

  @override
  Widget build(BuildContext context) {
    final sceneId = scene.folderName;
    final base =
        registry.findSceneFile(sceneId, 'cleanplate_full.webp') ??
        registry.findSceneFile(sceneId, 'opposite_view_full.webp');
    final isLivingRoom = scene == SceneId.s03Wohnzimmer;
    final isCityScene = switch (scene) {
      SceneId.s05Stadtstrasse01 ||
      SceneId.s06Stadtstrasse02 ||
      SceneId.s08Stadtpark => true,
      _ => false,
    };
    final dayPeriod = SceneManager.dayPeriodForHour(hourOfDay);
    final skySceneId = scene == SceneId.s08Stadtpark
        ? SceneId.s06Stadtstrasse02.folderName
        : sceneId;
    final sky = isCityScene
        ? registry.findSceneFile(
            skySceneId,
            'sky_${dayPeriod.name}_full.webp',
          )
        : null;
    final window = isLivingRoom
        ? registry.findSceneFile(
            sceneId,
            hourOfDay >= 6 && hourOfDay < 20
                ? 'window_view_day_full.webp'
                : 'window_view_night_full.webp',
          )
        : null;
    final light = _sceneLight(registry, scene, hourOfDay, dayPeriod);
    final title = switch (scene) {
      SceneId.s03Wohnzimmer => labels.livingRoom,
      SceneId.s09JobLager => labels.jobWarehouse,
      SceneId.s10Entsorgung => labels.disposalStation,
      _ => labels.sceneTitle.isEmpty ? labels.assetFallback : labels.sceneTitle,
    };

    return ClipRect(
      child: DecoratedBox(
        key: Key('world-stage-' + scene.folderName),
        decoration: const BoxDecoration(color: Color(0xFFD4DBD7)),
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (sky != null)
              Image.asset(
                sky.file,
                fit: BoxFit.cover,
                key: const Key('world-stage-sky'),
                errorBuilder: (_, _, _) => const SizedBox.shrink(),
              ),
            if (window != null)
              Image.asset(
                window.file,
                fit: BoxFit.cover,
                key: const Key('world-stage-window'),
                errorBuilder: (_, _, _) => const SizedBox.shrink(),
              ),
            if (base != null)
              Image.asset(
                base.file,
                fit: BoxFit.cover,
                key: const Key('world-stage-cleanplate'),
                errorBuilder: (_, _, _) => const SizedBox.shrink(),
              ),
            if (light != null)
              _ScreenBlend(
                child: Image.asset(
                  light.file,
                  fit: BoxFit.cover,
                  key: const Key('world-stage-light'),
                  errorBuilder: (_, _, _) => const SizedBox.shrink(),
                ),
              ),
            if (base == null)
              _FallbackScene(scene: scene, title: title, labels: labels),
          ],
        ),
      ),
    );
  }
}

AssetManifestEntry? _sceneLight(
  AssetRegistry registry,
  SceneId scene,
  int hourOfDay,
  SceneDayPeriod dayPeriod,
) {
  final selection = switch (scene) {
    SceneId.s03Wohnzimmer when hourOfDay >= 6 && hourOfDay < 18 =>
      (scene.folderName, 'sunbeams_day_full.webp'),
    SceneId.s05Stadtstrasse01 when hourOfDay >= 6 && hourOfDay < 10 =>
      (scene.folderName, 'sunbeams_morning_full.webp'),
    SceneId.s05Stadtstrasse01 when dayPeriod == SceneDayPeriod.night =>
      (scene.folderName, 'street_night_lamps_full.webp'),
    SceneId.s06Stadtstrasse02
        when dayPeriod == SceneDayPeriod.day && hourOfDay >= 12 =>
      (scene.folderName, 'sunbeams_afternoon_full.webp'),
    SceneId.s06Stadtstrasse02 when dayPeriod == SceneDayPeriod.night =>
      (scene.folderName, 'shopwindows_lamps_night_full.webp'),
    SceneId.s08Stadtpark when dayPeriod == SceneDayPeriod.day =>
      (scene.folderName, 'park_sunbeams_day_full.webp'),
    SceneId.s08Stadtpark when dayPeriod != SceneDayPeriod.day =>
      (scene.folderName, 'park_lamps_dusk_night_full.webp'),
    _ => null,
  };
  if (selection == null) return null;
  return registry.findSceneFile(selection.$1, selection.$2);
}

class _FallbackScene extends StatelessWidget {
  const _FallbackScene({
    required this.scene,
    required this.title,
    required this.labels,
  });

  final SceneId scene;
  final String title;
  final WorldSceneLabels labels;

  @override
  Widget build(BuildContext context) {
    final icon = switch (scene) {
      SceneId.s03Wohnzimmer => Icons.weekend_outlined,
      SceneId.s09JobLager => Icons.inventory_2_outlined,
      SceneId.s10Entsorgung => Icons.delete_outline,
      _ => Icons.home_work_outlined,
    };
    return ColoredBox(
      key: Key('world-stage-artwork-pending-${scene.folderName}'),
      color: ComicPalette.paper,
      child: Center(
        child: ComicPanel(
          backgroundColor: ComicPalette.paperLight,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 78, color: ComicPalette.ink),
              const SizedBox(height: 12),
              Text(
                title,
                style: Theme.of(context).textTheme.headlineSmall,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 6),
              Text(labels.assetFallback, textAlign: TextAlign.center),
            ],
          ),
        ),
      ),
    );
  }
}

class _ScreenBlend extends SingleChildRenderObjectWidget {
  const _ScreenBlend({required super.child});

  @override
  RenderObject createRenderObject(BuildContext context) => _ScreenBlendRender();
}

class _ScreenBlendRender extends RenderProxyBox {
  @override
  void paint(PaintingContext context, Offset offset) {
    if (child == null) return;
    context.canvas.saveLayer(
      offset & size,
      Paint()..blendMode = BlendMode.screen,
    );
    super.paint(context, offset);
    context.canvas.restore();
  }
}
