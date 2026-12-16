import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:growcrafter_academy/game/asset_registry.dart';
import 'package:growcrafter_academy/game/scene_manager.dart';
import 'package:material_ui/material_ui.dart';

/// Interactive 16:9 visual stage for `S02_seedshop` (`W3.2` / `M9.3`).
///
/// Renders approved WebP layers from [AssetRegistry] in canonical z-order
/// (`l0_behind` → `l1_base` → `l2_dynamic` → `l4_fx_light` with
/// `BlendMode.screen`), supports toggling between the cleanroom lab view and
/// the commercial counter close-up (`commercial_counter_closeup_full.webp`),
/// and degrades gracefully when assets are missing.
class SeedshopSceneStage extends StatefulWidget {
  /// Creates the Seedshop visual stage.
  const SeedshopSceneStage({
    required this.registry,
    required this.counterViewLabel,
    required this.cleanroomViewLabel,
    this.onTapCounter,
    this.enableCounterHotspot = true,
    this.animate = true,
    super.key,
  });

  /// Loaded runtime manifest registry.
  final AssetRegistry registry;

  /// Accessible label for toggling into the counter close-up view.
  final String counterViewLabel;

  /// Accessible label for returning to the cleanroom view.
  final String cleanroomViewLabel;

  /// Optional callback when the player taps the viewing window / counter.
  final VoidCallback? onTapCounter;

  /// Whether this stage owns the counter hotspot. Disable when an outer
  /// tap-to-walk controller handles scene interaction.
  final bool enableCounterHotspot;

  /// Enables periodic sprite-frame playback (disabled when reduced motion).
  final bool animate;

  @override
  State<SeedshopSceneStage> createState() => _SeedshopSceneStageState();
}

class _SeedshopSceneStageState extends State<SeedshopSceneStage> {
  static const _sceneId = 'S02_seedshop';
  Timer? _frameTimer;
  int _frameTick = 0;
  bool _counterCloseup = false;

  @override
  void initState() {
    super.initState();
    _syncTimer();
  }

  @override
  void didUpdateWidget(covariant SeedshopSceneStage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.animate != widget.animate) {
      _syncTimer();
    }
  }

  @override
  void dispose() {
    _frameTimer?.cancel();
    super.dispose();
  }

  void _syncTimer() {
    _frameTimer?.cancel();
    if (!widget.animate) return;
    _frameTimer = Timer.periodic(const Duration(milliseconds: 240), (_) {
      if (!mounted) return;
      setState(() => _frameTick++);
    });
  }

  void _toggleView() {
    setState(() => _counterCloseup = !_counterCloseup);
    widget.onTapCounter?.call();
  }

  @override
  Widget build(BuildContext context) {
    final reducedMotion =
        !widget.animate ||
        (MediaQuery.maybeDisableAnimationsOf(context) ?? false);

    final showroom = widget.registry.findSceneFile(
      _sceneId,
      'commercial_showroom_airlock_full.webp',
    );
    final counterCloseup = widget.registry.findSceneFile(
      _sceneId,
      'commercial_counter_closeup_full.webp',
    );
    final cleanplate = widget.registry.findSceneFile(
      _sceneId,
      'cleanplate_full.webp',
    );
    final fanFrames = widget.registry.findAnimationFrames(
      _sceneId,
      'clip_fan_loop_trans_f',
    );
    final catFrames = widget.registry.findAnimationFrames(
      _sceneId,
      'cellar_cat_sequence_trans_g01_f',
    );
    final windFrames = <AssetManifestEntry>[
      for (var i = 1; i <= 6; i++)
        if (widget.registry.findSceneFile(
              _sceneId,
              'mother_plants_giant_woody_wind_f${i}_01_trans.webp',
            )
            case final entry?)
          entry,
    ];
    final ledLight = widget.registry.findSceneFile(
      _sceneId,
      'veg_led_daylight_on_full.webp',
    );
    final shelfGlow = widget.registry.findSceneFile(
      _sceneId,
      'propagation_shelf_glow_full.webp',
    );
    final airlockSpill = widget.registry.findSceneFile(
      _sceneId,
      'airlock_showroom_spill_full.webp',
    );

    final hasBaseArt = cleanplate != null || counterCloseup != null;
    final fan = fanFrames.isEmpty
        ? null
        : fanFrames[reducedMotion ? 0 : _frameTick % fanFrames.length];
    final cat = catFrames.isEmpty
        ? null
        : catFrames[reducedMotion ? 0 : (_frameTick ~/ 2) % catFrames.length];
    final motherPlant = windFrames.isEmpty
        ? null
        : windFrames[reducedMotion ? 0 : _frameTick % windFrames.length];

    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: AspectRatio(
        aspectRatio: SceneViewport.aspectRatio,
        child: DecoratedBox(
          key: const Key('s02-seedshop-stage'),
          decoration: const BoxDecoration(color: Color(0xFF142224)),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final stageRect = SceneViewport.fitReferenceRect(
                constraints.biggest,
              );
              if (_counterCloseup && counterCloseup != null) {
                return Stack(
                  fit: StackFit.expand,
                  children: [
                    _fullLayerImage(
                      counterCloseup.file,
                      key: const Key('s02-l0-counter-closeup'),
                    ),
                    _hotspot(
                      stageRect: stageRect,
                      normalized: const Rect.fromLTWH(0.05, 0.05, 0.90, 0.90),
                      key: const Key('s02-hotspot-toggle-view'),
                      label: widget.cleanroomViewLabel,
                      onTap: _toggleView,
                    ),
                  ],
                );
              }
              return Stack(
                fit: StackFit.expand,
                children: [
                  if (!hasBaseArt)
                    const Center(
                      key: Key('s02-seedshop-fallback'),
                      child: Icon(
                        Icons.spa_outlined,
                        size: 48,
                        color: Colors.white54,
                      ),
                    ),
                  if (showroom != null)
                    _fullLayerImage(
                      showroom.file,
                      key: const Key('s02-l0-showroom'),
                    ),
                  if (cleanplate != null)
                    _fullLayerImage(
                      cleanplate.file,
                      key: const Key('s02-l1-cleanplate'),
                    ),
                  if (motherPlant != null)
                    _positionedSprite(
                      stageRect: stageRect,
                      normalized: const Rect.fromLTWH(0.06, 0.34, 0.24, 0.56),
                      assetPath: motherPlant.file,
                      key: const Key('s02-l2-mother-plant'),
                    ),
                  if (fan != null)
                    _positionedSprite(
                      stageRect: stageRect,
                      normalized: const Rect.fromLTWH(0.76, 0.16, 0.12, 0.18),
                      assetPath: fan.file,
                      key: const Key('s02-l2-fan'),
                    ),
                  if (cat != null)
                    _positionedSprite(
                      stageRect: stageRect,
                      normalized: const Rect.fromLTWH(0.24, 0.72, 0.12, 0.18),
                      assetPath: cat.file,
                      key: const Key('s02-l2-cat'),
                    ),
                  if (ledLight != null)
                    _ScreenBlendLayer(
                      child: _fullLayerImage(
                        ledLight.file,
                        key: const Key('s02-l4-veg-led'),
                      ),
                    ),
                  if (shelfGlow != null)
                    _ScreenBlendLayer(
                      child: _fullLayerImage(
                        shelfGlow.file,
                        key: const Key('s02-l4-shelf-glow'),
                      ),
                    ),
                  if (airlockSpill != null)
                    _ScreenBlendLayer(
                      child: _fullLayerImage(
                        airlockSpill.file,
                        key: const Key('s02-l4-airlock-spill'),
                      ),
                    ),
                  if (counterCloseup != null && widget.enableCounterHotspot)
                    _hotspot(
                      stageRect: stageRect,
                      normalized: const Rect.fromLTWH(0.34, 0.22, 0.32, 0.42),
                      key: const Key('s02-hotspot-toggle-view'),
                      label: widget.counterViewLabel,
                      onTap: _toggleView,
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _fullLayerImage(String assetPath, {Key? key}) => ExcludeSemantics(
    child: Image.asset(
      assetPath,
      key: key,
      fit: BoxFit.cover,
      gaplessPlayback: true,
      errorBuilder: (_, _, _) => const SizedBox.shrink(),
    ),
  );

  Widget _positionedSprite({
    required Rect stageRect,
    required Rect normalized,
    required String assetPath,
    Key? key,
  }) {
    final box = SceneViewport.resolveNormalizedRect(stageRect, normalized);
    return Positioned.fromRect(
      rect: box,
      child: ExcludeSemantics(
        child: Image.asset(
          assetPath,
          key: key,
          fit: BoxFit.contain,
          gaplessPlayback: true,
          errorBuilder: (_, _, _) => const SizedBox.shrink(),
        ),
      ),
    );
  }

  Widget _hotspot({
    required Rect stageRect,
    required Rect normalized,
    required Key key,
    required String label,
    required VoidCallback onTap,
  }) {
    final box = SceneViewport.resolveNormalizedRect(stageRect, normalized);
    final width = math.max(box.width, 48.0);
    final height = math.max(box.height, 48.0);
    var left = box.center.dx - width / 2;
    var top = box.center.dy - height / 2;
    if (stageRect.width >= width) {
      left = left.clamp(stageRect.left, stageRect.right - width).toDouble();
    }
    if (stageRect.height >= height) {
      top = top.clamp(stageRect.top, stageRect.bottom - height).toDouble();
    }
    final hitBox = Rect.fromLTWH(left, top, width, height);
    return Positioned.fromRect(
      rect: hitBox,
      child: Semantics(
        button: true,
        label: label,
        excludeSemantics: true,
        child: Tooltip(
          message: label,
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              key: key,
              onTap: onTap,
              borderRadius: BorderRadius.circular(8),
              splashColor: Colors.white24,
            ),
          ),
        ),
      ),
    );
  }
}

class _ScreenBlendLayer extends SingleChildRenderObjectWidget {
  const _ScreenBlendLayer({required super.child});

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderScreenBlendLayer();
}

class _RenderScreenBlendLayer extends RenderProxyBox {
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
