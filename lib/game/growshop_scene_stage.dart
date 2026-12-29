import 'dart:async';
import 'dart:math' as math;

import 'package:growcrafter_academy/game/asset_registry.dart';
import 'package:growcrafter_academy/game/scene_layout_config.dart';
import 'package:growcrafter_academy/game/scene_manager.dart';
import 'package:material_ui/material_ui.dart';

/// Weather variants represented by the approved S01 sky and window overlays.
enum GrowshopSceneWeather { clear, rain, snow }

enum GrowshopCatMode { sleep, wakeGreet, groomSettle }

/// Shopkeeper presentation states selected by the interaction layer.
enum GrowshopShopkeeperMode { idle, talk, wave, clipboard, explain, react }

/// Runtime composition for S01, driven by approved manifest files.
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
    this.weather = GrowshopSceneWeather.clear,
    this.shopkeeperMode = GrowshopShopkeeperMode.idle,
    this.catMode = GrowshopCatMode.sleep,
    this.tentDemoVariant = 2,
    required this.layoutConfig,
    required this.variationSeed,
    this.discoMode = false,
    super.key,
  });

  /// Loaded runtime manifest registry.
  final AssetRegistry registry;

  /// Local hour [0..23].
  final int hourOfDay;

  /// Accessible label for the counter hotspot.
  final String catalogueLabel;

  /// Accessible label for the demo tent hotspot.
  final String tentsLabel;

  /// Accessible label for the Seedshop door hotspot.
  final String seedshopLabel;

  /// Counter interaction callback.
  final VoidCallback? onTapCatalogue;

  /// Demo tent interaction callback.
  final VoidCallback? onTapTents;

  /// Seedshop door interaction callback.
  final VoidCallback? onTapSeedshop;

  /// Enables sprite playback and spatial street movement.
  final bool animate;

  /// Current street/window weather.
  final GrowshopSceneWeather weather;

  /// Shopkeeper animation selected by the interaction layer.
  final GrowshopShopkeeperMode shopkeeperMode;

  /// Explicit cat loop; no unlisted state transitions are invented.
  final GrowshopCatMode catMode;

  /// Selected tent state, 1 = closed and 2 = open.
  final int tentDemoVariant;

  /// Authoritative S01 placement and variation data.
  final SceneLayoutConfig layoutConfig;

  /// Per-visit seed used by the authored variation pools.
  final int variationSeed;

  /// Disco presentation state shared with the foreground FX layer.
  final bool discoMode;

  @override
  State<GrowshopSceneStage> createState() => _GrowshopSceneStageState();
}

class _GrowshopSceneStageState extends State<GrowshopSceneStage> {
  static const _sceneId = 'S01_growshop';
  Timer? _timer;
  int _elapsedMs = 0;
  List<SceneLayoutPlacement>? _cachedLayoutPlacements;
  String? _layoutPlacementsCacheKey;
  List<SceneLayoutTrackPlacement>? _cachedLayoutTracks;
  String? _layoutTracksCacheKey;

  @override
  void initState() {
    super.initState();
    _syncTimer();
  }

  @override
  void didUpdateWidget(covariant GrowshopSceneStage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.animate != widget.animate) _syncTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _syncTimer() {
    _timer?.cancel();
    if (!widget.animate) return;
    _timer = Timer.periodic(const Duration(milliseconds: 33), (_) {
      if (mounted) setState(() => _elapsedMs += 33);
    });
  }

  List<SceneLayoutPlacement> _selectedLayoutPlacements() {
    final layout = widget.layoutConfig;
    final cacheKey = <Object>[
      identityHashCode(layout),
      identityHashCode(widget.registry),
      widget.variationSeed,
      widget.discoMode,
      widget.tentDemoVariant,
      widget.shopkeeperMode,
      widget.catMode,
    ].join(':');
    if (_layoutPlacementsCacheKey == cacheKey &&
        _cachedLayoutPlacements != null) {
      return _cachedLayoutPlacements!;
    }
    final placements = layout.selectPlacements(
      registry: widget.registry,
      seed: widget.variationSeed + (widget.discoMode ? 104729 : 0),
      demoTentOpen: widget.tentDemoVariant.clamp(1, 2).toInt() == 2,
      stateOverrides: _layoutStateOverrides(),
    );
    _layoutPlacementsCacheKey = cacheKey;
    _cachedLayoutPlacements = placements;
    return placements;
  }

  List<SceneLayoutTrackPlacement> _selectedLayoutTracks() {
    final layout = widget.layoutConfig;
    final cacheKey = <Object>[
      identityHashCode(layout),
      identityHashCode(widget.registry),
      widget.variationSeed,
      widget.discoMode,
    ].join(':');
    if (_layoutTracksCacheKey == cacheKey && _cachedLayoutTracks != null) {
      return _cachedLayoutTracks!;
    }
    final tracks = layout.selectMovingTracks(
      registry: widget.registry,
      seed: widget.variationSeed + (widget.discoMode ? 130363 : 0),
    );
    _layoutTracksCacheKey = cacheKey;
    _cachedLayoutTracks = tracks;
    return tracks;
  }

  Map<String, String> _layoutStateOverrides() {
    final tentOpen = widget.tentDemoVariant.clamp(1, 2).toInt() == 2;
    final shopkeeperMode = switch (widget.shopkeeperMode) {
      GrowshopShopkeeperMode.talk => 'talk',
      GrowshopShopkeeperMode.explain => 'explain',
      GrowshopShopkeeperMode.react => 'react',
      _ => 'idle',
    };
    final catMode = switch (widget.catMode) {
      GrowshopCatMode.sleep => 'sleep',
      GrowshopCatMode.wakeGreet => 'wake_greet',
      GrowshopCatMode.groomSettle => 'groom_settle',
    };
    return <String, String>{
      'corner_left_demo_tent': 'cell:tent_demo:r0_c' + (tentOpen ? '1' : '0'),
      'shopkeeper_behind_counter': 'clip:shopkeeper_upper_' + shopkeeperMode,
      'cat_spot_window_floor': 'clip:cat_' + catMode,
      if (tentOpen) 'floor_left_demo_prop': 'clip:dwc_bucket',
    };
  }

  String _layoutPlacementKey(SceneLayoutPlacement placement) {
    final layer = placement.slot.layer == 'l3_occlusion' ? 'l3' : 'l2';
    final reference = placement.reference;
    if (reference.startsWith('asset:')) {
      return 's01-' + layer + '-' + placement.slot.slotId;
    }
    final cell = RegExp(r'^cell:([^:]+):r(\d+)_c(\d+)
      final atlas = cell.group(1)!;
      final row = int.parse(cell.group(2)!);
      final column = int.parse(cell.group(3)!);
      final columns = widget.layoutConfig.atlasColumns[atlas] ?? 1;
      final index = row * columns + column + 1;
      final frame = index.toString().padLeft(2, '0');
      return switch (atlas) {
        'shelf_set_a' => 's01-l2-shelf-set-a-' + frame,
        'shelf_set_b' => 's01-l2-shelf-set-b-' + frame,
        'wall_posters_chalk' => 's01-l2-wall-poster-' + frame,
        'tent_demo' => 's01-l2-tent-demo',
        'floor_props' => 's01-l2-floor-prop-' + frame,
        'counter_props_s' => 's01-l2-counter-prop-' + frame,
        'counter_small_props' => 's01-l2-counter-small-prop-' + frame,
        'customers_a' || 'customers_b' =>
          's01-l2-customer-' +
              (placement.slot.slotId.endsWith('right')
                  ? 'browse-right'
                  : 'browse-left'),
        'shopkeeper_states_a' ||
        'shopkeeper_states_b' => 's01-l2-shopkeeper-body',
        _ => 's01-' + layer + '-' + atlas + '-' + frame,
      };
    }
    final clipId = reference.substring('clip:'.length);
    return switch (clipId) {
      'dwc_bucket' => 's01-l2-animated-prop-dwc',
      'clip_fan' => 's01-l2-animated-prop-fan',
      'climate_controller' => 's01-l2-animated-prop-climate-controller',
      'humidifier' => 's01-l2-animated-prop-humidifier',
      'coffee' => 's01-l2-mug-01',
      'cola' => 's01-l2-mug-02',
      'water' => 's01-l2-mug-03',
      'orange_soda' => 's01-l2-mug-04',
      'customer_hoodie_browse' => 's01-l2-customer-hoodie',
      'customer_tote_browse' => 's01-l2-customer-tote',
      'shopkeeper_idle' ||
      'shopkeeper_talk' ||
      'shopkeeper_wave' ||
      'shopkeeper_clipboard' ||
      'shopkeeper_upper_idle' ||
      'shopkeeper_upper_talk' ||
      'shopkeeper_upper_explain' ||
      'shopkeeper_upper_react' => 's01-l2-shopkeeper-upper',
      'cat_sleep' || 'cat_wake_greet' || 'cat_groom_settle' => 's01-l2-cat',
      _ => 's01-' + layer + '-' + clipId,
    };
  }

  Widget _placeLayoutEntry(
    AssetManifestEntry entry,
    SceneLayoutSlot slot,
    Rect stageRect, {
    required Key key,
    required String reference,
  }) {
    final layout = widget.layoutConfig;
    final viewportScale = stageRect.width / layout.canvasWidth * slot.scale;
    // Manifest dimensions describe the source sprite, not permission to
    // exceed its authored scene slot. Clamp both axes to the slot bounds;
    // BoxFit.contain then preserves the source aspect ratio without overflow.
    final width =
        math.min(
          entry.displayWidthPx ?? slot.maxSpriteWidthFor(reference),
          slot.maxSpriteWidthFor(reference),
        ) *
        viewportScale;
    final height =
        math.min(
          entry.displayHeightPx ?? slot.maxSpriteHeightFor(reference),
          slot.maxSpriteHeightFor(reference),
        ) *
        viewportScale;
    final left = stageRect.left + slot.x / layout.canvasWidth * stageRect.width;
    final top = stageRect.top + slot.y / layout.canvasHeight * stageRect.height;
    final alignment = switch (slot.anchor) {
      'top_left' => const Offset(0, 0),
      'center' => const Offset(-0.5, -0.5),
      _ => const Offset(-0.5, -1),
    };
    final image = Image.asset(
      entry.file,
      key: key,
      width: width,
      height: height,
      fit: BoxFit.contain,
      alignment: Alignment.bottomCenter,
      gaplessPlayback: true,
      errorBuilder: (_, _, _) => const SizedBox.shrink(),
    );
    return Positioned(
      left: left,
      top: top,
      child: FractionalTranslation(
        translation: alignment,
        child: SizedBox(
          width: width,
          height: height,
          child: Align(
            alignment: Alignment.bottomCenter,
            child: ExcludeSemantics(child: image),
          ),
        ),
      ),
    );
  }

  List<Widget> _layoutSlotWidgets(
    Rect stageRect,
    bool reducedMotion, {
    required String layer,
  }) {
    final placements = _selectedLayoutPlacements();
    final seenKeys = <String>{};
    final result = <Widget>[];
    for (final placement in placements) {
      if (placement.slot.layer != layer) continue;
      if (placement.slot.slotId == 'shop_glass_door' ||
          placement.slot.slotId == 'door_frame_person_sensor' ||
          placement.slot.slotId == 'wall_security_camera') {
        continue;
      }
      final frames = placement.frames;
      final fps = placement.fps > 0 ? placement.fps : 6;
      final frameIndex = reducedMotion
          ? 0
          : (_elapsedMs * fps ~/ 1000) % frames.length;
      final entry = frames[frameIndex];
      var keyName = _layoutPlacementKey(placement);
      if (!seenKeys.add(keyName)) {
        keyName += '-' + placement.slot.slotId;
        seenKeys.add(keyName);
      }
      if (placement.slot.slotId == 'shopkeeper_floor_roam') {
        continue;
      }
      if (placement.slot.slotId == 'shopkeeper_behind_counter') {
        keyName = 's01-l2-shopkeeper-upper';
      }
      result.add(
        _placeLayoutEntry(
          entry,
          placement.slot,
          stageRect,
          key: Key(keyName),
          reference: placement.reference,
        ),
      );
    }
    return result;
  }

  List<Widget> _layoutStreetMovementWidgets(
    Rect stageRect,
    bool reducedMotion,
  ) {
    final layout = widget.layoutConfig;
    final tracks = _selectedLayoutTracks();
    final result = <Widget>[];
    for (final selected in tracks) {
      final track = selected.track;
      final distance = (track.endX - track.startX).abs();
      final travelDuration = track.speedPixelsPerSecond <= 0
          ? 0.0
          : distance / track.speedPixelsPerSecond;
      final trackSeed = track.trackId.codeUnits.fold<int>(
        widget.variationSeed,
        (value, codeUnit) => (value * 31 + codeUnit) & 0x7fffffff,
      );
      final trackRandom = math.Random(trackSeed);
      final spawnInterval =
          track.spawnIntervalMin +
          trackRandom.nextDouble() *
              (track.spawnIntervalMax - track.spawnIntervalMin);
      final cycleDuration = travelDuration + spawnInterval;
      final spawnOffset = cycleDuration <= 0
          ? 0.0
          : trackRandom.nextDouble() * cycleDuration;
      final phase = reducedMotion
          ? travelDuration / 2
          : (_elapsedMs / 1000 + spawnOffset) %
                (cycleDuration <= 0 ? 1 : cycleDuration);
      if (!reducedMotion && phase > travelDuration) continue;
      final progress = travelDuration <= 0
          ? 1.0
          : (phase / travelDuration).clamp(0.0, 1.0).toDouble();
      final x = track.startX + (track.endX - track.startX) * progress;
      final frameIndex = reducedMotion || selected.fps <= 0
          ? 0
          : (_elapsedMs * selected.fps ~/ 1000) % selected.frames.length;
      final entry = selected.frames[frameIndex];
      final left = stageRect.left + x / layout.canvasWidth * stageRect.width;
      final top =
          stageRect.top + track.y / layout.canvasHeight * stageRect.height;
      final trackScale = stageRect.width / layout.canvasWidth * track.scale;
      final boxWidth = track.spriteWidthPx * trackScale;
      final boxHeight = track.spriteHeightPx * trackScale;
      result.add(
        Positioned(
          left: left,
          top: top,
          child: FractionalTranslation(
            translation: const Offset(-0.5, -1),
            child: SizedBox(
              width: boxWidth,
              height: boxHeight,
              child: Align(
                alignment: Alignment.bottomCenter,
                child: ExcludeSemantics(
                  child: Image.asset(
                    entry.file,
                    key: Key('s01-l0-track-' + track.trackId),
                    fit: BoxFit.contain,
                    alignment: Alignment.bottomCenter,
                    gaplessPlayback: true,
                    errorBuilder: (_, _, _) => const SizedBox.shrink(),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }
    return result;
  }

  Widget? _sceneSkyLayer() {
    final period = SceneManager.dayPeriodForHour(widget.hourOfDay);
    final variant = widget.weather == GrowshopSceneWeather.rain
        ? 'rain'
        : period.name;
    final entry = widget.layoutConfig.resolveTimeWeatherVariant(
      variant,
      widget.registry,
    );
    if (entry == null) return null;
    return Positioned.fill(
      child: ExcludeSemantics(
        child: Image.asset(
          entry.file,
          key: const Key('s01-l0-sky'),
          fit: BoxFit.fill,
          gaplessPlayback: true,
          errorBuilder: (_, _, _) => const SizedBox.shrink(),
        ),
      ),
    );
  }

  /// Shows the layout-authored sky and moving street tracks only through
  /// the approved cleanplate glass openings.
  Widget _layoutWindowBackdrop(Rect stageRect, bool reducedMotion) =>
      Positioned.fill(
        child: ClipPath(
          key: const Key('s01-l0-window-backdrop-clip'),
          clipper: const _GrowshopWindowGlassClipper(),
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (_sceneSkyLayer() case final Widget skyLayer) skyLayer,
              ..._layoutStreetMovementWidgets(stageRect, reducedMotion),
            ],
          ),
        ),
      );

  Rect _slotHotspotRect(String slotId) {
    final slot = widget.layoutConfig.slotById(slotId)!;
    final reference = slot.pool.first;
    final width = slot.maxSpriteWidthFor(reference) * slot.scale;
    final height = slot.maxSpriteHeightFor(reference) * slot.scale;
    return Rect.fromLTWH(
      (slot.x - width / 2) / widget.layoutConfig.canvasWidth,
      (slot.y - height) / widget.layoutConfig.canvasHeight,
      width / widget.layoutConfig.canvasWidth,
      height / widget.layoutConfig.canvasHeight,
    );
  }

  @override
  Widget build(BuildContext context) {
    final reducedMotion =
        !widget.animate ||
        (MediaQuery.maybeDisableAnimationsOf(context) ?? false);
    final hasBase = _file('cleanplate_full.webp') != null;

    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: AspectRatio(
        aspectRatio: SceneViewport.aspectRatio,
        child: DecoratedBox(
          key: const Key('s01-growshop-stage'),
          decoration: const BoxDecoration(color: Color(0xFF182520)),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final rect = SceneViewport.fitReferenceRect(constraints.biggest);
              return Stack(
                fit: StackFit.expand,
                children: [
                  if (!hasBase)
                    const Center(
                      key: Key('s01-growshop-fallback'),
                      child: Icon(
                        Icons.storefront_outlined,
                        size: 48,
                        color: Colors.white54,
                      ),
                    ),
                  if (_fullLayer(
                        'cleanplate_full.webp',
                        key: const Key('s01-l1-cleanplate'),
                      )
                      case final Widget baseLayer)
                    baseLayer,
                  _layoutWindowBackdrop(rect, reducedMotion),
                  ..._layoutSlotWidgets(
                    rect,
                    reducedMotion,
                    layer: 'l2_dynamic',
                  ),
                  if (_counterFrontOcclusion()
                      case final Widget counterOcclusion)
                    counterOcclusion,
                  ..._layoutSlotWidgets(
                    rect,
                    reducedMotion,
                    layer: 'l3_occlusion',
                  ),
                  if (widget.onTapTents != null)
                    _hotspot(
                      stageRect: rect,
                      normalized: _slotHotspotRect('corner_left_demo_tent'),
                      key: const Key('s01-hotspot-tents'),
                      label: widget.tentsLabel,
                      onTap: widget.onTapTents!,
                    ),
                  if (widget.onTapCatalogue != null)
                    _hotspot(
                      stageRect: rect,
                      normalized: _slotHotspotRect('wall_order_terminal'),
                      key: const Key('s01-hotspot-terminal'),
                      label: widget.catalogueLabel,
                      onTap: widget.onTapCatalogue!,
                    ),
                  if (widget.onTapSeedshop != null)
                    _hotspot(
                      stageRect: rect,
                      normalized: _slotHotspotRect('shop_glass_door'),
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
}

/// Reference-pixel glass openings in cleanplate_full.webp (1920×1080).
///
/// Each rectangle stays inside its frame so the original mullions and door
/// frame remain visible above the clipped street composition.
class _GrowshopWindowGlassClipper extends CustomClipper<Path> {
  const _GrowshopWindowGlassClipper();

  static const _glassPanes = <Rect>[
    Rect.fromLTWH(1046, 292, 235, 101),
    Rect.fromLTWH(1308, 292, 227, 101),
    Rect.fromLTWH(1569, 292, 186, 101),
    Rect.fromLTWH(1046, 418, 235, 328),
    Rect.fromLTWH(1308, 418, 227, 328),
    Rect.fromLTWH(1583, 436, 155, 388),
  ];

  @override
  Path getClip(Size size) {
    final scaleX = size.width / 1920;
    final scaleY = size.height / 1080;
    final path = Path();
    for (final pane in _glassPanes) {
      path.addRect(
        Rect.fromLTWH(
          pane.left * scaleX,
          pane.top * scaleY,
          pane.width * scaleX,
          pane.height * scaleY,
        ),
      );
    }
    return path;
  }

  @override
  bool shouldReclip(covariant _GrowshopWindowGlassClipper oldClipper) => false;
}

/// Pixel-identical counter-front crop from the approved cleanplate.
class _GrowshopCounterFrontClipper extends CustomClipper<Path> {
  const _GrowshopCounterFrontClipper({required this.crop});

  final SceneLayoutRect crop;

  @override
  Path getClip(Size size) {
    final bounds = crop;
    const referenceWidth = 1920.0;
    const referenceHeight = 1080.0;
    final left = bounds.x / referenceWidth;
    final top = bounds.y / referenceHeight;
    final right = (bounds.x + bounds.width) / referenceWidth;
    final bottom = (bounds.y + bounds.height) / referenceHeight;
    return Path()
      ..moveTo(size.width * left, size.height * top)
      ..lineTo(size.width * right, size.height * top)
      ..lineTo(size.width * right, size.height * bottom)
      ..lineTo(size.width * left, size.height * bottom)
      ..close();
  }

  @override
  bool shouldReclip(covariant _GrowshopCounterFrontClipper oldClipper) =>
      oldClipper.crop.x != crop.x ||
      oldClipper.crop.y != crop.y ||
      oldClipper.crop.width != crop.width ||
      oldClipper.crop.height != crop.height;
}

/// L3 door/security foreground and L4 lighting/weather overlays for S01.
/// Pass to [WalkerCharacter.foreground] to occlude the player correctly.
class GrowshopSceneForeground extends StatefulWidget {
  /// Creates the S01 foreground stack.
  const GrowshopSceneForeground({
    required this.registry,
    required this.hourOfDay,
    this.animate = true,
    this.weather = GrowshopSceneWeather.clear,
    this.discoMode = false,
    this.doorOpen = false,
    this.fxVariant = 0,
    this.tentLightsOn = true,
    this.tentDemoVariant = 2,
    required this.layoutConfig,
    required this.variationSeed,
    this.playerY,
    super.key,
  });

  /// Approved runtime asset registry.
  final AssetRegistry registry;

  /// Local hour [0..23].
  final int hourOfDay;

  /// Enables frame playback.
  final bool animate;

  /// Current weather.
  final GrowshopSceneWeather weather;

  /// Enables disco light variants.
  final bool discoMode;

  /// Selects the animated open-door sequence.
  final bool doorOpen;

  /// Explicit selection among approved static FX variants.
  final int fxVariant;

  /// Enables the tent glow only while the tent is active.
  final bool tentLightsOn;

  /// Current closed (1) or open (2) demo-tent visual state.
  final int tentDemoVariant;

  /// Authoritative S01 layout used for foreground placement and FX.
  final SceneLayoutConfig layoutConfig;

  /// Per-visit seed shared with the scene stage.
  final int variationSeed;

  /// Optional normalized player-foot Y coordinate for counter occlusion.
  ///
  /// Values above the counter footline (0.925) enable the foreground crop.
  final double? playerY;

  @override
  State<GrowshopSceneForeground> createState() =>
      _GrowshopSceneForegroundState();
}

class _GrowshopSceneForegroundState extends State<GrowshopSceneForeground> {
  static const _sceneId = 'S01_growshop';
  Timer? _timer;
  int _elapsedMs = 0;

  @override
  void initState() {
    super.initState();
    _syncTimer();
  }

  @override
  void didUpdateWidget(covariant GrowshopSceneForeground oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.animate != widget.animate) _syncTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _syncTimer() {
    _timer?.cancel();
    if (!widget.animate) return;
    _timer = Timer.periodic(const Duration(milliseconds: 33), (_) {
      if (mounted) setState(() => _elapsedMs += 33);
    });
  }

  AssetManifestEntry? _file(String name) =>
      widget.registry.findSceneFile(_sceneId, name);

  Widget _placeLayoutEntry(
    AssetManifestEntry entry,
    SceneLayoutSlot slot,
    Rect stageRect, {
    required Key key,
    required String reference,
    BoxFit fit = BoxFit.contain,
    double opacity = 1,
  }) {
    final layout = widget.layoutConfig;
    final scale = stageRect.width / layout.canvasWidth * slot.scale;
    final width =
        (entry.displayWidthPx ?? slot.maxSpriteWidthFor(reference)) * scale;
    final height =
        (entry.displayHeightPx ?? slot.maxSpriteHeightFor(reference)) * scale;
    final left = stageRect.left + slot.x / layout.canvasWidth * stageRect.width;
    final top = stageRect.top + slot.y / layout.canvasHeight * stageRect.height;
    final translation = switch (slot.anchor) {
      'top_left' => const Offset(0, 0),
      'center' => const Offset(-0.5, -0.5),
      _ => const Offset(-0.5, -1),
    };
    final image = Image.asset(
      entry.file,
      key: key,
      width: width,
      height: height,
      fit: fit,
      alignment: Alignment.bottomCenter,
      gaplessPlayback: true,
      errorBuilder: (_, _, _) => const SizedBox.shrink(),
    );
    return Positioned(
      left: left,
      top: top,
      child: FractionalTranslation(
        translation: translation,
        child: SizedBox(
          width: width,
          height: height,
          child: Align(
            alignment: Alignment.bottomCenter,
            child: ExcludeSemantics(
              child: opacity >= 1
                  ? image
                  : Opacity(opacity: opacity, child: image),
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _layoutForegroundWidgets(Rect rect, bool reducedMotion) {
    final layout = widget.layoutConfig;
    const specs = <(String, String)>[
      ('shop_glass_door', 'glass_door'),
      ('wall_security_camera', 'security_cam'),
      ('door_frame_person_sensor', 'door_sensor'),
    ];
    final result = <Widget>[];
    for (final (slotId, clipId) in specs) {
      final slot = layout.slotById(slotId);
      if (slot == null) continue;
      final frames = layout.resolveClipReference(
        'clip:' + clipId,
        widget.registry,
      );
      if (frames.isEmpty) continue;
      final fps = layout.clips[clipId]?.fps ?? 0;
      final isDoor = clipId == 'glass_door';
      final shouldAnimate = isDoor ? widget.doorOpen : true;
      final frameIndex = !shouldAnimate || reducedMotion || fps <= 0
          ? 0
          : (_elapsedMs * fps ~/ 1000) % frames.length;
      final key = switch (clipId) {
        'glass_door' => const Key('s01-l3-door'),
        'security_cam' => const Key('s01-l3-security-camera'),
        _ => const Key('s01-l3-door-sensor'),
      };
      result.add(
        _placeLayoutEntry(
          frames[frameIndex],
          slot,
          rect,
          key: key,
          reference: 'clip:' + clipId,
          fit: isDoor ? BoxFit.fill : BoxFit.contain,
          opacity: isDoor && !widget.doorOpen ? 0 : 1,
        ),
      );
    }
    return result;
  }

  Widget? _layoutFxPreset(
    String presetId, {
    required Key key,
    required bool reducedMotion,
  }) {
    final layout = widget.layoutConfig;
    if (layout.fxLayer != 'l4_fx_light') return null;
    final preset = layout.fxPresets[presetId];
    if (preset == null) return null;
    final frames = layout.resolveFxPresetFrames(presetId, widget.registry);
    if (frames.isEmpty) return null;
    final seedOffset = widget.variationSeed.abs();
    final offset = (seedOffset + widget.fxVariant).abs();
    final frameIndex = reducedMotion || preset.fps <= 0
        ? offset % frames.length
        : preset.loop
        ? (offset + _elapsedMs * preset.fps ~/ 1000) % frames.length
        : ((_elapsedMs * preset.fps ~/ 1000) + offset)
              .clamp(0, frames.length - 1)
              .toInt();
    final image = ExcludeSemantics(
      child: Image.asset(
        frames[frameIndex].file,
        key: key,
        fit: BoxFit.fill,
        gaplessPlayback: true,
        errorBuilder: (_, _, _) => const SizedBox.shrink(),
      ),
    );
    final Widget blendedImage = layout.fxBlendMode == 'screen'
        ? ScreenLightOverlay(child: image)
        : image;
    return Positioned.fill(
      child: Opacity(opacity: preset.opacity, child: blendedImage),
    );
  }

  List<Widget> _layoutFxWidgets(bool reducedMotion) {
    final period = SceneManager.dayPeriodForHour(widget.hourOfDay);
    final weatherPreset = switch (widget.weather) {
      GrowshopSceneWeather.rain => 'weather_rain',
      GrowshopSceneWeather.snow => 'weather_snow',
      GrowshopSceneWeather.clear when period == SceneDayPeriod.day =>
        'weather_sunbeams',
      GrowshopSceneWeather.clear => null,
    };
    final ceilingPreset = widget.discoMode ? 'ceiling_disco' : 'ceiling_normal';
    final tentPreset = !widget.tentLightsOn || widget.tentDemoVariant != 2
        ? null
        : widget.discoMode
        ? 'tent_open_flare'
        : 'tent_open_glow';
    return <Widget>[
      if (_layoutFxPreset(
            ceilingPreset,
            key: const Key('s01-l4-ceiling-light'),
            reducedMotion: reducedMotion,
          )
          case final Widget ceiling)
        ceiling,
      if (tentPreset != null)
        if (_layoutFxPreset(
              tentPreset,
              key: const Key('s01-l4-tent-light'),
              reducedMotion: reducedMotion,
            )
            case final Widget tent)
          tent,
      if (weatherPreset != null)
        if (_layoutFxPreset(
              weatherPreset,
              key: const Key('s01-l4-window-weather-light'),
              reducedMotion: reducedMotion,
            )
            case final Widget weather)
          weather,
    ];
  }

  Widget? _counterFrontOcclusionAbovePlayer() {
    final playerY = widget.playerY;
    if (playerY == null || playerY >= 0.925) return null;
    final cleanplate = _file('cleanplate_full.webp');
    if (cleanplate == null) return null;
    return Positioned.fill(
      child: IgnorePointer(
        child: ClipPath(
          key: const Key('s01-l3-counter-front-occlusion-over-player'),
          clipper: _GrowshopCounterFrontClipper(
            crop: widget.layoutConfig.counterOcclusionCrop
          ),
          child: ExcludeSemantics(
            child: Image.asset(
              cleanplate.file,
              key: const Key(
                's01-l3-counter-front-occlusion-over-player-image',
              ),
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
  Widget build(BuildContext context) {
    final reducedMotion =
        !widget.animate ||
        (MediaQuery.maybeDisableAnimationsOf(context) ?? false);
    return LayoutBuilder(
      builder: (context, constraints) {
        final rect = SceneViewport.fitReferenceRect(constraints.biggest);
        return Stack(
          key: const Key('s01-growshop-foreground'),
          fit: StackFit.expand,
          children: [
            ..._layoutForegroundWidgets(rect, reducedMotion),
            if (_counterFrontOcclusionAbovePlayer()
                case final Widget counterFront)
              counterFront,
            ..._layoutFxWidgets(reducedMotion),
          ],
        );
      },
    );
  }
}

/// Converts opaque black-backed scene light into transparent pixels.
///
/// RGB is preserved while alpha is derived from Rec. 709 luminance. Thus an
/// exact black pixel receives zero alpha and coloured light remains coloured.
class ScreenLightOverlay extends StatelessWidget {
  const ScreenLightOverlay({required this.child, super.key});

  /// Image or image composition that contains the black-backed light pass.
  final Widget child;

  static const ColorFilter _luminanceToAlpha = ColorFilter.matrix(<double>[
    1,
    0,
    0,
    0,
    0,
    0,
    1,
    0,
    0,
    0,
    0,
    0,
    1,
    0,
    0,
    0.2126,
    0.7152,
    0.0722,
    0,
    0,
  ]);

  @override
  Widget build(BuildContext context) =>
      ColorFiltered(colorFilter: _luminanceToAlpha, child: child);
}
).firstMatch(reference);
    if (cell != null) {
      final atlas = cell.group(1)!;
      final row = int.parse(cell.group(2)!);
      final column = int.parse(cell.group(3)!);
      final columns = widget.layoutConfig.atlasColumns[atlas] ?? 1;
      final index = row * columns + column + 1;
      final frame = index.toString().padLeft(2, '0');
      return switch (atlas) {
        'shelf_set_a' => 's01-l2-shelf-set-a-' + frame,
        'shelf_set_b' => 's01-l2-shelf-set-b-' + frame,
        'wall_posters_chalk' => 's01-l2-wall-poster-' + frame,
        'tent_demo' => 's01-l2-tent-demo',
        'floor_props' => 's01-l2-floor-prop-' + frame,
        'counter_props_s' => 's01-l2-counter-prop-' + frame,
        'counter_small_props' => 's01-l2-counter-small-prop-' + frame,
        'customers_a' || 'customers_b' =>
          's01-l2-customer-' +
              (placement.slot.slotId.endsWith('right')
                  ? 'browse-right'
                  : 'browse-left'),
        'shopkeeper_states_a' ||
        'shopkeeper_states_b' => 's01-l2-shopkeeper-body',
        _ => 's01-' + layer + '-' + atlas + '-' + frame,
      };
    }
    final clipId = reference.substring('clip:'.length);
    return switch (clipId) {
      'dwc_bucket' => 's01-l2-animated-prop-dwc',
      'clip_fan' => 's01-l2-animated-prop-fan',
      'climate_controller' => 's01-l2-animated-prop-climate-controller',
      'humidifier' => 's01-l2-animated-prop-humidifier',
      'coffee' => 's01-l2-mug-01',
      'cola' => 's01-l2-mug-02',
      'water' => 's01-l2-mug-03',
      'orange_soda' => 's01-l2-mug-04',
      'customer_hoodie_browse' => 's01-l2-customer-hoodie',
      'customer_tote_browse' => 's01-l2-customer-tote',
      'shopkeeper_idle' ||
      'shopkeeper_talk' ||
      'shopkeeper_wave' ||
      'shopkeeper_clipboard' ||
      'shopkeeper_upper_idle' ||
      'shopkeeper_upper_talk' ||
      'shopkeeper_upper_explain' ||
      'shopkeeper_upper_react' => 's01-l2-shopkeeper-upper',
      'cat_sleep' || 'cat_wake_greet' || 'cat_groom_settle' => 's01-l2-cat',
      _ => 's01-' + layer + '-' + clipId,
    };
  }

  Widget _placeLayoutEntry(
    AssetManifestEntry entry,
    SceneLayoutSlot slot,
    Rect stageRect, {
    required Key key,
    required String reference,
  }) {
    final layout = widget.layoutConfig;
    final viewportScale = stageRect.width / layout.canvasWidth * slot.scale;
    // Manifest dimensions describe the source sprite, not permission to
    // exceed its authored scene slot. Clamp both axes to the slot bounds;
    // BoxFit.contain then preserves the source aspect ratio without overflow.
    final width =
        math.min(
          entry.displayWidthPx ?? slot.maxSpriteWidthFor(reference),
          slot.maxSpriteWidthFor(reference),
        ) *
        viewportScale;
    final height =
        math.min(
          entry.displayHeightPx ?? slot.maxSpriteHeightFor(reference),
          slot.maxSpriteHeightFor(reference),
        ) *
        viewportScale;
    final left = stageRect.left + slot.x / layout.canvasWidth * stageRect.width;
    final top = stageRect.top + slot.y / layout.canvasHeight * stageRect.height;
    final alignment = switch (slot.anchor) {
      'top_left' => const Offset(0, 0),
      'center' => const Offset(-0.5, -0.5),
      _ => const Offset(-0.5, -1),
    };
    final image = Image.asset(
      entry.file,
      key: key,
      width: width,
      height: height,
      fit: BoxFit.contain,
      alignment: Alignment.bottomCenter,
      gaplessPlayback: true,
      errorBuilder: (_, _, _) => const SizedBox.shrink(),
    );
    return Positioned(
      left: left,
      top: top,
      child: FractionalTranslation(
        translation: alignment,
        child: SizedBox(
          width: width,
          height: height,
          child: Align(
            alignment: Alignment.bottomCenter,
            child: ExcludeSemantics(child: image),
          ),
        ),
      ),
    );
  }

  List<Widget> _layoutSlotWidgets(
    Rect stageRect,
    bool reducedMotion, {
    required String layer,
  }) {
    final placements = _selectedLayoutPlacements();
    final seenKeys = <String>{};
    final result = <Widget>[];
    for (final placement in placements) {
      if (placement.slot.layer != layer) continue;
      if (placement.slot.slotId == 'shop_glass_door' ||
          placement.slot.slotId == 'door_frame_person_sensor' ||
          placement.slot.slotId == 'wall_security_camera') {
        continue;
      }
      final frames = placement.frames;
      final fps = placement.fps > 0 ? placement.fps : 6;
      final frameIndex = reducedMotion
          ? 0
          : (_elapsedMs * fps ~/ 1000) % frames.length;
      final entry = frames[frameIndex];
      var keyName = _layoutPlacementKey(placement);
      if (!seenKeys.add(keyName)) {
        keyName += '-' + placement.slot.slotId;
        seenKeys.add(keyName);
      }
      if (placement.slot.slotId == 'shopkeeper_floor_roam') {
        continue;
      }
      if (placement.slot.slotId == 'shopkeeper_behind_counter') {
        keyName = 's01-l2-shopkeeper-upper';
      }
      result.add(
        _placeLayoutEntry(
          entry,
          placement.slot,
          stageRect,
          key: Key(keyName),
          reference: placement.reference,
        ),
      );
    }
    return result;
  }

  List<Widget> _layoutStreetMovementWidgets(
    Rect stageRect,
    bool reducedMotion,
  ) {
    final layout = widget.layoutConfig;
    final tracks = _selectedLayoutTracks();
    final result = <Widget>[];
    for (final selected in tracks) {
      final track = selected.track;
      final distance = (track.endX - track.startX).abs();
      final travelDuration = track.speedPixelsPerSecond <= 0
          ? 0.0
          : distance / track.speedPixelsPerSecond;
      final trackSeed = track.trackId.codeUnits.fold<int>(
        widget.variationSeed,
        (value, codeUnit) => (value * 31 + codeUnit) & 0x7fffffff,
      );
      final trackRandom = math.Random(trackSeed);
      final spawnInterval =
          track.spawnIntervalMin +
          trackRandom.nextDouble() *
              (track.spawnIntervalMax - track.spawnIntervalMin);
      final cycleDuration = travelDuration + spawnInterval;
      final spawnOffset = cycleDuration <= 0
          ? 0.0
          : trackRandom.nextDouble() * cycleDuration;
      final phase = reducedMotion
          ? travelDuration / 2
          : (_elapsedMs / 1000 + spawnOffset) %
                (cycleDuration <= 0 ? 1 : cycleDuration);
      if (!reducedMotion && phase > travelDuration) continue;
      final progress = travelDuration <= 0
          ? 1.0
          : (phase / travelDuration).clamp(0.0, 1.0).toDouble();
      final x = track.startX + (track.endX - track.startX) * progress;
      final frameIndex = reducedMotion || selected.fps <= 0
          ? 0
          : (_elapsedMs * selected.fps ~/ 1000) % selected.frames.length;
      final entry = selected.frames[frameIndex];
      final left = stageRect.left + x / layout.canvasWidth * stageRect.width;
      final top =
          stageRect.top + track.y / layout.canvasHeight * stageRect.height;
      final trackScale = stageRect.width / layout.canvasWidth * track.scale;
      final boxWidth = track.spriteWidthPx * trackScale;
      final boxHeight = track.spriteHeightPx * trackScale;
      result.add(
        Positioned(
          left: left,
          top: top,
          child: FractionalTranslation(
            translation: const Offset(-0.5, -1),
            child: SizedBox(
              width: boxWidth,
              height: boxHeight,
              child: Align(
                alignment: Alignment.bottomCenter,
                child: ExcludeSemantics(
                  child: Image.asset(
                    entry.file,
                    key: Key('s01-l0-track-' + track.trackId),
                    fit: BoxFit.contain,
                    alignment: Alignment.bottomCenter,
                    gaplessPlayback: true,
                    errorBuilder: (_, _, _) => const SizedBox.shrink(),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }
    return result;
  }

  Widget? _sceneSkyLayer() {
    final period = SceneManager.dayPeriodForHour(widget.hourOfDay);
    final variant = widget.weather == GrowshopSceneWeather.rain
        ? 'rain'
        : period.name;
    final entry = widget.layoutConfig.resolveTimeWeatherVariant(
      variant,
      widget.registry,
    );
    if (entry == null) return null;
    return Positioned.fill(
      child: ExcludeSemantics(
        child: Image.asset(
          entry.file,
          key: const Key('s01-l0-sky'),
          fit: BoxFit.fill,
          gaplessPlayback: true,
          errorBuilder: (_, _, _) => const SizedBox.shrink(),
        ),
      ),
    );
  }

  /// Shows the layout-authored sky and moving street tracks only through
  /// the approved cleanplate glass openings.
  Widget _layoutWindowBackdrop(Rect stageRect, bool reducedMotion) =>
      Positioned.fill(
        child: ClipPath(
          key: const Key('s01-l0-window-backdrop-clip'),
          clipper: const _GrowshopWindowGlassClipper(),
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (_sceneSkyLayer() case final Widget skyLayer) skyLayer,
              ..._layoutStreetMovementWidgets(stageRect, reducedMotion),
            ],
          ),
        ),
      );

  Rect _slotHotspotRect(String slotId) {
    final slot = widget.layoutConfig.slotById(slotId)!;
    final reference = slot.pool.first;
    final width = slot.maxSpriteWidthFor(reference) * slot.scale;
    final height = slot.maxSpriteHeightFor(reference) * slot.scale;
    return Rect.fromLTWH(
      (slot.x - width / 2) / widget.layoutConfig.canvasWidth,
      (slot.y - height) / widget.layoutConfig.canvasHeight,
      width / widget.layoutConfig.canvasWidth,
      height / widget.layoutConfig.canvasHeight,
    );
  }

  @override
  Widget build(BuildContext context) {
    final reducedMotion =
        !widget.animate ||
        (MediaQuery.maybeDisableAnimationsOf(context) ?? false);
    final hasBase = _file('cleanplate_full.webp') != null;

    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: AspectRatio(
        aspectRatio: SceneViewport.aspectRatio,
        child: DecoratedBox(
          key: const Key('s01-growshop-stage'),
          decoration: const BoxDecoration(color: Color(0xFF182520)),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final rect = SceneViewport.fitReferenceRect(constraints.biggest);
              return Stack(
                fit: StackFit.expand,
                children: [
                  if (!hasBase)
                    const Center(
                      key: Key('s01-growshop-fallback'),
                      child: Icon(
                        Icons.storefront_outlined,
                        size: 48,
                        color: Colors.white54,
                      ),
                    ),
                  if (_fullLayer(
                        'cleanplate_full.webp',
                        key: const Key('s01-l1-cleanplate'),
                      )
                      case final Widget baseLayer)
                    baseLayer,
                  _layoutWindowBackdrop(rect, reducedMotion),
                  ..._layoutSlotWidgets(
                    rect,
                    reducedMotion,
                    layer: 'l2_dynamic',
                  ),
                  if (_counterFrontOcclusion()
                      case final Widget counterOcclusion)
                    counterOcclusion,
                  ..._layoutSlotWidgets(
                    rect,
                    reducedMotion,
                    layer: 'l3_occlusion',
                  ),
                  if (widget.onTapTents != null)
                    _hotspot(
                      stageRect: rect,
                      normalized: _slotHotspotRect('corner_left_demo_tent'),
                      key: const Key('s01-hotspot-tents'),
                      label: widget.tentsLabel,
                      onTap: widget.onTapTents!,
                    ),
                  if (widget.onTapCatalogue != null)
                    _hotspot(
                      stageRect: rect,
                      normalized: _slotHotspotRect('wall_order_terminal'),
                      key: const Key('s01-hotspot-terminal'),
                      label: widget.catalogueLabel,
                      onTap: widget.onTapCatalogue!,
                    ),
                  if (widget.onTapSeedshop != null)
                    _hotspot(
                      stageRect: rect,
                      normalized: _slotHotspotRect('shop_glass_door'),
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
}

/// Reference-pixel glass openings in cleanplate_full.webp (1920×1080).
///
/// Each rectangle stays inside its frame so the original mullions and door
/// frame remain visible above the clipped street composition.
class _GrowshopWindowGlassClipper extends CustomClipper<Path> {
  const _GrowshopWindowGlassClipper();

  static const _glassPanes = <Rect>[
    Rect.fromLTWH(1046, 292, 235, 101),
    Rect.fromLTWH(1308, 292, 227, 101),
    Rect.fromLTWH(1569, 292, 186, 101),
    Rect.fromLTWH(1046, 418, 235, 328),
    Rect.fromLTWH(1308, 418, 227, 328),
    Rect.fromLTWH(1583, 436, 155, 388),
  ];

  @override
  Path getClip(Size size) {
    final scaleX = size.width / 1920;
    final scaleY = size.height / 1080;
    final path = Path();
    for (final pane in _glassPanes) {
      path.addRect(
        Rect.fromLTWH(
          pane.left * scaleX,
          pane.top * scaleY,
          pane.width * scaleX,
          pane.height * scaleY,
        ),
      );
    }
    return path;
  }

  @override
  bool shouldReclip(covariant _GrowshopWindowGlassClipper oldClipper) => false;
}

/// Pixel-identical counter-front crop from the approved cleanplate.
class _GrowshopCounterFrontClipper extends CustomClipper<Path> {
  const _GrowshopCounterFrontClipper({required this.crop});

  final SceneLayoutRect crop;

  @override
  Path getClip(Size size) {
    final bounds = crop;
    const referenceWidth = 1920.0;
    const referenceHeight = 1080.0;
    final left = bounds.x / referenceWidth;
    final top = bounds.y / referenceHeight;
    final right = (bounds.x + bounds.width) / referenceWidth;
    final bottom = (bounds.y + bounds.height) / referenceHeight;
    return Path()
      ..moveTo(size.width * left, size.height * top)
      ..lineTo(size.width * right, size.height * top)
      ..lineTo(size.width * right, size.height * bottom)
      ..lineTo(size.width * left, size.height * bottom)
      ..close();
  }

  @override
  bool shouldReclip(covariant _GrowshopCounterFrontClipper oldClipper) =>
      oldClipper.crop.x != crop.x ||
      oldClipper.crop.y != crop.y ||
      oldClipper.crop.width != crop.width ||
      oldClipper.crop.height != crop.height;
}

/// L3 door/security foreground and L4 lighting/weather overlays for S01.
/// Pass to [WalkerCharacter.foreground] to occlude the player correctly.
class GrowshopSceneForeground extends StatefulWidget {
  /// Creates the S01 foreground stack.
  const GrowshopSceneForeground({
    required this.registry,
    required this.hourOfDay,
    this.animate = true,
    this.weather = GrowshopSceneWeather.clear,
    this.discoMode = false,
    this.doorOpen = false,
    this.fxVariant = 0,
    this.tentLightsOn = true,
    this.tentDemoVariant = 2,
    required this.layoutConfig,
    required this.variationSeed,
    this.playerY,
    super.key,
  });

  /// Approved runtime asset registry.
  final AssetRegistry registry;

  /// Local hour [0..23].
  final int hourOfDay;

  /// Enables frame playback.
  final bool animate;

  /// Current weather.
  final GrowshopSceneWeather weather;

  /// Enables disco light variants.
  final bool discoMode;

  /// Selects the animated open-door sequence.
  final bool doorOpen;

  /// Explicit selection among approved static FX variants.
  final int fxVariant;

  /// Enables the tent glow only while the tent is active.
  final bool tentLightsOn;

  /// Current closed (1) or open (2) demo-tent visual state.
  final int tentDemoVariant;

  /// Authoritative S01 layout used for foreground placement and FX.
  final SceneLayoutConfig layoutConfig;

  /// Per-visit seed shared with the scene stage.
  final int variationSeed;

  /// Optional normalized player-foot Y coordinate for counter occlusion.
  ///
  /// Values above the counter footline (0.925) enable the foreground crop.
  final double? playerY;

  @override
  State<GrowshopSceneForeground> createState() =>
      _GrowshopSceneForegroundState();
}

class _GrowshopSceneForegroundState extends State<GrowshopSceneForeground> {
  static const _sceneId = 'S01_growshop';
  Timer? _timer;
  int _elapsedMs = 0;

  @override
  void initState() {
    super.initState();
    _syncTimer();
  }

  @override
  void didUpdateWidget(covariant GrowshopSceneForeground oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.animate != widget.animate) _syncTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _syncTimer() {
    _timer?.cancel();
    if (!widget.animate) return;
    _timer = Timer.periodic(const Duration(milliseconds: 33), (_) {
      if (mounted) setState(() => _elapsedMs += 33);
    });
  }

  AssetManifestEntry? _file(String name) =>
      widget.registry.findSceneFile(_sceneId, name);

  Widget _placeLayoutEntry(
    AssetManifestEntry entry,
    SceneLayoutSlot slot,
    Rect stageRect, {
    required Key key,
    required String reference,
    BoxFit fit = BoxFit.contain,
    double opacity = 1,
  }) {
    final layout = widget.layoutConfig;
    final scale = stageRect.width / layout.canvasWidth * slot.scale;
    final width =
        (entry.displayWidthPx ?? slot.maxSpriteWidthFor(reference)) * scale;
    final height =
        (entry.displayHeightPx ?? slot.maxSpriteHeightFor(reference)) * scale;
    final left = stageRect.left + slot.x / layout.canvasWidth * stageRect.width;
    final top = stageRect.top + slot.y / layout.canvasHeight * stageRect.height;
    final translation = switch (slot.anchor) {
      'top_left' => const Offset(0, 0),
      'center' => const Offset(-0.5, -0.5),
      _ => const Offset(-0.5, -1),
    };
    final image = Image.asset(
      entry.file,
      key: key,
      width: width,
      height: height,
      fit: fit,
      alignment: Alignment.bottomCenter,
      gaplessPlayback: true,
      errorBuilder: (_, _, _) => const SizedBox.shrink(),
    );
    return Positioned(
      left: left,
      top: top,
      child: FractionalTranslation(
        translation: translation,
        child: SizedBox(
          width: width,
          height: height,
          child: Align(
            alignment: Alignment.bottomCenter,
            child: ExcludeSemantics(
              child: opacity >= 1
                  ? image
                  : Opacity(opacity: opacity, child: image),
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _layoutForegroundWidgets(Rect rect, bool reducedMotion) {
    final layout = widget.layoutConfig;
    const specs = <(String, String)>[
      ('shop_glass_door', 'glass_door'),
      ('wall_security_camera', 'security_cam'),
      ('door_frame_person_sensor', 'door_sensor'),
    ];
    final result = <Widget>[];
    for (final (slotId, clipId) in specs) {
      final slot = layout.slotById(slotId);
      if (slot == null) continue;
      final frames = layout.resolveClipReference(
        'clip:' + clipId,
        widget.registry,
      );
      if (frames.isEmpty) continue;
      final fps = layout.clips[clipId]?.fps ?? 0;
      final isDoor = clipId == 'glass_door';
      final shouldAnimate = isDoor ? widget.doorOpen : true;
      final frameIndex = !shouldAnimate || reducedMotion || fps <= 0
          ? 0
          : (_elapsedMs * fps ~/ 1000) % frames.length;
      final key = switch (clipId) {
        'glass_door' => const Key('s01-l3-door'),
        'security_cam' => const Key('s01-l3-security-camera'),
        _ => const Key('s01-l3-door-sensor'),
      };
      result.add(
        _placeLayoutEntry(
          frames[frameIndex],
          slot,
          rect,
          key: key,
          reference: 'clip:' + clipId,
          fit: isDoor ? BoxFit.fill : BoxFit.contain,
          opacity: isDoor && !widget.doorOpen ? 0 : 1,
        ),
      );
    }
    return result;
  }

  Widget? _layoutFxPreset(
    String presetId, {
    required Key key,
    required bool reducedMotion,
  }) {
    final layout = widget.layoutConfig;
    if (layout.fxLayer != 'l4_fx_light') return null;
    final preset = layout.fxPresets[presetId];
    if (preset == null) return null;
    final frames = layout.resolveFxPresetFrames(presetId, widget.registry);
    if (frames.isEmpty) return null;
    final seedOffset = widget.variationSeed.abs();
    final offset = (seedOffset + widget.fxVariant).abs();
    final frameIndex = reducedMotion || preset.fps <= 0
        ? offset % frames.length
        : preset.loop
        ? (offset + _elapsedMs * preset.fps ~/ 1000) % frames.length
        : ((_elapsedMs * preset.fps ~/ 1000) + offset)
              .clamp(0, frames.length - 1)
              .toInt();
    final image = ExcludeSemantics(
      child: Image.asset(
        frames[frameIndex].file,
        key: key,
        fit: BoxFit.fill,
        gaplessPlayback: true,
        errorBuilder: (_, _, _) => const SizedBox.shrink(),
      ),
    );
    final Widget blendedImage = layout.fxBlendMode == 'screen'
        ? ScreenLightOverlay(child: image)
        : image;
    return Positioned.fill(
      child: Opacity(opacity: preset.opacity, child: blendedImage),
    );
  }

  List<Widget> _layoutFxWidgets(bool reducedMotion) {
    final period = SceneManager.dayPeriodForHour(widget.hourOfDay);
    final weatherPreset = switch (widget.weather) {
      GrowshopSceneWeather.rain => 'weather_rain',
      GrowshopSceneWeather.snow => 'weather_snow',
      GrowshopSceneWeather.clear when period == SceneDayPeriod.day =>
        'weather_sunbeams',
      GrowshopSceneWeather.clear => null,
    };
    final ceilingPreset = widget.discoMode ? 'ceiling_disco' : 'ceiling_normal';
    final tentPreset = !widget.tentLightsOn || widget.tentDemoVariant != 2
        ? null
        : widget.discoMode
        ? 'tent_open_flare'
        : 'tent_open_glow';
    return <Widget>[
      if (_layoutFxPreset(
            ceilingPreset,
            key: const Key('s01-l4-ceiling-light'),
            reducedMotion: reducedMotion,
          )
          case final Widget ceiling)
        ceiling,
      if (tentPreset != null)
        if (_layoutFxPreset(
              tentPreset,
              key: const Key('s01-l4-tent-light'),
              reducedMotion: reducedMotion,
            )
            case final Widget tent)
          tent,
      if (weatherPreset != null)
        if (_layoutFxPreset(
              weatherPreset,
              key: const Key('s01-l4-window-weather-light'),
              reducedMotion: reducedMotion,
            )
            case final Widget weather)
          weather,
    ];
  }

  Widget? _counterFrontOcclusionAbovePlayer() {
    final playerY = widget.playerY;
    if (playerY == null || playerY >= 0.925) return null;
    final cleanplate = _file('cleanplate_full.webp');
    if (cleanplate == null) return null;
    return Positioned.fill(
      child: IgnorePointer(
        child: ClipPath(
          key: const Key('s01-l3-counter-front-occlusion-over-player'),
          clipper: _GrowshopCounterFrontClipper(
            crop: widget.layoutConfig.counterOcclusionCrop
          ),
          child: ExcludeSemantics(
            child: Image.asset(
              cleanplate.file,
              key: const Key(
                's01-l3-counter-front-occlusion-over-player-image',
              ),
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
  Widget build(BuildContext context) {
    final reducedMotion =
        !widget.animate ||
        (MediaQuery.maybeDisableAnimationsOf(context) ?? false);
    return LayoutBuilder(
      builder: (context, constraints) {
        final rect = SceneViewport.fitReferenceRect(constraints.biggest);
        return Stack(
          key: const Key('s01-growshop-foreground'),
          fit: StackFit.expand,
          children: [
            ..._layoutForegroundWidgets(rect, reducedMotion),
            if (_counterFrontOcclusionAbovePlayer()
                case final Widget counterFront)
              counterFront,
            ..._layoutFxWidgets(reducedMotion),
          ],
        );
      },
    );
  }
}

/// Converts opaque black-backed scene light into transparent pixels.
///
/// RGB is preserved while alpha is derived from Rec. 709 luminance. Thus an
/// exact black pixel receives zero alpha and coloured light remains coloured.
class ScreenLightOverlay extends StatelessWidget {
  const ScreenLightOverlay({required this.child, super.key});

  /// Image or image composition that contains the black-backed light pass.
  final Widget child;

  static const ColorFilter _luminanceToAlpha = ColorFilter.matrix(<double>[
    1,
    0,
    0,
    0,
    0,
    0,
    1,
    0,
    0,
    0,
    0,
    0,
    1,
    0,
    0,
    0.2126,
    0.7152,
    0.0722,
    0,
    0,
  ]);

  @override
  Widget build(BuildContext context) =>
      ColorFiltered(colorFilter: _luminanceToAlpha, child: child);
}
).firstMatch(reference)!;
      final atlas = cell.group(1)!;
      final row = int.parse(cell.group(2)!);
      final column = int.parse(cell.group(3)!);
      final columns = widget.layoutConfig.atlasColumns[atlas] ?? 1;
      final index = row * columns + column + 1;
      final frame = index.toString().padLeft(2, '0');
      return switch (atlas) {
        'shelf_set_a' => 's01-l2-shelf-set-a-' + frame,
        'shelf_set_b' => 's01-l2-shelf-set-b-' + frame,
        'wall_posters_chalk' => 's01-l2-wall-poster-' + frame,
        'tent_demo' => 's01-l2-tent-demo',
        'floor_props' => 's01-l2-floor-prop-' + frame,
        'counter_props_s' => 's01-l2-counter-prop-' + frame,
        'counter_small_props' => 's01-l2-counter-small-prop-' + frame,
        'customers_a' || 'customers_b' =>
          's01-l2-customer-' +
              (placement.slot.slotId.endsWith('right')
                  ? 'browse-right'
                  : 'browse-left'),
        'shopkeeper_states_a' ||
        'shopkeeper_states_b' => 's01-l2-shopkeeper-body',
        _ => 's01-' + layer + '-' + atlas + '-' + frame,
      };
    }
    final clipId = reference.substring('clip:'.length);
    return switch (clipId) {
      'dwc_bucket' => 's01-l2-animated-prop-dwc',
      'clip_fan' => 's01-l2-animated-prop-fan',
      'climate_controller' => 's01-l2-animated-prop-climate-controller',
      'humidifier' => 's01-l2-animated-prop-humidifier',
      'coffee' => 's01-l2-mug-01',
      'cola' => 's01-l2-mug-02',
      'water' => 's01-l2-mug-03',
      'orange_soda' => 's01-l2-mug-04',
      'customer_hoodie_browse' => 's01-l2-customer-hoodie',
      'customer_tote_browse' => 's01-l2-customer-tote',
      'shopkeeper_idle' ||
      'shopkeeper_talk' ||
      'shopkeeper_wave' ||
      'shopkeeper_clipboard' ||
      'shopkeeper_upper_idle' ||
      'shopkeeper_upper_talk' ||
      'shopkeeper_upper_explain' ||
      'shopkeeper_upper_react' => 's01-l2-shopkeeper-upper',
      'cat_sleep' || 'cat_wake_greet' || 'cat_groom_settle' => 's01-l2-cat',
      _ => 's01-' + layer + '-' + clipId,
    };
  }

  Widget _placeLayoutEntry(
    AssetManifestEntry entry,
    SceneLayoutSlot slot,
    Rect stageRect, {
    required Key key,
    required String reference,
  }) {
    final layout = widget.layoutConfig;
    final viewportScale = stageRect.width / layout.canvasWidth * slot.scale;
    // Manifest dimensions describe the source sprite, not permission to
    // exceed its authored scene slot. Clamp both axes to the slot bounds;
    // BoxFit.contain then preserves the source aspect ratio without overflow.
    final width =
        math.min(
          entry.displayWidthPx ?? slot.maxSpriteWidthFor(reference),
          slot.maxSpriteWidthFor(reference),
        ) *
        viewportScale;
    final height =
        math.min(
          entry.displayHeightPx ?? slot.maxSpriteHeightFor(reference),
          slot.maxSpriteHeightFor(reference),
        ) *
        viewportScale;
    final left = stageRect.left + slot.x / layout.canvasWidth * stageRect.width;
    final top = stageRect.top + slot.y / layout.canvasHeight * stageRect.height;
    final alignment = switch (slot.anchor) {
      'top_left' => const Offset(0, 0),
      'center' => const Offset(-0.5, -0.5),
      _ => const Offset(-0.5, -1),
    };
    final image = Image.asset(
      entry.file,
      key: key,
      width: width,
      height: height,
      fit: BoxFit.contain,
      alignment: Alignment.bottomCenter,
      gaplessPlayback: true,
      errorBuilder: (_, _, _) => const SizedBox.shrink(),
    );
    return Positioned(
      left: left,
      top: top,
      child: FractionalTranslation(
        translation: alignment,
        child: SizedBox(
          width: width,
          height: height,
          child: Align(
            alignment: Alignment.bottomCenter,
            child: ExcludeSemantics(child: image),
          ),
        ),
      ),
    );
  }

  List<Widget> _layoutSlotWidgets(
    Rect stageRect,
    bool reducedMotion, {
    required String layer,
  }) {
    final placements = _selectedLayoutPlacements();
    final seenKeys = <String>{};
    final result = <Widget>[];
    for (final placement in placements) {
      if (placement.slot.layer != layer) continue;
      if (placement.slot.slotId == 'shop_glass_door' ||
          placement.slot.slotId == 'door_frame_person_sensor' ||
          placement.slot.slotId == 'wall_security_camera') {
        continue;
      }
      final frames = placement.frames;
      final fps = placement.fps > 0 ? placement.fps : 6;
      final frameIndex = reducedMotion
          ? 0
          : (_elapsedMs * fps ~/ 1000) % frames.length;
      final entry = frames[frameIndex];
      var keyName = _layoutPlacementKey(placement);
      if (!seenKeys.add(keyName)) {
        keyName += '-' + placement.slot.slotId;
        seenKeys.add(keyName);
      }
      if (placement.slot.slotId == 'shopkeeper_floor_roam') {
        continue;
      }
      if (placement.slot.slotId == 'shopkeeper_behind_counter') {
        keyName = 's01-l2-shopkeeper-upper';
      }
      result.add(
        _placeLayoutEntry(
          entry,
          placement.slot,
          stageRect,
          key: Key(keyName),
          reference: placement.reference,
        ),
      );
    }
    return result;
  }

  List<Widget> _layoutStreetMovementWidgets(
    Rect stageRect,
    bool reducedMotion,
  ) {
    final layout = widget.layoutConfig;
    final tracks = _selectedLayoutTracks();
    final result = <Widget>[];
    for (final selected in tracks) {
      final track = selected.track;
      final distance = (track.endX - track.startX).abs();
      final travelDuration = track.speedPixelsPerSecond <= 0
          ? 0.0
          : distance / track.speedPixelsPerSecond;
      final trackSeed = track.trackId.codeUnits.fold<int>(
        widget.variationSeed,
        (value, codeUnit) => (value * 31 + codeUnit) & 0x7fffffff,
      );
      final trackRandom = math.Random(trackSeed);
      final spawnInterval =
          track.spawnIntervalMin +
          trackRandom.nextDouble() *
              (track.spawnIntervalMax - track.spawnIntervalMin);
      final cycleDuration = travelDuration + spawnInterval;
      final spawnOffset = cycleDuration <= 0
          ? 0.0
          : trackRandom.nextDouble() * cycleDuration;
      final phase = reducedMotion
          ? travelDuration / 2
          : (_elapsedMs / 1000 + spawnOffset) %
                (cycleDuration <= 0 ? 1 : cycleDuration);
      if (!reducedMotion && phase > travelDuration) continue;
      final progress = travelDuration <= 0
          ? 1.0
          : (phase / travelDuration).clamp(0.0, 1.0).toDouble();
      final x = track.startX + (track.endX - track.startX) * progress;
      final frameIndex = reducedMotion || selected.fps <= 0
          ? 0
          : (_elapsedMs * selected.fps ~/ 1000) % selected.frames.length;
      final entry = selected.frames[frameIndex];
      final left = stageRect.left + x / layout.canvasWidth * stageRect.width;
      final top =
          stageRect.top + track.y / layout.canvasHeight * stageRect.height;
      final trackScale = stageRect.width / layout.canvasWidth * track.scale;
      final boxWidth = track.spriteWidthPx * trackScale;
      final boxHeight = track.spriteHeightPx * trackScale;
      result.add(
        Positioned(
          left: left,
          top: top,
          child: FractionalTranslation(
            translation: const Offset(-0.5, -1),
            child: SizedBox(
              width: boxWidth,
              height: boxHeight,
              child: Align(
                alignment: Alignment.bottomCenter,
                child: ExcludeSemantics(
                  child: Image.asset(
                    entry.file,
                    key: Key('s01-l0-track-' + track.trackId),
                    fit: BoxFit.contain,
                    alignment: Alignment.bottomCenter,
                    gaplessPlayback: true,
                    errorBuilder: (_, _, _) => const SizedBox.shrink(),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }
    return result;
  }

  Widget? _sceneSkyLayer() {
    final period = SceneManager.dayPeriodForHour(widget.hourOfDay);
    final variant = widget.weather == GrowshopSceneWeather.rain
        ? 'rain'
        : period.name;
    final entry = widget.layoutConfig.resolveTimeWeatherVariant(
      variant,
      widget.registry,
    );
    if (entry == null) return null;
    return Positioned.fill(
      child: ExcludeSemantics(
        child: Image.asset(
          entry.file,
          key: const Key('s01-l0-sky'),
          fit: BoxFit.fill,
          gaplessPlayback: true,
          errorBuilder: (_, _, _) => const SizedBox.shrink(),
        ),
      ),
    );
  }

  /// Shows the layout-authored sky and moving street tracks only through
  /// the approved cleanplate glass openings.
  Widget _layoutWindowBackdrop(Rect stageRect, bool reducedMotion) =>
      Positioned.fill(
        child: ClipPath(
          key: const Key('s01-l0-window-backdrop-clip'),
          clipper: const _GrowshopWindowGlassClipper(),
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (_sceneSkyLayer() case final Widget skyLayer) skyLayer,
              ..._layoutStreetMovementWidgets(stageRect, reducedMotion),
            ],
          ),
        ),
      );

  Rect _slotHotspotRect(String slotId) {
    final slot = widget.layoutConfig.slotById(slotId)!;
    final reference = slot.pool.first;
    final width = slot.maxSpriteWidthFor(reference) * slot.scale;
    final height = slot.maxSpriteHeightFor(reference) * slot.scale;
    return Rect.fromLTWH(
      (slot.x - width / 2) / widget.layoutConfig.canvasWidth,
      (slot.y - height) / widget.layoutConfig.canvasHeight,
      width / widget.layoutConfig.canvasWidth,
      height / widget.layoutConfig.canvasHeight,
    );
  }

  @override
  Widget build(BuildContext context) {
    final reducedMotion =
        !widget.animate ||
        (MediaQuery.maybeDisableAnimationsOf(context) ?? false);
    final hasBase = _file('cleanplate_full.webp') != null;

    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: AspectRatio(
        aspectRatio: SceneViewport.aspectRatio,
        child: DecoratedBox(
          key: const Key('s01-growshop-stage'),
          decoration: const BoxDecoration(color: Color(0xFF182520)),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final rect = SceneViewport.fitReferenceRect(constraints.biggest);
              return Stack(
                fit: StackFit.expand,
                children: [
                  if (!hasBase)
                    const Center(
                      key: Key('s01-growshop-fallback'),
                      child: Icon(
                        Icons.storefront_outlined,
                        size: 48,
                        color: Colors.white54,
                      ),
                    ),
                  if (_fullLayer(
                        'cleanplate_full.webp',
                        key: const Key('s01-l1-cleanplate'),
                      )
                      case final Widget baseLayer)
                    baseLayer,
                  _layoutWindowBackdrop(rect, reducedMotion),
                  ..._layoutSlotWidgets(
                    rect,
                    reducedMotion,
                    layer: 'l2_dynamic',
                  ),
                  if (_counterFrontOcclusion()
                      case final Widget counterOcclusion)
                    counterOcclusion,
                  ..._layoutSlotWidgets(
                    rect,
                    reducedMotion,
                    layer: 'l3_occlusion',
                  ),
                  if (widget.onTapTents != null)
                    _hotspot(
                      stageRect: rect,
                      normalized: _slotHotspotRect('corner_left_demo_tent'),
                      key: const Key('s01-hotspot-tents'),
                      label: widget.tentsLabel,
                      onTap: widget.onTapTents!,
                    ),
                  if (widget.onTapCatalogue != null)
                    _hotspot(
                      stageRect: rect,
                      normalized: _slotHotspotRect('wall_order_terminal'),
                      key: const Key('s01-hotspot-terminal'),
                      label: widget.catalogueLabel,
                      onTap: widget.onTapCatalogue!,
                    ),
                  if (widget.onTapSeedshop != null)
                    _hotspot(
                      stageRect: rect,
                      normalized: _slotHotspotRect('shop_glass_door'),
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
}

/// Reference-pixel glass openings in cleanplate_full.webp (1920×1080).
///
/// Each rectangle stays inside its frame so the original mullions and door
/// frame remain visible above the clipped street composition.
class _GrowshopWindowGlassClipper extends CustomClipper<Path> {
  const _GrowshopWindowGlassClipper();

  static const _glassPanes = <Rect>[
    Rect.fromLTWH(1046, 292, 235, 101),
    Rect.fromLTWH(1308, 292, 227, 101),
    Rect.fromLTWH(1569, 292, 186, 101),
    Rect.fromLTWH(1046, 418, 235, 328),
    Rect.fromLTWH(1308, 418, 227, 328),
    Rect.fromLTWH(1583, 436, 155, 388),
  ];

  @override
  Path getClip(Size size) {
    final scaleX = size.width / 1920;
    final scaleY = size.height / 1080;
    final path = Path();
    for (final pane in _glassPanes) {
      path.addRect(
        Rect.fromLTWH(
          pane.left * scaleX,
          pane.top * scaleY,
          pane.width * scaleX,
          pane.height * scaleY,
        ),
      );
    }
    return path;
  }

  @override
  bool shouldReclip(covariant _GrowshopWindowGlassClipper oldClipper) => false;
}

/// Pixel-identical counter-front crop from the approved cleanplate.
class _GrowshopCounterFrontClipper extends CustomClipper<Path> {
  const _GrowshopCounterFrontClipper({required this.crop});

  final SceneLayoutRect crop;

  @override
  Path getClip(Size size) {
    final bounds = crop;
    const referenceWidth = 1920.0;
    const referenceHeight = 1080.0;
    final left = bounds.x / referenceWidth;
    final top = bounds.y / referenceHeight;
    final right = (bounds.x + bounds.width) / referenceWidth;
    final bottom = (bounds.y + bounds.height) / referenceHeight;
    return Path()
      ..moveTo(size.width * left, size.height * top)
      ..lineTo(size.width * right, size.height * top)
      ..lineTo(size.width * right, size.height * bottom)
      ..lineTo(size.width * left, size.height * bottom)
      ..close();
  }

  @override
  bool shouldReclip(covariant _GrowshopCounterFrontClipper oldClipper) =>
      oldClipper.crop.x != crop.x ||
      oldClipper.crop.y != crop.y ||
      oldClipper.crop.width != crop.width ||
      oldClipper.crop.height != crop.height;
}

/// L3 door/security foreground and L4 lighting/weather overlays for S01.
/// Pass to [WalkerCharacter.foreground] to occlude the player correctly.
class GrowshopSceneForeground extends StatefulWidget {
  /// Creates the S01 foreground stack.
  const GrowshopSceneForeground({
    required this.registry,
    required this.hourOfDay,
    this.animate = true,
    this.weather = GrowshopSceneWeather.clear,
    this.discoMode = false,
    this.doorOpen = false,
    this.fxVariant = 0,
    this.tentLightsOn = true,
    this.tentDemoVariant = 2,
    required this.layoutConfig,
    required this.variationSeed,
    this.playerY,
    super.key,
  });

  /// Approved runtime asset registry.
  final AssetRegistry registry;

  /// Local hour [0..23].
  final int hourOfDay;

  /// Enables frame playback.
  final bool animate;

  /// Current weather.
  final GrowshopSceneWeather weather;

  /// Enables disco light variants.
  final bool discoMode;

  /// Selects the animated open-door sequence.
  final bool doorOpen;

  /// Explicit selection among approved static FX variants.
  final int fxVariant;

  /// Enables the tent glow only while the tent is active.
  final bool tentLightsOn;

  /// Current closed (1) or open (2) demo-tent visual state.
  final int tentDemoVariant;

  /// Authoritative S01 layout used for foreground placement and FX.
  final SceneLayoutConfig layoutConfig;

  /// Per-visit seed shared with the scene stage.
  final int variationSeed;

  /// Optional normalized player-foot Y coordinate for counter occlusion.
  ///
  /// Values above the counter footline (0.925) enable the foreground crop.
  final double? playerY;

  @override
  State<GrowshopSceneForeground> createState() =>
      _GrowshopSceneForegroundState();
}

class _GrowshopSceneForegroundState extends State<GrowshopSceneForeground> {
  static const _sceneId = 'S01_growshop';
  Timer? _timer;
  int _elapsedMs = 0;

  @override
  void initState() {
    super.initState();
    _syncTimer();
  }

  @override
  void didUpdateWidget(covariant GrowshopSceneForeground oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.animate != widget.animate) _syncTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _syncTimer() {
    _timer?.cancel();
    if (!widget.animate) return;
    _timer = Timer.periodic(const Duration(milliseconds: 33), (_) {
      if (mounted) setState(() => _elapsedMs += 33);
    });
  }

  AssetManifestEntry? _file(String name) =>
      widget.registry.findSceneFile(_sceneId, name);

  Widget _placeLayoutEntry(
    AssetManifestEntry entry,
    SceneLayoutSlot slot,
    Rect stageRect, {
    required Key key,
    required String reference,
    BoxFit fit = BoxFit.contain,
    double opacity = 1,
  }) {
    final layout = widget.layoutConfig;
    final scale = stageRect.width / layout.canvasWidth * slot.scale;
    final width =
        (entry.displayWidthPx ?? slot.maxSpriteWidthFor(reference)) * scale;
    final height =
        (entry.displayHeightPx ?? slot.maxSpriteHeightFor(reference)) * scale;
    final left = stageRect.left + slot.x / layout.canvasWidth * stageRect.width;
    final top = stageRect.top + slot.y / layout.canvasHeight * stageRect.height;
    final translation = switch (slot.anchor) {
      'top_left' => const Offset(0, 0),
      'center' => const Offset(-0.5, -0.5),
      _ => const Offset(-0.5, -1),
    };
    final image = Image.asset(
      entry.file,
      key: key,
      width: width,
      height: height,
      fit: fit,
      alignment: Alignment.bottomCenter,
      gaplessPlayback: true,
      errorBuilder: (_, _, _) => const SizedBox.shrink(),
    );
    return Positioned(
      left: left,
      top: top,
      child: FractionalTranslation(
        translation: translation,
        child: SizedBox(
          width: width,
          height: height,
          child: Align(
            alignment: Alignment.bottomCenter,
            child: ExcludeSemantics(
              child: opacity >= 1
                  ? image
                  : Opacity(opacity: opacity, child: image),
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _layoutForegroundWidgets(Rect rect, bool reducedMotion) {
    final layout = widget.layoutConfig;
    const specs = <(String, String)>[
      ('shop_glass_door', 'glass_door'),
      ('wall_security_camera', 'security_cam'),
      ('door_frame_person_sensor', 'door_sensor'),
    ];
    final result = <Widget>[];
    for (final (slotId, clipId) in specs) {
      final slot = layout.slotById(slotId);
      if (slot == null) continue;
      final frames = layout.resolveClipReference(
        'clip:' + clipId,
        widget.registry,
      );
      if (frames.isEmpty) continue;
      final fps = layout.clips[clipId]?.fps ?? 0;
      final isDoor = clipId == 'glass_door';
      final shouldAnimate = isDoor ? widget.doorOpen : true;
      final frameIndex = !shouldAnimate || reducedMotion || fps <= 0
          ? 0
          : (_elapsedMs * fps ~/ 1000) % frames.length;
      final key = switch (clipId) {
        'glass_door' => const Key('s01-l3-door'),
        'security_cam' => const Key('s01-l3-security-camera'),
        _ => const Key('s01-l3-door-sensor'),
      };
      result.add(
        _placeLayoutEntry(
          frames[frameIndex],
          slot,
          rect,
          key: key,
          reference: 'clip:' + clipId,
          fit: isDoor ? BoxFit.fill : BoxFit.contain,
          opacity: isDoor && !widget.doorOpen ? 0 : 1,
        ),
      );
    }
    return result;
  }

  Widget? _layoutFxPreset(
    String presetId, {
    required Key key,
    required bool reducedMotion,
  }) {
    final layout = widget.layoutConfig;
    if (layout.fxLayer != 'l4_fx_light') return null;
    final preset = layout.fxPresets[presetId];
    if (preset == null) return null;
    final frames = layout.resolveFxPresetFrames(presetId, widget.registry);
    if (frames.isEmpty) return null;
    final seedOffset = widget.variationSeed.abs();
    final offset = (seedOffset + widget.fxVariant).abs();
    final frameIndex = reducedMotion || preset.fps <= 0
        ? offset % frames.length
        : preset.loop
        ? (offset + _elapsedMs * preset.fps ~/ 1000) % frames.length
        : ((_elapsedMs * preset.fps ~/ 1000) + offset)
              .clamp(0, frames.length - 1)
              .toInt();
    final image = ExcludeSemantics(
      child: Image.asset(
        frames[frameIndex].file,
        key: key,
        fit: BoxFit.fill,
        gaplessPlayback: true,
        errorBuilder: (_, _, _) => const SizedBox.shrink(),
      ),
    );
    final Widget blendedImage = layout.fxBlendMode == 'screen'
        ? ScreenLightOverlay(child: image)
        : image;
    return Positioned.fill(
      child: Opacity(opacity: preset.opacity, child: blendedImage),
    );
  }

  List<Widget> _layoutFxWidgets(bool reducedMotion) {
    final period = SceneManager.dayPeriodForHour(widget.hourOfDay);
    final weatherPreset = switch (widget.weather) {
      GrowshopSceneWeather.rain => 'weather_rain',
      GrowshopSceneWeather.snow => 'weather_snow',
      GrowshopSceneWeather.clear when period == SceneDayPeriod.day =>
        'weather_sunbeams',
      GrowshopSceneWeather.clear => null,
    };
    final ceilingPreset = widget.discoMode ? 'ceiling_disco' : 'ceiling_normal';
    final tentPreset = !widget.tentLightsOn || widget.tentDemoVariant != 2
        ? null
        : widget.discoMode
        ? 'tent_open_flare'
        : 'tent_open_glow';
    return <Widget>[
      if (_layoutFxPreset(
            ceilingPreset,
            key: const Key('s01-l4-ceiling-light'),
            reducedMotion: reducedMotion,
          )
          case final Widget ceiling)
        ceiling,
      if (tentPreset != null)
        if (_layoutFxPreset(
              tentPreset,
              key: const Key('s01-l4-tent-light'),
              reducedMotion: reducedMotion,
            )
            case final Widget tent)
          tent,
      if (weatherPreset != null)
        if (_layoutFxPreset(
              weatherPreset,
              key: const Key('s01-l4-window-weather-light'),
              reducedMotion: reducedMotion,
            )
            case final Widget weather)
          weather,
    ];
  }

  Widget? _counterFrontOcclusionAbovePlayer() {
    final playerY = widget.playerY;
    if (playerY == null || playerY >= 0.925) return null;
    final cleanplate = _file('cleanplate_full.webp');
    if (cleanplate == null) return null;
    return Positioned.fill(
      child: IgnorePointer(
        child: ClipPath(
          key: const Key('s01-l3-counter-front-occlusion-over-player'),
          clipper: _GrowshopCounterFrontClipper(
            crop: widget.layoutConfig.counterOcclusionCrop
          ),
          child: ExcludeSemantics(
            child: Image.asset(
              cleanplate.file,
              key: const Key(
                's01-l3-counter-front-occlusion-over-player-image',
              ),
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
  Widget build(BuildContext context) {
    final reducedMotion =
        !widget.animate ||
        (MediaQuery.maybeDisableAnimationsOf(context) ?? false);
    return LayoutBuilder(
      builder: (context, constraints) {
        final rect = SceneViewport.fitReferenceRect(constraints.biggest);
        return Stack(
          key: const Key('s01-growshop-foreground'),
          fit: StackFit.expand,
          children: [
            ..._layoutForegroundWidgets(rect, reducedMotion),
            if (_counterFrontOcclusionAbovePlayer()
                case final Widget counterFront)
              counterFront,
            ..._layoutFxWidgets(reducedMotion),
          ],
        );
      },
    );
  }
}

/// Converts opaque black-backed scene light into transparent pixels.
///
/// RGB is preserved while alpha is derived from Rec. 709 luminance. Thus an
/// exact black pixel receives zero alpha and coloured light remains coloured.
class ScreenLightOverlay extends StatelessWidget {
  const ScreenLightOverlay({required this.child, super.key});

  /// Image or image composition that contains the black-backed light pass.
  final Widget child;

  static const ColorFilter _luminanceToAlpha = ColorFilter.matrix(<double>[
    1,
    0,
    0,
    0,
    0,
    0,
    1,
    0,
    0,
    0,
    0,
    0,
    1,
    0,
    0,
    0.2126,
    0.7152,
    0.0722,
    0,
    0,
  ]);

  @override
  Widget build(BuildContext context) =>
      ColorFiltered(colorFilter: _luminanceToAlpha, child: child);
}
).firstMatch(reference);
    if (cell != null) {
      final atlas = cell.group(1)!;
      final row = int.parse(cell.group(2)!);
      final column = int.parse(cell.group(3)!);
      final columns = widget.layoutConfig.atlasColumns[atlas] ?? 1;
      final index = row * columns + column + 1;
      final frame = index.toString().padLeft(2, '0');
      return switch (atlas) {
        'shelf_set_a' => 's01-l2-shelf-set-a-' + frame,
        'shelf_set_b' => 's01-l2-shelf-set-b-' + frame,
        'wall_posters_chalk' => 's01-l2-wall-poster-' + frame,
        'tent_demo' => 's01-l2-tent-demo',
        'floor_props' => 's01-l2-floor-prop-' + frame,
        'counter_props_s' => 's01-l2-counter-prop-' + frame,
        'counter_small_props' => 's01-l2-counter-small-prop-' + frame,
        'customers_a' || 'customers_b' =>
          's01-l2-customer-' +
              (placement.slot.slotId.endsWith('right')
                  ? 'browse-right'
                  : 'browse-left'),
        'shopkeeper_states_a' ||
        'shopkeeper_states_b' => 's01-l2-shopkeeper-body',
        _ => 's01-' + layer + '-' + atlas + '-' + frame,
      };
    }
    final clipId = reference.substring('clip:'.length);
    return switch (clipId) {
      'dwc_bucket' => 's01-l2-animated-prop-dwc',
      'clip_fan' => 's01-l2-animated-prop-fan',
      'climate_controller' => 's01-l2-animated-prop-climate-controller',
      'humidifier' => 's01-l2-animated-prop-humidifier',
      'coffee' => 's01-l2-mug-01',
      'cola' => 's01-l2-mug-02',
      'water' => 's01-l2-mug-03',
      'orange_soda' => 's01-l2-mug-04',
      'customer_hoodie_browse' => 's01-l2-customer-hoodie',
      'customer_tote_browse' => 's01-l2-customer-tote',
      'shopkeeper_idle' ||
      'shopkeeper_talk' ||
      'shopkeeper_wave' ||
      'shopkeeper_clipboard' ||
      'shopkeeper_upper_idle' ||
      'shopkeeper_upper_talk' ||
      'shopkeeper_upper_explain' ||
      'shopkeeper_upper_react' => 's01-l2-shopkeeper-upper',
      'cat_sleep' || 'cat_wake_greet' || 'cat_groom_settle' => 's01-l2-cat',
      _ => 's01-' + layer + '-' + clipId,
    };
  }

  Widget _placeLayoutEntry(
    AssetManifestEntry entry,
    SceneLayoutSlot slot,
    Rect stageRect, {
    required Key key,
    required String reference,
  }) {
    final layout = widget.layoutConfig;
    final viewportScale = stageRect.width / layout.canvasWidth * slot.scale;
    // Manifest dimensions describe the source sprite, not permission to
    // exceed its authored scene slot. Clamp both axes to the slot bounds;
    // BoxFit.contain then preserves the source aspect ratio without overflow.
    final width =
        math.min(
          entry.displayWidthPx ?? slot.maxSpriteWidthFor(reference),
          slot.maxSpriteWidthFor(reference),
        ) *
        viewportScale;
    final height =
        math.min(
          entry.displayHeightPx ?? slot.maxSpriteHeightFor(reference),
          slot.maxSpriteHeightFor(reference),
        ) *
        viewportScale;
    final left = stageRect.left + slot.x / layout.canvasWidth * stageRect.width;
    final top = stageRect.top + slot.y / layout.canvasHeight * stageRect.height;
    final alignment = switch (slot.anchor) {
      'top_left' => const Offset(0, 0),
      'center' => const Offset(-0.5, -0.5),
      _ => const Offset(-0.5, -1),
    };
    final image = Image.asset(
      entry.file,
      key: key,
      width: width,
      height: height,
      fit: BoxFit.contain,
      alignment: Alignment.bottomCenter,
      gaplessPlayback: true,
      errorBuilder: (_, _, _) => const SizedBox.shrink(),
    );
    return Positioned(
      left: left,
      top: top,
      child: FractionalTranslation(
        translation: alignment,
        child: SizedBox(
          width: width,
          height: height,
          child: Align(
            alignment: Alignment.bottomCenter,
            child: ExcludeSemantics(child: image),
          ),
        ),
      ),
    );
  }

  List<Widget> _layoutSlotWidgets(
    Rect stageRect,
    bool reducedMotion, {
    required String layer,
  }) {
    final placements = _selectedLayoutPlacements();
    final seenKeys = <String>{};
    final result = <Widget>[];
    for (final placement in placements) {
      if (placement.slot.layer != layer) continue;
      if (placement.slot.slotId == 'shop_glass_door' ||
          placement.slot.slotId == 'door_frame_person_sensor' ||
          placement.slot.slotId == 'wall_security_camera') {
        continue;
      }
      final frames = placement.frames;
      final fps = placement.fps > 0 ? placement.fps : 6;
      final frameIndex = reducedMotion
          ? 0
          : (_elapsedMs * fps ~/ 1000) % frames.length;
      final entry = frames[frameIndex];
      var keyName = _layoutPlacementKey(placement);
      if (!seenKeys.add(keyName)) {
        keyName += '-' + placement.slot.slotId;
        seenKeys.add(keyName);
      }
      if (placement.slot.slotId == 'shopkeeper_floor_roam') {
        continue;
      }
      if (placement.slot.slotId == 'shopkeeper_behind_counter') {
        keyName = 's01-l2-shopkeeper-upper';
      }
      result.add(
        _placeLayoutEntry(
          entry,
          placement.slot,
          stageRect,
          key: Key(keyName),
          reference: placement.reference,
        ),
      );
    }
    return result;
  }

  List<Widget> _layoutStreetMovementWidgets(
    Rect stageRect,
    bool reducedMotion,
  ) {
    final layout = widget.layoutConfig;
    final tracks = _selectedLayoutTracks();
    final result = <Widget>[];
    for (final selected in tracks) {
      final track = selected.track;
      final distance = (track.endX - track.startX).abs();
      final travelDuration = track.speedPixelsPerSecond <= 0
          ? 0.0
          : distance / track.speedPixelsPerSecond;
      final trackSeed = track.trackId.codeUnits.fold<int>(
        widget.variationSeed,
        (value, codeUnit) => (value * 31 + codeUnit) & 0x7fffffff,
      );
      final trackRandom = math.Random(trackSeed);
      final spawnInterval =
          track.spawnIntervalMin +
          trackRandom.nextDouble() *
              (track.spawnIntervalMax - track.spawnIntervalMin);
      final cycleDuration = travelDuration + spawnInterval;
      final spawnOffset = cycleDuration <= 0
          ? 0.0
          : trackRandom.nextDouble() * cycleDuration;
      final phase = reducedMotion
          ? travelDuration / 2
          : (_elapsedMs / 1000 + spawnOffset) %
                (cycleDuration <= 0 ? 1 : cycleDuration);
      if (!reducedMotion && phase > travelDuration) continue;
      final progress = travelDuration <= 0
          ? 1.0
          : (phase / travelDuration).clamp(0.0, 1.0).toDouble();
      final x = track.startX + (track.endX - track.startX) * progress;
      final frameIndex = reducedMotion || selected.fps <= 0
          ? 0
          : (_elapsedMs * selected.fps ~/ 1000) % selected.frames.length;
      final entry = selected.frames[frameIndex];
      final left = stageRect.left + x / layout.canvasWidth * stageRect.width;
      final top =
          stageRect.top + track.y / layout.canvasHeight * stageRect.height;
      final trackScale = stageRect.width / layout.canvasWidth * track.scale;
      final boxWidth = track.spriteWidthPx * trackScale;
      final boxHeight = track.spriteHeightPx * trackScale;
      result.add(
        Positioned(
          left: left,
          top: top,
          child: FractionalTranslation(
            translation: const Offset(-0.5, -1),
            child: SizedBox(
              width: boxWidth,
              height: boxHeight,
              child: Align(
                alignment: Alignment.bottomCenter,
                child: ExcludeSemantics(
                  child: Image.asset(
                    entry.file,
                    key: Key('s01-l0-track-' + track.trackId),
                    fit: BoxFit.contain,
                    alignment: Alignment.bottomCenter,
                    gaplessPlayback: true,
                    errorBuilder: (_, _, _) => const SizedBox.shrink(),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }
    return result;
  }

  Widget? _sceneSkyLayer() {
    final period = SceneManager.dayPeriodForHour(widget.hourOfDay);
    final variant = widget.weather == GrowshopSceneWeather.rain
        ? 'rain'
        : period.name;
    final entry = widget.layoutConfig.resolveTimeWeatherVariant(
      variant,
      widget.registry,
    );
    if (entry == null) return null;
    return Positioned.fill(
      child: ExcludeSemantics(
        child: Image.asset(
          entry.file,
          key: const Key('s01-l0-sky'),
          fit: BoxFit.fill,
          gaplessPlayback: true,
          errorBuilder: (_, _, _) => const SizedBox.shrink(),
        ),
      ),
    );
  }

  /// Shows the layout-authored sky and moving street tracks only through
  /// the approved cleanplate glass openings.
  Widget _layoutWindowBackdrop(Rect stageRect, bool reducedMotion) =>
      Positioned.fill(
        child: ClipPath(
          key: const Key('s01-l0-window-backdrop-clip'),
          clipper: const _GrowshopWindowGlassClipper(),
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (_sceneSkyLayer() case final Widget skyLayer) skyLayer,
              ..._layoutStreetMovementWidgets(stageRect, reducedMotion),
            ],
          ),
        ),
      );

  Rect _slotHotspotRect(String slotId) {
    final slot = widget.layoutConfig.slotById(slotId)!;
    final reference = slot.pool.first;
    final width = slot.maxSpriteWidthFor(reference) * slot.scale;
    final height = slot.maxSpriteHeightFor(reference) * slot.scale;
    return Rect.fromLTWH(
      (slot.x - width / 2) / widget.layoutConfig.canvasWidth,
      (slot.y - height) / widget.layoutConfig.canvasHeight,
      width / widget.layoutConfig.canvasWidth,
      height / widget.layoutConfig.canvasHeight,
    );
  }

  @override
  Widget build(BuildContext context) {
    final reducedMotion =
        !widget.animate ||
        (MediaQuery.maybeDisableAnimationsOf(context) ?? false);
    final hasBase = _file('cleanplate_full.webp') != null;

    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: AspectRatio(
        aspectRatio: SceneViewport.aspectRatio,
        child: DecoratedBox(
          key: const Key('s01-growshop-stage'),
          decoration: const BoxDecoration(color: Color(0xFF182520)),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final rect = SceneViewport.fitReferenceRect(constraints.biggest);
              return Stack(
                fit: StackFit.expand,
                children: [
                  if (!hasBase)
                    const Center(
                      key: Key('s01-growshop-fallback'),
                      child: Icon(
                        Icons.storefront_outlined,
                        size: 48,
                        color: Colors.white54,
                      ),
                    ),
                  if (_fullLayer(
                        'cleanplate_full.webp',
                        key: const Key('s01-l1-cleanplate'),
                      )
                      case final Widget baseLayer)
                    baseLayer,
                  _layoutWindowBackdrop(rect, reducedMotion),
                  ..._layoutSlotWidgets(
                    rect,
                    reducedMotion,
                    layer: 'l2_dynamic',
                  ),
                  if (_counterFrontOcclusion()
                      case final Widget counterOcclusion)
                    counterOcclusion,
                  ..._layoutSlotWidgets(
                    rect,
                    reducedMotion,
                    layer: 'l3_occlusion',
                  ),
                  if (widget.onTapTents != null)
                    _hotspot(
                      stageRect: rect,
                      normalized: _slotHotspotRect('corner_left_demo_tent'),
                      key: const Key('s01-hotspot-tents'),
                      label: widget.tentsLabel,
                      onTap: widget.onTapTents!,
                    ),
                  if (widget.onTapCatalogue != null)
                    _hotspot(
                      stageRect: rect,
                      normalized: _slotHotspotRect('wall_order_terminal'),
                      key: const Key('s01-hotspot-terminal'),
                      label: widget.catalogueLabel,
                      onTap: widget.onTapCatalogue!,
                    ),
                  if (widget.onTapSeedshop != null)
                    _hotspot(
                      stageRect: rect,
                      normalized: _slotHotspotRect('shop_glass_door'),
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
}

/// Reference-pixel glass openings in cleanplate_full.webp (1920×1080).
///
/// Each rectangle stays inside its frame so the original mullions and door
/// frame remain visible above the clipped street composition.
class _GrowshopWindowGlassClipper extends CustomClipper<Path> {
  const _GrowshopWindowGlassClipper();

  static const _glassPanes = <Rect>[
    Rect.fromLTWH(1046, 292, 235, 101),
    Rect.fromLTWH(1308, 292, 227, 101),
    Rect.fromLTWH(1569, 292, 186, 101),
    Rect.fromLTWH(1046, 418, 235, 328),
    Rect.fromLTWH(1308, 418, 227, 328),
    Rect.fromLTWH(1583, 436, 155, 388),
  ];

  @override
  Path getClip(Size size) {
    final scaleX = size.width / 1920;
    final scaleY = size.height / 1080;
    final path = Path();
    for (final pane in _glassPanes) {
      path.addRect(
        Rect.fromLTWH(
          pane.left * scaleX,
          pane.top * scaleY,
          pane.width * scaleX,
          pane.height * scaleY,
        ),
      );
    }
    return path;
  }

  @override
  bool shouldReclip(covariant _GrowshopWindowGlassClipper oldClipper) => false;
}

/// Pixel-identical counter-front crop from the approved cleanplate.
class _GrowshopCounterFrontClipper extends CustomClipper<Path> {
  const _GrowshopCounterFrontClipper({required this.crop});

  final SceneLayoutRect crop;

  @override
  Path getClip(Size size) {
    final bounds = crop;
    const referenceWidth = 1920.0;
    const referenceHeight = 1080.0;
    final left = bounds.x / referenceWidth;
    final top = bounds.y / referenceHeight;
    final right = (bounds.x + bounds.width) / referenceWidth;
    final bottom = (bounds.y + bounds.height) / referenceHeight;
    return Path()
      ..moveTo(size.width * left, size.height * top)
      ..lineTo(size.width * right, size.height * top)
      ..lineTo(size.width * right, size.height * bottom)
      ..lineTo(size.width * left, size.height * bottom)
      ..close();
  }

  @override
  bool shouldReclip(covariant _GrowshopCounterFrontClipper oldClipper) =>
      oldClipper.crop.x != crop.x ||
      oldClipper.crop.y != crop.y ||
      oldClipper.crop.width != crop.width ||
      oldClipper.crop.height != crop.height;
}

/// L3 door/security foreground and L4 lighting/weather overlays for S01.
/// Pass to [WalkerCharacter.foreground] to occlude the player correctly.
class GrowshopSceneForeground extends StatefulWidget {
  /// Creates the S01 foreground stack.
  const GrowshopSceneForeground({
    required this.registry,
    required this.hourOfDay,
    this.animate = true,
    this.weather = GrowshopSceneWeather.clear,
    this.discoMode = false,
    this.doorOpen = false,
    this.fxVariant = 0,
    this.tentLightsOn = true,
    this.tentDemoVariant = 2,
    required this.layoutConfig,
    required this.variationSeed,
    this.playerY,
    super.key,
  });

  /// Approved runtime asset registry.
  final AssetRegistry registry;

  /// Local hour [0..23].
  final int hourOfDay;

  /// Enables frame playback.
  final bool animate;

  /// Current weather.
  final GrowshopSceneWeather weather;

  /// Enables disco light variants.
  final bool discoMode;

  /// Selects the animated open-door sequence.
  final bool doorOpen;

  /// Explicit selection among approved static FX variants.
  final int fxVariant;

  /// Enables the tent glow only while the tent is active.
  final bool tentLightsOn;

  /// Current closed (1) or open (2) demo-tent visual state.
  final int tentDemoVariant;

  /// Authoritative S01 layout used for foreground placement and FX.
  final SceneLayoutConfig layoutConfig;

  /// Per-visit seed shared with the scene stage.
  final int variationSeed;

  /// Optional normalized player-foot Y coordinate for counter occlusion.
  ///
  /// Values above the counter footline (0.925) enable the foreground crop.
  final double? playerY;

  @override
  State<GrowshopSceneForeground> createState() =>
      _GrowshopSceneForegroundState();
}

class _GrowshopSceneForegroundState extends State<GrowshopSceneForeground> {
  static const _sceneId = 'S01_growshop';
  Timer? _timer;
  int _elapsedMs = 0;

  @override
  void initState() {
    super.initState();
    _syncTimer();
  }

  @override
  void didUpdateWidget(covariant GrowshopSceneForeground oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.animate != widget.animate) _syncTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _syncTimer() {
    _timer?.cancel();
    if (!widget.animate) return;
    _timer = Timer.periodic(const Duration(milliseconds: 33), (_) {
      if (mounted) setState(() => _elapsedMs += 33);
    });
  }

  AssetManifestEntry? _file(String name) =>
      widget.registry.findSceneFile(_sceneId, name);

  Widget _placeLayoutEntry(
    AssetManifestEntry entry,
    SceneLayoutSlot slot,
    Rect stageRect, {
    required Key key,
    required String reference,
    BoxFit fit = BoxFit.contain,
    double opacity = 1,
  }) {
    final layout = widget.layoutConfig;
    final scale = stageRect.width / layout.canvasWidth * slot.scale;
    final width =
        (entry.displayWidthPx ?? slot.maxSpriteWidthFor(reference)) * scale;
    final height =
        (entry.displayHeightPx ?? slot.maxSpriteHeightFor(reference)) * scale;
    final left = stageRect.left + slot.x / layout.canvasWidth * stageRect.width;
    final top = stageRect.top + slot.y / layout.canvasHeight * stageRect.height;
    final translation = switch (slot.anchor) {
      'top_left' => const Offset(0, 0),
      'center' => const Offset(-0.5, -0.5),
      _ => const Offset(-0.5, -1),
    };
    final image = Image.asset(
      entry.file,
      key: key,
      width: width,
      height: height,
      fit: fit,
      alignment: Alignment.bottomCenter,
      gaplessPlayback: true,
      errorBuilder: (_, _, _) => const SizedBox.shrink(),
    );
    return Positioned(
      left: left,
      top: top,
      child: FractionalTranslation(
        translation: translation,
        child: SizedBox(
          width: width,
          height: height,
          child: Align(
            alignment: Alignment.bottomCenter,
            child: ExcludeSemantics(
              child: opacity >= 1
                  ? image
                  : Opacity(opacity: opacity, child: image),
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _layoutForegroundWidgets(Rect rect, bool reducedMotion) {
    final layout = widget.layoutConfig;
    const specs = <(String, String)>[
      ('shop_glass_door', 'glass_door'),
      ('wall_security_camera', 'security_cam'),
      ('door_frame_person_sensor', 'door_sensor'),
    ];
    final result = <Widget>[];
    for (final (slotId, clipId) in specs) {
      final slot = layout.slotById(slotId);
      if (slot == null) continue;
      final frames = layout.resolveClipReference(
        'clip:' + clipId,
        widget.registry,
      );
      if (frames.isEmpty) continue;
      final fps = layout.clips[clipId]?.fps ?? 0;
      final isDoor = clipId == 'glass_door';
      final shouldAnimate = isDoor ? widget.doorOpen : true;
      final frameIndex = !shouldAnimate || reducedMotion || fps <= 0
          ? 0
          : (_elapsedMs * fps ~/ 1000) % frames.length;
      final key = switch (clipId) {
        'glass_door' => const Key('s01-l3-door'),
        'security_cam' => const Key('s01-l3-security-camera'),
        _ => const Key('s01-l3-door-sensor'),
      };
      result.add(
        _placeLayoutEntry(
          frames[frameIndex],
          slot,
          rect,
          key: key,
          reference: 'clip:' + clipId,
          fit: isDoor ? BoxFit.fill : BoxFit.contain,
          opacity: isDoor && !widget.doorOpen ? 0 : 1,
        ),
      );
    }
    return result;
  }

  Widget? _layoutFxPreset(
    String presetId, {
    required Key key,
    required bool reducedMotion,
  }) {
    final layout = widget.layoutConfig;
    if (layout.fxLayer != 'l4_fx_light') return null;
    final preset = layout.fxPresets[presetId];
    if (preset == null) return null;
    final frames = layout.resolveFxPresetFrames(presetId, widget.registry);
    if (frames.isEmpty) return null;
    final seedOffset = widget.variationSeed.abs();
    final offset = (seedOffset + widget.fxVariant).abs();
    final frameIndex = reducedMotion || preset.fps <= 0
        ? offset % frames.length
        : preset.loop
        ? (offset + _elapsedMs * preset.fps ~/ 1000) % frames.length
        : ((_elapsedMs * preset.fps ~/ 1000) + offset)
              .clamp(0, frames.length - 1)
              .toInt();
    final image = ExcludeSemantics(
      child: Image.asset(
        frames[frameIndex].file,
        key: key,
        fit: BoxFit.fill,
        gaplessPlayback: true,
        errorBuilder: (_, _, _) => const SizedBox.shrink(),
      ),
    );
    final Widget blendedImage = layout.fxBlendMode == 'screen'
        ? ScreenLightOverlay(child: image)
        : image;
    return Positioned.fill(
      child: Opacity(opacity: preset.opacity, child: blendedImage),
    );
  }

  List<Widget> _layoutFxWidgets(bool reducedMotion) {
    final period = SceneManager.dayPeriodForHour(widget.hourOfDay);
    final weatherPreset = switch (widget.weather) {
      GrowshopSceneWeather.rain => 'weather_rain',
      GrowshopSceneWeather.snow => 'weather_snow',
      GrowshopSceneWeather.clear when period == SceneDayPeriod.day =>
        'weather_sunbeams',
      GrowshopSceneWeather.clear => null,
    };
    final ceilingPreset = widget.discoMode ? 'ceiling_disco' : 'ceiling_normal';
    final tentPreset = !widget.tentLightsOn || widget.tentDemoVariant != 2
        ? null
        : widget.discoMode
        ? 'tent_open_flare'
        : 'tent_open_glow';
    return <Widget>[
      if (_layoutFxPreset(
            ceilingPreset,
            key: const Key('s01-l4-ceiling-light'),
            reducedMotion: reducedMotion,
          )
          case final Widget ceiling)
        ceiling,
      if (tentPreset != null)
        if (_layoutFxPreset(
              tentPreset,
              key: const Key('s01-l4-tent-light'),
              reducedMotion: reducedMotion,
            )
            case final Widget tent)
          tent,
      if (weatherPreset != null)
        if (_layoutFxPreset(
              weatherPreset,
              key: const Key('s01-l4-window-weather-light'),
              reducedMotion: reducedMotion,
            )
            case final Widget weather)
          weather,
    ];
  }

  Widget? _counterFrontOcclusionAbovePlayer() {
    final playerY = widget.playerY;
    if (playerY == null || playerY >= 0.925) return null;
    final cleanplate = _file('cleanplate_full.webp');
    if (cleanplate == null) return null;
    return Positioned.fill(
      child: IgnorePointer(
        child: ClipPath(
          key: const Key('s01-l3-counter-front-occlusion-over-player'),
          clipper: _GrowshopCounterFrontClipper(
            crop: widget.layoutConfig.counterOcclusionCrop
          ),
          child: ExcludeSemantics(
            child: Image.asset(
              cleanplate.file,
              key: const Key(
                's01-l3-counter-front-occlusion-over-player-image',
              ),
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
  Widget build(BuildContext context) {
    final reducedMotion =
        !widget.animate ||
        (MediaQuery.maybeDisableAnimationsOf(context) ?? false);
    return LayoutBuilder(
      builder: (context, constraints) {
        final rect = SceneViewport.fitReferenceRect(constraints.biggest);
        return Stack(
          key: const Key('s01-growshop-foreground'),
          fit: StackFit.expand,
          children: [
            ..._layoutForegroundWidgets(rect, reducedMotion),
            if (_counterFrontOcclusionAbovePlayer()
                case final Widget counterFront)
              counterFront,
            ..._layoutFxWidgets(reducedMotion),
          ],
        );
      },
    );
  }
}

/// Converts opaque black-backed scene light into transparent pixels.
///
/// RGB is preserved while alpha is derived from Rec. 709 luminance. Thus an
/// exact black pixel receives zero alpha and coloured light remains coloured.
class ScreenLightOverlay extends StatelessWidget {
  const ScreenLightOverlay({required this.child, super.key});

  /// Image or image composition that contains the black-backed light pass.
  final Widget child;

  static const ColorFilter _luminanceToAlpha = ColorFilter.matrix(<double>[
    1,
    0,
    0,
    0,
    0,
    0,
    1,
    0,
    0,
    0,
    0,
    0,
    1,
    0,
    0,
    0.2126,
    0.7152,
    0.0722,
    0,
    0,
  ]);

  @override
  Widget build(BuildContext context) =>
      ColorFiltered(colorFilter: _luminanceToAlpha, child: child);
}
