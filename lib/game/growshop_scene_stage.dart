import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart' show visibleForTesting;

import 'package:growcrafter_academy/game/asset_registry.dart';
import 'package:growcrafter_academy/game/scene_layout_config.dart';
import 'package:growcrafter_academy/game/scene_manager.dart';
import 'package:material_ui/material_ui.dart';

/// Weather variants represented by the approved S01 sky and window overlays.
enum GrowshopSceneWeather { clear, rain, snow }

enum GrowshopCatMode { sleep, wakeGreet, groomSettle }

enum GrowshopCustomerMode { browse, idle }

/// Shopkeeper presentation states selected by the interaction layer.
enum GrowshopShopkeeperMode { idle, talk, wave, clipboard, explain, react }

/// Returns the measured transparent padding below approved S01 sprites.
@visibleForTesting
double s01SpriteBottomPadFraction(String assetFile) {
  if (assetFile.contains('cat_sleep_trans_')) return 24 / 180;
  if (assetFile.contains('cat_wake_greet_trans_')) return 23 / 180;
  if (assetFile.contains('shelf_set_a_01_trans')) return 16 / 180;
  if (assetFile.contains('shelf_set_a_07_trans')) return 30 / 180;
  if (assetFile.contains('shelf_set_a_09_trans')) return 29 / 180;
  if (assetFile.contains('shelf_set_b_01_trans')) return 23 / 180;
  if (assetFile.contains('shelf_set_b_03_trans') ||
      assetFile.contains('shelf_set_b_05_trans')) {
    return 20 / 180;
  }
  if (assetFile.contains('shelf_set_b_08_trans')) return 28 / 180;
  if (assetFile.contains('shelf_set_b_09_trans') ||
      assetFile.contains('shelf_set_b_16_trans')) {
    return 27 / 180;
  }
  if (assetFile.contains('shelf_set_b_10_trans') ||
      assetFile.contains('shelf_set_b_15_trans')) {
    return 32 / 180;
  }
  if (assetFile.contains('shelf_set_b_11_trans')) return 18 / 180;
  if (assetFile.contains('shelf_set_b_12_trans')) return 34 / 180;
  if (assetFile.contains('shelf_set_b_13_trans')) return 26 / 180;
  if (assetFile.contains('shelf_set_b_14_trans')) return 21 / 180;
  if (assetFile.contains('shopkeeper_upper_idle_trans_')) return 42 / 520;
  if (assetFile.contains('shopkeeper_upper_talk_trans_')) return 57 / 520;
  if (assetFile.contains('shopkeeper_upper_explain_trans_')) return 59 / 520;
  if (assetFile.contains('shopkeeper_upper_react_trans_')) return 80 / 520;
  if (assetFile.contains('door_security_trans_g02_')) return 146 / 720;
  if (assetFile.contains('door_security_trans_g03_')) return 195 / 720;
  return 0.0;
}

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
    this.shopkeeperStaticState,
    this.catMode = GrowshopCatMode.sleep,
    this.customerMode = GrowshopCustomerMode.browse,
    this.customerVariant = 0,
    this.posterLeftIndex = 5,
    this.posterRightIndex = 1,
    this.tentDemoVariant = 2,
    this.drinkVariant = 0,
    this.layoutConfig,
    this.variationSeed,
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

  /// Optional static state 0–5 from the two approved shopkeeper banks.
  final int? shopkeeperStaticState;

  /// Explicit cat loop; no unlisted state transitions are invented.
  final GrowshopCatMode catMode;

  /// Explicit customer state; browse loops are the default.
  final GrowshopCustomerMode customerMode;

  /// Static customer pose index 0–2 when [customerMode] is idle.
  final int customerVariant;

  /// Selected landscape poster frame, valid range 5–8.
  final int posterLeftIndex;

  /// Selected portrait poster frame, valid values 1–4 or 9–12.
  final int posterRightIndex;

  /// Selected tent state, 1 = closed and 2 = open.
  final int tentDemoVariant;

  /// Selected drink sequence 0–3; only one drink occupies the counter edge.
  final int drinkVariant;

  /// Optional parsed layout used for seeded, data-driven scene placement.
  final SceneLayoutConfig? layoutConfig;

  /// Per-visit seed; null preserves the established deterministic layout.
  final int? variationSeed;

  /// Disco presentation state shared with the foreground FX layer.
  final bool discoMode;

  @override
  State<GrowshopSceneStage> createState() => _GrowshopSceneStageState();
}

class _GrowshopSceneStageState extends State<GrowshopSceneStage> {
  static const _sceneId = 'S01_growshop';
  static const _leftShelfBottoms = <double>[0.50, 0.56, 0.62];
  static const _rightShelfBottoms = <double>[0.45, 0.51, 0.57, 0.63];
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

  String _twoDigits(int value) => value.toString().padLeft(2, '0');

  AssetManifestEntry? _file(String name) =>
      widget.registry.findSceneFile(_sceneId, name);

  AssetManifestEntry? _frame(
    String prefix, {
    required bool reducedMotion,
    int fallbackFps = 6,
    int phaseOffsetMs = 0,
  }) {
    final frames = widget.registry.findAnimationFrames(_sceneId, prefix);
    if (frames.isEmpty) return null;
    final fps = frames.first.fps?.round() ?? fallbackFps;
    final elapsed = reducedMotion ? 0 : _elapsedMs + phaseOffsetMs;
    return frames[(elapsed * fps ~/ 1000) % frames.length];
  }

  Widget? _fullLayer(String fileName, {required Key key}) {
    final entry = _file(fileName);
    if (entry == null) return null;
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

  Widget _place(
    AssetManifestEntry entry,
    Rect normalized,
    Rect stageRect, {
    required Key key,
  }) {
    final rect = SceneViewport.resolveNormalizedRect(stageRect, normalized);
    return Positioned.fromRect(
      rect: rect,
      child: Align(
        alignment: entry.placementAlignment,
        child: ExcludeSemantics(
          child: Image.asset(
            entry.file,
            key: key,
            fit: BoxFit.contain,
            gaplessPlayback: true,
            errorBuilder: (_, _, _) => const SizedBox.shrink(),
          ),
        ),
      ),
    );
  }

  Widget? _placeFile(
    String fileName,
    Rect normalized,
    Rect stageRect, {
    required Key key,
  }) {
    final entry = _file(fileName);
    return entry == null
        ? null
        : _place(entry, normalized, stageRect, key: key);
  }

  Widget? _placeFrame(
    String prefix,
    Rect normalized,
    Rect stageRect, {
    required Key key,
    required bool reducedMotion,
    int fallbackFps = 6,
    int phaseOffsetMs = 0,
  }) {
    final entry = _frame(
      prefix,
      reducedMotion: reducedMotion,
      fallbackFps: fallbackFps,
      phaseOffsetMs: phaseOffsetMs,
    );
    return entry == null
        ? null
        : _place(entry, normalized, stageRect, key: key);
  }

  Widget? _movingFrame(
    String prefix,
    Rect stageRect, {
    required Key key,
    required bool reducedMotion,
    required double width,
    required double height,
    required double bottom,
    required int durationMs,
    required int phaseOffsetMs,
    int fallbackFps = 6,
  }) {
    final entry = _frame(
      prefix,
      reducedMotion: reducedMotion,
      fallbackFps: fallbackFps,
      phaseOffsetMs: phaseOffsetMs,
    );
    if (entry == null) return null;
    final phase = reducedMotion
        ? 0.42
        : ((_elapsedMs + phaseOffsetMs) % durationMs) / durationMs;
    final start = 0.52 - width;
    final left = start + (0.94 - start) * phase;
    return _place(
      entry,
      Rect.fromLTWH(left, bottom - height, width, height),
      stageRect,
      key: key,
    );
  }

  Rect _shelfSlot(int index) {
    final leftRack = index < 9;
    final local = leftRack ? index : index - 9;
    final columns = leftRack ? 3 : 4;
    final row = local ~/ columns;
    final column = local % columns;
    final left = leftRack ? 0.185 + column * 0.055 : 0.352 + column * 0.041;
    final width = leftRack ? 0.052 : 0.040;
    final bottom = leftRack ? _leftShelfBottoms[row] : _rightShelfBottoms[row];
    return Rect.fromLTWH(left, bottom - 0.06, width, 0.06);
  }

  // Street vehicle and pedestrian sprites use separate sidewalk and roadway depth lanes.
  List<Widget> _traffic(Rect rect, bool reducedMotion) {
    const vehicles = <(String, String, int)>[
      ('vehicle_car_mint_trans_f', 'car-mint', 0),
      ('vehicle_van_white_trans_f', 'van-white', 6000),
      ('vehicle_cargobike_trans_f', 'cargobike', 12000),
      ('vehicle_scooter_trans_f', 'scooter', 18000),
    ];
    const pedestrians = <(String, String, int)>[
      ('pedestrian_coffee_trans_f', 'coffee', 0),
      ('pedestrian_dogwalker_trans_f', 'dogwalker', 7000),
      ('pedestrian_skater_trans_f', 'skater', 14000),
      ('pedestrian_wagon3pots_trans_f', 'wagon3pots', 21000),
    ];
    return [
      for (final item in vehicles)
        if (_movingFrame(
              item.$1,
              rect,
              key: Key('s01-l0-vehicle-' + item.$2),
              reducedMotion: reducedMotion,
              width: 0.15,
              height: 0.195,
              bottom: 0.6833333333,
              durationMs: 24000,
              phaseOffsetMs: item.$3,
              fallbackFps: 8,
            )
            case final Widget sprite)
          sprite,
      for (final item in pedestrians)
        if (_movingFrame(
              item.$1,
              rect,
              key: Key('s01-l0-pedestrian-' + item.$2),
              reducedMotion: reducedMotion,
              width: 0.078,
              height: 0.192,
              bottom: 0.70,
              durationMs: 28000,
              phaseOffsetMs: item.$3,
              fallbackFps: 7,
            )
            case final Widget sprite)
          sprite,
    ];
  }

  List<Widget> _shelfStock(Rect rect) {
    final files = <String>[
      for (var index = 1; index <= 9; index++)
        'shelf_set_a_' + _twoDigits(index) + '_trans.webp',
      for (var index = 1; index <= 16; index++)
        'shelf_set_b_' + _twoDigits(index) + '_trans.webp',
    ];
    return [
      for (var index = 0; index < files.length; index++)
        if (_placeFile(
              files[index],
              _shelfSlot(index),
              rect,
              key: Key(
                's01-l2-shelf-set-' +
                    (index < 9 ? 'a-' : 'b-') +
                    _twoDigits(index < 9 ? index + 1 : index - 8),
              ),
            )
            case final Widget sprite)
          sprite,
    ];
  }

  List<Widget> _counterProps(Rect rect) {
    const placements = <Rect>[
      Rect.fromLTWH(0.240, 0.575, 0.032, 0.085), // Tablet register.
      Rect.fromLTWH(0.274, 0.595, 0.021, 0.065), // Flyer/sticker stand.
      Rect.fromLTWH(0.297, 0.605, 0.019, 0.055), // Tester jar.
      Rect.fromLTWH(0.318, 0.615, 0.018, 0.045), // Card terminal.
      Rect.fromLTWH(0.338, 0.575, 0.026, 0.085), // Demo clip fan.
      Rect.fromLTWH(0.366, 0.605, 0.022, 0.055), // Digital scale.
      Rect.fromLTWH(0.390, 0.605, 0.022, 0.055), // Plant-tie basket.
      Rect.fromLTWH(0.414, 0.605, 0.022, 0.055), // Receipt printer.
      Rect.fromLTWH(0.438, 0.595, 0.021, 0.065), // Paper bags.
      Rect.fromLTWH(0.461, 0.595, 0.019, 0.065), // Pen holder.
      Rect.fromLTWH(0.482, 0.605, 0.018, 0.055), // Sanitizer.
      Rect.fromLTWH(0.430, 0.120, 0.070, 0.140), // Hanging lamp shade.
    ];
    return [
      for (var index = 1; index <= placements.length; index++)
        if (_placeFile(
              'counter_props_s_' + _twoDigits(index) + '_trans.webp',
              placements[index - 1],
              rect,
              key: Key('s01-l2-counter-prop-' + _twoDigits(index)),
            )
            case final Widget sprite)
          sprite,
    ];
  }

  List<Widget> _smallProps(Rect rect) => [
    for (var index = 1; index <= 20; index++)
      if (_placeFile(
            'counter_small_props_' + _twoDigits(index) + '_trans.webp',
            Rect.fromLTWH(
              0.245 + ((index - 1) % 10) * 0.025,
              (index - 1) ~/ 10 == 0 ? 0.625 : 0.645,
              0.021,
              0.018,
            ),
            rect,
            key: Key('s01-l2-counter-small-prop-' + _twoDigits(index)),
          )
          case final Widget sprite)
        sprite,
  ];

  List<Widget> _floorProps(Rect rect) {
    const placements = <Rect>[
      Rect.fromLTWH(0.100, 0.800, 0.130, 0.150), // Soil sacks on pallet.
      Rect.fromLTWH(0.820, 0.800, 0.110, 0.150), // Parcel boxes and hand truck.
      Rect.fromLTWH(0.020, 0.820, 0.080, 0.130), // Fabric-pot crate.
      Rect.fromLTWH(0.930, 0.780, 0.050, 0.170), // Umbrella stand by door.
      Rect.fromLTWH(0.530, 0.820, 0.100, 0.130), // Filter-roll stool.
      Rect.fromLTWH(0.700, 0.820, 0.120, 0.130), // Flex-duct shipping carton.
    ];
    return [
      for (var index = 1; index <= placements.length; index++)
        if (_placeFile(
              'floor_props_' + _twoDigits(index) + '_trans.webp',
              placements[index - 1],
              rect,
              key: Key('s01-l2-floor-prop-' + _twoDigits(index)),
            )
            case final Widget sprite)
          sprite,
    ];
  }

  List<Widget> _posters(Rect rect) {
    final leftIndex = widget.posterLeftIndex.clamp(5, 8).toInt();
    const rightVariants = <int>[1, 2, 3, 4, 9, 10, 11, 12];
    final rightIndex = rightVariants.contains(widget.posterRightIndex)
        ? widget.posterRightIndex
        : 1;
    final left = _placeFile(
      'wall_posters_chalk_' + _twoDigits(leftIndex) + '_trans.webp',
      const Rect.fromLTWH(0.235, 0.235, 0.165, 0.155),
      rect,
      key: const Key('s01-l2-wall-poster-02'),
    );
    final right = _placeFile(
      'wall_posters_chalk_' + _twoDigits(rightIndex) + '_trans.webp',
      const Rect.fromLTWH(0.415, 0.235, 0.075, 0.155),
      rect,
      key: const Key('s01-l2-wall-poster-01'),
    );
    return [if (left != null) left, if (right != null) right];
  }

  Widget? _customer(
    String browsePrefix,
    String staticPrefix,
    Rect normalized,
    Rect stageRect, {
    required Key key,
    required bool reducedMotion,
  }) {
    if (widget.customerMode == GrowshopCustomerMode.browse) {
      final entry = _frame(browsePrefix, reducedMotion: reducedMotion);
      return entry == null
          ? null
          : _place(entry, normalized, stageRect, key: key);
    }
    final index = widget.customerVariant.clamp(0, 2).toInt() + 1;
    return _placeFile(
      staticPrefix + _twoDigits(index) + '_trans.webp',
      normalized,
      stageRect,
      key: key,
    );
  }

  List<Widget> _shopkeeper(Rect rect, bool reducedMotion) {
    final staticState = widget.shopkeeperStaticState;
    if (staticState != null) {
      final value = staticState.clamp(0, 5);
      final bank = value < 3 ? 'a' : 'b';
      final frame = value % 3 + 1;
      final image = _placeFile(
        'shopkeeper_states_' + bank + '_0' + frame.toString() + '_trans.webp',
        const Rect.fromLTWH(0.33, 0.32, 0.13, 0.42),
        rect,
        key: const Key('s01-l2-shopkeeper-body'),
      );
      return [if (image != null) image];
    }

    final bodyPrefix = switch (widget.shopkeeperMode) {
      GrowshopShopkeeperMode.idle ||
      GrowshopShopkeeperMode.react ||
      GrowshopShopkeeperMode.explain => 'shopkeeper_idle_trans_f',
      GrowshopShopkeeperMode.talk => 'shopkeeper_talk_trans_f',
      GrowshopShopkeeperMode.wave => 'shopkeeper_wave_trans_f',
      GrowshopShopkeeperMode.clipboard => 'shopkeeper_clipboard_trans_f',
    };
    final upperPrefix = switch (widget.shopkeeperMode) {
      GrowshopShopkeeperMode.idle => 'shopkeeper_upper_idle_trans_f',
      GrowshopShopkeeperMode.talk => 'shopkeeper_upper_talk_trans_f',
      GrowshopShopkeeperMode.explain => 'shopkeeper_upper_explain_trans_f',
      GrowshopShopkeeperMode.react => 'shopkeeper_upper_react_trans_f',
      GrowshopShopkeeperMode.wave || GrowshopShopkeeperMode.clipboard => null,
    };
    final body = _frame(bodyPrefix, reducedMotion: reducedMotion);
    final upper = upperPrefix == null
        ? null
        : _frame(upperPrefix, reducedMotion: reducedMotion);
    const bounds = Rect.fromLTWH(0.33, 0.32, 0.13, 0.42);
    return [
      if (body != null)
        _place(body, bounds, rect, key: const Key('s01-l2-shopkeeper-body')),
      if (upper != null)
        _place(upper, bounds, rect, key: const Key('s01-l2-shopkeeper-upper')),
    ];
  }

  Widget? _cat(Rect rect, bool reducedMotion) {
    final prefix = switch (widget.catMode) {
      GrowshopCatMode.sleep => 'cat_sleep_trans_f',
      GrowshopCatMode.wakeGreet => 'cat_wake_greet_trans_f',
      GrowshopCatMode.groomSettle => 'cat_groom_settle_trans_f',
    };
    final entry = _frame(prefix, reducedMotion: reducedMotion);
    final bounds = widget.catMode == GrowshopCatMode.groomSettle
        ? const Rect.fromLTWH(0.42, 0.820, 0.090, 0.110)
        : const Rect.fromLTWH(0.42, 0.850, 0.090, 0.080);
    return entry == null
        ? null
        : _place(entry, bounds, rect, key: const Key('s01-l2-cat'));
  }

  List<Widget> _animatedProps(Rect rect, bool reducedMotion) {
    const placements = <(String, String, Rect)>[
      (
        'animated_props_trans_g01_f',
        'dwc',
        Rect.fromLTWH(0.075, 0.69, 0.065, 0.09),
      ),
      (
        'animated_props_trans_g02_f',
        'fan',
        Rect.fromLTWH(0.205, 0.45, 0.045, 0.07),
      ),
      (
        'animated_props_trans_g03_f',
        'climate-controller',
        Rect.fromLTWH(0.455, 0.45, 0.045, 0.07),
      ),
      (
        'animated_props_trans_g04_f',
        'humidifier',
        Rect.fromLTWH(0.63, 0.79, 0.06, 0.09),
      ),
    ];
    return [
      for (var index = 0; index < placements.length; index++)
        if (index != 0 || widget.tentDemoVariant.clamp(1, 2).toInt() == 2)
          if (_placeFrame(
                placements[index].$1,
                placements[index].$3,
                rect,
                key: Key('s01-l2-animated-prop-' + placements[index].$2),
                reducedMotion: reducedMotion,
              )
              case final Widget sprite)
            sprite,
    ];
  }

  List<Widget> _drinks(Rect rect, bool reducedMotion) {
    final variant = widget.drinkVariant.clamp(0, 3).toInt() + 1;
    final prefix = 'mug_steam_trans_g' + _twoDigits(variant) + '_f';
    final drink = _placeFrame(
      prefix,
      const Rect.fromLTWH(0.500, 0.600, 0.035, 0.060),
      rect,
      key: Key('s01-l2-mug-' + _twoDigits(variant)),
      reducedMotion: reducedMotion,
      fallbackFps: 5,
    );
    return [if (drink != null) drink];
  }

  /// Reuses approved cleanplate pixels to occlude the shopkeeper behind the
  /// counter. The player is painted later and remains in front of the counter.
  Widget? _counterFrontOcclusion() {
    final cleanplate = _file('cleanplate_full.webp');
    if (cleanplate == null) return null;
    return Positioned.fill(
      child: IgnorePointer(
        child: ClipPath(
          key: const Key('s01-l2-counter-front-occlusion'),
          clipper: _GrowshopCounterFrontClipper(
            crop: widget.layoutConfig?.counterOcclusionCrop,
          ),
          child: ExcludeSemantics(
            child: Image.asset(
              cleanplate.file,
              key: const Key('s01-l2-counter-front-occlusion-image'),
              fit: BoxFit.fill,
              gaplessPlayback: true,
              errorBuilder: (_, _, _) => const SizedBox.shrink(),
            ),
          ),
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
    return Positioned.fromRect(
      rect: Rect.fromLTWH(left, top, width, height),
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

  // A seeded visit must never fall back to legacy hard-coded placement.
  bool get _usesDataDrivenLayout =>
      widget.variationSeed != null && widget.layoutConfig != null;

  List<SceneLayoutPlacement> _selectedLayoutPlacements() {
    final layout = widget.layoutConfig!;
    final cacheKey = <Object>[
      identityHashCode(layout),
      identityHashCode(widget.registry),
      widget.variationSeed!,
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
      seed: widget.variationSeed! + (widget.discoMode ? 104729 : 0),
      demoTentOpen: widget.tentDemoVariant.clamp(1, 2).toInt() == 2,
      stateOverrides: _layoutStateOverrides(),
    );
    _layoutPlacementsCacheKey = cacheKey;
    _cachedLayoutPlacements = placements;
    return placements;
  }

  List<SceneLayoutTrackPlacement> _selectedLayoutTracks() {
    final layout = widget.layoutConfig!;
    final cacheKey = <Object>[
      identityHashCode(layout),
      identityHashCode(widget.registry),
      widget.variationSeed!,
      widget.discoMode,
    ].join(':');
    if (_layoutTracksCacheKey == cacheKey && _cachedLayoutTracks != null) {
      return _cachedLayoutTracks!;
    }
    final tracks = layout.selectMovingTracks(
      registry: widget.registry,
      seed: widget.variationSeed! + (widget.discoMode ? 130363 : 0),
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
    final cell = RegExp(r'^cell:([^:]+):r(\d+)_c(\d+)$').firstMatch(reference);
    if (cell != null) {
      final atlas = cell.group(1)!;
      final row = int.parse(cell.group(2)!);
      final column = int.parse(cell.group(3)!);
      final columns = widget.layoutConfig!.atlasColumns[atlas] ?? 1;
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
    final layout = widget.layoutConfig!;
    final viewportScale = stageRect.width / layout.canvasWidth * slot.scale;
    final width = slot.maxSpriteWidthFor(reference) * viewportScale;
    final height = slot.maxSpriteHeightFor(reference) * viewportScale;
    final left = stageRect.left + slot.x / layout.canvasWidth * stageRect.width;
    final top = stageRect.top + slot.y / layout.canvasHeight * stageRect.height;
    final alignment = switch (slot.anchor) {
      'top_left' => const Offset(0, 0),
      'center' => const Offset(-0.5, -0.5),
      _ => const Offset(-0.5, -1),
    };
    final bottomPadFraction = s01SpriteBottomPadFraction(entry.file);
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
    final bottomPaddedImage = bottomPadFraction > 0
        ? Transform.translate(
            offset: Offset(0, bottomPadFraction * height),
            child: image,
          )
        : image;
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
            child: ExcludeSemantics(
              child: bottomPaddedImage,
            ),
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
    final layout = widget.layoutConfig!;
    final tracks = _selectedLayoutTracks();
    final result = <Widget>[];
    for (final selected in tracks) {
      final track = selected.track;
      final distance = (track.endX - track.startX).abs();
      final travelDuration = track.speedPixelsPerSecond <= 0
          ? 0.0
          : distance / track.speedPixelsPerSecond;
      final trackSeed = track.trackId.codeUnits.fold<int>(
        widget.variationSeed!,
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
      final boxHeight =
          (track.trackId == 'street_vehicles' ? 210.0 : 280.0) *
          stageRect.width /
          layout.canvasWidth *
          track.scale;
      final bottomPadOffset = _vehicleBottomPadFraction(entry.file) * boxHeight;
      result.add(
        Positioned(
          left: left,
          top: top,
          child: FractionalTranslation(
            translation: const Offset(-0.5, -1),
            child: SizedBox(
              width:
                  (track.trackId == 'street_vehicles' ? 360.0 : 150.0) *
                  stageRect.width /
                  layout.canvasWidth *
                  track.scale,
              height: boxHeight,
              child: Align(
                alignment: Alignment.bottomCenter,
                child: ExcludeSemantics(
                  child: Transform.translate(
                    offset: Offset(0, bottomPadOffset),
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
        ),
      );
    }
    return result;
  }

  /// Fraction of sprite height that is empty transparent padding below wheels.
  /// Measured on the approved 320px-tall S01 vehicle frames.
  static double _vehicleBottomPadFraction(String file) {
    if (file.contains('vehicle_car_mint_trans_')) return 65 / 320;
    if (file.contains('vehicle_van_white_trans_')) return 58 / 320;
    return 0;
  }

  Widget? _sceneSkyLayer(String fallbackFile) {
    if (_usesDataDrivenLayout) {
      final period = SceneManager.dayPeriodForHour(widget.hourOfDay);
      final variant = widget.weather == GrowshopSceneWeather.rain
          ? 'rain'
          : period.name;
      final entry = widget.layoutConfig!.resolveTimeWeatherVariant(
        variant,
        widget.registry,
      );
      if (entry != null) {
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
    }
    return _fullLayer(fallbackFile, key: const Key('s01-l0-sky'));
  }

  /// Shows the street pass only through the actual glass openings in the
  /// cleanplate. The opaque window frames remain part of the cleanplate.
  Widget _layoutWindowBackdrop(
    Rect stageRect,
    bool reducedMotion,
    String fallbackSky,
  ) => Positioned.fill(
    child: ClipPath(
      key: const Key('s01-l0-window-backdrop-clip'),
      clipper: const _GrowshopWindowGlassClipper(),
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (_sceneSkyLayer(fallbackSky) case final Widget skyLayer) skyLayer,
          ..._layoutStreetMovementWidgets(stageRect, reducedMotion),
        ],
      ),
    ),
  );

  /// Small wall-mounted room terminal; the damaged opaque screen rectangle
  /// in terminal_wall_trans.webp is deliberately not used in the scene.
  Widget _compactOrderingTerminal(Rect stageRect) {
    final scale = stageRect.width / 1920;
    return Positioned(
      // Dedicated counter-end position: clear of the POS register at x=545
      // and the right display at x=845, outside the shopkeeper silhouette.
      left: stageRect.left + 880 * scale,
      top: stageRect.top + 614 * scale,
      child: SizedBox(
        key: const Key('s01-l3-ordering-terminal'),
        width: 80 * scale,
        height: 110 * scale,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: const Color(0xFF202820),
            borderRadius: BorderRadius.circular(8 * scale),
            border: Border.all(
              color: const Color(0xFFB8A88E),
              width: 1.5 * scale,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.32),
                offset: Offset(2 * scale, 3 * scale),
                blurRadius: 3 * scale,
              ),
            ],
          ),
          child: Padding(
            padding: EdgeInsets.all(6 * scale),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Icon(
                      Icons.spa_outlined,
                      size: 15 * scale,
                      color: const Color(0xFF9BE477),
                    ),
                    Container(
                      width: 6 * scale,
                      height: 6 * scale,
                      decoration: const BoxDecoration(
                        color: Color(0xFF9BE477),
                        shape: BoxShape.circle,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 4 * scale),
                Expanded(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF355D3B), Color(0xFF182F22)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(3 * scale),
                      border: Border.all(
                        color: const Color(0xFF789B65),
                        width: 0.7 * scale,
                      ),
                    ),
                    child: Center(
                      child:
                          // l10n-ignore: Diegetic in-scene storefront sign text
                          Text(
                            'GROW\nSHOP',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: const Color(0xFFEAF4D9),
                              fontSize: 8 * scale,
                              height: 1.15,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 0.5 * scale,
                            ),
                          ),
                    ),
                  ),
                ),
                SizedBox(height: 4 * scale),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    for (var index = 0; index < 3; index++)
                      Container(
                        width: 5 * scale,
                        height: 5 * scale,
                        margin: EdgeInsets.symmetric(horizontal: 2 * scale),
                        decoration: const BoxDecoration(
                          color: Color(0xFFB8A88E),
                          shape: BoxShape.circle,
                        ),
                      ),
                  ],
                ),
              ],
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
    final period = SceneManager.dayPeriodForHour(widget.hourOfDay);
    final sky = widget.weather == GrowshopSceneWeather.rain
        ? 'sky_street_rain_full.webp'
        : switch (period) {
            SceneDayPeriod.day => 'sky_street_day_full.webp',
            SceneDayPeriod.evening => 'sky_street_evening_full.webp',
            SceneDayPeriod.night => 'sky_street_night_full.webp',
          };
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
                  if (!_usesDataDrivenLayout)
                    if (_sceneSkyLayer(sky) case final Widget skyLayer)
                      skyLayer,
                  if (!_usesDataDrivenLayout) ..._traffic(rect, reducedMotion),
                  if (_fullLayer(
                        'cleanplate_full.webp',
                        key: const Key('s01-l1-cleanplate'),
                      )
                      case final Widget baseLayer)
                    baseLayer,
                  if (_usesDataDrivenLayout)
                    _layoutWindowBackdrop(rect, reducedMotion, sky),
                  if (_usesDataDrivenLayout)
                    ..._layoutSlotWidgets(
                      rect,
                      reducedMotion,
                      layer: 'l2_dynamic',
                    )
                  else ...[
                    if (_placeFile(
                          'tent_demo_' +
                              _twoDigits(
                                widget.tentDemoVariant.clamp(1, 2).toInt(),
                              ) +
                              '_trans.webp',
                          const Rect.fromLTWH(0.012, 0.475, 0.165, 0.375),
                          rect,
                          key: const Key('s01-l2-tent-demo'),
                        )
                        case final Widget tent)
                      tent,
                    ..._shelfStock(rect),
                    ..._posters(rect),
                    if (_customer(
                          'customer_hoodie_browse_trans_f',
                          'customers_a_',
                          const Rect.fromLTWH(0.53, 0.43, 0.115, 0.40),
                          rect,
                          key: const Key('s01-l2-customer-hoodie'),
                          reducedMotion: reducedMotion,
                        )
                        case final Widget customer)
                      customer,
                    if (_customer(
                          'customer_tote_browse_trans_f',
                          'customers_b_',
                          const Rect.fromLTWH(0.68, 0.43, 0.115, 0.40),
                          rect,
                          key: const Key('s01-l2-customer-tote'),
                          reducedMotion: reducedMotion,
                        )
                        case final Widget customer)
                      customer,
                    ..._shopkeeper(rect, reducedMotion),
                    ..._floorProps(rect),
                    ..._animatedProps(rect, reducedMotion),
                  ],
                  if (_counterFrontOcclusion()
                      case final Widget counterOcclusion)
                    counterOcclusion,
                  if (_usesDataDrivenLayout)
                    ..._layoutSlotWidgets(
                      rect,
                      reducedMotion,
                      layer: 'l3_occlusion',
                    )
                  else ...[
                    ..._counterProps(rect),
                    ..._drinks(rect, reducedMotion),
                    ..._smallProps(rect),
                    if (_cat(rect, reducedMotion) case final Widget cat) cat,
                  ],
                  if (_usesDataDrivenLayout)
                    _compactOrderingTerminal(rect)
                  else if (_placeFile(
                        'terminal_wall_trans.webp',
                        const Rect.fromLTWH(0.340, 0.480, 0.100, 0.190),
                        rect,
                        key: const Key('s01-l3-ordering-terminal'),
                      )
                      case final Widget orderingTerminal)
                    orderingTerminal,
                  if (widget.onTapTents != null)
                    _hotspot(
                      stageRect: rect,
                      normalized: const Rect.fromLTWH(
                        0.012,
                        0.475,
                        0.165,
                        0.375,
                      ),
                      key: const Key('s01-hotspot-tents'),
                      label: widget.tentsLabel,
                      onTap: widget.onTapTents!,
                    ),
                  // Keep the game-mode hit target on the compact counter terminal.
                  if (widget.onTapCatalogue != null)
                    _hotspot(
                      stageRect: rect,
                      normalized: _usesDataDrivenLayout
                          ? const Rect.fromLTWH(0.45, 0.55, 0.07, 0.14)
                          : const Rect.fromLTWH(0.340, 0.480, 0.100, 0.190),
                      key: const Key('s01-hotspot-terminal'),
                      label: widget.catalogueLabel,
                      onTap: widget.onTapCatalogue!,
                    ),
                  if (widget.onTapSeedshop != null)
                    _hotspot(
                      stageRect: rect,
                      normalized: const Rect.fromLTWH(0.82, 0.39, 0.11, 0.41),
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
  const _GrowshopCounterFrontClipper({this.crop});

  final SceneLayoutRect? crop;

  @override
  Path getClip(Size size) {
    final bounds = crop;
    if (bounds == null) {
      return Path()
        ..moveTo(size.width * 0.238, size.height * 0.663)
        ..lineTo(size.width * 0.497, size.height * 0.665)
        ..lineTo(size.width * 0.486, size.height * 0.924)
        ..lineTo(size.width * 0.246, size.height * 0.925)
        ..close();
    }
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
      oldClipper.crop?.x != crop?.x ||
      oldClipper.crop?.y != crop?.y ||
      oldClipper.crop?.width != crop?.width ||
      oldClipper.crop?.height != crop?.height;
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
    this.layoutConfig,
    this.variationSeed,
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

  /// Optional parsed layout used for data-driven foreground composition.
  final SceneLayoutConfig? layoutConfig;

  /// Per-visit seed shared with the scene stage.
  final int? variationSeed;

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

  AssetManifestEntry? _frame(
    String prefix, {
    required bool reducedMotion,
    int fallbackFps = 6,
  }) {
    final frames = widget.registry.findAnimationFrames(_sceneId, prefix);
    if (frames.isEmpty) return null;
    final fps = frames.first.fps?.round() ?? fallbackFps;
    return frames[(reducedMotion ? 0 : _elapsedMs * fps ~/ 1000) %
        frames.length];
  }

  Widget? _place(
    AssetManifestEntry? entry,
    Rect normalized,
    Rect rect, {
    required Key key,
  }) {
    if (entry == null) return null;
    final bounds = SceneViewport.resolveNormalizedRect(rect, normalized);
    return Positioned.fromRect(
      rect: bounds,
      child: Align(
        alignment: entry.placementAlignment,
        child: ExcludeSemantics(
          child: Image.asset(
            entry.file,
            key: key,
            fit: BoxFit.contain,
            gaplessPlayback: true,
            errorBuilder: (_, _, _) => const SizedBox.shrink(),
          ),
        ),
      ),
    );
  }

  Widget? _screenFx(String fileName, {required Key key}) {
    final entry = _file(fileName);
    if (entry == null) return null;
    return Positioned.fill(
      child: ScreenLightOverlay(
        child: ExcludeSemantics(
          child: Image.asset(
            entry.file,
            key: key,
            fit: BoxFit.fill,
            gaplessPlayback: true,
            errorBuilder: (_, _, _) => const SizedBox.shrink(),
          ),
        ),
      ),
    );
  }

  bool get _usesDataDrivenLayout =>
      widget.layoutConfig != null && widget.variationSeed != null;

  Widget _placeLayoutEntry(
    AssetManifestEntry entry,
    SceneLayoutSlot slot,
    Rect stageRect, {
    required Key key,
    required String reference,
    BoxFit fit = BoxFit.contain,
    double opacity = 1,
  }) {
    final layout = widget.layoutConfig!;
    final scale = stageRect.width / layout.canvasWidth * slot.scale;
    final width = slot.maxSpriteWidthFor(reference) * scale;
    final height = slot.maxSpriteHeightFor(reference) * scale;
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
    final bottomPadFraction = s01SpriteBottomPadFraction(entry.file);
    final bottomPaddedImage = bottomPadFraction > 0
        ? Transform.translate(
            offset: Offset(0, bottomPadFraction * height),
            child: image,
          )
        : image;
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
                  ? bottomPaddedImage
                  : Opacity(opacity: opacity, child: bottomPaddedImage),
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _layoutForegroundWidgets(Rect rect, bool reducedMotion) {
    final layout = widget.layoutConfig!;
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
    final layout = widget.layoutConfig!;
    if (layout.fxLayer != 'l4_fx_light') return null;
    final preset = layout.fxPresets[presetId];
    if (preset == null) return null;
    final frames = layout.resolveFxPresetFrames(presetId, widget.registry);
    if (frames.isEmpty) return null;
    final seedOffset = widget.variationSeed!.abs();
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
            crop: widget.layoutConfig?.counterOcclusionCrop,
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
    final period = SceneManager.dayPeriodForHour(widget.hourOfDay);
    final doorFrames = widget.registry.findAnimationFrames(
      _sceneId,
      'door_security_trans_g01_f',
    );
    final door = widget.doorOpen
        ? _frame('door_security_trans_g01_f', reducedMotion: reducedMotion)
        : (doorFrames.isEmpty ? null : doorFrames.first);
    final camera = _frame(
      'door_security_trans_g02_f',
      reducedMotion: reducedMotion,
    );
    final sensor = _frame(
      'door_security_trans_g03_f',
      reducedMotion: reducedMotion,
    );
    final variant = widget.fxVariant.clamp(0, 2).toInt();
    final ceiling = widget.discoMode
        ? [
            'lights_ceiling_disco_a_full.webp',
            'lights_ceiling_disco_b_full.webp',
          ][variant % 2]
        : 'lights_ceiling_on_full.webp';
    final String? tent = !widget.tentLightsOn || widget.tentDemoVariant != 2
        ? null
        : widget.discoMode
        ? [
            'tent_magenta_flare_a_full.webp',
            'tent_magenta_flare_b_full.webp',
          ][variant % 2]
        : 'tent_magenta_glow_full.webp';

    String? windowFx;
    if (widget.weather == GrowshopSceneWeather.rain) {
      const rainFiles = [
        'window_rain_streaks_full.webp',
        'window_rain_streaks_b_full.webp',
        'window_rain_streaks_c_full.webp',
      ];
      windowFx = rainFiles[variant % rainFiles.length];
    } else if (widget.weather == GrowshopSceneWeather.snow) {
      const snowFiles = ['window_snow_a_full.webp', 'window_snow_b_full.webp'];
      windowFx = snowFiles[variant % snowFiles.length];
    } else if (period == SceneDayPeriod.day) {
      const sunFiles = [
        'window_sunbeams_full.webp',
        'window_sunbeams_b_full.webp',
        'window_sunbeams_c_full.webp',
      ];
      windowFx = sunFiles[variant % sunFiles.length];
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final rect = SceneViewport.fitReferenceRect(constraints.biggest);
        return Stack(
          key: const Key('s01-growshop-foreground'),
          fit: StackFit.expand,
          children: [
            if (_usesDataDrivenLayout)
              ..._layoutForegroundWidgets(rect, reducedMotion)
            else ...[
              if (_place(
                    door,
                    const Rect.fromLTWH(0.82, 0.39, 0.11, 0.41),
                    rect,
                    key: const Key('s01-l3-door'),
                  )
                  case final Widget doorLayer)
                doorLayer,
              if (_place(
                    camera,
                    const Rect.fromLTWH(0.905, 0.32, 0.06, 0.08),
                    rect,
                    key: const Key('s01-l3-security-camera'),
                  )
                  case final Widget cameraLayer)
                cameraLayer,
              if (_place(
                    sensor,
                    const Rect.fromLTWH(0.815, 0.365, 0.12, 0.05),
                    rect,
                    key: const Key('s01-l3-door-sensor'),
                  )
                  case final Widget sensorLayer)
                sensorLayer,
            ],
            if (_counterFrontOcclusionAbovePlayer()
                case final Widget counterFront)
              counterFront,
            if (_usesDataDrivenLayout)
              ..._layoutFxWidgets(reducedMotion)
            else ...[
              if (_screenFx(ceiling, key: const Key('s01-l4-ceiling-light'))
                  case final Widget ceilingLayer)
                ceilingLayer,
              if (tent != null)
                if (_screenFx(tent, key: const Key('s01-l4-tent-light'))
                    case final Widget tentLayer)
                  tentLayer,
              if (windowFx != null)
                if (_screenFx(
                      windowFx,
                      key: const Key('s01-l4-window-weather-light'),
                    )
                    case final Widget windowLayer)
                  windowLayer,
            ],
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
