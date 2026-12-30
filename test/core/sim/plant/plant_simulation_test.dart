import 'package:collection/collection.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/core/events/game_event.dart';
import 'package:growcrafter_academy/core/random/seeded_rng.dart';
import 'package:growcrafter_academy/core/sim/climate/room_climate.dart';
import 'package:growcrafter_academy/core/sim/climate/tent_climate.dart';
import 'package:growcrafter_academy/core/sim/genetics/strain_catalog.dart';
import 'package:growcrafter_academy/core/sim/plant/plant_simulation.dart';
import 'package:growcrafter_academy/core/sim/plant_state.dart';
import 'package:growcrafter_academy/core/sim/room_environment.dart';

void main() {
  final strain = StrainCatalog([
    // The test definition is deliberately isolated from external catalog data.
    StrainCatalog.fromJsonString('''
      {"schemaVersion":1,"strains":[{
        "id":"test_auto","nameKey":"test","type":"auto",
        "floweringDays":2,"vegRecommendedDays":1,
        "yieldFactor":1,"potencyFactor":1,"terpeneProfile":{"fresh":1},
        "heightFactor":1,"stressTolerance":0.7,"moldSusceptibility":0.2,
        "priceTier":"standard","status":"approved","reviewNote":"test"
      }]}
    ''').strains.first,
  ]).strains.first;
  final autoStrain = strain;

  final climate = TentClimate.calculate(
    room: RoomClimate.at(
      baseline: RoomEnvironment(),
      simTimeUtc: DateTime.utc(2026, 6, 1, 12),
    ),
    equipment: ClimateEquipmentProfile.basic,
    lampOn: true,
    plantTranspirationLoad: 0.1,
  );

  PlantState plant({
    PlantStage stage = PlantStage.vegetative,
    int age = 10 * 86400,
    double moisture = 60,
    double nutrients = 60,
    double health = 100,
    double stress = 0,
  }) => PlantState(
    id: 'plant-1',
    strainId: 'test_auto',
    phenotype: const {},
    stage: stage,
    ageSimSeconds: age,
    size: 1,
    moisture: moisture,
    nutrients: nutrients,
    health: health,
    stress: stress,
    potSizeLiters: 10,
    careStats: const {},
  );

  test('advances age and consumes water and nutrients deterministically', () {
    final initial = plant();
    final first = PlantSimulation.advanceMinute(
      plant: initial,
      strain: strain,
      climate: climate,
      lightFactor: 1,
      lightHoursPerDay: 18,
      rng: SeededRng(42),
    );
    final second = PlantSimulation.advanceMinute(
      plant: initial,
      strain: strain,
      climate: climate,
      lightFactor: 1,
      lightHoursPerDay: 18,
      rng: SeededRng(42),
    );

    expect(first.plant.toJson(), second.plant.toJson());
    expect(first.plant.ageSimSeconds, initial.ageSimSeconds + 60);
    expect(first.plant.careStats['vegetativeTotalSeconds'], 60);
    expect(first.plant.moisture, lessThan(initial.moisture));
    expect(first.plant.nutrients, lessThan(initial.nutrients));
  });

  test('auto variety enters flowering on its age timeline', () {
    final result = PlantSimulation.advanceMinute(
      plant: plant(age: 30 * 86400),
      strain: strain,
      climate: climate,
      lightFactor: 1,
      lightHoursPerDay: 18,
      rng: SeededRng(42),
    );

    expect(result.plant.stage, PlantStage.flowering);
    expect(result.events, hasLength(1));
    expect(result.events.single, isA<PlantStageChanged>());
  });

  test('photoperiod variety enters flowering after the short-day choice', () {
    final photoperiod = StrainCatalog.fromJsonString('''
      {"schemaVersion":1,"strains":[{
        "id":"test_photo","nameKey":"test","type":"feminized",
        "floweringDays":2,"vegRecommendedDays":1,
        "yieldFactor":1,"potencyFactor":1,"terpeneProfile":{"fresh":1},
        "heightFactor":1,"stressTolerance":0.7,"moldSusceptibility":0.2,
        "priceTier":"standard","status":"approved","reviewNote":"test"
      }]}
    ''').strains.first;
    final result = PlantSimulation.advanceMinute(
      plant: plant(age: 30 * 86400),
      strain: photoperiod,
      climate: climate,
      lightFactor: 1,
      lightHoursPerDay: 12,
      rng: SeededRng(42),
    );

    expect(result.plant.stage, PlantStage.flowering);
  });

  test('flowering uses the lower upper-humidity stress threshold', () {
    const humidClimate = TentClimate(
      temperatureCelsius: 24,
      relativeHumidityPercent: 77,
      airExchangeEffectiveness: 0.5,
    );
    final vegetative = PlantSimulation.advanceMinute(
      plant: plant(stage: PlantStage.vegetative),
      strain: strain,
      climate: humidClimate,
      lightFactor: 1,
      lightHoursPerDay: 18,
      rng: SeededRng(71),
    );
    final flowering = PlantSimulation.advanceMinute(
      plant: plant(stage: PlantStage.flowering),
      strain: strain,
      climate: humidClimate,
      lightFactor: 1,
      lightHoursPerDay: 12,
      rng: SeededRng(71),
    );

    expect(flowering.plant.stress, greaterThan(vegetative.plant.stress));
  });

  test('excess moisture damages roots and severe stress damages health', () {
    final result = PlantSimulation.advanceMinute(
      plant: plant(moisture: 99, nutrients: 0),
      strain: strain,
      climate: climate,
      lightFactor: 2,
      lightHoursPerDay: 18,
      rng: SeededRng(42),
    );

    expect(result.plant.rootHealth, lessThan(100));
    expect(result.plant.stress, greaterThan(0));
  });

  test(
    'five days without watering causes death at normal simulation speed',
    () {
      var current = plant();
      final rng = SeededRng(777);
      PlantDied? deathEvent;
      for (
        var minute = 0;
        minute < 5 * 24 * 60 && deathEvent == null;
        minute++
      ) {
        final result = PlantSimulation.advanceMinute(
          plant: current,
          strain: strain,
          climate: climate,
          lightFactor: 1,
          lightHoursPerDay: 18,
          rng: rng,
        );
        current = result.plant;
        deathEvent = result.events.whereType<PlantDied>().firstOrNull;
      }

      expect(current.moisture, 0);
      expect(current.health, 0);
      expect(deathEvent, isNotNull);
      expect(deathEvent!.contributingFactors, contains('underwatering'));
    },
  );

  test('germination failure emits a typed death cause and factor', () {
    final result = PlantSimulation.advanceMinute(
      plant: plant(stage: PlantStage.seed, age: 86400, moisture: 55),
      strain: strain,
      climate: climate,
      lightFactor: 1,
      lightHoursPerDay: 18,
      rng: SeededRng(321),
    );

    expect(result.plant.health, 0);
    final death = result.events.whereType<PlantDied>().single;
    expect(death.cause, PlantDeathCause.other);
    expect(death.contributingFactors, contains('germinationFailed'));
    expect(
      death.parameters['contributingFactors'],
      contains('germinationFailed'),
    );
    final repeated = PlantSimulation.advanceMinute(
      plant: result.plant,
      strain: strain,
      climate: climate,
      lightFactor: 1,
      lightHoursPerDay: 18,
      rng: SeededRng(321),
    );
    expect(repeated.events, isEmpty);
  });

  test('persistent overwatering eventually causes root rot with factors', () {
    var current = plant(moisture: 100);
    final rng = SeededRng(22);
    PlantDied? deathEvent;
    for (var minute = 0; minute < 4500 && deathEvent == null; minute++) {
      final result = PlantSimulation.advanceMinute(
        plant: current,
        strain: autoStrain,
        climate: climate,
        lightFactor: 1,
        lightHoursPerDay: 18,
        rng: rng,
      );
      current = result.plant.copyWith(moisture: 100);
      deathEvent = result.events.whereType<PlantDied>().firstOrNull;
    }

    expect(deathEvent?.cause, PlantDeathCause.rootRot);
    expect(deathEvent?.contributingFactors, contains('overwatering'));
  });

  test('substrate pH outside the target reduces growth and adds stress', () {
    final normal = plant();
    final alkaline = normal.copyWith(substratePh: 8);
    final normalResult = PlantSimulation.advanceMinute(
      plant: normal,
      strain: strain,
      climate: climate,
      lightFactor: 1,
      lightHoursPerDay: 18,
      rng: SeededRng(18),
    );
    final alkalineResult = PlantSimulation.advanceMinute(
      plant: alkaline,
      strain: strain,
      climate: climate,
      lightFactor: 1,
      lightHoursPerDay: 18,
      rng: SeededRng(18),
    );

    expect(alkalineResult.plant.size, lessThan(normalResult.plant.size));
    expect(alkalineResult.plant.stress, greaterThan(normalResult.plant.stress));
  });

  test('death events expose multiple contributing factors', () {
    final stressed = plant(
      moisture: 100,
      nutrients: 100,
      health: 0.05,
      stress: 100,
    ).copyWith(rootHealth: 0.02, substratePh: 8);
    const hotDryClimate = TentClimate(
      temperatureCelsius: 35,
      relativeHumidityPercent: 20,
      airExchangeEffectiveness: 0.5,
    );
    final result = PlantSimulation.advanceMinute(
      plant: stressed,
      strain: strain,
      climate: hotDryClimate,
      lightFactor: 2,
      lightHoursPerDay: 18,
      rng: SeededRng(18),
    );
    final death = result.events.whereType<PlantDied>().single;

    expect(death.cause, PlantDeathCause.rootRot);
    expect(
      death.contributingFactors,
      containsAll([
        'overwatering',
        'nutrientBurn',
        'heatStress',
        'lowHumidity',
        'substratePhStress',
        'lightTooClose',
      ]),
    );
  });

  test('cold and insufficient light are reported as contributing factors', () {
    final stressed = plant(
      moisture: 10,
      nutrients: 10,
      health: 0.05,
      stress: 100,
    ).copyWith(substratePh: 5);
    const coldDryClimate = TentClimate(
      temperatureCelsius: 5,
      relativeHumidityPercent: 20,
      airExchangeEffectiveness: 0.5,
    );
    final result = PlantSimulation.advanceMinute(
      plant: stressed,
      strain: strain,
      climate: coldDryClimate,
      lightFactor: 0.1,
      lightHoursPerDay: 18,
      rng: SeededRng(19),
    );
    final death = result.events.whereType<PlantDied>().single;

    expect(death.cause, PlantDeathCause.cold);
    expect(
      death.contributingFactors,
      containsAll([
        'underwatering',
        'nutrientDeficiency',
        'coldStress',
        'lowHumidity',
        'substratePhStress',
        'lightInsufficient',
      ]),
    );
  });

  test('healthy conditions slowly recover health and reduce stress', () {
    final stressed = plant().copyWith(health: 80, stress: 10);
    final result = PlantSimulation.advanceMinute(
      plant: stressed,
      strain: strain,
      climate: climate,
      lightFactor: 1,
      lightHoursPerDay: 18,
      rng: SeededRng(18),
    );

    expect(result.plant.health, greaterThan(stressed.health));
    expect(result.plant.stress, lessThan(stressed.stress));
  });

  test('auto plant can progress from seed to ripe under maintained care', () {
    var current = plant(
      stage: PlantStage.seed,
      age: 0,
      moisture: 58,
      nutrients: 55,
    ).copyWith(substratePh: 6.4);
    final rng = SeededRng(42);
    for (var minute = 0; minute < 35 * 24 * 60; minute++) {
      final result = PlantSimulation.advanceMinute(
        plant: current,
        strain: autoStrain,
        climate: climate,
        lightFactor: 1,
        lightHoursPerDay: 18,
        rng: rng,
      );
      current = result.plant.copyWith(
        moisture: 58,
        nutrients: 55,
        health: 100,
        stress: 0,
        rootHealth: 100,
      );
      if (current.stage == PlantStage.ripe) break;
    }

    expect(current.stage, PlantStage.ripe);
    expect(current.careStats['flowering'], greaterThan(0));
  });

  test(
    'mold death is deterministic and requires flowering climate pressure',
    () {
      const moldClimate = TentClimate(
        temperatureCelsius: 24,
        relativeHumidityPercent: 95,
        airExchangeEffectiveness: 0.05,
      );
      var observedMoldDeath = false;
      for (var seed = 0; seed < 1000 && !observedMoldDeath; seed++) {
        final result = PlantSimulation.advanceMinute(
          plant: plant(stage: PlantStage.flowering),
          strain: strain,
          climate: moldClimate,
          lightFactor: 1,
          lightHoursPerDay: 12,
          rng: SeededRng(seed),
        );
        observedMoldDeath = result.events.any(
          (event) => event is PlantDied && event.cause == PlantDeathCause.mold,
        );
      }
      expect(observedMoldDeath, isTrue);
    },
  );

  test('dark periods do not add insufficient-light stress', () {
    final initial = plant();
    final dark = PlantSimulation.advanceMinute(
      plant: initial,
      strain: strain,
      climate: climate,
      lightFactor: 0,
      lightHoursPerDay: 18,
      lightOn: false,
      rng: SeededRng(42),
    );
    final incorrectlyLit = PlantSimulation.advanceMinute(
      plant: initial,
      strain: strain,
      climate: climate,
      lightFactor: 0,
      lightHoursPerDay: 18,
      lightOn: true,
      rng: SeededRng(42),
    );

    expect(dark.plant.stress, lessThan(incorrectlyLit.plant.stress));
  });

  test('rejects invalid light conditions and leaves ripe plants unchanged', () {
    expect(
      () => PlantSimulation.advanceMinute(
        plant: plant(),
        strain: strain,
        climate: climate,
        lightFactor: -1,
        lightHoursPerDay: 18,
        rng: SeededRng(42),
      ),
      throwsArgumentError,
    );
    final ripe = plant(stage: PlantStage.ripe);
    final result = PlantSimulation.advanceMinute(
      plant: ripe,
      strain: strain,
      climate: climate,
      lightFactor: 1,
      lightHoursPerDay: 12,
      rng: SeededRng(42),
    );
    expect(result.plant, same(ripe));
  });
}
