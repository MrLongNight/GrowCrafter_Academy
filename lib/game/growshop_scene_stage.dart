import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:growcrafter_academy/game/asset_registry.dart';
import 'package:growcrafter_academy/game/scene_manager.dart';
import 'package:material_ui/material_ui.dart';

/// Weather variants represented by the approved S01 sky and window overlays.
enum GrowshopSceneWeather { clear, rain, snow }

enum GrowshopCatMode { sleep, wakeGreet, groomSettle }

enum GrowshopCustomerMode { browse, idle }

/// Shopkeeper presentation states selected by the interaction layer.
enum GrowshopShopkeeperMode { idle, talk, wave, clipboard, explain, react }

/// Retained legacy asset whose pixels do not match its door/bell manifest.
/// Excluded until a correctly matched approved source is supplied.
const growshopS01ExcludedRetainedAssetIds = <String>{'door_states_bell'};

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

  @override
  State<GrowshopSceneStage> createState() => _GrowshopSceneStageState();
}

class _GrowshopSceneStageState extends State<GrowshopSceneStage> {
  static const _sceneId = 'S01_growshop';
  static const _leftShelfBottoms = <double>[0.50, 0.56, 0.62];
  static const _rightShelfBottoms = <double>[0.45, 0.51, 0.57, 0.63];
  Timer? _timer;
  int _elapsedMs = 0;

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

  // Traffic sprites use separate sidewalk and roadway depth lanes.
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
              height: 0.105,
              bottom: 0.70,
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
              width: 0.075,
              height: 0.115,
              bottom: 0.60,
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
      Rect.fromLTWH(0.820, 0.800, 0.110, 0.150), // Delivery boxes and dolly.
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
        ? const Rect.fromLTWH(0.420, 0.820, 0.090, 0.110)
        : const Rect.fromLTWH(0.420, 0.850, 0.090, 0.080);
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
          clipper: const _GrowshopCounterFrontClipper(),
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
                  if (_fullLayer(sky, key: const Key('s01-l0-sky'))
                      case final Widget skyLayer)
                    skyLayer,
                  ..._traffic(rect, reducedMotion),
                  if (_fullLayer(
                        'cleanplate_full.webp',
                        key: const Key('s01-l1-cleanplate'),
                      )
                      case final Widget baseLayer)
                    baseLayer,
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
                  if (_counterFrontOcclusion()
                      case final Widget counterOcclusion)
                    counterOcclusion,
                  // Opaque powered-off display backing: the chroma-keyed
                  // screen opening must never reveal the scene behind it.
                  Positioned.fromRect(
                    rect: SceneViewport.resolveNormalizedRect(
                      rect,
                      const Rect.fromLTWH(0.365, 0.524, 0.065, 0.063),
                    ),
                    child: const IgnorePointer(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: Color(0xFF10251C),
                          borderRadius: BorderRadius.all(Radius.circular(5)),
                        ),
                      ),
                    ),
                  ),
                  if (_placeFile(
                        'terminal_wall_trans_OK.webp',
                        const Rect.fromLTWH(0.340, 0.480, 0.100, 0.190),
                        rect,
                        key: const Key('s01-l3-ordering-terminal'),
                      )
                      case final Widget orderingTerminal)
                    orderingTerminal,
                  ..._counterProps(rect),
                  ..._drinks(rect, reducedMotion),
                  ..._smallProps(rect),
                  if (_cat(rect, reducedMotion) case final Widget cat) cat,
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
                  if (widget.onTapCatalogue != null)
                    _hotspot(
                      stageRect: rect,
                      normalized: const Rect.fromLTWH(0.340, 0.480, 0.100, 0.190),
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

/// Pixel-identical counter-front crop from the approved cleanplate.
class _GrowshopCounterFrontClipper extends CustomClipper<Path> {
  const _GrowshopCounterFrontClipper();

  @override
  Path getClip(Size size) => Path()
    ..moveTo(size.width * 0.238, size.height * 0.663)
    ..lineTo(size.width * 0.497, size.height * 0.665)
    ..lineTo(size.width * 0.486, size.height * 0.924)
    ..lineTo(size.width * 0.246, size.height * 0.925)
    ..close();

  @override
  bool shouldReclip(covariant _GrowshopCounterFrontClipper oldClipper) => false;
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
      child: _ScreenBlendLayer(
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
    final String? tent = !widget.tentLightsOn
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
        );
      },
    );
  }
}

/// Applies a screen blend to black-backed FX overlays.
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
