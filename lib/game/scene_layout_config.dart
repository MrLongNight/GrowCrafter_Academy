// dart format off
import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:growcrafter_academy/game/asset_registry.dart';

/// Parsed, data-driven scene layout from an authored layout JSON file.
final class SceneLayoutConfig {
  /// Creates a parsed scene layout.
  SceneLayoutConfig({
    required this.sceneId,
    required this.canvasWidth,
    required this.canvasHeight,
    required this.counterOcclusionCrop,
    List<SceneLayoutOcclusionCrop> foregroundOcclusionCrops =
        const <SceneLayoutOcclusionCrop>[],
    required Map<String, int> atlasColumns,
    Set<String> excludedAtlasIds = const <String>{},
    required Map<String, SceneLayoutClip> clips,
    required List<SceneLayoutMovingTrack> movingTracks,
    required List<SceneLayoutSlot> slots,
    required List<String> baseAssetIds,
    required Map<String, String> timeWeatherVariants,
    required Map<String, SceneLayoutFxPreset> fxPresets,
    required this.fxLayer,
    required this.fxBlendMode,
  }) : atlasColumns = Map.unmodifiable(atlasColumns),
       excludedAtlasIds = Set.unmodifiable(excludedAtlasIds),
       foregroundOcclusionCrops = List.unmodifiable(
         foregroundOcclusionCrops,
       ),
       clips = Map.unmodifiable(clips),
       movingTracks = List.unmodifiable(movingTracks),
       slots = List.unmodifiable(slots),
       baseAssetIds = List.unmodifiable(baseAssetIds),
       timeWeatherVariants = Map.unmodifiable(timeWeatherVariants),
       fxPresets = Map.unmodifiable(fxPresets);

  /// Canonical bundled layout path for the Growshop scene.
  static const String assetPath =
      'game_assets/scenes/S01_growshop/S01_growshop_layout.json';

  /// Canonical bundled layout path for the seedshop scene.
  static const String seedshopAssetPath =
      'game_assets/scenes/S02_seedshop/S02_seedshop_layout.json';

  /// Atlas column counts used to resolve cell references.
  static const Map<String, int> defaultAtlasColumns = <String, int>{
    'wall_posters_chalk': 4,
    'shelf_set_a': 3,
    'shelf_set_b': 4,
    'tent_demo': 2,
    'floor_props': 3,
    'shopkeeper_states_a': 3,
    'shopkeeper_states_b': 3,
    'customers_a': 3,
    'customers_b': 3,
    'counter_props_s': 4,
    'counter_small_props': 5,
  };

  /// Empty, safe fallback used when a bundle does not contain the layout.
  static final SceneLayoutConfig fallback = SceneLayoutConfig(
    sceneId: 'S01_growshop',
    canvasWidth: 1920,
    canvasHeight: 1080,
    counterOcclusionCrop: const SceneLayoutRect(
      x: 456,
      y: 708,
      width: 490,
      height: 280,
    ),
    atlasColumns: defaultAtlasColumns,
    clips: const <String, SceneLayoutClip>{},
    movingTracks: const <SceneLayoutMovingTrack>[],
    slots: const <SceneLayoutSlot>[],
    baseAssetIds: const <String>['cleanplate'],
    timeWeatherVariants: const <String, String>{},
    fxPresets: const <String, SceneLayoutFxPreset>{},
    fxLayer: 'l4_fx_light',
    fxBlendMode: 'screen',
  );

  /// Stable scene identifier used by AssetRegistry.
  final String sceneId;

  /// Authored scene width in reference pixels.
  final int canvasWidth;

  /// Authored scene height in reference pixels.
  final int canvasHeight;

  /// Crop bounds for the cleanplate-derived counter occlusion.
  final SceneLayoutRect counterOcclusionCrop;

  /// Foreground crop rectangles used to mask dynamic objects behind scenery.
  final List<SceneLayoutOcclusionCrop> foregroundOcclusionCrops;

  /// Atlas dimensions indexed by source atlas identifier.
  final Map<String, int> atlasColumns;

  /// Atlas identifiers intentionally excluded from runtime cell resolution.
  final Set<String> excludedAtlasIds;

  /// Animation clip definitions indexed by clip identifier.
  final Map<String, SceneLayoutClip> clips;

  /// Moving street tracks declared by the layout.
  final List<SceneLayoutMovingTrack> movingTracks;

  /// Dynamic scene slots declared by the layout.
  final List<SceneLayoutSlot> slots;

  /// Full-canvas base asset identifiers.
  final List<String> baseAssetIds;

  /// Time/weather variants from the full-layer section.
  final Map<String, String> timeWeatherVariants;

  /// L4 lighting and weather presets indexed by preset name.
  final Map<String, SceneLayoutFxPreset> fxPresets;

  /// Authored layer used by the FX preset collection.
  final String fxLayer;

  /// Authored blend mode used by the FX preset collection.
  final String fxBlendMode;

  /// Loads a layout from [bundle], returning [fallback] if unavailable.
  static Future<SceneLayoutConfig> loadFromBundle(
    String layoutPath, {
    AssetBundle? bundle,
  }) async {
    final source = bundle ?? rootBundle;
    try {
      return SceneLayoutConfig.fromJsonString(
        await source.loadString(layoutPath),
      );
    } on Object {
      return fallback;
    }
  }

  /// Parses a layout JSON document.
  factory SceneLayoutConfig.fromJsonString(String rawJson) {
    final root = _asMap(jsonDecode(rawJson));
    if (root.isEmpty) {
      throw const FormatException(
        'Scene layout root must be a non-empty JSON object.',
      );
    }

    final canvas = _asMap(root['canvas']);
    final crop = _asMap(root['counter_occlusion_crop']);
    final fullLayers = _asMap(root['full_layers']);
    final weatherSection = _asMap(fullLayers['time_weather_variants']);
    final weatherVariants = _asMap(weatherSection['variants']);
    final fxSection = _asMap(fullLayers['fx_presets']);
    final rawPresets = _asMap(fxSection['presets']);
    final rawClips = _asMap(root['clips']);
    final rawAtlasColumns = _asMap(root['atlas_columns']);
    final excludedAtlasIds = _asStringList(root['excluded_atlas_ids']).toSet();
    final inferredAtlasColumns = <String, int>{};
    for (final rawSlot in _asList(root['slots'])) {
      final slot = _asMap(rawSlot);
      for (final reference in _asStringList(slot['pool'])) {
        final match = RegExp(r'^cell:([^:]+):r\d+_c(\d+)$')
            .firstMatch(reference);
        if (match == null) continue;
        final atlasId = match.group(1)!;
        final columnCount = int.parse(match.group(2)!) + 1;
        final current = inferredAtlasColumns[atlasId] ?? 0;
        if (columnCount > current) {
          inferredAtlasColumns[atlasId] = columnCount;
        }
      }
    }

    final parsedClips = <String, SceneLayoutClip>{
      for (final entry in rawClips.entries)
        if (_asMap(entry.value).isNotEmpty)
          entry.key: SceneLayoutClip.fromJson(
            entry.key,
            _asMap(entry.value),
          ),
    };
    final parsedPresets = <String, SceneLayoutFxPreset>{
      for (final entry in rawPresets.entries)
        if (_asMap(entry.value).isNotEmpty)
          entry.key: SceneLayoutFxPreset.fromJson(
            entry.key,
            _asMap(entry.value),
          ),
    };

    return SceneLayoutConfig(
      sceneId: root['scene_id'] is String
          ? root['scene_id']! as String
          : 'S01_growshop',
      canvasWidth: _asInt(canvas['width'], 1920),
      canvasHeight: _asInt(canvas['height'], 1080),
      counterOcclusionCrop: SceneLayoutRect(
        x: _asDouble(crop['x'], 456),
        y: _asDouble(crop['y'], 708),
        width: _asDouble(crop['width'], 490),
        height: _asDouble(crop['height'], 280),
      ),
      foregroundOcclusionCrops: <SceneLayoutOcclusionCrop>[
        for (final item in _asList(root['foreground_occlusion_crops']))
          if (_asMap(item).isNotEmpty)
            SceneLayoutOcclusionCrop.fromJson(_asMap(item)),
      ],
      atlasColumns: <String, int>{
        ...defaultAtlasColumns,
        ...inferredAtlasColumns,
        for (final entry in rawAtlasColumns.entries)
          if (entry.value is num)
            entry.key: (entry.value! as num).toInt(),
      },
      excludedAtlasIds: excludedAtlasIds,
      clips: parsedClips,
      movingTracks: <SceneLayoutMovingTrack>[
        for (final item in _asList(root['moving_tracks']))
          if (_asMap(item).isNotEmpty)
            SceneLayoutMovingTrack.fromJson(_asMap(item)),
      ],
      slots: <SceneLayoutSlot>[
        for (final item in _asList(root['slots']))
          if (_asMap(item).isNotEmpty)
            SceneLayoutSlot.fromJson(_asMap(item)),
      ],
      baseAssetIds: _asStringList(fullLayers['base']),
      timeWeatherVariants: <String, String>{
        for (final entry in weatherVariants.entries)
          if (entry.value is String) entry.key: entry.value! as String,
      },
      fxPresets: parsedPresets,
      fxLayer: fxSection['layer'] is String
          ? fxSection['layer']! as String
          : 'l4_fx_light',
      fxBlendMode: fxSection['blend_mode'] is String
          ? fxSection['blend_mode']! as String
          : 'screen',
    );
  }

  /// Serializes this complete layout back into the authored JSON schema.
  Map<String, Object?> toJson({
    List<Map<String, Object?>>? slotOverrides,
  }) => <String, Object?>{
    'scene_id': sceneId,
    'canvas': <String, Object?>{'width': canvasWidth, 'height': canvasHeight},
    'counter_occlusion_crop': counterOcclusionCrop.toJson(),
    if (foregroundOcclusionCrops.isNotEmpty)
      'foreground_occlusion_crops': <Map<String, Object?>>[
        for (final crop in foregroundOcclusionCrops) crop.toJson(),
      ],
    'atlas_columns': atlasColumns,
    if (excludedAtlasIds.isNotEmpty)
      'excluded_atlas_ids': excludedAtlasIds.toList(growable: false),
    'clips': <String, Object?>{
      for (final entry in clips.entries) entry.key: entry.value.toJson(),
    },
    'moving_tracks': <Map<String, Object?>>[
      for (final track in movingTracks) track.toJson(),
    ],
    'slots':
        slotOverrides ??
        <Map<String, Object?>>[for (final slot in slots) slot.toJson()],
    'full_layers': <String, Object?>{
      'base': baseAssetIds,
      'time_weather_variants': <String, Object?>{
        'variants': timeWeatherVariants,
      },
      'fx_presets': <String, Object?>{
        'layer': fxLayer,
        'blend_mode': fxBlendMode,
        'presets': <String, Object?>{
          for (final entry in fxPresets.entries)
            entry.key: entry.value.toJson(),
        },
      },
    },
  };

  /// Serializes this complete layout to a JSON string.
  String toJsonString({bool pretty = true}) => pretty
      ? const JsonEncoder.withIndent('  ').convert(toJson())
      : jsonEncode(toJson());

  /// Returns a slot by its stable identifier.
  SceneLayoutSlot? slotById(String slotId) {
    for (final slot in slots) {
      if (slot.slotId == slotId) return slot;
    }
    return null;
  }

  /// Resolves an atlas cell reference to an approved runtime image.
  ///
  /// The 1-based index is calculated as row * columns + column + 1.
  AssetManifestEntry? resolveCellReference(
    String reference,
    AssetRegistry registry,
  ) {
    final match = RegExp(r'^cell:([^:]+):r(\d+)_c(\d+)$')
        .firstMatch(reference);
    if (match == null) return null;
    final atlasId = match.group(1)!;
    if (excludedAtlasIds.contains(atlasId)) return null;
    final columns = atlasColumns[atlasId];
    if (columns == null || columns <= 0) return null;
    final row = int.tryParse(match.group(2)!);
    final column = int.tryParse(match.group(3)!);
    if (row == null || column == null || row < 0 || column < 0) {
      return null;
    }
    final index = row * columns + column + 1;
    final frame = index.toString().padLeft(2, '0');
    final exact = registry.findSceneFile(
      sceneId,
      atlasId + '_' + frame + '_trans.webp',
    );
    if (exact != null) return exact;

    // Imported runtime IDs occasionally carry a normalized suffix/prefix
    // that differs from the authored atlas ID. Resolve against the actual
    // approved scene files rather than requiring a source-manifest alias.
    final normalizedAtlas = _normalizeAtlasId(atlasId);
    final suffix = '_$frame' + '_trans.webp';
    for (final entry in registry.entriesForScene(sceneId)) {
      final fileName = entry.file.split('/').last;
      if (!fileName.endsWith(suffix)) continue;
      final stem = fileName.substring(0, fileName.length - suffix.length);
      final normalizedStem = _normalizeAtlasId(stem);
      if (normalizedStem == normalizedAtlas ||
          normalizedStem.endsWith(normalizedAtlas) ||
          normalizedAtlas.endsWith(normalizedStem)) {
        return entry;
      }
    }
    return null;
  }

  static String _normalizeAtlasId(String value) => value
      .toLowerCase()
      .replaceAll(RegExp(r'[^a-z0-9]'), '')
      .replaceFirst(RegExp(r'^(?:scenes)?s\d+'), '');

  /// Resolves a clip reference to its approved, ordered runtime frames.
  List<AssetManifestEntry> resolveClipReference(
    String reference,
    AssetRegistry registry,
  ) {
    if (!reference.startsWith('clip:')) {
      return const <AssetManifestEntry>[];
    }
    final clipId = reference.substring('clip:'.length);
    final clip = clips[clipId];
    if (clip == null) return const <AssetManifestEntry>[];
    var frames = registry.findAnimationFrames(
      sceneId,
      _clipFramePrefix(clip),
    );
    final group = (clip.row + 1).toString().padLeft(2, '0');
    if (frames.isEmpty) {
      frames = registry.findAnimationFrames(
        sceneId,
        clip.assetId + '_trans_g' + group + '_f',
      );
    }
    if (frames.isEmpty) {
      frames = registry.findAnimationFrames(
        sceneId,
        clip.assetId + '_trans_f',
      );
    }
    if (frames.isEmpty) {
      final numbered = registry.entriesForScene(sceneId)
          .where((entry) {
            final name = entry.file.split('/').last;
            return name.startsWith(clip.assetId + '_') &&
                RegExp(
                  '^' + RegExp.escape(clip.assetId) +
                      r'_\d+_trans\.webp' + r'$',
                ).hasMatch(name);
          })
          .toList()
        ..sort((a, b) => a.file.compareTo(b.file));
      frames = numbered.skip(clip.row * clip.frameCount).toList(
        growable: false,
      );
    }
    if (frames.isEmpty) return const <AssetManifestEntry>[];
    return frames
        .skip(clip.startCol)
        .take(clip.frameCount)
        .toList(growable: false);
  }

  /// Resolves a cell or clip reference into runtime image frames.
  List<AssetManifestEntry> resolveReference(
    String reference,
    AssetRegistry registry,
  ) {
    if (reference.startsWith('cell:')) {
      final entry = resolveCellReference(reference, registry);
      return entry == null
          ? const <AssetManifestEntry>[]
          : <AssetManifestEntry>[entry];
    }
    if (reference.startsWith('asset:')) {
      final entry = registry.findSceneFile(
        sceneId,
        reference.substring('asset:'.length),
      );
      return entry == null
          ? const <AssetManifestEntry>[]
          : <AssetManifestEntry>[entry];
    }
    return resolveClipReference(reference, registry);
  }

  /// Resolves a full-canvas asset identifier to its runtime entry.
  AssetManifestEntry? resolveFullLayerAsset(
    String assetId,
    AssetRegistry registry,
  ) => registry.findSceneFile(sceneId, assetId + '_full.webp');

  /// Resolves the selected time/weather variant to its runtime entry.
  AssetManifestEntry? resolveTimeWeatherVariant(
    String variant,
    AssetRegistry registry,
  ) {
    final assetId = timeWeatherVariants[variant];
    return assetId == null ? null : resolveFullLayerAsset(assetId, registry);
  }

  /// Resolves all runtime frames declared by an L4 preset.
  List<AssetManifestEntry> resolveFxPresetFrames(
    String presetId,
    AssetRegistry registry,
  ) {
    final preset = fxPresets[presetId];
    if (preset == null) return const <AssetManifestEntry>[];
    final entries = <AssetManifestEntry>[];
    for (final assetId in preset.frames) {
      final entry = resolveFullLayerAsset(assetId, registry);
      if (entry != null) entries.add(entry);
    }
    return List.unmodifiable(entries);
  }

  /// Selects one fresh, deterministic set of visible assets for [seed].
  ///
  /// Customer slots use different source files when both are visible.
  List<SceneLayoutPlacement> selectPlacements({
    required AssetRegistry registry,
    required int seed,
    required bool demoTentOpen,
    Map<String, String> stateOverrides = const <String, String>{},
  }) {
    final random = math.Random(seed);
    final placements = <SceneLayoutPlacement>[];
    final customerFiles = <String>{};

    for (final slot in slots) {
      // S01 uses the behind-counter upper-body presentation exclusively.
      // Keep the floor-roam bank authored for a future state, but never
      // select it in this room where it would duplicate the shopkeeper.
      if (slot.slotId == 'shopkeeper_floor_roam') continue;
      if (slot.spawnChance <= 0) continue;
      if (slot.pickMode == 'random_one' &&
          slot.spawnChance < 1 &&
          random.nextDouble() >= slot.spawnChance) {
        continue;
      }

      var references = slot.pool;
      if (slot.slotId == 'floor_left_demo_prop' && !demoTentOpen) {
        references = references
            .where((reference) => reference != 'clip:dwc_bucket')
            .toList(growable: false);
      }
      if (slot.slotId == 'floor_left_demo_prop' && demoTentOpen) {
        references = <String>['clip:dwc_bucket'];
      }
      if (references.isEmpty) continue;

      final resolved = <SceneLayoutPlacement>[];
      for (final reference in references) {
        final frames = resolveReference(reference, registry);
        if (frames.isEmpty) continue;
        final clipId = reference.startsWith('clip:')
            ? reference.substring('clip:'.length)
            : null;
        resolved.add(
          SceneLayoutPlacement(
            slot: slot,
            reference: reference,
            frames: frames,
            fps: clips[clipId]?.fps ?? 0,
          ),
        );
      }
      if (resolved.isEmpty) continue;

      final override = stateOverrides[slot.slotId];
      SceneLayoutPlacement? choice;
      if (override != null) {
        for (final candidate in resolved) {
          if (candidate.reference == override) {
            choice = candidate;
            break;
          }
        }
      }
      choice ??= slot.pickMode == 'random_one'
          ? resolved[random.nextInt(resolved.length)]
          : resolved.first;

      if (slot.slotId.startsWith('customer_browse_')) {
        final selectedFile = choice.frames.first.file;
        if (customerFiles.contains(selectedFile)) {
          final alternatives = resolved
              .where(
                (candidate) =>
                    !customerFiles.contains(candidate.frames.first.file),
              )
              .toList(growable: false);
          if (alternatives.isEmpty) continue;
          choice = alternatives[random.nextInt(alternatives.length)];
        }
        customerFiles.add(choice.frames.first.file);
      }
      placements.add(choice);
    }
    return List.unmodifiable(placements);
  }

  /// Selects one approved clip for each declared moving track.
  List<SceneLayoutTrackPlacement> selectMovingTracks({
    required AssetRegistry registry,
    required int seed,
  }) {
    final random = math.Random(seed);
    final result = <SceneLayoutTrackPlacement>[];
    for (final track in movingTracks) {
      final choices = <SceneLayoutTrackPlacement>[];
      for (final reference in track.pool) {
        final frames = resolveReference(reference, registry);
        if (frames.isEmpty) continue;
        final clipId = reference.substring('clip:'.length);
        choices.add(
          SceneLayoutTrackPlacement(
            track: track,
            reference: reference,
            frames: frames,
            fps: clips[clipId]?.fps ?? 0,
          ),
        );
      }
      if (choices.isNotEmpty) {
        result.add(choices[random.nextInt(choices.length)]);
      }
    }
    return List.unmodifiable(result);
  }

  static String _clipFramePrefix(SceneLayoutClip clip) {
    final row = (clip.row + 1).toString().padLeft(2, '0');
    return switch (clip.assetId) {
      'animated_props_4x4' => 'animated_props_trans_g' + row + '_f',
      'mug_steam_drinks_loop' => 'mug_steam_trans_g' + row + '_f',
      'door_security_4x3' => 'door_security_trans_g' + row + '_f',
      _ => clip.assetId.replaceFirst(RegExp(r'_loop$'), '') + '_trans_f',
    };
  }
}

/// One reference-canvas rectangle used by the layout metadata.
final class SceneLayoutRect {
  /// Creates a reference-canvas rectangle.
  const SceneLayoutRect({
    required this.x,
    required this.y,
    required this.width,
    required this.height,
  });

  /// Horizontal origin in reference pixels.
  final double x;

  /// Vertical origin in reference pixels.
  final double y;

  /// Rectangle width in reference pixels.
  final double width;

  /// Rectangle height in reference pixels.
  final double height;

  /// Serializes this rectangle to JSON.
  Map<String, Object?> toJson() => <String, Object?>{
    'x': x,
    'y': y,
    'width': width,
    'height': height,
  };
}

/// One foreground crop rectangle used for scene occlusion.
final class SceneLayoutOcclusionCrop {
  /// Creates a foreground crop rectangle.
  const SceneLayoutOcclusionCrop({
    required this.id,
    required this.rect,
  });

  /// Stable crop identifier from the layout JSON.
  final String id;

  /// Crop bounds in reference pixels.
  final SceneLayoutRect rect;

  /// Parses a foreground crop from the layout JSON.
  factory SceneLayoutOcclusionCrop.fromJson(Map<String, Object?> json) =>
      SceneLayoutOcclusionCrop(
        id: json['id'] is String ? json['id']! as String : '',
        rect: SceneLayoutRect(
          x: _asDouble(json['x'], 0),
          y: _asDouble(json['y'], 0),
          width: _asDouble(json['width'], 0),
          height: _asDouble(json['height'], 0),
        ),
      );

  /// Serializes this foreground crop to JSON.
  Map<String, Object?> toJson() => <String, Object?>{
    'id': id,
    ...rect.toJson(),
  };
}

/// One animation clip declaration.
final class SceneLayoutClip {
  /// Creates a clip definition.
  const SceneLayoutClip({
    required this.id,
    required this.assetId,
    required this.row,
    required this.startCol,
    required this.frameCount,
    required this.fps,
    required this.loop,
  });

  /// Stable clip identifier from the layout JSON.
  final String id;

  /// Runtime atlas or animation asset identifier.
  final String assetId;

  /// Zero-based row within the source atlas.
  final int row;

  /// Zero-based first frame column.
  final int startCol;

  /// Number of sequential frames in this clip.
  final int frameCount;

  /// Playback rate declared by the layout.
  final int fps;

  /// Whether this clip loops.
  final bool loop;

  /// Parses a clip from the layout JSON.
  factory SceneLayoutClip.fromJson(
    String id,
    Map<String, Object?> json,
  ) => SceneLayoutClip(
    id: id,
    assetId: json['asset_id'] is String
        ? json['asset_id']! as String
        : '',
    row: _asInt(json['row'], 0),
    startCol: _asInt(json['start_col'], 0),
    frameCount: _asInt(json['frame_count'], 1),
    fps: _asInt(json['fps'], 0),
    loop: json['loop'] is bool ? json['loop']! as bool : true,
  );

  /// Serializes this clip definition to JSON.
  Map<String, Object?> toJson() => <String, Object?>{
    'asset_id': assetId,
    'row': row,
    'start_col': startCol,
    'frame_count': frameCount,
    'fps': fps,
    'loop': loop,
  };
}

/// One moving track defined in the scene layout.
final class SceneLayoutMovingTrack {
  /// Creates a moving track.
  const SceneLayoutMovingTrack({
    required this.trackId,
    required this.layer,
    required this.startX,
    required this.endX,
    required this.y,
    required this.speedPixelsPerSecond,
    required this.spriteWidthPx,
    required this.spriteHeightPx,
    required this.scale,
    required this.anchor,
    required this.spawnIntervalMin,
    required this.spawnIntervalMax,
    required this.maxActive,
    required this.pool,
  });

  /// Stable track identifier.
  final String trackId;

  /// Scene layer, for example l0_behind.
  final String layer;

  /// Initial horizontal position in reference pixels.
  final double startX;

  /// Final horizontal position in reference pixels.
  final double endX;

  /// Vertical anchor position in reference pixels.
  final double y;

  /// Horizontal movement speed in reference pixels per second.
  final double speedPixelsPerSecond;

  /// Authored sprite width in reference pixels.
  final double spriteWidthPx;

  /// Authored sprite height in reference pixels.
  final double spriteHeightPx;

  /// Per-track sprite scale.
  final double scale;

  /// Anchor convention declared by the layout.
  final String anchor;

  /// Minimum spawn interval in seconds.
  final double spawnIntervalMin;

  /// Maximum spawn interval in seconds.
  final double spawnIntervalMax;

  /// Maximum simultaneous sprites.
  final int maxActive;

  /// Candidate clip references for the track.
  final List<String> pool;

  /// Parses a moving track.
  factory SceneLayoutMovingTrack.fromJson(
    Map<String, Object?> json,
  ) {
    final interval = _asMap(json['spawn_interval_sec']);
    return SceneLayoutMovingTrack(
      trackId: json['track_id'] is String
          ? json['track_id']! as String
          : '',
      layer: json['layer'] is String ? json['layer']! as String : '',
      startX: _asDouble(json['start_x'], 0),
      endX: _asDouble(json['end_x'], 0),
      y: _asDouble(json['y'], 0),
      speedPixelsPerSecond: _asDouble(json['speed_px_per_sec'], 0),
      spriteWidthPx: _asDouble(json['sprite_width_px'], 0),
      spriteHeightPx: _asDouble(json['sprite_height_px'], 0),
      scale: _asDouble(json['scale'], 1),
      anchor: json['anchor'] is String
          ? json['anchor']! as String
          : 'bottom_center',
      spawnIntervalMin: _asDouble(interval['min'], 0),
      spawnIntervalMax: _asDouble(interval['max'], 0),
      maxActive: _asInt(json['max_active'], 1),
      pool: _asStringList(json['pool']),
    );
  }

  /// Serializes this moving track to JSON.
  Map<String, Object?> toJson() => <String, Object?>{
    'track_id': trackId,
    'layer': layer,
    'start_x': startX,
    'end_x': endX,
    'y': y,
    'speed_px_per_sec': speedPixelsPerSecond,
    'sprite_width_px': spriteWidthPx,
    'sprite_height_px': spriteHeightPx,
    'scale': scale,
    'anchor': anchor,
    'spawn_interval_sec': <String, Object?>{
      'min': spawnIntervalMin,
      'max': spawnIntervalMax,
    },
    'max_active': maxActive,
    'pool': pool,
  };
}

/// One authored scene placement slot.
final class SceneLayoutSlot {
  /// Creates a scene slot.
  const SceneLayoutSlot({
    required this.slotId,
    required this.layer,
    required this.x,
    required this.y,
    required this.scale,
    required this.anchor,
    required this.spawnChance,
    required this.pickMode,
    required this.interactionId,
    required this.pool,
    required this.stateChain,
  });

  /// Stable slot identifier.
  final String slotId;

  /// Scene layer for this object.
  final String layer;

  /// Horizontal position in reference pixels.
  final double x;

  /// Vertical position in reference pixels.
  final double y;

  /// Per-slot sprite scale.
  final double scale;

  /// Anchor convention, currently bottom_center.
  final String anchor;

  /// Probability that the slot is spawned.
  final double spawnChance;

  /// Selection strategy, for example random_one or state_driven.
  final String pickMode;

  /// Optional stable interaction identifier.
  final String interactionId;

  /// Candidate cell and clip references.
  final List<String> pool;

  /// Optional ordered state references.
  final List<String> stateChain;

  /// Size category selected from the slot role and the resolved asset.
  ///
  /// The runtime manifest does not currently publish size classes, so the
  /// stable scene-slot category is the authoritative fallback.
  String sizeClassFor(String reference) {
    final canvas = _s02ReferenceCanvas(reference);
    if (canvas != null) {
      if (canvas[0] <= 120) return 'xs';
      if (canvas[0] <= 260) return 'm';
      if (canvas[0] <= 416) return 'l';
      return 'xl';
    }
    if (slotId.startsWith('counter_')) return 'xs';
    if (reference == 'clip:dwc_bucket' ||
        reference == 'clip:clip_fan' ||
        reference == 'clip:climate_controller' ||
        reference == 'clip:humidifier' ||
        slotId.startsWith('shelf_') ||
        slotId == 'cat_spot_window_floor' ||
        slotId == 'wall_chalkboard' ||
        slotId == 'wall_poster') {
      return 's';
    }
    if (slotId == 'corner_left_demo_tent' ||
        slotId == 'shop_glass_door' ||
        slotId == 'wall_security_camera' ||
        slotId == 'door_frame_person_sensor') {
      return 'xl';
    }
    if (slotId.startsWith('shopkeeper_') ||
        slotId.startsWith('customer_browse_')) {
      return 'l';
    }
    return 'm';
  }

  /// Maximum authored reference-pixel width for the selected size category.
  double maxSpriteWidthFor(String reference) {
    final canvas = _s02ReferenceCanvas(reference);
    if (canvas != null) return canvas[0];
    switch (sizeClassFor(reference)) {
      case 'xs':
        return 95;
      case 's':
        return switch (slotId) {
          'wall_chalkboard' => 330,
          'wall_poster' => 115,
          'cat_spot_window_floor' => 160,
          _ => 145,
        };
      case 'm':
        return 250;
      case 'l':
        return slotId == 'shopkeeper_behind_counter' ? 210 : 220;
      case 'xl':
        return switch (slotId) {
          'corner_left_demo_tent' => 410,
          'shop_glass_door' => 242,
          'wall_security_camera' => 85,
          'door_frame_person_sensor' => 60,
          _ => 340,
        };
      default:
        return 180;
    }
  }

  /// Maximum authored reference-pixel height for the selected size category.
  double maxSpriteHeightFor(String reference) {
    final canvas = _s02ReferenceCanvas(reference);
    if (canvas != null) return canvas[1];
    switch (sizeClassFor(reference)) {
      case 'xs':
        return 95;
      case 's':
        return switch (slotId) {
          'wall_chalkboard' => 152,
          'wall_poster' => 162,
          'cat_spot_window_floor' => 110,
          _ => 90,
        };
      case 'm':
        return 210;
      case 'l':
        return slotId == 'shopkeeper_behind_counter' ? 270 : 470;
      case 'xl':
        return switch (slotId) {
          'corner_left_demo_tent' => 580,
          'shop_glass_door' => 460,
          'wall_security_camera' => 65,
          'door_frame_person_sensor' => 60,
          _ => 560,
        };
      default:
        return 180;
    }
  }

  List<double>? _s02ReferenceCanvas(String reference) {
    final normalizedReference = reference.toLowerCase();
    if (normalizedReference.contains('airlock_door_states') ||
        normalizedReference.contains('airlock_door_open') ||
        normalizedReference.contains('led_bars_climate_xl') ||
        normalizedReference.contains('grow_tables_benches') ||
        normalizedReference.contains('mother_plants_')) {
      return const <double>[550, 720];
    }
    if (normalizedReference.contains('hygiene_station_m') ||
        normalizedReference.contains('propagation_domes_m')) {
      return const <double>[416, 320];
    }
    if (normalizedReference.contains('cellar_cat_sequence') ||
        normalizedReference.contains('cellar_micro_loops') ||
        normalizedReference.contains('clip_fan_loop') ||
        normalizedReference.contains('wall_charts_posters') ||
        normalizedReference.contains('cat_peek_airlock') ||
        normalizedReference.contains('cat_sleep_eurobox') ||
        normalizedReference.contains('clip_fan_spin') ||
        normalizedReference.contains('ultrasonic_humidifier_mist') ||
        normalizedReference.contains('aero_cloner_bubbles') ||
        normalizedReference.contains('climate_controller_leds')) {
      return const <double>[260, 180];
    }
    if (normalizedReference.contains('cloning_tools_xs')) {
      return const <double>[120, 90];
    }

    if (slotId == 'cellar_airlock_door' ||
        slotId.startsWith('ceiling_led_bar_') ||
        slotId == 'ebb_and_flow_mother_table' ||
        slotId.startsWith('mother_slot_') ||
        slotId == 'cloning_workbench' ||
        slotId == 'propagation_shelving_rack' ||
        slotId == 'nutrient_reservoir_tank' ||
        slotId == 'furniture_hires_variant_backup') {
      return const <double>[550, 720];
    }
    if (slotId == 'wall_lab_coat_rack' ||
        slotId == 'wall_hygiene_dispenser' ||
        slotId == 'wall_utility_sink' ||
        slotId == 'floor_quarantine_tent' ||
        slotId == 'floor_ultrasonic_humidifier' ||
        slotId == 'floor_pedal_trash_bin' ||
        slotId == 'workbench_propagation_tray' ||
        slotId == 'workbench_lower_storage' ||
        slotId.startsWith('rack_tier')) {
      return const <double>[416, 320];
    }
    if (slotId == 'wall_info_chart_upper' ||
        slotId == 'wall_whiteboard_lower' ||
        slotId == 'wall_climate_controller' ||
        slotId == 'clip_fan_left' ||
        slotId == 'clip_fan_right' ||
        slotId == 'cat_airlock_threshold') {
      return const <double>[260, 180];
    }
    if (slotId == 'wall_thermo_hygrometer' ||
        slotId == 'workbench_cloning_tools_left' ||
        slotId == 'workbench_cloning_tools_right') {
      return const <double>[120, 90];
    }
    return null;
  }

  /// Parses an authored slot.
  factory SceneLayoutSlot.fromJson(Map<String, Object?> json) =>
      SceneLayoutSlot(
        slotId: json['slot_id'] is String
            ? json['slot_id']! as String
            : '',
        layer: json['layer'] is String ? json['layer']! as String : '',
        x: _asDouble(json['x'], 0),
        y: _asDouble(json['y'], 0),
        scale: _asDouble(json['scale'], 1),
        anchor: json['anchor'] is String
            ? json['anchor']! as String
            : 'bottom_center',
        spawnChance: _asDouble(json['spawn_chance'], 1).clamp(0, 1)
            .toDouble(),
        pickMode: json['pick_mode'] is String
            ? json['pick_mode']! as String
            : 'fixed',
        interactionId: json['interaction_id'] is String
            ? json['interaction_id']! as String
            : '',
        pool: _asStringList(json['pool']),
        stateChain: _asStringList(json['state_chain']),
      );

  /// Serializes this slot definition to JSON.
  Map<String, Object?> toJson() => <String, Object?>{
    'slot_id': slotId,
    'layer': layer,
    'x': x,
    'y': y,
    'scale': scale,
    'anchor': anchor,
    'spawn_chance': spawnChance,
    'pick_mode': pickMode,
    'interaction_id': interactionId,
    if (pool.isNotEmpty) 'pool': pool,
    if (stateChain.isNotEmpty) 'state_chain': stateChain,
  };
}

/// One lighting or weather preset in the L4 layer.
final class SceneLayoutFxPreset {
  /// Creates an L4 preset.
  const SceneLayoutFxPreset({
    required this.id,
    required this.frames,
    required this.fps,
    required this.loop,
    required this.opacity,
    required this.condition,
  });

  /// Stable preset identifier.
  final String id;

  /// Full-canvas source asset identifiers.
  final List<String> frames;

  /// Playback rate.
  final int fps;

  /// Whether the frame sequence loops.
  final bool loop;

  /// Overall opacity for the preset.
  final double opacity;

  /// Authored condition expression for the preset.
  final String condition;

  /// Parses an L4 preset.
  factory SceneLayoutFxPreset.fromJson(
    String id,
    Map<String, Object?> json,
  ) => SceneLayoutFxPreset(
    id: id,
    frames: _asStringList(json['frames']),
    fps: _asInt(json['fps'], 0),
    loop: json['loop'] is bool ? json['loop']! as bool : true,
    opacity: _asDouble(json['opacity'], 1).clamp(0, 1).toDouble(),
    condition: json['condition'] is String
        ? json['condition']! as String
        : '',
  );

  /// Serializes this FX preset to JSON.
  Map<String, Object?> toJson() => <String, Object?>{
    'frames': frames,
    'fps': fps,
    'loop': loop,
    'opacity': opacity,
    'condition': condition,
  };
}

/// A resolved selection for one authored slot.
final class SceneLayoutPlacement {
  /// Creates a resolved layout placement.
  const SceneLayoutPlacement({
    required this.slot,
    required this.reference,
    required this.frames,
    required this.fps,
  });

  /// Source layout slot.
  final SceneLayoutSlot slot;

  /// Selected cell or clip reference.
  final String reference;

  /// Approved frames resolved through AssetRegistry.
  final List<AssetManifestEntry> frames;

  /// Playback rate for animated placements.
  final int fps;
}

/// A selected clip for one moving track.
final class SceneLayoutTrackPlacement {
  /// Creates a selected moving track.
  const SceneLayoutTrackPlacement({
    required this.track,
    required this.reference,
    required this.frames,
    required this.fps,
  });

  /// Source track.
  final SceneLayoutMovingTrack track;

  /// Selected clip reference.
  final String reference;

  /// Approved animation frames.
  final List<AssetManifestEntry> frames;

  /// Playback rate.
  final int fps;
}

Map<String, Object?> _asMap(Object? value) {
  if (value is Map<String, Object?>) return value;
  if (value is Map<Object?, Object?>) {
    return <String, Object?>{
      for (final entry in value.entries)
        if (entry.key is String) entry.key as String: entry.value,
    };
  }
  return <String, Object?>{};
}

List<Object?> _asList(Object? value) =>
    value is List<Object?> ? value : const <Object?>[];

List<String> _asStringList(Object? value) => value is List
    ? value.whereType<String>().toList(growable: false)
    : const <String>[];

int _asInt(Object? value, int fallback) =>
    value is num ? value.toInt() : fallback;

double _asDouble(Object? value, double fallback) =>
    value is num ? value.toDouble() : fallback;
// dart format on
