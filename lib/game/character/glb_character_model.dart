import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/services.dart';

/// One named mesh primitive decoded from a glTF binary character asset.
class GlbCharacterPrimitive {
  const GlbCharacterPrimitive({
    required this.name,
    required this.positions,
    required this.indices,
    required this.outlineIndices,
    required this.isDefault,
    this.materialName,
  });

  final String name;
  final List<GlbPosition> positions;
  final List<int> indices;
  final List<int> outlineIndices;
  final bool isDefault;
  final String? materialName;

  /// Wardrobe layer inferred from the authored mesh name.
  String? get wardrobeSlot {
    final normalized = name.toLowerCase();
    if (normalized.contains('hair')) return 'hair';
    if (normalized.contains('shoe') || normalized.contains('boot')) {
      return 'shoes';
    }
    if (normalized.contains('pant') || normalized.contains('bottom')) {
      return 'bottom';
    }
    if (normalized.contains('accessory') || normalized.contains('glasses')) {
      return 'accessory';
    }
    if (normalized.contains('badge')) return 'chestBadge';
    if (normalized.contains('print')) return 'shirtPrint';
    if (normalized.contains('shirt') ||
        normalized.contains('hoodie') ||
        normalized.contains('top')) {
      return 'top';
    }
    return null;
  }

  /// Whether this layer matches the selected wardrobe item.
  bool isVisibleFor(Map<String, String> selectedItems) {
    final slot = wardrobeSlot;
    if (slot == null) return true;
    final selected = selectedItems[slot];
    return selected == null
        ? isDefault
        : name.toLowerCase().contains(selected.toLowerCase());
  }
}

/// A decoded glTF position.
class GlbPosition {
  const GlbPosition(this.x, this.y, this.z);

  final double x;
  final double y;
  final double z;
}

/// Small, dependency-free GLB 2.0 reader for the character renderer.
///
/// Unsupported or malformed assets are rejected by [parse], allowing the
/// caller to keep using its in-memory painter rig.
class GlbCharacterModel {
  const GlbCharacterModel({
    required this.primitives,
    required this.animationNames,
  });

  static const String assetPath =
      'game_assets/runtime/characters/modular_humanoid_v1.glb';

  final List<GlbCharacterPrimitive> primitives;
  final Set<String> animationNames;

  bool get isModular => primitives.length > 1;

  static Future<GlbCharacterModel> load({AssetBundle? bundle}) async {
    final data = await (bundle ?? rootBundle).load(assetPath);
    return parse(Uint8List.sublistView(data));
  }

  /// Parses a GLB container and its POSITION/index accessors.
  static GlbCharacterModel parse(Uint8List bytes) {
    if (bytes.length < 20) {
      throw const FormatException('GLB header is truncated.');
    }
    final header = ByteData.view(
      bytes.buffer,
      bytes.offsetInBytes,
      bytes.lengthInBytes,
    );
    if (header.getUint32(0, Endian.little) != 0x46546C67 ||
        header.getUint32(4, Endian.little) != 2) {
      throw const FormatException('Expected a glTF 2.0 binary asset.');
    }
    final declaredLength = header.getUint32(8, Endian.little);
    if (declaredLength > bytes.length || declaredLength < 20) {
      throw const FormatException('GLB declared length is invalid.');
    }

    Map<String, Object?>? document;
    Uint8List? binary;
    var offset = 12;
    while (offset + 8 <= declaredLength) {
      final chunkLength = header.getUint32(offset, Endian.little);
      final chunkType = header.getUint32(offset + 4, Endian.little);
      final chunkStart = offset + 8;
      final chunkEnd = chunkStart + chunkLength;
      if (chunkEnd > declaredLength) {
        throw const FormatException('GLB chunk exceeds the file boundary.');
      }
      if (chunkType == 0x4E4F534A) {
        final jsonText = utf8.decode(bytes.sublist(chunkStart, chunkEnd));
        document = _asMap(jsonDecode(jsonText));
      } else if (chunkType == 0x004E4942) {
        binary = Uint8List.sublistView(bytes, chunkStart, chunkEnd);
      }
      offset = chunkEnd;
    }
    if (document == null || binary == null) {
      throw const FormatException('GLB requires JSON and BIN chunks.');
    }

    final views = _asList(document['bufferViews']);
    final accessors = _asList(document['accessors']);
    final meshes = _asList(document['meshes']);
    final materials = _asList(document['materials']);
    final nodeDefaults = <int, bool>{};
    final nodes = _asList(document['nodes']);
    for (final nodeValue in nodes) {
      final node = _asMap(nodeValue);
      final meshIndex = node['mesh'];
      if (meshIndex is int) {
        final extras = _asMap(node['extras']);
        nodeDefaults[meshIndex] = extras['default'] == true;
      }
    }
    final primitives = <GlbCharacterPrimitive>[];

    for (final meshValue in meshes) {
      final mesh = _asMap(meshValue);
      final meshName = mesh['name'] is String
          ? mesh['name']! as String
          : 'unnamed_mesh';
      final rawPrimitives = _asList(mesh['primitives']);
      for (
        var primitiveIndex = 0;
        primitiveIndex < rawPrimitives.length;
        primitiveIndex++
      ) {
        final primitive = _asMap(rawPrimitives[primitiveIndex]);
        final attributes = _asMap(primitive['attributes']);
        final positionAccessor = attributes['POSITION'];
        if (positionAccessor is! int ||
            positionAccessor < 0 ||
            positionAccessor >= accessors.length) {
          continue;
        }
        final positions = _readPositions(
          _asMap(accessors[positionAccessor]),
          views,
          binary,
        );
        if (positions.isEmpty) continue;
        final rawIndices = primitive['indices'];
        final indices =
            rawIndices is int &&
                rawIndices >= 0 &&
                rawIndices < accessors.length
            ? _readIndices(_asMap(accessors[rawIndices]), views, binary)
            : List<int>.generate(positions.length, (index) => index);
        if (indices.length < 3) continue;

        String? materialName;
        final materialIndex = primitive['material'];
        if (materialIndex is int &&
            materialIndex >= 0 &&
            materialIndex < materials.length) {
          final material = _asMap(materials[materialIndex]);
          if (material['name'] is String) {
            materialName = material['name']! as String;
          }
        }
        final extras = _asMap(mesh['extras']);
        primitives.add(
          GlbCharacterPrimitive(
            name: rawPrimitives.length == 1
                ? meshName
                : '$meshName-$primitiveIndex',
            positions: List.unmodifiable(positions),
            indices: List.unmodifiable(indices),
            outlineIndices: List.unmodifiable(_boundaryEdges(indices)),
            isDefault: extras['default'] == true || nodeDefaults[meshes.indexOf(meshValue)] == true,
            materialName: materialName,
          ),
        );
      }
    }

    final animationNames = <String>{};
    for (final animation in _asList(document['animations'])) {
      final name = _asMap(animation)['name'];
      if (name is String && name.isNotEmpty) animationNames.add(name);
    }
    if (primitives.isEmpty) {
      throw const FormatException('GLB contains no readable mesh primitives.');
    }
    return GlbCharacterModel(
      primitives: List.unmodifiable(primitives),
      animationNames: Set.unmodifiable(animationNames),
    );
  }

  static List<int> _boundaryEdges(List<int> indices) {
    final counts = <(int, int), int>{};
    for (var index = 0; index + 2 < indices.length; index += 3) {
      final triangle = [
        indices[index],
        indices[index + 1],
        indices[index + 2],
      ];
      for (var edgeIndex = 0; edgeIndex < 3; edgeIndex++) {
        final first = triangle[edgeIndex];
        final second = triangle[(edgeIndex + 1) % 3];
        final edge = first < second ? (first, second) : (second, first);
        counts.update(edge, (count) => count + 1, ifAbsent: () => 1);
      }
    }
    return [
      for (final entry in counts.entries)
        if (entry.value == 1) ...[entry.key.$1, entry.key.$2],
    ];
  }

  static List<GlbPosition> _readPositions(
    Map<String, Object?> accessor,
    List<Object?> views,
    Uint8List binary,
  ) {
    if (accessor['componentType'] != 5126 || accessor['type'] != 'VEC3') {
      return const [];
    }
    final count = accessor['count'];
    final viewIndex = accessor['bufferView'];
    if (count is! int ||
        count <= 0 ||
        count > 100000 ||
        viewIndex is! int ||
        viewIndex < 0 ||
        viewIndex >= views.length) {
      return const [];
    }
    final view = _asMap(views[viewIndex]);
    final viewOffset = _asInt(view['byteOffset'], 0);
    final accessorOffset = _asInt(accessor['byteOffset'], 0);
    final stride = _asInt(view['byteStride'], 12);
    if (stride < 12) return const [];
    final data = ByteData.view(
      binary.buffer,
      binary.offsetInBytes,
      binary.lengthInBytes,
    );
    final positions = <GlbPosition>[];
    for (var index = 0; index < count; index++) {
      final start = viewOffset + accessorOffset + index * stride;
      if (start < 0 || start + 12 > binary.length) return const [];
      positions.add(
        GlbPosition(
          data.getFloat32(start, Endian.little),
          data.getFloat32(start + 4, Endian.little),
          data.getFloat32(start + 8, Endian.little),
        ),
      );
    }
    return positions;
  }

  static List<int> _readIndices(
    Map<String, Object?> accessor,
    List<Object?> views,
    Uint8List binary,
  ) {
    final componentType = accessor['componentType'];
    final count = accessor['count'];
    final viewIndex = accessor['bufferView'];
    if (count is! int ||
        count < 3 ||
        count > 300000 ||
        viewIndex is! int ||
        viewIndex < 0 ||
        viewIndex >= views.length ||
        !const [5121, 5123, 5125].contains(componentType)) {
      return const [];
    }
    final view = _asMap(views[viewIndex]);
    final start =
        _asInt(view['byteOffset'], 0) + _asInt(accessor['byteOffset'], 0);
    final bytesPerIndex = componentType == 5121
        ? 1
        : componentType == 5123
        ? 2
        : 4;
    if (start < 0 || start + count * bytesPerIndex > binary.length) {
      return const [];
    }
    final data = ByteData.view(
      binary.buffer,
      binary.offsetInBytes,
      binary.lengthInBytes,
    );
    return List<int>.generate(count, (index) {
      final position = start + index * bytesPerIndex;
      return switch (componentType) {
        5121 => data.getUint8(position),
        5123 => data.getUint16(position, Endian.little),
        _ => data.getUint32(position, Endian.little),
      };
    }, growable: false);
  }

  static Map<String, Object?> _asMap(Object? value) =>
      value is Map<String, Object?>
      ? value
      : value is Map
      ? value.map((key, value) => MapEntry(key.toString(), value))
      : <String, Object?>{};

  static List<Object?> _asList(Object? value) =>
      value is List ? value.cast<Object?>() : const <Object?>[];

  static int _asInt(Object? value, int fallback) =>
      value is int ? value : fallback;
}
