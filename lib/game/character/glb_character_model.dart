// dart format off
import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Welded edge linking two vertex indices to their adjacent triangle indices.
class GlbEdgeAdjacency {
  /// Creates an edge adjacency entry.
  const GlbEdgeAdjacency(this.vA, this.vB, this.triA, this.triB);

  /// First vertex index of the edge.
  final int vA;

  /// Second vertex index of the edge.
  final int vB;

  /// Index of the first incident triangle.
  final int triA;

  /// Index of the second incident triangle, or `-1` for an open boundary edge.
  final int triB;
}

/// One named mesh primitive decoded from a glTF binary character asset.
class GlbCharacterPrimitive {
  const GlbCharacterPrimitive({
    required this.name,
    required this.positions,
    required this.indices,
    required this.outlineIndices,
    required this.isDefault,
    required this.nodeIndex,
    required this.skinIndex,
    required this.jointIndices,
    required this.jointWeights,
    this.edgeAdjacency = const <GlbEdgeAdjacency>[],
    this.weldedVertexIds = const <int>[],
    this.weldedVertexCount = 0,
    this.uvs = const <(double, double)>[],
    this.materialName,
  });

  /// Guaranteed starter outfit defaults when a save/profile has empty slots.
  static const Map<String, String> defaultSlotItems = <String, String>{
    'hair': 'hair_short_messy',
    'top': 'top_tshirt',
    'bottom': 'bottom_jeans',
    'shoes': 'shoes_sneakers',
  };

  final String name;
  final List<GlbPosition> positions;
  final List<int> indices;
  final List<int> outlineIndices;
  final List<GlbEdgeAdjacency> edgeAdjacency;
  final List<int> weldedVertexIds;
  final int weldedVertexCount;
  /// Per-vertex glTF `TEXCOORD_0` UV coordinates, or empty when absent.
  final List<(double, double)> uvs;
  final bool isDefault;
  final int nodeIndex;
  final int? skinIndex;
  final List<List<int>> jointIndices;
  final List<List<double>> jointWeights;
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

  /// Whether this layer matches the selected wardrobe item (with safe starter defaults).
  bool isVisibleFor(Map<String, String> selectedItems) {
    final slot = wardrobeSlot;
    if (slot == null) return true;
    final selected = selectedItems[slot];
    if (selected != null) {
      return _matchesItemId(name, selected);
    }
    if (isDefault) return true;
    final fallback = defaultSlotItems[slot];
    return fallback != null && _matchesItemId(name, fallback);
  }

  static bool _matchesItemId(String meshName, String itemId) {
    final base = meshName.toLowerCase().replaceFirst(RegExp(r'-\d+$'), '');
    final target = itemId.toLowerCase();
    return base == target ||
        base == 'accessory_$target' ||
        base == 'hair_$target';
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
  const GlbCharacterModel._({
    required this.primitives,
    required this.animationNames,
    required List<_GlbNodeData> nodes,
    required List<_GlbSkinData> skins,
    required List<int> parents,
    required Map<String, _GlbAnimationClip> animations,
  }) : _nodes = nodes,
       _skins = skins,
       _parents = parents,
       _animations = animations;

  static const String assetPath =
      'game_assets/runtime/characters/modular_humanoid_v1.glb';

  static final Map<(AssetBundle, String), Future<GlbCharacterModel>> _cache =
      {};

  final List<GlbCharacterPrimitive> primitives;
  final Set<String> animationNames;
  final List<_GlbNodeData> _nodes;
  final List<_GlbSkinData> _skins;
  final List<int> _parents;
  final Map<String, _GlbAnimationClip> _animations;

  bool get isModular => primitives.length > 1;
  bool get hasSkin => _skins.isNotEmpty;

  /// Loads the bundled model once per [bundle]; failed loads are not cached.
  static Future<GlbCharacterModel> load({AssetBundle? bundle}) {
    final source = bundle ?? rootBundle;
    final key = (source, assetPath);
    final cached = _cache[key];
    if (cached != null) return cached;
    final pending = Future<ByteData>.sync(() => source.load(assetPath))
        .then((data) => parse(Uint8List.sublistView(data)));
    _cache[key] = pending;
    unawaited(
      pending.then<void>(
        (model) {
          // A completed future stays bound to the zone that created it (for
          // example a finished widget test), so keep a zone-free one instead.
          if (identical(_cache[key], pending)) {
            _cache[key] = SynchronousFuture<GlbCharacterModel>(model);
          }
        },
        onError: (Object _) {
          // The caller receives the error through the returned future.
          if (identical(_cache[key], pending)) {
            unawaited(_cache.remove(key));
          }
        },
      ),
    );
    return pending;
  }

  /// Drops all cached models.
  @visibleForTesting
  static void clearCacheForTesting() => _cache.clear();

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
    final parents = List<int>.filled(nodes.length, -1);
    final nodeData = <_GlbNodeData>[];
    for (var nodeIndex = 0; nodeIndex < nodes.length; nodeIndex++) {
      final node = _asMap(nodes[nodeIndex]);
      final translation = _numberList(node['translation'], const [0, 0, 0]);
      final rotation = _numberList(node['rotation'], const [0, 0, 0, 1]);
      final scale = _numberList(node['scale'], const [1, 1, 1]);
      final rawMatrix = node['matrix'];
      final matrix = rawMatrix is List && rawMatrix.length == 16
          ? _numberList(rawMatrix, const [])
          : null;
      nodeData.add(_GlbNodeData(
        name: node['name'] is String ? node['name']! as String : '',
        translation: translation,
        rotation: rotation,
        scale: scale,
        matrix: matrix,
      ));
      for (final child in _asList(node['children'])) {
        if (child is int && child >= 0 && child < nodes.length) {
          parents[child] = nodeIndex;
        }
      }
    }
    final skins = <_GlbSkinData>[];
    for (final skinValue in _asList(document['skins'])) {
      final skin = _asMap(skinValue);
      final joints = _asList(skin['joints']).whereType<int>().toList();
      final inverseIndex = skin['inverseBindMatrices'];
      final inverseBind = inverseIndex is int &&
              inverseIndex >= 0 &&
              inverseIndex < accessors.length
          ? _readVectors(_asMap(accessors[inverseIndex]), 16, views, binary)
          : <List<double>>[];
      skins.add(_GlbSkinData(joints, inverseBind));
    }
    final meshNodes = <int, int>{};
    for (var nodeIndex = 0; nodeIndex < nodes.length; nodeIndex++) {
      final node = _asMap(nodes[nodeIndex]);
      final meshIndex = node['mesh'];
      if (meshIndex is int) meshNodes[meshIndex] = nodeIndex;
      if (meshIndex is int) {
        final extras = _asMap(node['extras']);
        nodeDefaults[meshIndex] = extras['default'] == true;
      }
    }
    final primitives = <GlbCharacterPrimitive>[];

    for (var meshIndex = 0; meshIndex < meshes.length; meshIndex++) {
      final meshValue = meshes[meshIndex];
      final mesh = _asMap(meshValue);
      final nodeIndex = meshNodes[meshIndex] ?? -1;
      final node = nodeIndex >= 0 ? _asMap(nodes[nodeIndex]) : const <String, Object?>{};
      final skinValue = node['skin'];
      final skinIndex = skinValue is int ? skinValue : null;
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
        final jointsIndex = attributes['JOINTS_0'];
        final weightsIndex = attributes['WEIGHTS_0'];
        final uvIndex = attributes['TEXCOORD_0'];
        final jointIndices = jointsIndex is int && jointsIndex >= 0 && jointsIndex < accessors.length
            ? _readJoints(_asMap(accessors[jointsIndex]), views, binary)
            : const <List<int>>[];
        final jointWeights = weightsIndex is int && weightsIndex >= 0 && weightsIndex < accessors.length
            ? _readWeights(_asMap(accessors[weightsIndex]), views, binary)
            : const <List<double>>[];
        final rawUvs = uvIndex is int && uvIndex >= 0 && uvIndex < accessors.length
            ? _readVectors(_asMap(accessors[uvIndex]), 2, views, binary)
            : const <List<double>>[];
        final uvs = rawUvs.length == positions.length
            ? List<(double, double)>.unmodifiable([
                for (final row in rawUvs) (row[0], row[1]),
              ])
            : const <(double, double)>[];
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
        final welded = _weldVertices(positions);
        primitives.add(
          GlbCharacterPrimitive(
            name: rawPrimitives.length == 1
                ? meshName
                : '$meshName-$primitiveIndex',
            positions: List.unmodifiable(positions),
            indices: List.unmodifiable(indices),
            outlineIndices: List.unmodifiable(_boundaryEdges(positions, indices)),
            edgeAdjacency: List.unmodifiable(_edgeAdjacency(positions, indices)),
            weldedVertexIds: List.unmodifiable(welded.$1),
            weldedVertexCount: welded.$2,
            uvs: uvs,
            isDefault: extras['default'] == true || nodeDefaults[meshIndex] == true,
            nodeIndex: nodeIndex,
            skinIndex: skinIndex,
            jointIndices: List.unmodifiable(jointIndices),
            jointWeights: List.unmodifiable(jointWeights),
            materialName: materialName,
          ),
        );
      }
    }

    final animations = _readAnimations(
      _asList(document['animations']),
      accessors,
      views,
      binary,
    );
    final animationNames = animations.keys.toSet();
    if (primitives.isEmpty) {
      throw const FormatException('GLB contains no readable mesh primitives.');
    }
    return GlbCharacterModel._(
      primitives: List.unmodifiable(primitives),
      animationNames: Set.unmodifiable(animationNames),
      nodes: List.unmodifiable(nodeData),
      skins: List.unmodifiable(skins),
      parents: List.unmodifiable(parents),
      animations: Map.unmodifiable(animations),
    );
  }

  /// Applies the selected glTF animation clip and skin to mesh vertices.
  List<GlbPosition> posePositions(
    GlbCharacterPrimitive primitive,
    String action,
    double phase,
  ) {
    final skinIndex = primitive.skinIndex;
    if (skinIndex == null || skinIndex < 0 || skinIndex >= _skins.length ||
        primitive.jointIndices.length != primitive.positions.length ||
        primitive.jointWeights.length != primitive.positions.length) {
      return primitive.positions;
    }
    final skin = _skins[skinIndex];
    final localTranslations = <List<double>>[
      for (final node in _nodes) List<double>.of(node.translation),
    ];
    final localRotations = <List<double>>[
      for (final node in _nodes) List<double>.of(node.rotation),
    ];
    final localScales = <List<double>>[
      for (final node in _nodes) List<double>.of(node.scale),
    ];
    final animatedNodes = <int>{};
    final clip = _animations[action] ?? _animations['idle'];
    if (clip != null && clip.tracks.isNotEmpty) {
      final safePhase = phase.isFinite ? (phase % 1 + 1) % 1 : 0.0;
      final time = clip.start + (clip.end - clip.start) * safePhase;
      for (final track in clip.tracks) {
        if (track.nodeIndex < 0 || track.nodeIndex >= _nodes.length) continue;
        final value = track.sample(time);
        switch (track.path) {
          case 'translation':
            if (value.length == 3) {
              localTranslations[track.nodeIndex] = value;
              animatedNodes.add(track.nodeIndex);
            }
            break;
          case 'rotation':
            if (value.length == 4) {
              localRotations[track.nodeIndex] = value;
              animatedNodes.add(track.nodeIndex);
            }
            break;
          case 'scale':
            if (value.length == 3) {
              localScales[track.nodeIndex] = value;
              animatedNodes.add(track.nodeIndex);
            }
            break;
        }
      }
    } else {
      final safePhase = phase.isFinite ? phase : 0.0;
      for (var index = 0; index < _nodes.length; index++) {
        final angle = _actionBoneAngle(
          _nodes[index].name.toLowerCase(),
          action,
          safePhase,
        );
        if (angle != 0) {
          localRotations[index] = _multiplyQuaternion(
            localRotations[index],
            [0, math.sin(angle / 2), 0, math.cos(angle / 2)],
          );
        }
      }
    }
    final globals = List<List<double>?>.filled(_nodes.length, null);
    List<double> globalMatrix(int index) {
      final cached = globals[index];
      if (cached != null) return cached;
      final node = _nodes[index];
      final local = node.matrix != null && !animatedNodes.contains(index)
          ? List<double>.of(node.matrix!)
          : _composeMatrix(
              localTranslations[index],
              localRotations[index],
              localScales[index],
            );
      final parent = _parents[index];
      final result = parent >= 0
          ? _multiplyMatrix(globalMatrix(parent), local)
          : local;
      globals[index] = result;
      return result;
    }
    for (var index = 0; index < _nodes.length; index++) {
      globalMatrix(index);
    }
    final meshGlobal = primitive.nodeIndex >= 0 &&
            primitive.nodeIndex < globals.length
        ? globals[primitive.nodeIndex]!
        : _identityMatrix();
    final inverseMeshGlobal = _inverseMatrix(meshGlobal) ?? _identityMatrix();
    final jointMatrices = <List<double>>[];
    for (var index = 0; index < skin.joints.length; index++) {
      final joint = skin.joints[index];
      if (joint < 0 || joint >= globals.length) {
        jointMatrices.add(_identityMatrix());
      } else {
        final inverseBind = index < skin.inverseBindMatrices.length
            ? skin.inverseBindMatrices[index]
            : _identityMatrix();
        final meshLocalJoint = _multiplyMatrix(
          inverseMeshGlobal,
          _multiplyMatrix(globals[joint]!, inverseBind),
        );
        jointMatrices.add(meshLocalJoint);
      }
    }
    final posed = <GlbPosition>[];
    for (var vertex = 0; vertex < primitive.positions.length; vertex++) {
      final point = primitive.positions[vertex];
      final joints = primitive.jointIndices[vertex];
      final weights = primitive.jointWeights[vertex];
      var x = 0.0, y = 0.0, z = 0.0, total = 0.0;
      for (var influence = 0; influence < joints.length && influence < weights.length; influence++) {
        final joint = joints[influence], weight = weights[influence];
        if (joint < 0 || joint >= jointMatrices.length || weight <= 0) continue;
        final transformed = _transformMatrixPoint(jointMatrices[joint], point);
        x += transformed.x * weight;
        y += transformed.y * weight;
        z += transformed.z * weight;
        total += weight;
      }
      posed.add(total <= 0 ? point : GlbPosition(x / total, y / total, z / total));
    }
    return posed;
  }

  static Map<String, _GlbAnimationClip> _readAnimations(
    List<Object?> values,
    List<Object?> accessors,
    List<Object?> views,
    Uint8List binary,
  ) {
    final clips = <String, _GlbAnimationClip>{};
    for (final animationValue in values) {
      final animation = _asMap(animationValue);
      final name = animation['name'];
      if (name is! String || name.isEmpty) continue;
      final samplers = _asList(animation['samplers']);
      final tracks = <_GlbAnimationTrack>[];
      for (final channelValue in _asList(animation['channels'])) {
        final channel = _asMap(channelValue);
        final target = _asMap(channel['target']);
        final samplerIndex = channel['sampler'];
        final nodeIndex = target['node'];
        final path = target['path'];
        if (samplerIndex is! int ||
            samplerIndex < 0 ||
            samplerIndex >= samplers.length ||
            nodeIndex is! int ||
            path is! String) {
          continue;
        }
        final sampler = _asMap(samplers[samplerIndex]);
        final inputIndex = sampler['input'];
        final outputIndex = sampler['output'];
        if (inputIndex is! int ||
            outputIndex is! int ||
            inputIndex < 0 ||
            outputIndex < 0 ||
            inputIndex >= accessors.length ||
            outputIndex >= accessors.length) {
          continue;
        }
        final times = _readVectors(
          _asMap(accessors[inputIndex]),
          1,
          views,
          binary,
        ).map((row) => row.first).toList(growable: false);
        final componentCount = path == 'rotation' ? 4 : 3;
        final keyValues = _readVectors(
          _asMap(accessors[outputIndex]),
          componentCount,
          views,
          binary,
        );
        if (times.isEmpty || keyValues.isEmpty) continue;
        tracks.add(_GlbAnimationTrack(
          nodeIndex: nodeIndex,
          path: path,
          times: times,
          values: keyValues,
          interpolation: sampler['interpolation'] is String
              ? sampler['interpolation']! as String
              : 'LINEAR',
        ));
      }
      if (tracks.isNotEmpty) {
        clips[name] = _GlbAnimationClip(name, List.unmodifiable(tracks));
      }
    }
    return clips;
  }

  static double _actionBoneAngle(String bone, String action, double phase) {
    final left = bone.contains('left');
    final arm = bone.contains('arm') || bone.contains('shoulder');
    final leg = bone.contains('leg') || bone.contains('foot');
    final cycle = math.sin(phase * math.pi * 2);
    if (action == 'walk' || action == 'run') {
      final stride = action == 'run' ? 0.58 : 0.32;
      final swing = action == 'run' ? 0.38 : 0.20;
      if (leg) return cycle * stride * (left ? 1 : -1);
      if (arm) return cycle * swing * (left ? -1 : 1);
    }
    if (action == 'wave' && bone.contains('rightarm')) return -1.05 + cycle * 0.18;
    if (action == 'wave' && bone.contains('rightforearm')) return -0.55 + cycle * 0.32;
    if (action == 'inspect' && bone.contains('rightarm')) return -0.42;
    if (action == 'inspect' && bone.contains('rightforearm')) return -0.32;
    if (action == 'water_plant' && bone.contains('rightarm')) return 0.50 + cycle * 0.08;
    if (action == 'water_plant' && bone.contains('rightforearm')) return 0.40 + cycle * 0.12;
    if (action == 'harvest' && bone.contains('rightarm')) return 0.72 + cycle * 0.08;
    if (action == 'harvest' && bone.contains('leftarm')) return -0.30;
    if (action == 'celebrate' && arm) return left ? 0.95 : -0.95;
    return 0;
  }

  /// Returns geometric boundary edges, welding duplicated GLTF vertices.
  ///
  /// Position quantization absorbs tiny exporter precision differences while
  /// preserving the original vertex indices required by the painter.
  static List<int> _boundaryEdges(
    List<GlbPosition> positions,
    List<int> indices,
  ) {
    (int, int, int) positionKey(int index) {
      final point = positions[index];
      const precision = 100000;
      return (
        (point.x * precision).round(),
        (point.y * precision).round(),
        (point.z * precision).round(),
      );
    }

    final counts = <((int, int, int), (int, int, int)), int>{};
    final representatives =
        <((int, int, int), (int, int, int)), (int, int)>{};
    for (var index = 0; index + 2 < indices.length; index += 3) {
      final triangle = [
        indices[index],
        indices[index + 1],
        indices[index + 2],
      ];
      if (triangle.any((vertex) => vertex < 0 || vertex >= positions.length)) {
        continue;
      }
      for (var edgeIndex = 0; edgeIndex < 3; edgeIndex++) {
        final first = triangle[edgeIndex];
        final second = triangle[(edgeIndex + 1) % 3];
        final firstKey = positionKey(first);
        final secondKey = positionKey(second);
        final edge = _comparePositionKeys(firstKey, secondKey) <= 0
            ? (firstKey, secondKey)
            : (secondKey, firstKey);
        counts.update(edge, (count) => count + 1, ifAbsent: () => 1);
        representatives.putIfAbsent(edge, () => (first, second));
      }
    }
    return [
      for (final entry in counts.entries)
        if (entry.value == 1) ...[
          representatives[entry.key]!.$1,
          representatives[entry.key]!.$2,
        ],
    ];
  }

  /// Builds welded geometric edge-to-triangle adjacency for silhouette outlines.
  static List<GlbEdgeAdjacency> _edgeAdjacency(
    List<GlbPosition> positions,
    List<int> indices,
  ) {
    (int, int, int) positionKey(int index) {
      final point = positions[index];
      const precision = 10000;
      return (
        (point.x * precision).round(),
        (point.y * precision).round(),
        (point.z * precision).round(),
      );
    }

    final edges = <((int, int, int), (int, int, int)), (int, int, int, int)>{};
    final triCount = indices.length ~/ 3;
    for (var tri = 0; tri < triCount; tri++) {
      final base = tri * 3;
      final t0 = indices[base];
      final t1 = indices[base + 1];
      final t2 = indices[base + 2];
      if (t0 < 0 ||
          t0 >= positions.length ||
          t1 < 0 ||
          t1 >= positions.length ||
          t2 < 0 ||
          t2 >= positions.length) {
        continue;
      }
      final verts = [t0, t1, t2];
      for (var e = 0; e < 3; e++) {
        final first = verts[e];
        final second = verts[(e + 1) % 3];
        final firstKey = positionKey(first);
        final secondKey = positionKey(second);
        final key = _comparePositionKeys(firstKey, secondKey) <= 0
            ? (firstKey, secondKey)
            : (secondKey, firstKey);
        final existing = edges[key];
        if (existing == null) {
          edges[key] = (first, second, tri, -1);
        } else if (existing.$4 == -1) {
          edges[key] = (existing.$1, existing.$2, existing.$3, tri);
        }
      }
    }
    return [
      for (final entry in edges.values)
        GlbEdgeAdjacency(entry.$1, entry.$2, entry.$3, entry.$4),
    ];
  }

  /// Groups coincident vertices by quantized position for smooth cel normals.
  static (List<int>, int) _weldVertices(List<GlbPosition> positions) {
    const precision = 10000;
    final idsByKey = <(int, int, int), int>{};
    final welded = List<int>.filled(positions.length, 0);
    for (var index = 0; index < positions.length; index++) {
      final point = positions[index];
      final key = (
        (point.x * precision).round(),
        (point.y * precision).round(),
        (point.z * precision).round(),
      );
      welded[index] = idsByKey.putIfAbsent(key, () => idsByKey.length);
    }
    return (welded, idsByKey.length);
  }

  static int _comparePositionKeys(
    (int, int, int) first,
    (int, int, int) second,
  ) {
    final x = first.$1.compareTo(second.$1);
    if (x != 0) return x;
    final y = first.$2.compareTo(second.$2);
    return y != 0 ? y : first.$3.compareTo(second.$3);
  }

  /// Test seam for the GLB outline topology without requiring an asset load.
  @visibleForTesting
  static List<int> boundaryEdgesForTesting(
    List<GlbPosition> positions,
    List<int> indices,
  ) => _boundaryEdges(positions, indices);

  /// Test seam for vertex welding used by smooth Ligne-Claire cel shading.
  @visibleForTesting
  static (List<int>, int) weldVerticesForTesting(List<GlbPosition> positions) =>
      _weldVertices(positions);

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

  static List<double> _numberList(Object? value, List<double> fallback) =>
      value is List ? value.map((item) => (item as num).toDouble()).toList() : List<double>.of(fallback);

  static List<List<double>> _readVectors(
    Map<String, Object?> accessor,
    int components,
    List<Object?> views,
    Uint8List binary,
  ) {
    final expectedType = switch (components) {
      1 => 'SCALAR',
      2 => 'VEC2',
      3 => 'VEC3',
      4 => 'VEC4',
      16 => 'MAT4',
      _ => '',
    };
    if (accessor['componentType'] != 5126 ||
        accessor['type'] != expectedType) {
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
    final startOffset = _asInt(view['byteOffset'], 0) +
        _asInt(accessor['byteOffset'], 0);
    final stride = _asInt(view['byteStride'], components * 4);
    if (stride < components * 4) return const [];
    final data = ByteData.view(
      binary.buffer,
      binary.offsetInBytes,
      binary.lengthInBytes,
    );
    final rows = <List<double>>[];
    for (var row = 0; row < count; row++) {
      final start = startOffset + row * stride;
      if (start < 0 || start + components * 4 > binary.length) {
        return const [];
      }
      rows.add(List<double>.generate(
        components,
        (column) => data.getFloat32(
          start + column * 4,
          Endian.little,
        ),
        growable: false,
      ));
    }
    return rows;
  }

  static List<List<int>> _readJoints(Map<String, Object?> accessor, List<Object?> views, Uint8List binary) {
    final type = accessor['componentType'];
    if (type != 5121 && type != 5123) return const [];
    return _readUnsignedVectors(accessor, 4, views, binary)
        .map((row) => row.map((value) => value.toInt()).toList()).toList();
  }

  static List<List<double>> _readWeights(Map<String, Object?> accessor, List<Object?> views, Uint8List binary) {
    if (accessor['componentType'] == 5126) return _readVectors(accessor, 4, views, binary);
    final type = accessor['componentType'];
    final maximum = type == 5121 ? 255.0 : type == 5123 ? 65535.0 : 0.0;
    if (maximum == 0) return const [];
    return _readUnsignedVectors(accessor, 4, views, binary)
        .map((row) => row.map((value) => value / maximum).toList()).toList();
  }

  static List<List<double>> _readUnsignedVectors(Map<String, Object?> accessor, int components, List<Object?> views, Uint8List binary) {
    final type = accessor['componentType'];
    final bytes = type == 5121 ? 1 : type == 5123 ? 2 : 0;
    final count = accessor['count'], viewIndex = accessor['bufferView'];
    if (bytes == 0 || count is! int || viewIndex is! int || viewIndex < 0 || viewIndex >= views.length) return const [];
    final view = _asMap(views[viewIndex]);
    final start = _asInt(view['byteOffset'], 0) + _asInt(accessor['byteOffset'], 0);
    final stride = _asInt(view['byteStride'], components * bytes);
    final data = ByteData.view(binary.buffer, binary.offsetInBytes, binary.lengthInBytes);
    final result = <List<double>>[];
    for (var row = 0; row < count; row++) {
      final offset = start + row * stride;
      if (offset < 0 || offset + components * bytes > binary.length) return const [];
      result.add(List<double>.generate(components, (column) {
        final position = offset + column * bytes;
        return type == 5121 ? data.getUint8(position).toDouble() : data.getUint16(position, Endian.little).toDouble();
      }));
    }
    return result;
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

class _GlbNodeData {
  const _GlbNodeData({
    required this.name,
    required this.translation,
    required this.rotation,
    required this.scale,
    this.matrix,
  });
  final String name;
  final List<double> translation;
  final List<double> rotation;
  final List<double> scale;
  final List<double>? matrix;
}

class _GlbSkinData {
  const _GlbSkinData(this.joints, this.inverseBindMatrices);
  final List<int> joints;
  final List<List<double>> inverseBindMatrices;
}

List<double> _identityMatrix() => [1,0,0,0, 0,1,0,0, 0,0,1,0, 0,0,0,1];

List<double> _composeMatrix(List<double> t, List<double> q, List<double> s) {
  final x=q[0], y=q[1], z=q[2], w=q[3];
  final xx=x*x, yy=y*y, zz=z*z, xy=x*y, xz=x*z, yz=y*z, wx=w*x, wy=w*y, wz=w*z;
  return [
    (1-2*(yy+zz))*s[0], (2*(xy+wz))*s[0], (2*(xz-wy))*s[0], 0,
    (2*(xy-wz))*s[1], (1-2*(xx+zz))*s[1], (2*(yz+wx))*s[1], 0,
    (2*(xz+wy))*s[2], (2*(yz-wx))*s[2], (1-2*(xx+yy))*s[2], 0,
    t[0],t[1],t[2],1,
  ];
}

List<double> _multiplyMatrix(List<double> a, List<double> b) {
  final result=List<double>.filled(16,0);
  for(var c=0;c<4;c++){for(var r=0;r<4;r++){for(var k=0;k<4;k++){result[c*4+r]+=a[k*4+r]*b[c*4+k];}}}
  return result;
}

List<double>? _inverseMatrix(List<double> matrix) {
  if (matrix.length != 16) return null;
  final rows = List<List<double>>.generate(
    4,
    (row) => [
      for (var column = 0; column < 4; column++)
        matrix[column * 4 + row],
      for (var column = 0; column < 4; column++)
        row == column ? 1.0 : 0.0,
    ],
  );
  for (var pivot = 0; pivot < 4; pivot++) {
    var best = pivot;
    for (var row = pivot + 1; row < 4; row++) {
      if (rows[row][pivot].abs() > rows[best][pivot].abs()) {
        best = row;
      }
    }
    if (rows[best][pivot].abs() < 1e-12) return null;
    final swap = rows[pivot];
    rows[pivot] = rows[best];
    rows[best] = swap;
    final divisor = rows[pivot][pivot];
    for (var column = 0; column < 8; column++) {
      rows[pivot][column] /= divisor;
    }
    for (var row = 0; row < 4; row++) {
      if (row == pivot) continue;
      final factor = rows[row][pivot];
      for (var column = 0; column < 8; column++) {
        rows[row][column] -= factor * rows[pivot][column];
      }
    }
  }
  return [
    for (var column = 0; column < 4; column++)
      for (var row = 0; row < 4; row++)
        rows[row][column + 4],
  ];
}

List<double> _multiplyQuaternion(List<double> a, List<double> b) => [
  a[3]*b[0]+a[0]*b[3]+a[1]*b[2]-a[2]*b[1],
  a[3]*b[1]-a[0]*b[2]+a[1]*b[3]+a[2]*b[0],
  a[3]*b[2]+a[0]*b[1]-a[1]*b[0]+a[2]*b[3],
  a[3]*b[3]-a[0]*b[0]-a[1]*b[1]-a[2]*b[2],
];

GlbPosition _transformMatrixPoint(List<double> m, GlbPosition p) {
  final x=m[0]*p.x+m[4]*p.y+m[8]*p.z+m[12];
  final y=m[1]*p.x+m[5]*p.y+m[9]*p.z+m[13];
  final z=m[2]*p.x+m[6]*p.y+m[10]*p.z+m[14];
  final w=m[3]*p.x+m[7]*p.y+m[11]*p.z+m[15];
  return w==0 || w==1 ? GlbPosition(x,y,z) : GlbPosition(x/w,y/w,z/w);
}
// dart format on

class _GlbAnimationTrack {
  const _GlbAnimationTrack({
    required this.nodeIndex,
    required this.path,
    required this.times,
    required this.values,
    required this.interpolation,
  });

  final int nodeIndex;
  final String path;
  final List<double> times;
  final List<List<double>> values;
  final String interpolation;

  List<double> sample(double time) {
    if (times.isEmpty || values.isEmpty) return const [];
    if (time <= times.first) return _keyValue(0);
    if (time >= times.last) return _keyValue(times.length - 1);
    var upper = 1;
    while (upper < times.length && times[upper] < time) {
      upper++;
    }
    final lower = upper - 1;
    if (interpolation == 'STEP') return _keyValue(lower);
    final span = times[upper] - times[lower];
    final amount = span <= 0 ? 0.0 : (time - times[lower]) / span;
    final a = _keyValue(lower);
    final b = _keyValue(upper);
    List<double> result;
    if (interpolation == 'CUBICSPLINE' && values.length >= times.length * 3) {
      final outTangent = values[lower * 3 + 2];
      final inTangent = values[upper * 3];
      final t2 = amount * amount;
      final t3 = t2 * amount;
      final h00 = 2 * t3 - 3 * t2 + 1;
      final h10 = t3 - 2 * t2 + amount;
      final h01 = -2 * t3 + 3 * t2;
      final h11 = t3 - t2;
      result = List<double>.generate(
        a.length,
        (index) =>
            h00 * a[index] +
            h10 * span * outTangent[index] +
            h01 * b[index] +
            h11 * span * inTangent[index],
      );
    } else if (path == 'rotation' && a.length == 4 && b.length == 4) {
      var dot = 0.0;
      for (var index = 0; index < 4; index++) {
        dot += a[index] * b[index];
      }
      final sign = dot < 0 ? -1.0 : 1.0;
      result = List<double>.generate(
        4,
        (index) => a[index] + (b[index] * sign - a[index]) * amount,
      );
    } else {
      result = List<double>.generate(
        a.length,
        (index) => a[index] + (b[index] - a[index]) * amount,
      );
    }
    if (path == 'rotation' && result.length == 4) {
      final magnitude = math.sqrt(
        result.fold<double>(0, (sum, value) => sum + value * value),
      );
      return magnitude <= 0
          ? const [0, 0, 0, 1]
          : result.map((value) => value / magnitude).toList();
    }
    return result;
  }

  List<double> _keyValue(int index) {
    if (interpolation == 'CUBICSPLINE' && values.length >= times.length * 3) {
      return values[index * 3 + 1];
    }
    return values[index];
  }
}

class _GlbAnimationClip {
  const _GlbAnimationClip(this.name, this.tracks);

  final String name;
  final List<_GlbAnimationTrack> tracks;

  double get start =>
      tracks.map((track) => track.times.first).reduce((a, b) => a < b ? a : b);

  double get end =>
      tracks.map((track) => track.times.last).reduce((a, b) => a > b ? a : b);
}
