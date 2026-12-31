import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:growcrafter_academy/game/asset_registry.dart';
import 'package:growcrafter_academy/game/debug/scene_inspector_controller.dart';
import 'package:growcrafter_academy/game/growshop_scene_stage.dart';
import 'package:growcrafter_academy/game/scene_layout_config.dart';
import 'package:growcrafter_academy/game/scene_manager.dart';
import 'package:growcrafter_academy/ui/game/scene_inspector_drawer.dart';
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
    this.enableAirlockHotspot = true,
    this.animate = true,
    this.layoutConfig,
    this.variationSeed,
    this.airlockOpen = false,
    this.airlockOpenOverride,
    this.vegLightsOn = true,
    this.propagationLightsOn = true,
    this.inspector,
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

  /// Whether this stage owns the airlock hotspot. Disable when an outer
  /// tap-to-walk controller places the airlock hotspot above its floor layer.
  final bool enableAirlockHotspot;

  /// Enables periodic sprite-frame playback (disabled when reduced motion).
  final bool animate;

  /// Optional parsed S02 layout for seeded scene composition.
  final SceneLayoutConfig? layoutConfig;

  /// Per-visit seed; null keeps the legacy composition.
  final int? variationSeed;

  /// Whether the airlock door is open.
  final bool airlockOpen;

  /// Optional external airlock state override controlled by an outer screen.
  final bool? airlockOpenOverride;

  /// Whether the vegetation lights are active.
  final bool vegLightsOn;

  /// Whether the propagation shelf lights are active.
  final bool propagationLightsOn;

  /// Optional live QA Scene Inspector controller (`WORLD-11`).
  final SceneInspectorController? inspector;

  @override
  State<SeedshopSceneStage> createState() => _SeedshopSceneStageState();
}

class _SeedshopSceneStageState extends State<SeedshopSceneStage> {
  static const _sceneId = 'S02_seedshop';
  Timer? _frameTimer;
  int _frameTick = 0;
  List<SceneLayoutPlacement>? _cachedLayoutPlacements;
  String? _layoutPlacementsCacheKey;
  bool _counterCloseup = false;
  bool _airlockOpen = true;

  bool get _effectiveAirlockOpen => widget.airlockOpenOverride ?? _airlockOpen;

  void _onInspectorChanged() {
    if (mounted) setState(() {});
  }

  @override
  void initState() {
    super.initState();
    widget.inspector?.addListener(_onInspectorChanged);
    _syncTimer();
  }

  @override
  void didUpdateWidget(covariant SeedshopSceneStage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.inspector != widget.inspector) {
      oldWidget.inspector?.removeListener(_onInspectorChanged);
      widget.inspector?.addListener(_onInspectorChanged);
    }
    if (oldWidget.animate != widget.animate ||
        (oldWidget.layoutConfig != null && oldWidget.variationSeed != null) !=
            _usesDataDrivenLayout) {
      _syncTimer();
    }
  }

  @override
  void dispose() {
    widget.inspector?.removeListener(_onInspectorChanged);
    _frameTimer?.cancel();
    super.dispose();
  }

  void _syncTimer() {
    _frameTimer?.cancel();
    if (!widget.animate) return;
    final tick = _usesDataDrivenLayout ? 33 : 240;
    _frameTimer = Timer.periodic(Duration(milliseconds: tick), (_) {
      if (!mounted) return;
      setState(() => _frameTick++);
    });
  }

  bool get _usesDataDrivenLayout =>
      widget.layoutConfig != null && widget.variationSeed != null;

  List<SceneLayoutPlacement> _selectedLayoutPlacements() {
    final layout = widget.layoutConfig!;
    final inspector = widget.inspector;
    final effectiveSeed = inspector?.seedOverride ?? widget.variationSeed!;
    final effectiveAirlockOpen =
        _effectiveAirlockOpen ||
        widget.airlockOpen ||
        (inspector?.forceDoorOpen ?? false);
    final cacheKey = <Object?>[
      identityHashCode(layout),
      identityHashCode(widget.registry),
      effectiveSeed,
      effectiveAirlockOpen,
      widget.vegLightsOn,
      inspector?.cacheSignature,
    ].join(':');
    if (_layoutPlacementsCacheKey == cacheKey &&
        _cachedLayoutPlacements != null) {
      return _cachedLayoutPlacements!;
    }
    final placements = layout.selectPlacements(
      registry: widget.registry,
      seed: effectiveSeed,
      demoTentOpen: false,
      stateOverrides: <String, String>{
        'cellar_airlock_door': effectiveAirlockOpen
            ? 'clip:airlock_door_open'
            : 'cell:airlock_door_states:r0_c0',
        'ceiling_led_bar_left': widget.vegLightsOn
            ? 'cell:led_bars_climate_xl:r0_c1'
            : 'cell:led_bars_climate_xl:r0_c0',
        'ceiling_led_bar_right': widget.vegLightsOn
            ? 'cell:led_bars_climate_xl:r0_c1'
            : 'cell:led_bars_climate_xl:r0_c0',
        ...?inspector?.buildStateOverrides(),
      },
    );
    _layoutPlacementsCacheKey = cacheKey;
    _cachedLayoutPlacements = placements;
    return placements;
  }

  Widget _fullLayoutLayer(AssetManifestEntry? entry, {required Key key}) {
    if (entry == null) return const SizedBox.shrink();
    return Positioned.fill(
      child: ExcludeSemantics(
        child: Image.asset(
          entry.file,
          key: key,
          fit: BoxFit.fill,
          gaplessPlayback: true,
          errorBuilder: (_, _, _) => const SizedBox.shrink(),
        ),
      ),
    );
  }

  Widget _placeLayoutEntry(
    SceneLayoutPlacement placement,
    AssetManifestEntry entry,
    Rect stageRect,
  ) {
    final layout = widget.layoutConfig!;
    final inspector = widget.inspector;
    final slot = inspector == null
        ? placement.slot
        : inspector.effectiveSlot(placement.slot);
    final scale = stageRect.width / layout.canvasWidth * slot.scale;
    final targetW =
        (entry.displayWidthPx ?? slot.maxSpriteWidthFor(placement.reference)) *
        scale;
    final targetH =
        (entry.displayHeightPx ??
            slot.maxSpriteHeightFor(placement.reference)) *
        scale;
    final resolved = resolveVisibleSpriteBox(entry, targetW, targetH);
    final width = resolved.width;
    final height = resolved.height;
    final left = stageRect.left + slot.x / layout.canvasWidth * stageRect.width;
    final top = stageRect.top + slot.y / layout.canvasHeight * stageRect.height;
    // The asset's manifest anchor is its actual pivot. Use the same
    // alignment both inside the slot canvas and when positioning that canvas.
    final assetAlignment = entry.placementAlignment;
    final translation = Offset(
      -(assetAlignment.x + 1) / 2,
      -(assetAlignment.y + 1) / 2,
    );
    final image = Image.asset(
      entry.file,
      key: Key('s02-l2-${slot.slotId}'),
      width: width,
      height: height,
      fit: BoxFit.contain,
      alignment: assetAlignment,
      gaplessPlayback: true,
      errorBuilder: (_, _, _) => const SizedBox.shrink(),
    );
    Widget sprite = SizedBox(
      width: width,
      height: height,
      child: Align(
        alignment: assetAlignment,
        child: ExcludeSemantics(child: image),
      ),
    );
    if (inspector != null &&
        (inspector.isOpen || inspector.showBoundsOverlay)) {
      final isSelected = inspector.selectedSlotId == slot.slotId;
      if (isSelected || inspector.showBoundsOverlay) {
        sprite = SceneSlotBoundsOverlay(
          slot: slot,
          isSelected: isSelected,
          showDetails: inspector.showBoundsOverlay,
          anchorAlignment: assetAlignment,
          onTapSelect: () => inspector.selectSlot(slot.slotId),
          onDragDelta: stageRect.width > 0 && stageRect.height > 0
              ? (delta) => inspector.nudgeSelected(
                  dx: delta.dx * layout.canvasWidth / stageRect.width,
                  dy: delta.dy * layout.canvasHeight / stageRect.height,
                )
              : null,
          child: sprite,
        );
      }
    }
    return Positioned(
      left: left,
      top: top,
      child: FractionalTranslation(translation: translation, child: sprite),
    );
  }

  Widget _buildDataDrivenScene(Rect stageRect, bool reducedMotion) {
    final layout = widget.layoutConfig!;
    final showroom = layout.resolveTimeWeatherVariant(
      'default',
      widget.registry,
    );
    final cleanplate = layout.resolveFullLayerAsset(
      'cleanplate',
      widget.registry,
    );
    final counterCloseup = layout.resolveFullLayerAsset(
      'commercial_counter_closeup',
      widget.registry,
    );
    if (_counterCloseup && counterCloseup != null) {
      return Stack(
        fit: StackFit.expand,
        children: [
          _fullLayoutLayer(
            counterCloseup,
            key: const Key('s02-l0-counter-closeup'),
          ),
          if (widget.enableCounterHotspot)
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

    if (!_effectiveAirlockOpen) {
      return Stack(
        fit: StackFit.expand,
        children: [
          _fullLayoutLayer(showroom, key: const Key('s02-l0-showroom')),
          if (widget.enableAirlockHotspot)
            _hotspot(
              stageRect: stageRect,
              normalized: const Rect.fromLTWH(0.12, 0.25, 0.17, 0.60),
              key: const Key('s02-hotspot-airlock'),
              label: 'Mother plant room airlock',
              onTap: _toggleAirlock,
            ),
        ],
      );
    }

    final placements = _selectedLayoutPlacements();
    final dynamicLayers = <Widget>[];
    for (final placement in placements) {
      if (placement.slot.layer != 'l2_dynamic' || placement.frames.isEmpty) {
        continue;
      }
      final frames = placement.frames;
      final clipId = placement.reference.startsWith('clip:')
          ? placement.reference.substring('clip:'.length)
          : null;
      final clip = clipId == null ? null : layout.clips[clipId];
      final fps = placement.fps;
      final rawFrame = reducedMotion || fps <= 0
          ? 0
          : _frameTick * 33 * fps ~/ 1000;
      final frameIndex = clip != null && !clip.loop
          ? rawFrame.clamp(0, frames.length - 1).toInt()
          : rawFrame % frames.length;
      dynamicLayers.add(
        _placeLayoutEntry(placement, frames[frameIndex], stageRect),
      );
    }

    return Stack(
      fit: StackFit.expand,
      children: [
        _fullLayoutLayer(showroom, key: const Key('s02-l0-showroom')),
        _fullLayoutLayer(cleanplate, key: const Key('s02-l1-cleanplate')),
        ...dynamicLayers,
        if (widget.enableAirlockHotspot)
          _hotspot(
            stageRect: stageRect,
            normalized: const Rect.fromLTWH(0.12, 0.25, 0.17, 0.60),
            key: const Key('s02-hotspot-airlock'),
            label: 'Mother plant room airlock',
            onTap: _toggleAirlock,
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
  }

  void _toggleView() {
    setState(() => _counterCloseup = !_counterCloseup);
    widget.onTapCounter?.call();
  }

  void _toggleAirlock() {
    setState(() => _airlockOpen = !_airlockOpen);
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
              if (_usesDataDrivenLayout) {
                return _buildDataDrivenScene(stageRect, reducedMotion);
              }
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

/// Foreground occlusion and L4 lighting for the data-driven seedshop scene.
class SeedshopSceneForeground extends StatelessWidget {
  /// Creates the seedshop foreground stack.
  const SeedshopSceneForeground({
    required this.registry,
    required this.layoutConfig,
    required this.variationSeed,
    required this.animate,
    this.airlockOpen = false,
    this.vegLightsOn = true,
    this.propagationLightsOn = true,
    this.playerY,
    super.key,
  });

  /// Approved runtime asset registry.
  final AssetRegistry registry;

  /// Parsed S02 layout metadata.
  final SceneLayoutConfig layoutConfig;

  /// Per-visit seed shared with the stage.
  final int variationSeed;

  /// Enables scene animation.
  final bool animate;

  /// Whether the airlock door is open.
  final bool airlockOpen;

  /// Whether the vegetation lights are active.
  final bool vegLightsOn;

  /// Whether the propagation shelf lights are active.
  final bool propagationLightsOn;

  /// Normalized player-foot Y coordinate.
  final double? playerY;

  Widget? _cropLayer(
    SceneLayoutOcclusionCrop crop,
    AssetManifestEntry cleanplate,
    Rect stageRect,
  ) {
    final cropRect = Rect.fromLTWH(
      stageRect.left + crop.rect.x / layoutConfig.canvasWidth * stageRect.width,
      stageRect.top +
          crop.rect.y / layoutConfig.canvasHeight * stageRect.height,
      crop.rect.width / layoutConfig.canvasWidth * stageRect.width,
      crop.rect.height / layoutConfig.canvasHeight * stageRect.height,
    );
    return Positioned.fromRect(
      rect: cropRect,
      child: ClipRect(
        key: Key('s02-l3-occlusion-${crop.id}'),
        child: OverflowBox(
          alignment: Alignment.topLeft,
          minWidth: stageRect.width,
          maxWidth: stageRect.width,
          minHeight: stageRect.height,
          maxHeight: stageRect.height,
          child: Transform.translate(
            offset: Offset(
              stageRect.left - cropRect.left,
              stageRect.top - cropRect.top,
            ),
            child: ExcludeSemantics(
              child: Image.asset(
                cleanplate.file,
                width: stageRect.width,
                height: stageRect.height,
                fit: BoxFit.fill,
                gaplessPlayback: true,
                errorBuilder: (_, _, _) => const SizedBox.shrink(),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget? _fxPreset(String presetId, Key key) {
    if (layoutConfig.fxLayer != 'l4_fx_light') return null;
    final preset = layoutConfig.fxPresets[presetId];
    if (preset == null) return null;
    final frames = layoutConfig.resolveFxPresetFrames(presetId, registry);
    if (frames.isEmpty) return null;
    return Positioned.fill(
      child: Opacity(
        opacity: preset.opacity,
        child: ScreenLightOverlay(
          child: ExcludeSemantics(
            child: Image.asset(
              frames.first.file,
              key: key,
              fit: BoxFit.fill,
              gaplessPlayback: true,
              errorBuilder: (_, _, _) => const SizedBox.shrink(),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final stageRect = SceneViewport.fitReferenceRect(constraints.biggest);
      final cleanplate = layoutConfig.resolveFullLayerAsset(
        'cleanplate',
        registry,
      );
      const alwaysCropIds = <String>{
        'airlock_door_frame_left',
        'airlock_door_frame_right',
      };
      const tableCropIds = <String>{
        'mother_table_front',
        'cloning_workbench_front',
      };
      final crops = <Widget>[];
      final footY = playerY;
      final showTableOcclusion = footY != null && footY < 0.90;
      if (cleanplate != null) {
        for (final crop in layoutConfig.foregroundOcclusionCrops) {
          final isAlways = alwaysCropIds.contains(crop.id);
          final isTable = tableCropIds.contains(crop.id);
          if (!isAlways && !(isTable && showTableOcclusion)) continue;
          final layer = _cropLayer(crop, cleanplate, stageRect);
          if (layer != null) crops.add(layer);
        }
      }

      final fxLayers = <Widget>[];
      if (vegLightsOn) {
        if (_fxPreset('veg_led_full_on', const Key('s02-l4-veg-led'))
            case final Widget layer) {
          fxLayers.add(layer);
        }
      }
      if (propagationLightsOn || !vegLightsOn) {
        if (_fxPreset(
              'propagation_shelf_work',
              const Key('s02-l4-propagation-shelf'),
            )
            case final Widget layer) {
          fxLayers.add(layer);
        }
      }
      final spillPreset = airlockOpen
          ? 'airlock_open_spill'
          : 'window_ambient_spill';
      final spillKey = airlockOpen
          ? const Key('s02-l4-airlock-spill')
          : const Key('s02-l4-window-spill');
      if (_fxPreset(spillPreset, spillKey) case final Widget layer) {
        fxLayers.add(layer);
      }

      return Stack(
        key: const Key('s02-seedshop-foreground'),
        fit: StackFit.expand,
        children: [...crops, ...fxLayers],
      );
    },
  );
}
