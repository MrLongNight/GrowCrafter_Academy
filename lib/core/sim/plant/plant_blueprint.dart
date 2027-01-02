import 'dart:math' as math;

import 'package:growcrafter_academy/core/random/seeded_rng.dart';

/// Training action applied at a simulation age.
enum PlantTrainingType { topping, lst, defoliation }

/// A deterministic training event, expressed in simulation days.
final class PlantTrainingEvent {
  const PlantTrainingEvent({
    required this.type,
    required this.ageDays,
    this.intensity = 1,
    this.direction = 1,
  });

  final PlantTrainingType type;
  final double ageDays;
  final double intensity;
  final double direction;
}

/// One generated stem segment in plant-local coordinates.
final class PlantBlueprintShoot {
  const PlantBlueprintShoot({
    required this.id,
    required this.parentId,
    required this.order,
    required this.x,
    required this.y,
    required this.z,
    required this.length,
    required this.angleRadians,
    required this.isLeader,
  });

  final String id;
  final String? parentId;
  final int order;
  final double x;
  final double y;
  final double z;
  final double length;
  final double angleRadians;
  final bool isLeader;
}

/// A generated leaf instance attached to a shoot.
final class PlantBlueprintLeaf {
  const PlantBlueprintLeaf({
    required this.id,
    required this.shootId,
    required this.x,
    required this.y,
    required this.z,
    required this.rotation,
    required this.fingerCount,
  });

  final String id;
  final String shootId;
  final double x;
  final double y;
  final double z;
  final double rotation;
  final int fingerCount;
}

/// A generated flower cluster attached to a shoot.
final class PlantBlueprintFlower {
  const PlantBlueprintFlower({
    required this.id,
    required this.shootId,
    required this.x,
    required this.y,
    required this.z,
    required this.scale,
    required this.type,
  });

  final String id;
  final String shootId;
  final double x;
  final double y;
  final double z;
  final double scale;
  final String type;
}

/// Immutable, GPU-independent geometry plan for procedural plant rendering.
final class PlantBlueprint {
  PlantBlueprint._({
    required this.profileId,
    required this.seed,
    required this.ageDays,
    required List<PlantBlueprintShoot> shoots,
    required List<PlantBlueprintLeaf> leaves,
    required List<PlantBlueprintFlower> flowers,
  }) : shoots = List.unmodifiable(shoots),
       leaves = List.unmodifiable(leaves),
       flowers = List.unmodifiable(flowers);

  final String profileId;
  final int seed;
  final double ageDays;
  final List<PlantBlueprintShoot> shoots;
  final List<PlantBlueprintLeaf> leaves;
  final List<PlantBlueprintFlower> flowers;

  /// Builds stable local-space geometry from one v3.1 profile and a seed.
  ///
  /// The profile is a decoded entry from
  /// `plant_3d_profiles_v3_1.json` (the `profiles` array).
  factory PlantBlueprint.generate({
    required Map<String, Object?> profile,
    required int seed,
    required double ageDays,
    List<PlantTrainingEvent> interventions = const [],
  }) {
    if (seed < 0 || !ageDays.isFinite || ageDays < 0) {
      throw ArgumentError('Seed and ageDays must be non-negative.');
    }
    final id = profile['product_id'];
    final archetype = profile['canopy_archetype_3d'];
    final internode = _number(profile, 'internode_length_0_to_1');
    final width = _number(profile, 'leaf_blade_width_0_to_1');
    final branchAngle = _number(profile, 'branch_angle_deg');
    final fingers = profile['leaf_fingers_max'];
    final budType = profile['bud_type'];
    final budDensity = _number(profile, 'bud_density_0_to_1');
    final stretch = _number(profile, 'stretch_factor');
    if (id is! String ||
        id.isEmpty ||
        archetype is! String ||
        archetype.isEmpty ||
        fingers is! int ||
        fingers < 1 ||
        fingers > 15 ||
        budType is! String ||
        budType.isEmpty) {
      throw const FormatException('Invalid plant profile identity or shape.');
    }
    if (seed > 9007199254740991) {
      throw ArgumentError.value(seed, 'seed', 'Must be a safe integer.');
    }
    for (final event in interventions) {
      if (!event.ageDays.isFinite ||
          event.ageDays < 0 ||
          !event.intensity.isFinite ||
          event.intensity < 0 ||
          event.intensity > 1 ||
          !event.direction.isFinite) {
        throw ArgumentError('Invalid plant training event.');
      }
    }

    final rng = SeededRng(seed).fork('plant-blueprint:$id');
    final dwarf = archetype == 'dwarf_auto';
    final broad = archetype == 'broad_indica_bush';
    final tall = archetype == 'tall_sativa_spire';
    final branchCount = dwarf
        ? 3
        : broad
        ? 6
        : tall
        ? 4
        : 5;
    final internodeScale = 0.65 + internode * 0.7;
    final ageProgress = (ageDays / 90).clamp(0, 1).toDouble();
    final nodeCount = (1 + ageDays / (dwarf ? 7 : 6))
        .floor()
        .clamp(1, 16)
        .toInt();
    final topEvent = interventions
        .where(
          (event) =>
              event.type == PlantTrainingType.topping &&
              event.ageDays <= ageDays,
        )
        .fold<double?>(
          null,
          (latest, event) =>
              latest == null || event.ageDays > latest ? event.ageDays : latest,
        );
    final lstEvents =
        interventions
            .where(
              (event) =>
                  event.type == PlantTrainingType.lst &&
                  event.ageDays <= ageDays,
            )
            .toList()
          ..sort((a, b) => a.ageDays.compareTo(b.ageDays));
    final defoliation = interventions
        .where(
          (event) =>
              event.type == PlantTrainingType.defoliation &&
              event.ageDays <= ageDays,
        )
        .fold<double>(
          0,
          (sum, event) => (sum + event.intensity).clamp(0, 1).toDouble(),
        );

    final shoots = <PlantBlueprintShoot>[];
    final leaves = <PlantBlueprintLeaf>[];
    final flowers = <PlantBlueprintFlower>[];
    final leaderTopped = topEvent != null;
    final height = (0.25 + ageProgress * 1.4) * stretch;
    final trunk = PlantBlueprintShoot(
      id: 'trunk',
      parentId: null,
      order: 0,
      x: 0,
      y: height,
      z: 0,
      length: height,
      angleRadians: 0,
      isLeader: true,
    );
    shoots.add(trunk);

    for (var node = 1; node <= nodeCount; node++) {
      final progress = node / nodeCount;
      final y = height * progress;
      final radial = (0.12 + progress * 0.5) * (broad ? 1.15 : 1);
      final leaderVisible = !leaderTopped || progress < 0.72;
      if (leaderVisible) {
        _addLeaf(
          leaves,
          rng,
          'leader-$node',
          trunk.id,
          0,
          y,
          0,
          fingers,
          width,
          defoliation,
        );
      }
      for (var branch = 0; branch < branchCount; branch++) {
        final phase = (branch / branchCount) * math.pi * 2;
        final baseAngle = branchAngle * math.pi / 180;
        final lst = lstEvents.fold<double>(
          0,
          (offset, event) =>
              offset +
              event.direction.sign *
                  event.intensity *
                  (event.ageDays / math.max(1, ageDays)) *
                  0.8,
        );
        final angle = baseAngle + lst;
        final side = node.isEven ? 1.0 : -1.0;
        final x = math.cos(phase) * radial;
        final z = math.sin(phase) * radial;
        final shootId = 'shoot-$node-$branch';
        final length =
            height *
            (0.12 + internodeScale * 0.1) *
            (1 - progress * 0.25) *
            (0.85 + rng.nextDouble() * 0.3);
        shoots.add(
          PlantBlueprintShoot(
            id: shootId,
            parentId: trunk.id,
            order: node,
            x: x,
            y: y + math.sin(angle) * length,
            z: z,
            length: length,
            angleRadians: angle * side,
            isLeader: false,
          ),
        );
        if (progress < 0.88) {
          _addLeaf(
            leaves,
            rng,
            '$shootId-leaf',
            shootId,
            x,
            y,
            z,
            fingers,
            width,
            defoliation,
          );
        }
        if (ageDays >= 45 && progress > 0.35) {
          final scale =
              (0.35 + ageProgress * 0.65) *
              budDensity *
              (0.9 + rng.nextDouble() * 0.2);
          flowers.add(
            PlantBlueprintFlower(
              id: '$shootId-flower',
              shootId: shootId,
              x: x,
              y: y + length * 0.45,
              z: z,
              scale: scale,
              type: budType,
            ),
          );
        }
      }
    }
    if (leaderTopped && ageDays >= topEvent! + 1) {
      for (var branch = 0; branch < 2; branch++) {
        final angle = branch * math.pi;
        final length = height * 0.18;
        shoots.add(
          PlantBlueprintShoot(
            id: 'topping-leader-$branch',
            parentId: trunk.id,
            order: nodeCount + 1,
            x: math.cos(angle) * length,
            y: height * 0.76 + length * 0.2,
            z: math.sin(angle) * length,
            length: length,
            angleRadians: angle,
            isLeader: false,
          ),
        );
      }
    }
    return PlantBlueprint._(
      profileId: id,
      seed: seed,
      ageDays: ageDays,
      shoots: shoots,
      leaves: leaves,
      flowers: flowers,
    );
  }
}

void _addLeaf(
  List<PlantBlueprintLeaf> leaves,
  SeededRng rng,
  String id,
  String shootId,
  double x,
  double y,
  double z,
  int maxFingers,
  double bladeWidth,
  double removedFraction,
) {
  if (rng.nextDouble() < removedFraction) return;
  final count = math
      .max(1, (maxFingers * (0.45 + bladeWidth * 0.55)).round())
      .toInt();
  leaves.add(
    PlantBlueprintLeaf(
      id: id,
      shootId: shootId,
      x: x,
      y: y,
      z: z,
      rotation: rng.nextDouble() * math.pi * 2,
      fingerCount: count,
    ),
  );
}

double _number(Map<String, Object?> profile, String key) {
  final value = profile[key];
  if (value is! num || !value.toDouble().isFinite) {
    throw FormatException('Invalid plant profile field: $key.');
  }
  return value.toDouble();
}
