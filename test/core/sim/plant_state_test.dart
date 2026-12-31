import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/core/sim/plant_state.dart';

void main() {
  PlantState createPlant() => PlantState(
    id: 'plant-1',
    strainId: 'strain-1',
    phenotype: {'heightFactor': 1.05},
    stage: PlantStage.seedling,
    ageSimSeconds: 3600,
    size: 2.5,
    moisture: 60,
    nutrients: 45,
    health: 100,
    stress: 0,
    potSizeLiters: 11,
    careStats: {
      'seedling': {'optimalSeconds': 1800},
    },
  );

  test('round-trips a typed plant and preserves immutable nested data', () {
    final plant = createPlant();
    final restored = PlantState.fromJson(plant.toJson());

    expect(restored.toJson(), plant.toJson());
    expect(restored.stage, PlantStage.seedling);
    expect(restored.rootHealth, 100);
    expect(restored.substratePh, 6.5);
    expect(restored.growingMedium, GrowingMedium.soil);
    final legacy = plant.toJson()..remove('growingMedium');
    expect(PlantState.fromJson(legacy).growingMedium, GrowingMedium.soil);
    expect(
      () => restored.phenotype['heightFactor'] = 1.2,
      throwsUnsupportedError,
    );
    expect(restored.copyWith(health: 80).health, 80);
    expect(restored.copyWith(slotIndex: 2).slotIndex, 2);
    expect(
      restored.copyWith(slotIndex: 2).copyWith(clearSlotIndex: true).slotIndex,
      isNull,
    );
  });

  test('rejects out-of-range physiology values and invalid identifiers', () {
    final plant = createPlant();

    expect(() => plant.copyWith(moisture: 101), throwsArgumentError);
    expect(() => plant.copyWith(stress: -1), throwsArgumentError);
    expect(() => plant.copyWith(potSizeLiters: 0), throwsArgumentError);
    expect(() => plant.copyWith(rootHealth: 101), throwsArgumentError);
    expect(() => plant.copyWith(substratePh: 14.1), throwsArgumentError);
    expect(
      () => plant.copyWith(growingMedium: GrowingMedium.hydro),
      throwsArgumentError,
    );
    expect(
      plant
          .copyWith(growingMedium: GrowingMedium.hydro, substratePh: 5.8)
          .growingMedium,
      GrowingMedium.hydro,
    );
    expect(
      () => plant.copyWith(
        growingMedium: GrowingMedium.soilless,
        substratePh: 6.3,
      ),
      throwsArgumentError,
    );
    expect(() => plant.copyWith(id: ''), throwsArgumentError);
    expect(() => plant.copyWith(slotIndex: 3), throwsArgumentError);
  });

  test('rejects malformed serialized plant values', () {
    final json = createPlant().toJson()..['stage'] = 'unknown';

    expect(() => PlantState.fromJson(json), throwsFormatException);
  });
}
