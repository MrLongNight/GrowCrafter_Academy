import 'dart:ui' as ui;

/// Canonical MVP scene identifiers aligned with `SCENE_REGISTRY.md` (`W3.2`).
enum SceneId {
  /// Growshop (`S01_growshop`) – equipment & consumables.
  s01Growshop('S01_growshop'),

  /// Seedshop (`S02_seedshop`) – feminized & autoflower seeds (clones locked).
  s02Seedshop('S02_seedshop'),

  /// Living room (`S03_wohnzimmer`) – academy / study hub.
  s03Wohnzimmer('S03_wohnzimmer'),

  /// Bedroom grow tent (`S05_schlafzimmer_growzelt`) – primary grow room.
  s05SchlafzimmerGrowzelt('S05_schlafzimmer_growzelt'),

  /// Legal disposal (`S11_entsorgung`) – KCanG surplus disposal.
  s11Entsorgung('S11_entsorgung');

  SceneId(this.folderName);

  /// Folder and manifest identifier (for example `S01_growshop`).
  final String folderName;
}

/// Canonical 5-layer z-order shared across all 1920×1080 scenes.
const List<String> canonicalSceneLayers = <String>[
  'l0_behind',
  'l1_base',
  'l2_dynamic',
  'l3_occlusion',
  'l4_fx_light',
];

/// Reference 1920×1080 (16:9) viewport transform and safe-area helper (`M9.1`).
final class SceneViewport {
  /// Canonical design width in pixels.
  static const double referenceWidth = 1920;

  /// Canonical design height in pixels.
  static const double referenceHeight = 1080;

  /// Canonical 16:9 aspect ratio.
  static const double aspectRatio = referenceWidth / referenceHeight;

  /// Computes a centered 16:9 rect inside [availableSize] without stretching.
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

  /// Converts a normalized `[0..1]` hotspot rect into pixel coordinates inside
  /// [stageRect].
  static ui.Rect resolveNormalizedRect(ui.Rect stageRect, ui.Rect normalized) =>
      ui.Rect.fromLTWH(
        stageRect.left + normalized.left * stageRect.width,
        stageRect.top + normalized.top * stageRect.height,
        normalized.width * stageRect.width,
        normalized.height * stageRect.height,
      );
}

/// Daylight period used to pick `l0_behind` sky/street plates and `l4_fx_light`.
enum SceneDayPeriod {
  /// 06:00–17:59 local time.
  day,

  /// 18:00–20:59 local time.
  evening,

  /// 21:00–05:59 local time.
  night,
}

/// Manages active scene transitions and time-of-day visual state (`M9.1`).
final class SceneManager {
  /// Creates a scene manager starting on [initialScene].
  SceneManager({SceneId initialScene = SceneId.s05SchlafzimmerGrowzelt})
    : _activeScene = initialScene;

  SceneId _activeScene;

  /// Currently active scene.
  SceneId get activeScene => _activeScene;

  /// Switches to [target] and returns `true` if the active scene changed.
  bool transitionTo(SceneId target) {
    if (_activeScene == target) return false;
    _activeScene = target;
    return true;
  }

  /// Resolves the daylight period for an hour in `[0..23]`.
  static SceneDayPeriod dayPeriodForHour(int hour) {
    final normalized = hour % 24;
    if (normalized >= 6 && normalized < 18) return SceneDayPeriod.day;
    if (normalized >= 18 && normalized < 21) return SceneDayPeriod.evening;
    return SceneDayPeriod.night;
  }
}
