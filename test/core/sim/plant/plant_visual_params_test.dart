import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/core/sim/climate/tent_climate.dart';
import 'package:growcrafter_academy/core/sim/diagnosis/diagnosis.dart';
import 'package:growcrafter_academy/core/sim/genetics/strain_def.dart';
import 'package:growcrafter_academy/core/sim/plant/plant_visual_params.dart';
import 'package:growcrafter_academy/core/sim/plant_state.dart';

StrainDef _strain({
  String id = 'amber_drift',
  StrainType type = StrainType.feminized,
  int vegDays = 28,
  int flowerDays = 56,
  double heightFactor = 1,
  double yieldFactor = 1,
}) => StrainDef(
  id: id,
  nameKey: 'strain.$id',
  type: type,
  floweringDays: flowerDays,
  vegRecommendedDays: vegDays,
  yieldFactor: yieldFactor,
  potencyFactor: 1,
  terpeneProfile: const {'citrus': 0.7},
  heightFactor: heightFactor,
  stressTolerance: 0.6,
  moldSusceptibility: 0.4,
  priceTier: 'starter',
  status: StrainReviewStatus.approved,
  reviewNote: 'test',
);

PlantState _plant({
  PlantStage stage = PlantStage.vegetative,
  int ageSimSeconds = 15 * 86400,
  int stageStartedAtSeconds = 14 * 86400,
  double size = 0.5,
  double moisture = 58,
  double nutrients = 55,
  double health = 95,
  double stress = 5,
  double rootHealth = 98,
  double substratePh = 6.5,
  Map<String, Object?> extraCareStats = const {},
  Map<String, Object?> phenotype = const {},
  String strainId = 'amber_drift',
}) => PlantState(
  id: 'p1',
  strainId: strainId,
  phenotype: phenotype,
  stage: stage,
  ageSimSeconds: ageSimSeconds,
  size: size,
  moisture: moisture,
  nutrients: nutrients,
  health: health,
  stress: stress,
  potSizeLiters: 11,
  rootHealth: rootHealth,
  substratePh: substratePh,
  careStats: {
    'stageStartedAtSeconds': stageStartedAtSeconds,
    ...extraCareStats,
  },
);

const _idealClimate = TentClimate(
  temperatureCelsius: 24,
  relativeHumidityPercent: 55,
  airExchangeEffectiveness: 0.7,
);

void main() {
  test(
    'timelapse growthProgress increases monotonically across all 7 stages',
    () {
      final strain = _strain();
      final samples = <PlantVisualParams>[
        PlantVisualParams.from(
          plant: _plant(
            stage: PlantStage.seed,
            ageSimSeconds: 0,
            stageStartedAtSeconds: 0,
          ),
          climate: _idealClimate,
          strain: strain,
        ),
        PlantVisualParams.from(
          plant: _plant(
            stage: PlantStage.germination,
            ageSimSeconds: 2 * 86400,
            stageStartedAtSeconds: 86400,
          ),
          climate: _idealClimate,
          strain: strain,
        ),
        PlantVisualParams.from(
          plant: _plant(
            stage: PlantStage.seedling,
            ageSimSeconds: 8 * 86400,
            stageStartedAtSeconds: 4 * 86400,
          ),
          climate: _idealClimate,
          strain: strain,
        ),
        PlantVisualParams.from(
          plant: _plant(ageSimSeconds: 28 * 86400),
          climate: _idealClimate,
          strain: strain,
        ),
        PlantVisualParams.from(
          plant: _plant(
            stage: PlantStage.preflower,
            ageSimSeconds: 45 * 86400,
            stageStartedAtSeconds: 42 * 86400,
          ),
          climate: _idealClimate,
          strain: strain,
        ),
        PlantVisualParams.from(
          plant: _plant(
            stage: PlantStage.flowering,
            ageSimSeconds: 75 * 86400,
            stageStartedAtSeconds: 49 * 86400,
          ),
          climate: _idealClimate,
          strain: strain,
        ),
        PlantVisualParams.from(
          plant: _plant(
            stage: PlantStage.ripe,
            ageSimSeconds: 112 * 86400,
            stageStartedAtSeconds: 105 * 86400,
          ),
          climate: _idealClimate,
          strain: strain,
        ),
      ];

      for (var i = 1; i < samples.length; i++) {
        expect(
          samples[i].growthProgress,
          greaterThan(samples[i - 1].growthProgress),
        );
        expect(samples[i].growthProgress, inInclusiveRange(0, 1));
      }
      expect(samples.first.budMaturity, equals(0));
      expect(samples[3].budMaturity, equals(0));
      expect(samples[4].budMaturity, greaterThan(0));
      expect(samples[5].budMaturity, greaterThan(samples[4].budMaturity));
      expect(samples.last.budMaturity, equals(1));
      expect(samples.last.autumnFade, greaterThan(0.5));
    },
  );

  test('cutting origin skips early cotyledon phase and defaults to seed', () {
    final strain = _strain();
    final seedParams = PlantVisualParams.from(
      plant: _plant(
        stage: PlantStage.seed,
        ageSimSeconds: 0,
        stageStartedAtSeconds: 0,
      ),
      climate: _idealClimate,
      strain: strain,
    );
    final cuttingParams = PlantVisualParams.from(
      plant: _plant(
        stage: PlantStage.seed,
        ageSimSeconds: 0,
        stageStartedAtSeconds: 0,
        extraCareStats: const {'originMode': 'cutting'},
      ),
      climate: _idealClimate,
      strain: strain,
    );

    expect(seedParams.originMode, PlantOriginMode.seed);
    expect(seedParams.growthProgress, closeTo(0, 0.001));
    expect(cuttingParams.originMode, PlantOriginMode.cutting);
    expect(cuttingParams.growthProgress, greaterThanOrEqualTo(0.18));
  });

  test('continuous symptom intensities provide early warning and scale', () {
    final strain = _strain(id: 'night_market');
    const stressedClimate = TentClimate(
      temperatureCelsius: 34,
      relativeHumidityPercent: 84,
      airExchangeEffectiveness: 0.15,
    );
    final stressedPlant = _plant(
      stage: PlantStage.flowering,
      ageSimSeconds: 80 * 86400,
      stageStartedAtSeconds: 49 * 86400,
      moisture: 18,
      nutrients: 10,
      rootHealth: 50,
      substratePh: 4.9,
      strainId: 'night_market',
    );
    final findings = Diagnosis.forPlant(stressedPlant, stressedClimate);
    final params = PlantVisualParams.from(
      plant: stressedPlant,
      climate: stressedClimate,
      strain: strain,
      findings: findings,
    );

    expect(params.droopy, greaterThan(0.6));
    expect(params.yellowLowerLeaves, greaterThan(0.6));
    expect(params.curledUp, greaterThan(0.6));
    expect(params.whiteFuzz, greaterThan(0.5));
    expect(params.potMoistureState, PotMoistureVisualState.dry);
    expect(params.extraSymptoms['ph_lockout'], greaterThan(0));
    expect(params.extraSymptoms['root_stress'], greaterThan(0));
    expect(params.purpleFade, greaterThan(0.3));
  });

  test('potMoistureState switches cleanly between dry, normal, and wet', () {
    final strain = _strain();
    expect(
      PlantVisualParams.from(
        plant: _plant(moisture: 20),
        climate: _idealClimate,
        strain: strain,
      ).potMoistureState,
      PotMoistureVisualState.dry,
    );
    expect(
      PlantVisualParams.from(
        plant: _plant(),
        climate: _idealClimate,
        strain: strain,
      ).potMoistureState,
      PotMoistureVisualState.normal,
    );
    expect(
      PlantVisualParams.from(
        plant: _plant(moisture: 90),
        climate: _idealClimate,
        strain: strain,
      ).potMoistureState,
      PotMoistureVisualState.wet,
    );
  });

  test('timelapse acceleration damps chaotic wind and lerps smoothly', () {
    final strain = _strain();
    final normal = PlantVisualParams.from(
      plant: _plant(ageSimSeconds: 20 * 86400),
      climate: _idealClimate,
      strain: strain,
      timeOfDayHours: 23.5,
    );
    final fast = PlantVisualParams.from(
      plant: _plant(
        stage: PlantStage.flowering,
        ageSimSeconds: 70 * 86400,
        stageStartedAtSeconds: 49 * 86400,
      ),
      climate: _idealClimate,
      strain: strain,
      timeOfDayHours: 0.5,
      timeAccelerationFactor: 500,
    );

    expect(fast.windWeight, lessThan(normal.windWeight));
    expect(fast.circadianWeight, greaterThan(normal.circadianWeight));

    final mid = normal.lerp(fast, 0.5);
    expect(mid.growthProgress, greaterThan(normal.growthProgress));
    expect(mid.growthProgress, lessThan(fast.growthProgress));
    // Wrapped midnight interpolation between 23.5h and 0.5h lands at ~0.0h.
    expect(mid.circadianPhase < 0.02 || mid.circadianPhase > 0.98, isTrue);
  });
  test('strain tint RGB snapshots are immutable, including lerp results', () {
    final params = PlantVisualParams.from(
      plant: _plant(),
      climate: _idealClimate,
      strain: _strain(),
    );
    expect(() => params.strainTintRgb[0] = 9, throwsUnsupportedError);

    final other = PlantVisualParams.from(
      plant: _plant(stage: PlantStage.flowering, ageSimSeconds: 70 * 86400),
      climate: _idealClimate,
      strain: _strain(id: 'night_market'),
    );
    final interpolated = params.lerp(other, 0.5);
    expect(() => interpolated.strainTintRgb[0] = 9, throwsUnsupportedError);
  });

}
