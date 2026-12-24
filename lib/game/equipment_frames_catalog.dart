import 'dart:convert';

import 'package:flutter/services.dart';

/// The four presentation frames exported for each Growshop equipment item.
enum EquipmentFrameVariant {
  /// Transparent product artwork used by Growshop product cards.
  shopCard('shop_card'),

  /// Equipment shown while installed and active in the tent.
  tentActive('tent_active'),

  /// Equipment shown while installed but switched off.
  tentOff('tent_off'),

  /// Approved alternate product pose for the tent.
  tentAlt('tent_alt');

  const EquipmentFrameVariant(this.indexKey);

  /// Exact key used by equipment_frames_index.json.
  final String indexKey;
}

/// One transparent WebP frame and its source dimensions.
final class EquipmentFrameAsset {
  /// Creates a frame descriptor.
  const EquipmentFrameAsset({
    required this.assetPath,
    required this.width,
    required this.height,
  });

  /// Flutter asset-bundle path.
  final String assetPath;

  /// Source frame width in pixels.
  final double width;

  /// Source frame height in pixels.
  final double height;
}

/// Index metadata for one catalog product's exported equipment frames.
final class EquipmentFrameItem {
  /// Creates an equipment frame item.
  EquipmentFrameItem({
    required this.productId,
    required this.name,
    required this.isMvp,
    required this.zone,
    required this.anchor,
    required Map<EquipmentFrameVariant, EquipmentFrameAsset> frames,
  }) : frames = Map.unmodifiable(frames);

  /// Stable Growshop catalog product ID.
  final String productId;

  /// Product name captured by the source index.
  final String name;

  /// Whether the source index marks this item as MVP artwork.
  final bool isMvp;

  /// Suggested tent zone from the source index.
  final String zone;

  /// Sprite anchor from the source index.
  final String anchor;

  /// Available, key-safe frames by presentation variant.
  final Map<EquipmentFrameVariant, EquipmentFrameAsset> frames;
}

/// Safe lookup over the read-only equipment frame index.
///
/// Product IDs are joined to the Growshop mapping/catalog; absent or
/// explicitly unkeyed frames return null so callers can keep their fallback.
final class EquipmentFramesCatalog {
  /// Creates an empty fallback catalog.
  const EquipmentFramesCatalog._({
    required this.itemsByProductId,
    required this.sourceSheetCount,
    required this.generatedWebpCount,
  });

  /// Empty catalog used when the optional index cannot be loaded.
  static const empty = EquipmentFramesCatalog._(
    itemsByProductId: {},
    sourceSheetCount: 0,
    generatedWebpCount: 0,
  );

  /// Canonical read-only index path.
  static const assetIndexPath =
      'game_assets/sprites/equipment/equipment_frames_index.json';

  static const Map<EquipmentFrameVariant, List<EquipmentFrameVariant>>
  _fallbackOrder = {
    EquipmentFrameVariant.shopCard: [EquipmentFrameVariant.shopCard],
    EquipmentFrameVariant.tentActive: [
      EquipmentFrameVariant.tentActive,
      EquipmentFrameVariant.tentAlt,
      EquipmentFrameVariant.tentOff,
    ],
    EquipmentFrameVariant.tentOff: [
      EquipmentFrameVariant.tentOff,
      EquipmentFrameVariant.tentActive,
      EquipmentFrameVariant.tentAlt,
    ],
    EquipmentFrameVariant.tentAlt: [
      EquipmentFrameVariant.tentAlt,
      EquipmentFrameVariant.tentActive,
      EquipmentFrameVariant.tentOff,
    ],
  };

  /// Parses the equipment index without changing its source document.
  factory EquipmentFramesCatalog.fromJson(Map<String, Object?> json) {
    final rawItems = json['items'];
    if (rawItems is! List) {
      throw const FormatException(
        'Equipment frame index items must be a list.',
      );
    }

    final blockedFrames = <String>{};
    final rawNotes = json['keyer_notes'];
    if (rawNotes is List) {
      for (final note in rawNotes.whereType<String>()) {
        final separator = note.indexOf(':');
        if (separator <= 0) continue;
        final key = note.substring(0, separator).trim();
        if (key.contains('/')) blockedFrames.add(key);
      }
    }

    final items = <String, EquipmentFrameItem>{};
    for (final rawItem in rawItems) {
      if (rawItem is! Map<String, Object?>) {
        throw const FormatException(
          'Equipment frame index item must be an object.',
        );
      }
      final productId = _requiredText(rawItem, 'product_id');
      final rawFrames = rawItem['frames'];
      if (rawFrames is! Map<String, Object?>) {
        throw FormatException('Frames for $productId must be an object.');
      }

      final frames = <EquipmentFrameVariant, EquipmentFrameAsset>{};
      for (final variant in EquipmentFrameVariant.values) {
        final rawFrame = rawFrames[variant.indexKey];
        if (rawFrame == null ||
            blockedFrames.contains('$productId/${variant.indexKey}')) {
          continue;
        }
        if (rawFrame is! Map<String, Object?>) {
          throw FormatException(
            'Frame ${variant.indexKey} for $productId must be an object.',
          );
        }
        final file = _requiredText(rawFrame, 'file');
        final size = rawFrame['size'];
        if (!file.startsWith('sprites/equipment/frames/') ||
            !file.endsWith('.webp') ||
            size is! List ||
            size.length != 2 ||
            size.any((value) => value is! num || value <= 0)) {
          throw FormatException(
            'Invalid frame path or dimensions for ' +
                '$productId/${variant.indexKey}.',
          );
        }
        frames[variant] = EquipmentFrameAsset(
          assetPath: 'game_assets/$file',
          width: (size[0] as num).toDouble(),
          height: (size[1] as num).toDouble(),
        );
      }

      final name = rawItem['name'];
      final isMvp = rawItem['mvp'];
      final zone = rawItem['zone'];
      final anchor = rawItem['anchor'];
      if (name is! String ||
          isMvp is! bool ||
          zone is! String ||
          anchor is! String) {
        throw FormatException(
          'Invalid metadata for equipment frame item $productId.',
        );
      }
      if (items.containsKey(productId)) {
        throw FormatException(
          'Duplicate equipment frame product ID: $productId.',
        );
      }
      items[productId] = EquipmentFrameItem(
        productId: productId,
        name: name,
        isMvp: isMvp,
        zone: zone,
        anchor: anchor,
        frames: Map.unmodifiable(frames),
      );
    }

    return EquipmentFramesCatalog._(
      itemsByProductId: Map.unmodifiable(items),
      sourceSheetCount: _optionalInt(json['source_sheets']),
      generatedWebpCount: _optionalInt(json['generated_webp_count']),
    );
  }

  /// Loads the index from the supplied bundle, or returns [empty] on absence.
  static Future<EquipmentFramesCatalog> loadFromBundle([
    AssetBundle? bundle,
  ]) async {
    final source = bundle ?? rootBundle;
    try {
      final raw = await source.loadString(assetIndexPath);
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, Object?>) return empty;
      return EquipmentFramesCatalog.fromJson(decoded);
    } on Object {
      return empty;
    }
  }

  /// Indexed equipment items keyed by catalog product ID.
  final Map<String, EquipmentFrameItem> itemsByProductId;

  /// Number of source sheets recorded by the importer.
  final int sourceSheetCount;

  /// Number of exported WebP frames recorded by the importer.
  final int generatedWebpCount;

  /// Number of product entries in the index.
  int get itemCount => itemsByProductId.length;

  /// Returns index metadata for [productId], or null when not indexed.
  EquipmentFrameItem? itemFor(String productId) =>
      itemsByProductId[productId];

  /// Resolves a frame with safe variant fallback, or null when unavailable.
  EquipmentFrameAsset? frameFor(
    String productId,
    EquipmentFrameVariant variant,
  ) {
    final item = itemsByProductId[productId];
    if (item == null) return null;
    for (final candidate in _fallbackOrder[variant]!) {
      final frame = item.frames[candidate];
      if (frame != null) return frame;
    }
    return null;
  }
}

String _requiredText(Map<String, Object?> json, String key) {
  final value = json[key];
  if (value is! String || value.trim().isEmpty) {
    throw FormatException('Missing equipment frame index string: $key.');
  }
  return value;
}

int _optionalInt(Object? value) => value is int && value >= 0 ? value : 0;
