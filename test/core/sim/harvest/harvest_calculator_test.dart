import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/core/sim/genetics/phenotype.dart';
import 'package:growcrafter_academy/core/sim/genetics/strain_def.dart';
import 'package:growcrafter_academy/core/sim/harvest/harvest_calculator.dart';
import 'package:growcrafter_academy/core/sim/plant_state.dart';

void main() {
  final strain = StrainDef(
    id: 'test-strain',
    nameKey: 'test_strain',
    type: StrainType.feminized,
    floweringDays: 56,
    vegRecommendedDays: 28,
    yieldFactor: 1,
    potencyFactor: 1,
    terpeneProfile: const {'fresh': 1},
    heightFactor: 1,
    stressTolerance: 0.7,
    moldSusceptibility: 0.2,
    priceTier: 'standard',
    status: StrainReviewStatus.approved,
    reviewNote: 'Test fixture.',
  );
  final phenotype = Phenotype(
    heightFactor: 1,
    yieldFactor: 1,
    potencyFactor: 1,
    stressTolerance: 0.7,
    moldSusceptibility: 0.2,
  );
  final equipment = HarvestEquipment(
    lampPowerWatts: 100,
    lampEfficiency: 0.4,
    dailyLightHours: 18,
    coverageFraction: 0.8,
    plantCount: 1,
  );

  Map<String, Object?> careStats(double optimalFraction) {
    final stats = <String, Object?>{};
    const stages = [
      PlantStage.seed,
      PlantStage.germination,
      PlantStage.seedling,
      PlantStage.vegetative,
      PlantStage.preflower,
      PlantStage.flowering,
    ];
    for (final stage in stages) {
      stats[stage.name] = (10000 * optimalFraction).round();
      stats['${stage.name}TotalSeconds'] = 10000;
    }
    return stats;
  }

  PlantState plant({
    PlantStage stage = PlantStage.ripe,
    double stress = 0,
    double potSizeLiters = 10,
    double care = 1,
    int ageDays = 70,
  }) => PlantState(
    id: 'plant-1',
    strainId: strain.id,
    phenotype: phenotype.toJson(),
    stage: stage,
    ageSimSeconds: ageDays * 86400,
    size: 1,
    moisture: 58,
    nutrients: 55,
    health: 100,
    stress: stress,
    potSizeLiters: potSizeLiters,
    rootHealth: 100,
    slotIndex: 0,
    careStats: careStats(care),
  );

  HarvestResult calculate({
    PlantState? plantState,
    HarvestEquipment? setup,
    double ripeness = 0.65,
  }) {
    final currentPlant = plantState ?? plant();
    return HarvestCalculator.calculateHarvest(
      plant: currentPlant,
      strain: strain,
      phenotype: phenotype,
      equipment: setup ?? equipment,
      careHistory: HarvestCareHistory.fromPlantState(currentPlant),
      ripeness: ripeness,
    );
  }

  test('keeps a well-managed baseline grow in the target dry-weight range', () {
    final result = calculate();

    expect(result.dryWeightGrams, inInclusiveRange(20, 45));
    expect(result.wetWeightGrams, greaterThan(result.dryWeightGrams));
    expect(result.qualityFactor, inInclusiveRange(0, 1));
  });

  test(
    'additional delivered light energy never reduces the calculated yield',
    () {
      final baseline = calculate();
      final strongerLamp = HarvestEquipment(
        lampPowerWatts: 120,
        lampEfficiency: 0.4,
        dailyLightHours: 18,
        coverageFraction: 0.8,
        plantCount: 1,
      );

      final improved = calculate(setup: strongerLamp);

      expect(improved.dryWeightGrams, greaterThan(baseline.dryWeightGrams));
    },
  );

  test('more time in optimal care increases yield and quality', () {
    final neglected = calculate(plantState: plant(care: 0.2));
    final wellManaged = calculate(plantState: plant(care: 1));

    expect(wellManaged.dryWeightGrams, greaterThan(neglected.dryWeightGrams));
    expect(wellManaged.qualityFactor, greaterThan(neglected.qualityFactor));
  });

  test('early and late ripeness both reduce yield and quality', () {
    final optimal = calculate(ripeness: 0.65);
    final early = calculate(ripeness: 0.1);
    final late = calculate(ripeness: 0.95);

    expect(early.dryWeightGrams, lessThan(optimal.dryWeightGrams));
    expect(late.dryWeightGrams, lessThan(optimal.dryWeightGrams));
    expect(early.qualityFactor, lessThan(optimal.qualityFactor));
    expect(late.qualityFactor, lessThan(optimal.qualityFactor));
  });

  test('same plant, equipment and care history produce identical results', () {
    final first = calculate();
    final second = calculate();

    expect(first.toJson(), second.toJson());
  });

  test('rejects an unripe or dead plant', () {
    expect(
      () => calculate(plantState: plant(stage: PlantStage.flowering)),
      throwsStateError,
    );
    expect(
      () => calculate(plantState: plant().copyWith(health: 0)),
      throwsStateError,
    );
    expect(
      () => calculate(plantState: plant().copyWith(rootHealth: 0)),
      throwsStateError,
    );
  });

  test('rejects ripeness outside the normalized range', () {
    expect(() => calculate(ripeness: -0.01), throwsArgumentError);
    expect(() => calculate(ripeness: 1.01), throwsArgumentError);
  });

  test('rejects mismatched and unapproved strains', () {
    expect(
      () => HarvestCalculator.calculateHarvest(
        plant: plant(),
        strain: StrainDef(
          id: 'other-strain',
          nameKey: 'other',
          type: StrainType.feminized,
          floweringDays: 56,
          vegRecommendedDays: 28,
          yieldFactor: 1,
          potencyFactor: 1,
          terpeneProfile: const {'fresh': 1},
          heightFactor: 1,
          stressTolerance: 0.7,
          moldSusceptibility: 0.2,
          priceTier: 'standard',
          status: StrainReviewStatus.approved,
          reviewNote: 'Test fixture.',
        ),
        phenotype: phenotype,
        equipment: equipment,
        careHistory: HarvestCareHistory.fromPlantState(plant()),
        ripeness: 0.65,
      ),
      throwsArgumentError,
    );
    expect(
      () => HarvestCalculator.calculateHarvest(
        plant: plant(),
        strain: StrainDef(
          id: strain.id,
          nameKey: 'pending',
          type: StrainType.feminized,
          floweringDays: 56,
          vegRecommendedDays: 28,
          yieldFactor: 1,
          potencyFactor: 1,
          terpeneProfile: const {'fresh': 1},
          heightFactor: 1,
          stressTolerance: 0.7,
          moldSusceptibility: 0.2,
          priceTier: 'standard',
          status: StrainReviewStatus.pending,
          reviewNote: 'Test fixture.',
        ),
        phenotype: phenotype,
        equipment: equipment,
        careHistory: HarvestCareHistory.fromPlantState(plant()),
        ripeness: 0.65,
      ),
      throwsStateError,
    );
  });

  test('stress, crowding and pot volume influence dry yield', () {
    final baseline = calculate();
    final stressed = calculate(plantState: plant(stress: 80));
    final largerPot = calculate(plantState: plant(potSizeLiters: 20));
    final crowdedSetup = HarvestEquipment(
      lampPowerWatts: 100,
      lampEfficiency: 0.4,
      dailyLightHours: 18,
      coverageFraction: 0.8,
      plantCount: 3,
    );
    final crowded = calculate(setup: crowdedSetup);

    expect(stressed.dryWeightGrams, lessThan(baseline.dryWeightGrams));
    expect(largerPot.dryWeightGrams, greaterThan(baseline.dryWeightGrams));
    expect(crowded.dryWeightGrams, lessThan(baseline.dryWeightGrams));
  });

  test('rejects invalid lighting equipment values', () {
    expect(
      () => HarvestEquipment(
        lampPowerWatts: 100,
        lampEfficiency: 1.2,
        dailyLightHours: 18,
        coverageFraction: 0.8,
        plantCount: 1,
      ),
      throwsArgumentError,
    );
    expect(
      () => HarvestEquipment(
        lampPowerWatts: 100,
        lampEfficiency: 0.4,
        dailyLightHours: 18,
        coverageFraction: 0,
        plantCount: 1,
      ),
      throwsArgumentError,
    );
  });

  test(
    'records phase time separately from time spent in the optimal range',
    () {
      final state = plant().copyWith(careStats: careStats(0.5));
      final history = HarvestCareHistory.fromPlantState(state);

      expect(history.optimalCareFraction, 0.5);
    },
  );

  test(
    'uses a neutral care estimate for legacy saves without phase totals',
    () {
      final state = plant().copyWith(careStats: const {});
      final history = HarvestCareHistory.fromPlantState(state);

      expect(history.optimalCareFraction, 0.5);
    },
  );
}
