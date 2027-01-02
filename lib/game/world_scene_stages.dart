import 'dart:async';

import 'package:flutter/rendering.dart';
import 'package:growcrafter_academy/game/asset_registry.dart';
import 'package:growcrafter_academy/game/scene_manager.dart';
import 'package:growcrafter_academy/ui/comic/comic_palette.dart';
import 'package:growcrafter_academy/ui/comic/comic_panel.dart';
import 'package:growcrafter_academy/ui/comic/comic_speech_bubble.dart';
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
    this.isRaining = false,
    required this.labels,
    this.sceneStatuses = const {},
    super.key,
  });

  /// Approved runtime asset lookup.
  final AssetRegistry registry;

  /// Scene whose background is being displayed.
  final SceneId scene;

  /// Local hour in the range [0..23].
  final int hourOfDay;

  /// Whether supported city scenes should use their approved rain state.
  final bool isRaining;

  /// Localized scene labels.
  final WorldSceneLabels labels;

  /// Optional runtime-status overrides for scenes with dynamic availability.
  final Map<SceneId, SceneRuntimeStatus> sceneStatuses;

  @override
  Widget build(BuildContext context) {
    final status = sceneStatuses[scene] ?? SceneManager.defaultStatusFor(scene);
    if (status == SceneRuntimeStatus.locked ||
        status == SceneRuntimeStatus.assetsMissing) {
      return const SizedBox.shrink(key: Key('world-stage-unavailable'));
    }
    final sceneId = scene.folderName;
    final base = scene == SceneId.s03Wohnzimmer
        ? (registry.findSceneFile(sceneId, 'opposite_view_full.webp') ??
              registry.findSceneFile(sceneId, 'cleanplate_full.webp'))
        : (registry.findSceneFile(sceneId, 'cleanplate_full.webp') ??
              registry.findSceneFile(sceneId, 'opposite_view_full.webp'));
    final isLivingRoom = scene == SceneId.s03Wohnzimmer;
    final isCityScene = switch (scene) {
      SceneId.s05Stadtstrasse01 ||
      SceneId.s06Stadtstrasse02 ||
      SceneId.s08Stadtpark => true,
      _ => false,
    };
    final dayPeriod = SceneManager.dayPeriodForHour(hourOfDay);
    final supportsRain =
        scene == SceneId.s05Stadtstrasse01 ||
        scene == SceneId.s06Stadtstrasse02;
    final showRain = isRaining && supportsRain;
    final skySceneId = scene == SceneId.s08Stadtpark
        ? SceneId.s06Stadtstrasse02.folderName
        : sceneId;
    final sky = isCityScene
        ? registry.findSceneFile(
            skySceneId,
            showRain ? 'sky_rain_full.webp' : 'sky_${dayPeriod.name}_full.webp',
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
        key: Key('world-stage-${scene.folderName}'),
        decoration: const BoxDecoration(color: Color(0xFFD4DBD7)),
        child: LayoutBuilder(
          builder: (context, constraints) => Stack(
            fit: StackFit.expand,
            children: [
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 700),
                switchInCurve: Curves.easeInOut,
                switchOutCurve: Curves.easeInOut,
                transitionBuilder: (child, animation) =>
                    FadeTransition(opacity: animation, child: child),
                child: sky == null
                    ? const SizedBox.shrink(key: ValueKey<String>('sky-empty'))
                    : KeyedSubtree(
                        key: ValueKey<String>(sky.file),
                        child: Image.asset(
                          sky.file,
                          fit: BoxFit.cover,
                          key: const Key('world-stage-sky'),
                          errorBuilder: (_, _, _) => const SizedBox.shrink(),
                        ),
                      ),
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
              if (_sceneMoodTint(scene, hourOfDay) case final tint?)
                Positioned.fill(
                  child: ColoredBox(
                    key: const Key('world-stage-mood-tint'),
                    color: tint,
                  ),
                ),
              for (final sprite in _sceneStaticSprites(registry, scene))
                _positionedSprite(registry, scene, sprite, constraints),
              for (final sprite in _sceneLoopSprites(registry, scene))
                _positionedLoop(registry, scene, sprite, constraints),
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
              _SceneEntryBubble(scene: scene),
            ],
          ),
        ),
      ),
    );
  }
}

/// Foreground depth objects rendered above the player to preserve occlusion.
class WorldSceneForeground extends StatelessWidget {
  /// Creates the L3 foreground layer for [scene].
  const WorldSceneForeground({
    required this.registry,
    required this.scene,
    this.isRaining = false,
    super.key,
  });

  /// Approved runtime asset lookup.
  final AssetRegistry registry;

  /// Active scene.
  final SceneId scene;

  /// Whether an approved foreground rain effect should be rendered.
  final bool isRaining;

  @override
  Widget build(BuildContext context) {
    final sprites = _sceneForegroundSprites(registry, scene);
    final rainFile = switch (scene) {
      SceneId.s05Stadtstrasse01 when isRaining => 'rain_overlay_full.webp',
      SceneId.s06Stadtstrasse02 when isRaining => 'rain_street_fx_full.webp',
      _ => null,
    };
    final rainOverlay = rainFile == null
        ? null
        : registry.findSceneFile(scene.folderName, rainFile);
    if (sprites.isEmpty && rainOverlay == null) {
      return const SizedBox.shrink();
    }
    return LayoutBuilder(
      builder: (context, constraints) => Stack(
        key: const Key('world-scene-l3-foreground'),
        fit: StackFit.expand,
        children: [
          for (final sprite in sprites)
            _positionedSprite(registry, scene, sprite, constraints),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 900),
            switchInCurve: Curves.easeInOut,
            switchOutCurve: Curves.easeInOut,
            transitionBuilder: (child, animation) =>
                FadeTransition(opacity: animation, child: child),
            child: rainOverlay == null
                ? const SizedBox.shrink(
                    key: ValueKey<String>('rain-overlay-empty'),
                  )
                : KeyedSubtree(
                    key: ValueKey<String>(rainOverlay.file),
                    child: Opacity(
                      opacity: 0.62,
                      child: Image.asset(
                        rainOverlay.file,
                        fit: BoxFit.cover,
                        key: const Key('world-stage-rain-overlay'),
                        errorBuilder: (_, _, _) => const SizedBox.shrink(),
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

class _SceneSpritePlacement {
  const _SceneSpritePlacement({
    required this.file,
    required this.key,
    required this.centerX,
    required this.centerY,
    required this.width,
    required this.height,
  });

  final String file;
  final String key;
  final double centerX;
  final double centerY;
  final double width;
  final double height;
}

class _SceneLoopPlacement {
  const _SceneLoopPlacement({
    required this.prefix,
    required this.key,
    required this.centerX,
    required this.bottomY,
    required this.width,
    required this.height,
    required this.fallbackFps,
    this.travelDurationSeconds,
  });

  final String prefix;
  final String key;
  final double centerX;
  final double bottomY;
  final double width;
  final double height;
  final double fallbackFps;
  final double? travelDurationSeconds;
}

List<_SceneSpritePlacement> _sceneStaticSprites(
  AssetRegistry registry,
  SceneId scene,
) {
  final placements = switch (scene) {
    SceneId.s03Wohnzimmer => const [
      _SceneSpritePlacement(
        file: 'furniture_main_01_trans.webp',
        key: 'world-stage-l2-sofa',
        centerX: 0.57,
        centerY: 0.72,
        width: 0.34,
        height: 0.30,
      ),
      _SceneSpritePlacement(
        file: 'houseplants_set_01_trans.webp',
        key: 'world-stage-l2-houseplant',
        centerX: 0.39,
        centerY: 0.69,
        width: 0.12,
        height: 0.24,
      ),
      _SceneSpritePlacement(
        file: 'decor_posters_s_01_trans.webp',
        key: 'world-stage-l2-poster',
        centerX: 0.57,
        centerY: 0.37,
        width: 0.13,
        height: 0.22,
      ),
    ],
    SceneId.s05Stadtstrasse01 => const [
      _SceneSpritePlacement(
        file: 'parked_cars_01_trans.webp',
        key: 'world-stage-l2-parked-car',
        centerX: 0.30,
        centerY: 0.85,
        width: 0.26,
        height: 0.24,
      ),
    ],
    SceneId.s06Stadtstrasse02 => const [
      _SceneSpritePlacement(
        file: 'cafe_street_furniture_01_trans.webp',
        key: 'world-stage-l2-cafe-furniture',
        centerX: 0.14,
        centerY: 0.83,
        width: 0.219,
        height: 0.296,
      ),
    ],
    SceneId.s08Stadtpark => const [
      _SceneSpritePlacement(
        file: 'hangout_structures_xl_01_trans.webp',
        key: 'world-stage-l2-hangout-structure',
        centerX: 0.52,
        centerY: 0.66,
        width: 0.286,
        height: 0.667,
      ),
      _SceneSpritePlacement(
        file: 'hangout_furniture_m_01_trans.webp',
        key: 'world-stage-l2-hangout-furniture',
        centerX: 0.76,
        centerY: 0.84,
        width: 0.219,
        height: 0.296,
      ),
    ],
    _ => const <_SceneSpritePlacement>[],
  };
  return placements
      .where(
        (sprite) =>
            registry.findSceneFile(scene.folderName, sprite.file) != null,
      )
      .toList(growable: false);
}

List<_SceneLoopPlacement> _sceneLoopSprites(
  AssetRegistry registry,
  SceneId scene,
) {
  final placements = switch (scene) {
    SceneId.s05Stadtstrasse01 => const [
      _SceneLoopPlacement(
        prefix: 'vehicle_kombi_blue_trans_f',
        key: 'world-stage-l2-vehicle-kombi',
        centerX: 0.5,
        bottomY: 0.96,
        width: 0.30,
        height: 0.24,
        fallbackFps: 8,
        travelDurationSeconds: 18,
      ),
      _SceneLoopPlacement(
        prefix: 'vehicle_bike_commuter_trans_f',
        key: 'world-stage-l2-vehicle-bike',
        centerX: 0.5,
        bottomY: 0.94,
        width: 0.16,
        height: 0.22,
        fallbackFps: 7,
        travelDurationSeconds: 13,
      ),
      _SceneLoopPlacement(
        prefix: 'pedestrian_jogger_trans_f',
        key: 'world-stage-l2-pedestrian',
        centerX: 0.70,
        bottomY: 0.89,
        width: 0.219,
        height: 0.296,
        fallbackFps: 8,
      ),
      _SceneLoopPlacement(
        prefix: 'pedestrian_stroller_trans_f',
        key: 'world-stage-l2-pedestrian-stroller',
        centerX: 0.89,
        bottomY: 0.90,
        width: 0.16,
        height: 0.25,
        fallbackFps: 6,
      ),
      _SceneLoopPlacement(
        prefix: 'pigeon_bird_loops_trans_g01_f',
        key: 'world-stage-l2-pigeon',
        centerX: 0.47,
        bottomY: 0.92,
        width: 0.11,
        height: 0.16,
        fallbackFps: 6,
      ),
      _SceneLoopPlacement(
        prefix: 'pigeon_bird_loops_trans_g02_f',
        key: 'world-stage-l2-pigeon-group-2',
        centerX: 0.56,
        bottomY: 0.92,
        width: 0.11,
        height: 0.16,
        fallbackFps: 6,
      ),
      _SceneLoopPlacement(
        prefix: 'comedy_bin_dog_loops_trans_g01_f',
        key: 'world-stage-l2-comedy-bin-dog',
        centerX: 0.16,
        bottomY: 0.91,
        width: 0.13,
        height: 0.19,
        fallbackFps: 7,
      ),
    ],
    SceneId.s06Stadtstrasse02 => const [
      _SceneLoopPlacement(
        prefix: 'vehicle_citybus_trans_f',
        key: 'world-stage-l2-vehicle-bus',
        centerX: 0.5,
        bottomY: 0.97,
        width: 0.38,
        height: 0.30,
        fallbackFps: 8,
        travelDurationSeconds: 24,
      ),
      _SceneLoopPlacement(
        prefix: 'vehicle_bikecourier_trans_f',
        key: 'world-stage-l2-vehicle-courier',
        centerX: 0.5,
        bottomY: 0.95,
        width: 0.16,
        height: 0.22,
        fallbackFps: 8,
        travelDurationSeconds: 14,
      ),
      _SceneLoopPlacement(
        prefix: 'pedestrian_shopper_trans_f',
        key: 'world-stage-l2-pedestrian',
        centerX: 0.70,
        bottomY: 0.89,
        width: 0.219,
        height: 0.296,
        fallbackFps: 8,
      ),
      _SceneLoopPlacement(
        prefix: 'pedestrian_business_trans_f',
        key: 'world-stage-l2-pedestrian-business',
        centerX: 0.89,
        bottomY: 0.90,
        width: 0.17,
        height: 0.29,
        fallbackFps: 8,
      ),
    ],
    SceneId.s08Stadtpark => const [
      _SceneLoopPlacement(
        prefix: 'patrol_officer_walk_trans_f',
        key: 'world-stage-l2-patrol',
        centerX: 0.28,
        bottomY: 0.90,
        width: 0.13,
        height: 0.34,
        fallbackFps: 8,
      ),
      _SceneLoopPlacement(
        prefix: 'buddy_alex_idle_handover_trans_g01_f',
        key: 'world-stage-l2-buddy-alex',
        centerX: 0.70,
        bottomY: 0.89,
        width: 0.13,
        height: 0.34,
        fallbackFps: 6,
      ),
      _SceneLoopPlacement(
        prefix: 'witness_dogwalker_park_trans_f',
        key: 'world-stage-l2-witness-dogwalker',
        centerX: 0.89,
        bottomY: 0.92,
        width: 0.12,
        height: 0.32,
        fallbackFps: 8,
      ),
      _SceneLoopPlacement(
        prefix: 'witness_birdwatcher_trans_f',
        key: 'world-stage-l2-witness-birdwatcher',
        centerX: 0.49,
        bottomY: 0.92,
        width: 0.12,
        height: 0.32,
        fallbackFps: 8,
      ),
      _SceneLoopPlacement(
        prefix: 'park_ambient_leaves_moths_trans_g01_f',
        key: 'world-stage-l2-park-leaves-moths-1',
        centerX: 0.18,
        bottomY: 0.58,
        width: 0.10,
        height: 0.13,
        fallbackFps: 6,
      ),
      _SceneLoopPlacement(
        prefix: 'park_ambient_leaves_moths_trans_g02_f',
        key: 'world-stage-l2-park-leaves-moths-2',
        centerX: 0.82,
        bottomY: 0.58,
        width: 0.10,
        height: 0.13,
        fallbackFps: 6,
      ),
      _SceneLoopPlacement(
        prefix: 'park_ambient_loops_trans_g01_f',
        key: 'world-stage-l2-park-ambient-1',
        centerX: 0.32,
        bottomY: 0.64,
        width: 0.10,
        height: 0.13,
        fallbackFps: 6,
      ),
      _SceneLoopPlacement(
        prefix: 'park_ambient_loops_trans_g02_f',
        key: 'world-stage-l2-park-ambient-2',
        centerX: 0.68,
        bottomY: 0.64,
        width: 0.10,
        height: 0.13,
        fallbackFps: 6,
      ),
    ],
    _ => const <_SceneLoopPlacement>[],
  };
  return placements
      .where(
        (sprite) => registry
            .findAnimationFrames(scene.folderName, sprite.prefix)
            .isNotEmpty,
      )
      .toList(growable: false);
}

List<_SceneSpritePlacement> _sceneForegroundSprites(
  AssetRegistry registry,
  SceneId scene,
) {
  final prefix = switch (scene) {
    SceneId.s05Stadtstrasse01 => 'street_foreground_',
    SceneId.s06Stadtstrasse02 => 'urban_foreground_',
    SceneId.s08Stadtpark => 'park_cover_foreground_',
    _ => null,
  };
  if (prefix == null) return const [];
  final keyPrefix = switch (scene) {
    SceneId.s05Stadtstrasse01 => 'street-foreground',
    SceneId.s06Stadtstrasse02 => 'urban-foreground',
    SceneId.s08Stadtpark => 'park-cover-foreground',
    _ => 'foreground',
  };
  const positions = [0.14, 0.52, 0.90];
  return [
        for (var index = 0; index < positions.length; index++)
          if (scene == SceneId.s05Stadtstrasse01 && index == 2)
            _SceneSpritePlacement(
              file:
                  '$prefix${(index + 1).toString().padLeft(2, '0')}_trans.webp',
              key: 'world-stage-l3-$keyPrefix-${index + 1}',
              centerX: 0.88,
              centerY: 0.84,
              width: 0.22,
              height: 0.26,
            )
          else if (scene == SceneId.s05Stadtstrasse01)
            _SceneSpritePlacement(
              file:
                  '$prefix${(index + 1).toString().padLeft(2, '0')}_trans.webp',
              key: 'world-stage-l3-$keyPrefix-${index + 1}',
              centerX: positions[index],
              centerY: index == 0 ? 0.66 : 0.65,
              width: index == 0 ? 0.22 : 0.28,
              height: index == 0 ? 0.66 : 0.68,
            )
          else if (scene == SceneId.s06Stadtstrasse02)
            _SceneSpritePlacement(
              file:
                  '$prefix${(index + 1).toString().padLeft(2, '0')}_trans.webp',
              key: 'world-stage-l3-$keyPrefix-${index + 1}',
              centerX: positions[index],
              centerY: 0.72,
              width: 0.24,
              height: 0.56,
            )
          else
            _SceneSpritePlacement(
              file:
                  '$prefix${(index + 1).toString().padLeft(2, '0')}_trans.webp',
              key: 'world-stage-l3-$keyPrefix-${index + 1}',
              centerX: positions[index],
              centerY: 0.74,
              width: 0.20,
              height: 0.40,
            ),
      ]
      .where(
        (sprite) =>
            registry.findSceneFile(scene.folderName, sprite.file) != null,
      )
      .toList(growable: false);
}

Positioned _positionedSprite(
  AssetRegistry registry,
  SceneId scene,
  _SceneSpritePlacement sprite,
  BoxConstraints constraints,
) {
  final entry = registry.findSceneFile(scene.folderName, sprite.file);
  final width = constraints.maxWidth * sprite.width;
  final height = constraints.maxHeight * sprite.height;
  return Positioned(
    left: constraints.maxWidth * sprite.centerX - width / 2,
    top: constraints.maxHeight * sprite.centerY - height / 2,
    width: width,
    height: height,
    child: Image.asset(
      entry!.file,
      key: Key(sprite.key),
      fit: BoxFit.contain,
      errorBuilder: (_, _, _) => const SizedBox.shrink(),
    ),
  );
}

Positioned _positionedLoop(
  AssetRegistry registry,
  SceneId scene,
  _SceneLoopPlacement sprite,
  BoxConstraints constraints,
) {
  final frames = registry.findAnimationFrames(scene.folderName, sprite.prefix);
  final width = constraints.maxWidth * sprite.width;
  final height = constraints.maxHeight * sprite.height;
  final travelDurationSeconds = sprite.travelDurationSeconds;
  final isTraveling = travelDurationSeconds != null;
  return Positioned(
    left: isTraveling
        ? -width
        : constraints.maxWidth * sprite.centerX - width / 2,
    bottom: constraints.maxHeight * (1 - sprite.bottomY),
    width: width,
    height: height,
    child: _SceneLoopSprite(
      key: Key(sprite.key),
      frames: frames,
      fps: frames.first.fps ?? sprite.fallbackFps,
      travelDistance: isTraveling ? constraints.maxWidth + width : 0,
      travelDurationSeconds: travelDurationSeconds,
    ),
  );
}

class _SceneLoopSprite extends StatefulWidget {
  const _SceneLoopSprite({
    required this.frames,
    required this.fps,
    required this.travelDistance,
    this.travelDurationSeconds,
    super.key,
  });

  final List<AssetManifestEntry> frames;
  final double fps;
  final double travelDistance;
  final double? travelDurationSeconds;

  @override
  State<_SceneLoopSprite> createState() => _SceneLoopSpriteState();
}

class _SceneLoopSpriteState extends State<_SceneLoopSprite>
    with TickerProviderStateMixin {
  late final AnimationController _controller;
  AnimationController? _travelController;

  @override
  void initState() {
    super.initState();
    final frameRate = widget.fps.isFinite && widget.fps > 0 ? widget.fps : 8.0;
    _controller = AnimationController(
      vsync: this,
      duration: Duration(
        microseconds: (widget.frames.length * 1000000 / frameRate).round(),
      ),
    )..repeat();
    final travelDuration = widget.travelDurationSeconds;
    if (travelDuration != null && travelDuration > 0) {
      _travelController = AnimationController(
        vsync: this,
        duration: Duration(microseconds: (travelDuration * 1000000).round()),
      )..repeat();
    }
  }

  @override
  void dispose() {
    _travelController?.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _controller,
    builder: (context, _) {
      final index = (_controller.value * widget.frames.length).floor().clamp(
        0,
        widget.frames.length - 1,
      );
      final frame = widget.frames[index];
      final image = Image.asset(
        frame.file,
        key: ValueKey<String>(frame.file),
        fit: BoxFit.contain,
        errorBuilder: (_, _, _) => const SizedBox.shrink(),
      );
      final travelController = _travelController;
      if (travelController == null) return image;
      return AnimatedBuilder(
        animation: travelController,
        builder: (context, _) => Transform.translate(
          key: const Key('world-stage-l2-vehicle-travel'),
          offset: Offset(widget.travelDistance * travelController.value, 0),
          child: image,
        ),
      );
    },
  );
}

Color? _sceneMoodTint(SceneId scene, int hourOfDay) {
  final hour = hourOfDay % 24;
  return switch (scene) {
    SceneId.s03Wohnzimmer when hour >= 6 && hour < 18 => const Color(
      0x12F6D6A4,
    ),
    SceneId.s03Wohnzimmer when hour >= 18 && hour < 21 => const Color(
      0x20D98A55,
    ),
    SceneId.s03Wohnzimmer => const Color(0x243D5480),
    SceneId.s04SchlafzimmerGrowzelt when hour >= 6 && hour < 18 => const Color(
      0x16F4C56B,
    ),
    SceneId.s04SchlafzimmerGrowzelt => const Color(0x25E7A94F),
    _ => null,
  };
}

const double _sceneEntryBubbleMaxWidth = 400;

class _SceneEntryBubble extends StatefulWidget {
  const _SceneEntryBubble({required this.scene});

  final SceneId scene;

  @override
  State<_SceneEntryBubble> createState() => _SceneEntryBubbleState();
}

class _SceneEntryBubbleState extends State<_SceneEntryBubble> {
  Timer? _hideTimer;
  bool _visible = false;

  String? get _line => switch (widget.scene) {
    SceneId.s01Growshop =>
      // l10n-ignore: short authored scene-entry quip.
      'Schon wieder hier? Der Feierabend kann warten.',
    SceneId.s02Seedshop =>
      // l10n-ignore: short authored scene-entry quip.
      'Die Pflanzen sehen heute verdächtig zufrieden aus.',
    SceneId.s08Stadtpark =>
      // l10n-ignore: short authored scene-entry quip.
      'Frische Luft. Fast so gut wie ein guter Grow-Plan.',
    _ => null,
  };

  @override
  void initState() {
    super.initState();
    _showForEntry();
  }

  @override
  void didUpdateWidget(covariant _SceneEntryBubble oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.scene != widget.scene) _showForEntry();
  }

  void _showForEntry() {
    _hideTimer?.cancel();
    _visible = _line != null;
    if (_visible) {
      _hideTimer = Timer(const Duration(seconds: 4), () {
        if (mounted) setState(() => _visible = false);
      });
    }
  }

  @override
  void dispose() {
    _hideTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final line = _line;
    if (line == null) return const SizedBox.shrink();
    return Positioned(
      top: 18,
      left: 18,
      right: 18,
      child: IgnorePointer(
        child: AnimatedOpacity(
          key: const Key('world-scene-entry-bubble'),
          opacity: _visible ? 1 : 0,
          duration: const Duration(milliseconds: 300),
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: _sceneEntryBubbleMaxWidth,
              ),
              child: ComicSpeechBubble(
                tail: ComicBubbleTail.left,
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                child: Text(
                  line,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium
                      ?.copyWith(fontWeight: FontWeight.w600),
                ),
              ),
            ),
          ),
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
    SceneId.s03Wohnzimmer when hourOfDay >= 6 && hourOfDay < 18 => (
      scene.folderName,
      'sunbeams_day_full.webp',
    ),
    SceneId.s05Stadtstrasse01 when hourOfDay >= 6 && hourOfDay < 10 => (
      scene.folderName,
      'sunbeams_morning_full.webp',
    ),
    SceneId.s05Stadtstrasse01 when dayPeriod == SceneDayPeriod.night => (
      scene.folderName,
      'street_night_lamps_full.webp',
    ),
    SceneId.s06Stadtstrasse02
        when dayPeriod == SceneDayPeriod.day && hourOfDay >= 12 =>
      (scene.folderName, 'sunbeams_afternoon_full.webp'),
    SceneId.s06Stadtstrasse02 when dayPeriod == SceneDayPeriod.night => (
      scene.folderName,
      'shopwindows_lamps_night_full.webp',
    ),
    SceneId.s08Stadtpark when dayPeriod == SceneDayPeriod.day => (
      scene.folderName,
      'park_sunbeams_day_full.webp',
    ),
    SceneId.s08Stadtpark when dayPeriod != SceneDayPeriod.day => (
      scene.folderName,
      'park_lamps_dusk_night_full.webp',
    ),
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
