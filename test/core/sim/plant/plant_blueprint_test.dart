import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/core/sim/plant/plant_blueprint.dart';

void main() {
  const profile = <String, Object?>{
    'product_id': 'seed_t1_01',
    'canopy_archetype_3d': 'dwarf_auto',
    'internode_length_0_to_1': 0.25,
    'leaf_blade_width_0_to_1': 0.71,
    'branch_angle_deg': 45,
    'leaf_fingers_max': 7,
    'bud_type': 'central_cola',
    'bud_density_0_to_1': 0.7,
    'stretch_factor': 1.3,
  };

  test('same profile, seed and age produce identical geometry', () {
    final first = PlantBlueprint.generate(
      profile: profile,
      seed: 17,
      ageDays: 70,
    );
    final second = PlantBlueprint.generate(
      profile: profile,
      seed: 17,
      ageDays: 70,
    );

    expect(first.profileId, 'seed_t1_01');
    expect(
      first.shoots.map((s) => [s.id, s.x, s.y, s.z, s.length]).toList(),
      second.shoots.map((s) => [s.id, s.x, s.y, s.z, s.length]).toList(),
    );
    expect(
      first.leaves.map((l) => [l.id, l.rotation]).toList(),
      second.leaves.map((l) => [l.id, l.rotation]).toList(),
    );
    expect(
      first.flowers.map((f) => [f.id, f.scale]).toList(),
      second.flowers.map((f) => [f.id, f.scale]).toList(),
    );
  });

  test('age increases structural detail and enables flower clusters', () {
    final young = PlantBlueprint.generate(
      profile: profile,
      seed: 4,
      ageDays: 14,
    );
    final mature = PlantBlueprint.generate(
      profile: profile,
      seed: 4,
      ageDays: 70,
    );

    expect(mature.shoots.length, greaterThan(young.shoots.length));
    expect(young.flowers, isEmpty);
    expect(mature.flowers, isNotEmpty);
  });

  test('topping and LST add deterministic branching changes', () {
    final baseline = PlantBlueprint.generate(
      profile: profile,
      seed: 8,
      ageDays: 70,
    );
    final trained = PlantBlueprint.generate(
      profile: profile,
      seed: 8,
      ageDays: 70,
      interventions: const [
        PlantTrainingEvent(type: PlantTrainingType.topping, ageDays: 25),
        PlantTrainingEvent(
          type: PlantTrainingType.lst,
          ageDays: 30,
          intensity: 0.8,
          direction: -1,
        ),
      ],
    );

    expect(trained.shoots.length, greaterThan(baseline.shoots.length));
    expect(
      trained.shoots.map((s) => s.angleRadians).toList(),
      isNot(equals(baseline.shoots.map((s) => s.angleRadians).toList())),
    );
  });

  test('defoliation reduces leaf count without changing shoot topology', () {
    final baseline = PlantBlueprint.generate(
      profile: profile,
      seed: 9,
      ageDays: 70,
    );
    final defoliated = PlantBlueprint.generate(
      profile: profile,
      seed: 9,
      ageDays: 70,
      interventions: const [
        PlantTrainingEvent(
          type: PlantTrainingType.defoliation,
          ageDays: 40,
          intensity: 1,
        ),
      ],
    );

    expect(defoliated.shoots.length, baseline.shoots.length);
    expect(defoliated.leaves.length, lessThan(baseline.leaves.length));
  });

  test('rejects invalid profile values and training events', () {
    expect(
      () => PlantBlueprint.generate(profile: profile, seed: -1, ageDays: 1),
      throwsArgumentError,
    );
    expect(
      () => PlantBlueprint.generate(profile: profile, seed: 1, ageDays: -1),
      throwsArgumentError,
    );
    expect(
      () => PlantBlueprint.generate(
        profile: profile,
        seed: 1,
        ageDays: 10,
        interventions: const [
          PlantTrainingEvent(
            type: PlantTrainingType.lst,
            ageDays: 1,
            intensity: 2,
          ),
        ],
      ),
      throwsArgumentError,
    );
  });

  test('future interventions do not affect the current blueprint', () {
    final baseline = PlantBlueprint.generate(
      profile: profile,
      seed: 23,
      ageDays: 20,
    );
    final withFutureTraining = PlantBlueprint.generate(
      profile: profile,
      seed: 23,
      ageDays: 20,
      interventions: const [
        PlantTrainingEvent(type: PlantTrainingType.topping, ageDays: 21),
        PlantTrainingEvent(type: PlantTrainingType.lst, ageDays: 30),
        PlantTrainingEvent(
          type: PlantTrainingType.defoliation,
          ageDays: 40,
          intensity: 1,
        ),
      ],
    );

    expect(
      withFutureTraining.shoots.map((shoot) => shoot.id),
      baseline.shoots.map((shoot) => shoot.id),
    );
    expect(
      withFutureTraining.leaves.map((leaf) => leaf.id),
      baseline.leaves.map((leaf) => leaf.id),
    );
    expect(
      withFutureTraining.flowers.map((flower) => flower.id),
      baseline.flowers.map((flower) => flower.id),
    );
  });

  test('generated geometry collections are immutable', () {
    final blueprint = PlantBlueprint.generate(
      profile: profile,
      seed: 31,
      ageDays: 70,
    );

    expect(
      () => blueprint.shoots.add(
        const PlantBlueprintShoot(
          id: 'extra',
          parentId: null,
          order: 0,
          x: 0,
          y: 0,
          z: 0,
          length: 0,
          angleRadians: 0,
          isLeader: false,
        ),
      ),
      throwsUnsupportedError,
    );
    expect(
      () => blueprint.leaves.clear(),
      throwsUnsupportedError,
    );
    expect(
      () => blueprint.flowers.clear(),
      throwsUnsupportedError,
    );
  });
}
