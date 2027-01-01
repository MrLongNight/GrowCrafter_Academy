import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart' show ChangeNotifier, kDebugMode;
import 'package:growcrafter_academy/game/scene_layout_config.dart';

/// Compile-time flag allowing the Scene Inspector in dev/test release APKs
/// via `--dart-define=GCA_SCENE_INSPECTOR=true` while staying off in Play Store
/// production builds.
const bool kSceneInspectorCompileFlag = bool.fromEnvironment(
  'GCA_SCENE_INSPECTOR',
);

/// Whether the Scene Inspector Drawer is available in the current build.
bool get kSceneInspectorAvailable => kDebugMode || kSceneInspectorCompileFlag;

/// Per-slot live adjustment values held by [SceneInspectorController].
final class SceneSlotTweak {
  /// Creates an immutable slot tweak.
  const SceneSlotTweak({
    this.dx = 0,
    this.dy = 0,
    this.dScale = 0,
    this.poolIndex,
  });

  /// Horizontal offset in authored layout pixels.
  final double dx;

  /// Vertical offset in authored layout pixels.
  final double dy;

  /// Additive scale delta applied to `slot.scale`.
  final double dScale;

  /// Optional explicit index into `slot.pool` for stepping variants.
  final int? poolIndex;

  /// Whether any adjustment differs from the authored default.
  bool get hasChanges => dx != 0 || dy != 0 || dScale != 0 || poolIndex != null;

  /// Returns a copy with updated fields.
  SceneSlotTweak copyWith({
    double? dx,
    double? dy,
    double? dScale,
    int? poolIndex,
    bool clearPoolIndex = false,
  }) => SceneSlotTweak(
    dx: dx ?? this.dx,
    dy: dy ?? this.dy,
    dScale: dScale ?? this.dScale,
    poolIndex: clearPoolIndex ? null : (poolIndex ?? this.poolIndex),
  );
}

/// Shared state controller for the collapsible Scene Inspector Drawer
/// (`WORLD-11`).
///
/// Works with both data-driven [SceneLayoutConfig] stages (S01, S02, …) and
/// simpler stages (S03–S10) for time-of-day, weather, and carousel stepping.
class SceneInspectorController extends ChangeNotifier {
  /// Creates a scene inspector controller for [sceneId].
  SceneInspectorController({
    required this.sceneId,
    SceneLayoutConfig? layoutConfig,
    bool initiallyOpen = false,
  }) : _layoutConfig = layoutConfig,
       _isOpen = initiallyOpen {
    _syncDefaultSelection();
  }

  /// Identifier of the active scene (e.g. `S01_growshop`).
  final String sceneId;

  SceneLayoutConfig? _layoutConfig;
  bool _isOpen;
  bool _showBoundsOverlay = false;
  bool _autoCarousel = false;
  Timer? _carouselTimer;

  String? _selectedSlotId;
  final Map<String, SceneSlotTweak> _slotTweaks = <String, SceneSlotTweak>{};

  // Global scene state overrides.
  int? _hourOverride;
  int _weatherIndex = 0; // 0 = clear, 1 = rain, 2 = snow
  bool _forceDoorOpen = false;
  bool _discoModeOverride = false;
  bool? _tentOpenOverride;
  int? _shopkeeperModeIndex;
  int? _catModeIndex;
  int? _seedOverride;

  /// Standard time-of-day presets for quick stepping (`null` = live clock).
  static const List<int?> hourPresets = <int?>[null, 10, 18, 23];

  /// Attached data-driven layout config, if available for this scene.
  SceneLayoutConfig? get layoutConfig => _layoutConfig;

  /// Whether the drawer panel is currently expanded.
  bool get isOpen => _isOpen;

  /// Whether green target boxes, red anchor dots and slot labels are drawn.
  bool get showBoundsOverlay => _showBoundsOverlay;

  /// Whether the automatic variant carousel timer is active.
  bool get autoCarousel => _autoCarousel;

  /// Currently selected slot identifier for stepping/nudging.
  String? get selectedSlotId => _selectedSlotId;

  /// Optional hour-of-day override (`null` uses the live game clock).
  int? get hourOverride => _hourOverride;

  /// Weather override index: `0` clear, `1` rain, `2` snow.
  int get weatherIndex => _weatherIndex;

  /// Whether doors / airlocks are forced open for inspection.
  bool get forceDoorOpen => _forceDoorOpen;

  /// Whether disco FX mode is toggled on for inspection.
  bool get discoModeOverride => _discoModeOverride;

  /// Optional demo-tent state override (`null` = default, `true` = open).
  bool? get tentOpenOverride => _tentOpenOverride;

  /// Optional shopkeeper mode index (`0..5`), or `null` for default.
  int? get shopkeeperModeIndex => _shopkeeperModeIndex;

  /// Optional cat mode index (`0..2`), or `null` for default.
  int? get catModeIndex => _catModeIndex;

  /// Optional visit seed override for cycling random layout rolls.
  int? get seedOverride => _seedOverride;

  /// All slots declared in the attached [layoutConfig].
  List<SceneLayoutSlot> get slots =>
      _layoutConfig?.slots ?? const <SceneLayoutSlot>[];

  /// Currently selected [SceneLayoutSlot], if any.
  SceneLayoutSlot? get selectedSlot {
    final id = _selectedSlotId;
    if (id == null) return null;
    for (final slot in slots) {
      if (slot.slotId == id) return slot;
    }
    return null;
  }

  /// Updates the attached [SceneLayoutConfig] once loaded asynchronously.
  void attachLayout(SceneLayoutConfig? layout) {
    if (identical(_layoutConfig, layout)) return;
    _layoutConfig = layout;
    _syncDefaultSelection();
    notifyListeners();
  }

  void _syncDefaultSelection() {
    if (slots.isEmpty) {
      _selectedSlotId = null;
      return;
    }
    if (_selectedSlotId == null ||
        !slots.any((slot) => slot.slotId == _selectedSlotId)) {
      _selectedSlotId = slots.first.slotId;
    }
  }

  /// Expands or collapses the drawer.
  void toggleOpen() {
    _isOpen = !_isOpen;
    notifyListeners();
  }

  /// Sets the drawer open state explicitly.
  void setOpen({required bool open}) {
    if (_isOpen == open) return;
    _isOpen = open;
    notifyListeners();
  }

  /// Toggles the green box / red anchor debug overlay.
  void toggleBoundsOverlay() {
    _showBoundsOverlay = !_showBoundsOverlay;
    notifyListeners();
  }

  /// Selects a slot by [slotId] for variant stepping and live nudging.
  void selectSlot(String? slotId) {
    if (_selectedSlotId == slotId) return;
    _selectedSlotId = slotId;
    notifyListeners();
  }

  /// Steps to the previous or next slot in [slots].
  void stepSelectedSlot(int delta) {
    if (slots.isEmpty) return;
    final currentIndex = slots.indexWhere((s) => s.slotId == _selectedSlotId);
    final base = currentIndex < 0 ? 0 : currentIndex;
    final next = (base + delta) % slots.length;
    _selectedSlotId = slots[next < 0 ? next + slots.length : next].slotId;
    notifyListeners();
  }

  /// Returns the current [SceneSlotTweak] for [slotId].
  SceneSlotTweak tweakFor(String slotId) =>
      _slotTweaks[slotId] ?? const SceneSlotTweak();

  /// Returns the effective [SceneLayoutSlot] with live `(dx, dy, dScale)`
  /// applied.
  SceneLayoutSlot effectiveSlot(SceneLayoutSlot slot) {
    final tweak = _slotTweaks[slot.slotId];
    if (tweak == null ||
        (tweak.dx == 0 && tweak.dy == 0 && tweak.dScale == 0)) {
      return slot;
    }
    final nextScale = (slot.scale + tweak.dScale).clamp(0.05, 5.0);
    return SceneLayoutSlot(
      slotId: slot.slotId,
      layer: slot.layer,
      x: slot.x + tweak.dx,
      y: slot.y + tweak.dy,
      scale: nextScale,
      anchor: slot.anchor,
      spawnChance: slot.spawnChance,
      pickMode: slot.pickMode,
      interactionId: slot.interactionId,
      pool: slot.pool,
      stateChain: slot.stateChain,
    );
  }

  /// Returns the overridden pool reference for [slot], if the user stepped its
  /// variant.
  String? overrideReferenceFor(SceneLayoutSlot slot) {
    final idx = _slotTweaks[slot.slotId]?.poolIndex;
    if (idx == null || slot.pool.isEmpty) return null;
    final safeIdx = idx % slot.pool.length;
    return slot.pool[safeIdx < 0 ? safeIdx + slot.pool.length : safeIdx];
  }

  /// Map of all active slot reference overrides (`slotId -> ref`).
  Map<String, String> buildStateOverrides() {
    final overrides = <String, String>{};
    for (final slot in slots) {
      final ref = overrideReferenceFor(slot);
      if (ref != null) {
        overrides[slot.slotId] = ref;
      }
    }
    return overrides;
  }

  /// Steps the variant (`poolIndex`) of the currently selected slot.
  void stepSelectedVariant(int delta) {
    final slot = selectedSlot;
    if (slot == null || slot.pool.isEmpty) return;
    final current = tweakFor(slot.slotId);
    final base = current.poolIndex ?? 0;
    final next = (base + delta) % slot.pool.length;
    final normalized = next < 0 ? next + slot.pool.length : next;
    _slotTweaks[slot.slotId] = current.copyWith(poolIndex: normalized);
    notifyListeners();
  }

  /// Nudges position (`dx`, `dy` in authored px) or scale (`dScale`) of the
  /// currently selected slot.
  void nudgeSelected({double dx = 0, double dy = 0, double dScale = 0}) {
    final slot = selectedSlot;
    if (slot == null) return;
    final current = tweakFor(slot.slotId);
    _slotTweaks[slot.slotId] = current.copyWith(
      dx: current.dx + dx,
      dy: current.dy + dy,
      dScale: double.parse((current.dScale + dScale).toStringAsFixed(3)),
    );
    notifyListeners();
  }

  /// Scales the currently selected slot multiplicatively by [factor]
  /// (used for two-finger pinch scaling in the scene asset editor).
  void scaleSelectedByFactor(double factor) {
    final slot = selectedSlot;
    if (slot == null || !factor.isFinite || factor <= 0) return;
    final current = tweakFor(slot.slotId);
    final currentScale = (slot.scale + current.dScale).clamp(0.05, 5.0);
    final targetScale = (currentScale * factor).clamp(0.05, 5.0);
    final nextDScale = double.parse(
      (targetScale - slot.scale).toStringAsFixed(3),
    );
    if (nextDScale == current.dScale) return;
    _slotTweaks[slot.slotId] = current.copyWith(dScale: nextDScale);
    notifyListeners();
  }

  /// Adjusts the currently selected slot's rendered width by exact authored
  /// pixels (`deltaPx`), e.g. `-1`, `+1`, `-5`, `+5`.
  void nudgeSelectedSizePx(double deltaPx) {
    final slot = selectedSlot;
    if (slot == null || deltaPx == 0) return;
    final activeRef =
        overrideReferenceFor(slot) ??
        (slot.pool.isNotEmpty ? slot.pool.first : '');
    final baseWidth = slot.maxSpriteWidthFor(activeRef);
    final safeBaseWidth = baseWidth > 0 ? baseWidth : 200.0;
    nudgeSelected(dScale: deltaPx / safeBaseWidth);
  }

  /// Resets tweaks for the currently selected slot.
  void resetSelectedSlot() {
    final id = _selectedSlotId;
    if (id == null) return;
    if (_slotTweaks.remove(id) != null) {
      notifyListeners();
    }
  }

  /// Resets all slot tweaks and global scene overrides.
  void resetAll() {
    _slotTweaks.clear();
    _hourOverride = null;
    _weatherIndex = 0;
    _forceDoorOpen = false;
    _discoModeOverride = false;
    _tentOpenOverride = null;
    _shopkeeperModeIndex = null;
    _catModeIndex = null;
    _seedOverride = null;
    stopCarousel();
    notifyListeners();
  }

  /// Steps the hour-of-day preset (`Live -> 10:00 -> 18:00 -> 23:00`).
  void stepHour(int delta) {
    final idx = hourPresets.indexOf(_hourOverride);
    final base = idx < 0 ? 0 : idx;
    final next = (base + delta) % hourPresets.length;
    _hourOverride = hourPresets[next < 0 ? next + hourPresets.length : next];
    notifyListeners();
  }

  /// Steps weather (`0 = Clear -> 1 = Rain -> 2 = Snow`).
  void stepWeather(int delta) {
    const count = 3;
    final next = (_weatherIndex + delta) % count;
    _weatherIndex = next < 0 ? next + count : next;
    notifyListeners();
  }

  /// Toggles forced door / airlock open state.
  void toggleDoorOpen() {
    _forceDoorOpen = !_forceDoorOpen;
    notifyListeners();
  }

  /// Toggles disco FX mode.
  void toggleDiscoMode() {
    _discoModeOverride = !_discoModeOverride;
    notifyListeners();
  }

  /// Cycles demo tent override (`Auto -> Open -> Closed`).
  void stepTentOpen() {
    _tentOpenOverride = switch (_tentOpenOverride) {
      null => true,
      true => false,
      false => null,
    };
    notifyListeners();
  }

  /// Steps S01 shopkeeper mode (`Auto -> 0..5`).
  void stepShopkeeperMode(int delta) {
    const total = 7; // null + 6 enum values
    final base = _shopkeeperModeIndex == null ? 0 : _shopkeeperModeIndex! + 1;
    final next = (base + delta) % total;
    final norm = next < 0 ? next + total : next;
    _shopkeeperModeIndex = norm == 0 ? null : norm - 1;
    notifyListeners();
  }

  /// Steps S01 cat mode (`Auto -> 0..2`).
  void stepCatMode(int delta) {
    const total = 4; // null + 3 enum values
    final base = _catModeIndex == null ? 0 : _catModeIndex! + 1;
    final next = (base + delta) % total;
    final norm = next < 0 ? next + total : next;
    _catModeIndex = norm == 0 ? null : norm - 1;
    notifyListeners();
  }

  /// Steps visit seed override to inspect randomized shelf/customer rolls.
  void stepSeed(int delta) {
    final base = _seedOverride ?? 1;
    final next = base + delta;
    _seedOverride = next < 1 ? 99 : next;
    notifyListeners();
  }

  /// Toggles the automatic variant carousel.
  void toggleCarousel({
    Duration interval = const Duration(milliseconds: 1400),
  }) {
    if (_autoCarousel) {
      stopCarousel();
      notifyListeners();
      return;
    }
    _autoCarousel = true;
    _carouselTimer?.cancel();
    _carouselTimer = Timer.periodic(interval, (_) {
      final slot = selectedSlot;
      if (slot != null && slot.pool.length > 1) {
        stepSelectedVariant(1);
      } else {
        stepHour(1);
      }
    });
    notifyListeners();
  }

  /// Stops the automatic variant carousel timer without notifying.
  void stopCarousel() {
    _carouselTimer?.cancel();
    _carouselTimer = null;
    _autoCarousel = false;
  }

  /// Builds a copy-ready JSON snippet for the currently selected slot (or the
  /// complete re-importable layout JSON when [includeAllModified] is `true`).
  String exportLayoutJson({bool includeAllModified = false}) {
    if (includeAllModified) {
      final layout = _layoutConfig;
      if (layout != null) {
        final exportedSlots = <Map<String, Object?>>[
          for (final slot in slots) _slotExportMapForLayout(slot),
        ];
        return const JsonEncoder.withIndent('  ')
            .convert(layout.toJson(slotOverrides: exportedSlots));
      }
      final allSlots = <Map<String, Object?>>[
        for (final slot in slots) _slotJsonMap(slot),
      ];
      if (allSlots.isNotEmpty) {
        return const JsonEncoder.withIndent('  ')
            .convert(<String, Object?>{'scene_id': sceneId, 'slots': allSlots});
      }
    }
    final slot = selectedSlot;
    if (slot == null) {
      return const JsonEncoder.withIndent('  ').convert(<String, Object?>{
        'scene_id': sceneId,
        'hour_override': _hourOverride,
        'weather_index': _weatherIndex,
        'force_door_open': _forceDoorOpen,
      });
    }
    return const JsonEncoder.withIndent('  ').convert(_slotJsonMap(slot));
  }

  Map<String, Object?> _slotExportMapForLayout(SceneLayoutSlot slot) {
    final eff = effectiveSlot(slot);
    final activeRef = overrideReferenceFor(slot);
    final orderedPool = activeRef != null && eff.pool.contains(activeRef)
        ? <String>[activeRef, ...eff.pool.where((ref) => ref != activeRef)]
        : eff.pool;
    return <String, Object?>{
      'slot_id': eff.slotId,
      'layer': eff.layer,
      'x': double.parse(eff.x.toStringAsFixed(1)),
      'y': double.parse(eff.y.toStringAsFixed(1)),
      'scale': double.parse(eff.scale.toStringAsFixed(3)),
      'anchor': eff.anchor,
      'spawn_chance': eff.spawnChance,
      'pick_mode': eff.pickMode,
      'interaction_id': eff.interactionId,
      if (orderedPool.isNotEmpty) 'pool': orderedPool,
      if (eff.stateChain.isNotEmpty) 'state_chain': eff.stateChain,
    };
  }

  Map<String, Object?> _slotJsonMap(SceneLayoutSlot slot) {
    final eff = effectiveSlot(slot);
    final activeRef = overrideReferenceFor(slot);
    return <String, Object?>{
      'slot_id': eff.slotId,
      'layer': eff.layer,
      'x': double.parse(eff.x.toStringAsFixed(1)),
      'y': double.parse(eff.y.toStringAsFixed(1)),
      'scale': double.parse(eff.scale.toStringAsFixed(3)),
      'anchor': eff.anchor,
      'spawn_chance': eff.spawnChance,
      'pick_mode': eff.pickMode,
      'interaction_id': eff.interactionId,
      if (eff.pool.isNotEmpty) 'pool': eff.pool,
      if (eff.stateChain.isNotEmpty) 'state_chain': eff.stateChain,
      'selected_ref': ?activeRef,
    };
  }

  /// Hashable revision signature for layout placement caches.
  String get cacheSignature => <Object?>[
    _hourOverride,
    _weatherIndex,
    _forceDoorOpen,
    _discoModeOverride,
    _tentOpenOverride,
    _shopkeeperModeIndex,
    _catModeIndex,
    _seedOverride,
    _showBoundsOverlay,
    _selectedSlotId,
    for (final e in _slotTweaks.entries)
      '${e.key}:${e.value.dx},${e.value.dy},'
          '${e.value.dScale},${e.value.poolIndex}',
  ].join('|');

  @override
  void dispose() {
    stopCarousel();
    super.dispose();
  }
}
