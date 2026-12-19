import 'dart:convert';

import 'package:flutter/painting.dart';
import 'package:flutter/services.dart';

/// One approved runtime asset entry from `game_assets/runtime/manifest.json` (schema v3).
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
  });

  /// Parses an entry from a decoded JSON object.
  factory AssetManifestEntry.fromJson(Map<String, Object?> json) =>
      AssetManifestEntry(
        id: (json['id'] as String?) ?? '',
        file: (json['file'] as String?) ?? '',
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
      );

  /// Stable manifest identifier.
  final String id;

  /// Flutter bundle asset path (for example `game_assets/runtime/scenes/S01_growshop/...`).
  final String file;

  /// Approval status (`approved` or `stale`).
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
  /// [anchorApplied] remains processor provenance and is never silently rewritten.
  Alignment get placementAlignment => switch (anchorSource ?? anchor) {
    'top_left' => Alignment.topLeft,
    'center' => Alignment.center,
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

  /// Whether this entry is approved for runtime display.
  bool get isApproved => status == 'approved' && file.isNotEmpty;

  /// Scene identifier extracted from `game_assets/runtime/scenes/<sceneId>/...`, if any.
  String? get sceneId {
    final segments = file.split('/');
    if (segments.length >= 4 &&
        segments[0] == 'game_assets' &&
        segments[1] == 'runtime' &&
        segments[2] == 'scenes') {
      return segments[3];
    }
    return null;
  }
}

/// Read-only runtime registry backed by `game_assets/runtime/manifest.json` (`M9.2`).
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

  /// Empty fallback registry used when `game_assets/runtime/manifest.json` is absent.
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

  /// Loads `game_assets/runtime/manifest.json` from [bundle], falling back to [empty].
  static Future<AssetRegistry> loadFromBundle([AssetBundle? bundle]) async {
    final source = bundle ?? rootBundle;
    try {
      final raw = await source.loadString('game_assets/runtime/manifest.json');
      return AssetRegistry.fromJsonString(raw);
    } on Object {
      return AssetRegistry.empty;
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
