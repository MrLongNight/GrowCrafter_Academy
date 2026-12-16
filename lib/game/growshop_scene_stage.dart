import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:growcrafter_academy/game/asset_registry.dart';
import 'package:growcrafter_academy/game/scene_manager.dart';
import 'package:material_ui/material_ui.dart';

/// Interactive 16:9 visual stage for `S01_growshop` (`W3.2` / `M9.3`).
///
/// Renders approved WebP layers from [AssetRegistry] in canonical z-order
/// (`l0_behind` → `l1_base` → `l2_dynamic` → `l4_fx_light` with
/// `BlendMode.screen`) and degrades gracefully when assets are missing.
class GrowshopSceneStage extends StatefulWidget {
  /// Creates the Growshop visual stage.
  const GrowshopSceneStage({
    required this.registry,
    required this.hourOfDay,
    required this.catalogueLabel,
    required this.tentsLabel,
    required this.seedshopLabel,
    this.onTapCatalogue,
    this.onTapTents,
    this.onTapSeedshop,
    this.animate = true,
    super.key,
  });

  /// Loaded runtime manifest registry.
  final AssetRegistry registry;

  /// Local hour `[0..23]` driving `l0_behind` sky and `l4_fx_light` sunbeams.
  final int hourOfDay;

  /// Accessible label for the counter / catalogue hotspot.
  final String catalogueLabel;

  /// Accessible label for the demo grow tent hotspot.
  final String tentsLabel;

  /// Accessible label for the door / Seedshop (`S02`) hotspot.
  final String seedshopLabel;

  /// Triggered when the player taps the shop counter / shelves.
  final VoidCallback? onTapCatalogue;

  /// Triggered when the player taps the demo grow tent.
  final VoidCallback? onTapTents;

  /// Triggered when the player taps the exit door toward `S02_seedshop`.
  final VoidCallback? onTapSeedshop;

  /// Enables periodic sprite-frame playback (disabled when reduced motion).
  final bool animate;

  @override
  State<GrowshopSceneStage> createState() => _GrowshopSceneStageState();
}

class _GrowshopSceneStageState extends State<GrowshopSceneStage> {
  static const _sceneId = 'S01_growshop';
  Timer? _frameTimer;
  int _frameTick = 0;

  @override
  void initState() {
    super.initState();
    _syncTimer();
  }

  @override
  void didUpdateWidget(covariant GrowshopSceneStage oldWidget) {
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
    _frameTimer = Timer.periodic(const Duration(milliseconds: 220), (_) {
      if (!mounted) return;
      setState(() => _frameTick++);
    });
  }

  @override
  Widget build(BuildContext context) {
    final reducedMotion =
        !widget.animate ||
        (MediaQuery.maybeDisableAnimationsOf(context) ?? false);
    final period = SceneManager.dayPeriodForHour(widget.hourOfDay);

    final skyFile = switch (period) {
      SceneDayPeriod.day => 'sky_street_day_full.webp',
      SceneDayPeriod.evening => 'sky_street_evening_full.webp',
      SceneDayPeriod.night => 'sky_street_night_full.webp',
    };
    final skyEntry = widget.registry.findSceneFile(_sceneId, skyFile);
    final cleanplate = widget.registry.findSceneFile(
      _sceneId,
      'cleanplate_full.webp',
    );
    final tentDemo = widget.registry.findSceneFile(
      _sceneId,
      'tent_demo_01_trans.webp',
    );
    final shopkeeperFrames = widget.registry.findAnimationFrames(
      _sceneId,
      'shopkeeper_upper_idle_trans_f',
    );
    final catFrames = widget.registry.findAnimationFrames(
      _sceneId,
      'cat_sleep_trans_f',
    );
    final ceilingLights = widget.registry.findSceneFile(
      _sceneId,
      'lights_ceiling_on_full.webp',
    );
    final tentGlow = widget.registry.findSceneFile(
      _sceneId,
      'tent_magenta_glow_full.webp',
    );
    final sunbeams = period == SceneDayPeriod.day
        ? widget.registry.findSceneFile(_sceneId, 'window_sunbeams_full.webp')
        : null;

    final hasBaseArt = cleanplate != null;
    final shopkeeper = shopkeeperFrames.isEmpty
        ? null
        : shopkeeperFrames[reducedMotion
              ? 0
              : _frameTick % shopkeeperFrames.length];
    final cat = catFrames.isEmpty
        ? null
        : catFrames[reducedMotion ? 0 : (_frameTick ~/ 2) % catFrames.length];

    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: AspectRatio(
        aspectRatio: SceneViewport.aspectRatio,
        child: DecoratedBox(
          key: const Key('s01-growshop-stage'),
          decoration: const BoxDecoration(color: Color(0xFF182520)),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final stageRect = SceneViewport.fitReferenceRect(
                constraints.biggest,
              );
              return Stack(
                fit: StackFit.expand,
                children: [
                  if (!hasBaseArt)
                    const Center(
                      key: Key('s01-growshop-fallback'),
                      child: Icon(
                        Icons.storefront_outlined,
                        size: 48,
                        color: Colors.white54,
                      ),
                    ),
                  if (skyEntry != null)
                    _fullLayerImage(
                      skyEntry.file,
                      key: const Key('s01-l0-sky'),
                    ),
                  if (cleanplate != null)
                    _fullLayerImage(
                      cleanplate.file,
                      key: const Key('s01-l1-cleanplate'),
                    ),
                  if (tentDemo != null)
                    _positionedSprite(
                      stageRect: stageRect,
                      normalized: const Rect.fromLTWH(0.04, 0.24, 0.24, 0.62),
                      assetPath: tentDemo.file,
                      key: const Key('s01-l2-tent'),
                    ),
                  if (shopkeeper != null)
                    _positionedSprite(
                      stageRect: stageRect,
                      normalized: const Rect.fromLTWH(0.32, 0.34, 0.20, 0.42),
                      assetPath: shopkeeper.file,
                      key: const Key('s01-l2-shopkeeper'),
                    ),
                  if (cat != null)
                    _positionedSprite(
                      stageRect: stageRect,
                      normalized: const Rect.fromLTWH(0.47, 0.56, 0.10, 0.14),
                      assetPath: cat.file,
                      key: const Key('s01-l2-cat'),
                    ),
                  if (ceilingLights != null)
                    _ScreenBlendLayer(
                      child: _fullLayerImage(
                        ceilingLights.file,
                        key: const Key('s01-l4-ceiling'),
                      ),
                    ),
                  if (tentGlow != null)
                    _ScreenBlendLayer(
                      child: _fullLayerImage(
                        tentGlow.file,
                        key: const Key('s01-l4-tent-glow'),
                      ),
                    ),
                  if (sunbeams != null)
                    _ScreenBlendLayer(
                      child: _fullLayerImage(
                        sunbeams.file,
                        key: const Key('s01-l4-sunbeams'),
                      ),
                    ),
                  // Interactive hotspots aligned with the 1920x1080 cleanplate.
                  if (widget.onTapTents != null)
                    _hotspot(
                      stageRect: stageRect,
                      normalized: const Rect.fromLTWH(0.04, 0.26, 0.23, 0.60),
                      key: const Key('s01-hotspot-tents'),
                      label: widget.tentsLabel,
                      onTap: widget.onTapTents!,
                    ),
                  if (widget.onTapCatalogue != null)
                    _hotspot(
                      stageRect: stageRect,
                      normalized: const Rect.fromLTWH(0.30, 0.36, 0.24, 0.46),
                      key: const Key('s01-hotspot-counter'),
                      label: widget.catalogueLabel,
                      onTap: widget.onTapCatalogue!,
                    ),
                  if (widget.onTapSeedshop != null)
                    _hotspot(
                      stageRect: stageRect,
                      normalized: const Rect.fromLTWH(0.76, 0.18, 0.20, 0.68),
                      key: const Key('s01-hotspot-seedshop'),
                      label: widget.seedshopLabel,
                      onTap: widget.onTapSeedshop!,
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

/// Composites `l4_fx_light` overlays onto lower scene layers with
/// `BlendMode.screen` (`INTEGRATION_GUIDE.md §3`).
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
