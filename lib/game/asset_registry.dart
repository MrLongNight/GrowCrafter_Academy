import 'dart:convert';

import 'package:flutter/painting.dart';
import 'package:flutter/services.dart';

/// One indexed scene/runtime asset entry from the scene or runtime manifests.
final class AssetManifestEntry {
  /// Creates a runtime asset entry.
  const AssetManifestEntry({
    required this.id,
    required this.file,
    required this.status,
    required this.role,
    required this.sha256,
    this.layer,
    this.blendMode,
    this.anchor,
    this.anchorSource,
    this.anchorApplied,
    this.background,
    this.fps,
    this.playback,
    this.frames,
    this.displayWidthPx,
    this.displayHeightPx,
    this.canvasWidth,
    this.canvasHeight,
    this.visibleWidth,
    this.visibleHeight,
  });

  /// Parses an entry from a decoded JSON object.
  factory AssetManifestEntry.fromJson(Map<String, Object?> json) {
    final file = (json['file'] as String?) ?? '';
    final zoom = _cameraZoom(file);
    final displayWidth = (json['displayWidthPx'] as num?)?.toDouble();
    final displayHeight = (json['displayHeightPx'] as num?)?.toDouble();
    return AssetManifestEntry(
      id: (json['id'] as String?) ?? '',
      file: file,
      status: (json['status'] as String?) ?? 'unknown',
      role: (json['role'] as String?) ?? 'unknown',
      sha256: (json['sha256'] as String?) ?? '',
      layer: json['layer'] as String?,
      blendMode: json['blendMode'] as String?,
      anchor: json['anchor'] as String?,
      anchorSource: json['anchorSource'] as String?,
      anchorApplied: json['anchorApplied'] as String?,
      background: json['background'] as String?,
      fps: (json['fps'] as num?)?.toDouble(),
      playback: json['playback'] as String?,
      frames: (json['frames'] as num?)?.toInt(),
      displayWidthPx: displayWidth == null ? null : displayWidth * zoom,
      displayHeightPx: displayHeight == null ? null : displayHeight * zoom,
      canvasWidth: (json['canvasWidth'] as num?)?.toDouble(),
      canvasHeight: (json['canvasHeight'] as num?)?.toDouble(),
      visibleWidth: (json['visibleWidth'] as num?)?.toDouble(),
      visibleHeight: (json['visibleHeight'] as num?)?.toDouble(),
    );
  }

  /// S01 interior camera zoom: the cleanplate shows a 3 m wall on 705 px,
  /// while manifest sizes use the global 120 px per metre.
  static const double s01InteriorZoom = 705 / 3 / 120;

  /// Only interior sprites are zoomed; street sprites and full layers are not.
  static double _cameraZoom(String file) {
    final isInterior =
        file.contains('/S01_growshop/l2_dynamic/') ||
        file.contains('/S01_growshop/l3_occlusion/');
    return isInterior ? s01InteriorZoom : 1;
  }

  /// Stable manifest identifier.
  final String id;

  /// Flutter bundle asset path (for example `game_assets/runtime/scenes/S01_growshop/...`).
  final String file;

  /// Approval status; non-approved indexed artwork stays unavailable.
  final String status;

  /// Asset role (`scene`, `sprite`, `audio`).
  final String role;

  /// SHA-256 checksum of the bundled runtime file.
  final String sha256;

  /// Canonical scene layer (`l0_behind`, `l1_base`, `l2_dynamic`, ...).
  final String? layer;

  /// Blend mode declared by the scene manifest (`normal`, `screen`, ...).
  final String? blendMode;

  /// Anchor declared for placement (`top_left`, `center`, `bottom_center`).
  final String? anchor;

  /// Anchor requested by the source scene manifest.
  final String? anchorSource;

  /// Anchor recorded by the asset processor.
  final String? anchorApplied;

  /// Runtime alignment derived from the source manifest, not processor default.
  /// Processor provenance remains available through [anchorApplied].
  Alignment get placementAlignment => switch (anchorSource ?? anchor) {
    'top_left' => Alignment.topLeft,
    'top_center' => Alignment.topCenter,
    'center' => Alignment.center,
    'center_left' => Alignment.centerLeft,
    'center_right' => Alignment.centerRight,
    'bottom_center' => Alignment.bottomCenter,
    _ => Alignment.bottomCenter,
  };

  /// Background mode (`opaque`, `transparent`, `black_screen`).
  final String? background;

  /// Optional animation playback rate in frames per second.
  final double? fps;

  /// Optional playback mode (`loop`, `ping_pong`, `once`).
  final String? playback;

  /// Number of frames in this asset or sequence.
  final int? frames;

  /// Optional Schema-2.0 display width in 1920x1080 reference pixels.
  final double? displayWidthPx;

  /// Optional Schema-2.0 display height in 1920x1080 reference pixels.
  final double? displayHeightPx;

  /// Full WebP canvas width in pixels.
  final double? canvasWidth;

  /// Full WebP canvas height in pixels.
  final double? canvasHeight;

  /// Tight visible non-transparent sprite width in pixels.
  final double? visibleWidth;

  /// Tight visible non-transparent sprite height in pixels.
  final double? visibleHeight;

  /// Whether this entry is approved for runtime display.
  bool get isApproved => status == 'approved' && file.isNotEmpty;

  /// Scene identifier extracted from runtime or source scene asset paths.
  String? get sceneId {
    final segments = file.split('/');
    if (segments.length >= 4 &&
        segments[0] == 'game_assets' &&
        ((segments[1] == 'runtime' && segments[2] == 'scenes') ||
            segments[1] == 'scenes')) {
      return segments[segments[1] == 'runtime' ? 3 : 2];
    }
    return null;
  }
}

/// Read-only registry for approved runtime and pending indexed scene assets.
///
/// Provides safe lookup with deterministic missing-asset fallback so scenes
/// whose Gemini artwork has not yet been imported never crash the app.
final class AssetRegistry {
  /// Creates a registry from parsed manifest entries.
  AssetRegistry({
    required this.schemaVersion,
    required List<AssetManifestEntry> entries,
  }) : entries = List.unmodifiable(entries),
       _byFile = {for (final entry in entries) entry.file: entry};

  /// Empty fallback registry used when runtime assets are unavailable.
  static final AssetRegistry empty = AssetRegistry(
    schemaVersion: 3,
    entries: const [],
  );

  /// Parses `game_assets/runtime/manifest.json` JSON text.
  factory AssetRegistry.fromJsonString(String rawJson) {
    final decoded = jsonDecode(rawJson);
    if (decoded is! Map<String, Object?>) {
      throw const FormatException('Asset manifest root must be a JSON object.');
    }
    final schemaVersion = (decoded['schemaVersion'] as num?)?.toInt() ?? 1;
    final rawAssets = decoded['assets'];
    if (rawAssets is! List) {
      throw const FormatException('Asset manifest "assets" must be a list.');
    }
    final parsed = <AssetManifestEntry>[];
    for (final item in rawAssets) {
      if (item is Map<String, Object?>) {
        final entry = AssetManifestEntry.fromJson(item);
        if (entry.file.isNotEmpty) {
          parsed.add(entry);
        }
      }
    }
    return AssetRegistry(schemaVersion: schemaVersion, entries: parsed);
  }

  /// Loads approved runtime assets and indexed S10 artwork awaiting QA.
  static Future<AssetRegistry> loadFromBundle([AssetBundle? bundle]) async {
    final source = bundle ?? rootBundle;
    AssetRegistry runtime;
    try {
      final raw = await source.loadString('game_assets/runtime/manifest.json');
      runtime = AssetRegistry.fromJsonString(raw);
    } on Object {
      runtime = AssetRegistry.empty;
    }

    try {
      final raw = await source.loadString(
        'game_assets/scenes/S10_entsorgung/S10_processed_index.json',
      );
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, Object?> ||
          decoded['scene_id'] != 'S10_entsorgung' ||
          decoded['frames'] is! List) {
        return runtime;
      }
      final pending = <AssetManifestEntry>[];
      for (final item in decoded['frames'] as List) {
        if (item is! Map<String, Object?>) continue;
        final relativeFile = item['file'];
        if (relativeFile is! String || !relativeFile.endsWith('.webp')) {
          continue;
        }
        pending.add(
          AssetManifestEntry(
            id: 's10_${relativeFile.split('/').last}',
            file: 'game_assets/$relativeFile',
            status: 'qa_pending_review',
            role: 'scene',
            sha256: '',
            layer: item['layer'] as String?,
          ),
        );
      }
      return AssetRegistry(
        schemaVersion: runtime.schemaVersion,
        entries: [...runtime.entries, ...pending],
      );
    } on Object {
      return runtime;
    }
  }

  /// Manifest schema version (expected `3`).
  final int schemaVersion;

  /// All registered runtime asset entries.
  final List<AssetManifestEntry> entries;

  final Map<String, AssetManifestEntry> _byFile;

  /// Returns `true` when [assetPath] is registered and approved.
  bool hasApprovedAsset(String assetPath) =>
      _byFile[assetPath]?.isApproved ?? false;

  /// Returns the entry for [assetPath], or `null` if missing.
  AssetManifestEntry? entryForPath(String assetPath) => _byFile[assetPath];

  /// Returns all approved entries belonging to [sceneId].
  List<AssetManifestEntry> entriesForScene(String sceneId) => entries
      .where((entry) => entry.isApproved && entry.sceneId == sceneId)
      .toList(growable: false);

  /// Returns indexed but not yet approved entries belonging to [sceneId].
  List<AssetManifestEntry> pendingEntriesForScene(String sceneId) => entries
      .where((entry) => !entry.isApproved && entry.sceneId == sceneId)
      .toList(growable: false);

  /// Returns all approved entries for [sceneId] in [layer].
  List<AssetManifestEntry> entriesForLayer(String sceneId, String layer) =>
      entries
          .where(
            (entry) =>
                entry.isApproved &&
                entry.sceneId == sceneId &&
                entry.layer == layer,
          )
          .toList(growable: false);

  /// Finds the first approved asset in [sceneId] whose file path ends with
  /// [fileName] (for example `cleanplate_full.webp`), or `null` if absent.
  AssetManifestEntry? findSceneFile(String sceneId, String fileName) {
    for (final entry in entries) {
      if (entry.isApproved &&
          entry.sceneId == sceneId &&
          entry.file.endsWith('/$fileName')) {
        return entry;
      }
    }
    return null;
  }

  /// Returns sorted animation frames in [sceneId] matching [filePrefix]
  /// (for example `shopkeeper_upper_idle_trans_f`).
  List<AssetManifestEntry> findAnimationFrames(
    String sceneId,
    String filePrefix,
  ) {
    final matches = entries
        .where(
          (entry) =>
              entry.isApproved &&
              entry.sceneId == sceneId &&
              entry.file.split('/').last.startsWith(filePrefix),
        )
        .toList();
    matches.sort((a, b) => a.file.compareTo(b.file));
    return List.unmodifiable(matches);
  }
}
