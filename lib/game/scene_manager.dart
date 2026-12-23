import 'dart:ui' as ui;

/// Canonical identifiers for all ten registered world scenes.
enum SceneId {
  /// Growshop interior.
  s01Growshop('S01_growshop'),

  /// Seedshop and mother-plant room.
  s02Seedshop('S02_seedshop'),

  /// Player living room and home hub.
  s03Wohnzimmer('S03_wohnzimmer'),

  /// Bedroom and interactive grow tent.
  s04SchlafzimmerGrowzelt('S04_schlafzimmer_growzelt'),

  /// Residential street transition.
  s05Stadtstrasse01('S05_stadtstrasse_01'),

  /// Shopping street transition.
  s06Stadtstrasse02('S06_stadtstrasse_02'),

  /// Balcony attached to the apartment.
  s07Balkon('S07_balkon'),

  /// Public city park.
  s08Stadtpark('S08_stadtpark'),

  /// Warehouse shift.
  s09JobLager('S09_job_lager'),

  /// Legal excess-disposal station.
  s10Entsorgung('S10_entsorgung');

  /// Creates a scene identifier from its canonical asset-folder name.
  const SceneId(this.folderName);

  /// Whether this scene is only shown as a brief travel cutaway.
  bool get isTransitionOnly =>
      this == SceneId.s05Stadtstrasse01 || this == SceneId.s06Stadtstrasse02;

  /// Exact folder and runtime-manifest identifier.
  final String folderName;
}

/// Runtime availability of a canonical world scene.
enum SceneRuntimeStatus {
  /// Scene has approved runtime artwork and can be entered normally.
  playable,

  /// Scene is a short cutaway used only during travel.
  transition,

  /// Scene is intentionally unavailable until its gameplay is unlocked.
  locked,

  /// Scene is expected but has no approved runtime artwork.
  assetsMissing,
}

/// Canonical z-order shared by all 1920×1080 scenes.
const List<String> canonicalSceneLayers = <String>[
  'l0_behind',
  'l1_base',
  'l2_dynamic',
  'l3_occlusion',
  'l4_fx_light',
];

/// Reference 1920×1080 (16:9) viewport transform and safe-area helper.
final class SceneViewport {
  /// Canonical design width in pixels.
  static const double referenceWidth = 1920;

  /// Canonical design height in pixels.
  static const double referenceHeight = 1080;

  /// Canonical 16:9 aspect ratio.
  static const double aspectRatio = referenceWidth / referenceHeight;

  /// Fits a centered 16:9 rect inside [availableSize] without stretching.
  static ui.Rect fitReferenceRect(ui.Size availableSize) {
    if (availableSize.width <= 0 || availableSize.height <= 0) {
      return ui.Rect.zero;
    }
    final availableRatio = availableSize.width / availableSize.height;
    if (availableRatio > aspectRatio) {
      final height = availableSize.height;
      final width = height * aspectRatio;
      return ui.Rect.fromLTWH(
        (availableSize.width - width) / 2,
        0,
        width,
        height,
      );
    }
    final width = availableSize.width;
    final height = width / aspectRatio;
    return ui.Rect.fromLTWH(
      0,
      (availableSize.height - height) / 2,
      width,
      height,
    );
  }

  /// Resolves a normalized [0..1] rect into pixel coordinates in [stageRect].
  static ui.Rect resolveNormalizedRect(ui.Rect stageRect, ui.Rect normalized) =>
      ui.Rect.fromLTWH(
        stageRect.left + normalized.left * stageRect.width,
        stageRect.top + normalized.top * stageRect.height,
        normalized.width * stageRect.width,
        normalized.height * stageRect.height,
      );
}

/// Daylight period used to select sky plates and lighting overlays.
enum SceneDayPeriod {
  /// Daylight, 06:00–17:59.
  day,

  /// Evening, 18:00–20:59.
  evening,

  /// Night, 21:00–05:59.
  night,
}

/// Tracks the active world scene and resolves its time-of-day appearance.
final class SceneManager {
  /// Creates a scene manager starting in the living-room hub.
  SceneManager({
    SceneId initialScene = SceneId.s03Wohnzimmer,
    Map<SceneId, SceneRuntimeStatus> sceneStatuses = const {},
  }) : _activeScene = initialScene,
       _sceneStatuses = {...defaultSceneStatuses, ...sceneStatuses};

  /// Default runtime availability derived from the approved scene inventory.
  static const Map<SceneId, SceneRuntimeStatus> defaultSceneStatuses = {
    SceneId.s01Growshop: SceneRuntimeStatus.playable,
    SceneId.s02Seedshop: SceneRuntimeStatus.playable,
    SceneId.s03Wohnzimmer: SceneRuntimeStatus.playable,
    SceneId.s04SchlafzimmerGrowzelt: SceneRuntimeStatus.playable,
    SceneId.s05Stadtstrasse01: SceneRuntimeStatus.transition,
    SceneId.s06Stadtstrasse02: SceneRuntimeStatus.transition,
    SceneId.s07Balkon: SceneRuntimeStatus.locked,
    SceneId.s08Stadtpark: SceneRuntimeStatus.playable,
    SceneId.s09JobLager: SceneRuntimeStatus.locked,
    SceneId.s10Entsorgung: SceneRuntimeStatus.locked,
  };

  final Map<SceneId, SceneRuntimeStatus> _sceneStatuses;

  /// Returns the configured default status for [scene].
  static SceneRuntimeStatus defaultStatusFor(SceneId scene) =>
      defaultSceneStatuses[scene] ?? SceneRuntimeStatus.assetsMissing;

  /// Current runtime availability of [scene].
  SceneRuntimeStatus statusFor(SceneId scene) =>
      _sceneStatuses[scene] ?? SceneRuntimeStatus.assetsMissing;

  /// Whether [scene] can be entered as a normal destination.
  bool canEnter(SceneId scene) =>
      statusFor(scene) == SceneRuntimeStatus.playable;

  SceneId _activeScene;

  /// Currently active scene.
  SceneId get activeScene => _activeScene;

  /// Switches to [target] and returns true when the scene changes.
  bool transitionTo(SceneId target) {
    final status = statusFor(target);
    if (status == SceneRuntimeStatus.locked ||
        status == SceneRuntimeStatus.assetsMissing ||
        _activeScene == target) {
      return false;
    }
    _activeScene = target;
    return true;
  }

  /// Resolves the daylight period for an hour in the range [0..23].
  static SceneDayPeriod dayPeriodForHour(int hour) {
    final normalized = hour % 24;
    if (normalized >= 6 && normalized < 18) return SceneDayPeriod.day;
    if (normalized >= 18 && normalized < 21) return SceneDayPeriod.evening;
    return SceneDayPeriod.night;
  }
}
