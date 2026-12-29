import 'package:growcrafter_academy/core/random/seeded_rng.dart';
import 'package:growcrafter_academy/core/sim/climate/tent_climate.dart';
import 'package:growcrafter_academy/core/sim/genetics/phenotype.dart';
import 'package:growcrafter_academy/core/sim/genetics/strain_catalog.dart';
import 'package:growcrafter_academy/core/sim/genetics/strain_def.dart';
import 'package:growcrafter_academy/core/sim/plant/plant_simulation.dart';
import 'package:growcrafter_academy/core/sim/plant_state.dart';

/// Repeatable care patterns used by the manual balancing workflow.
enum BalanceStrategy {
  /// Maintains resources and adjusts the light schedule by strain type.
  perfect,

  /// Applies care at longer intervals with modest resource reserves.
  solid,

  /// Leaves the plant without additional care.
  neglect,

  /// Keeps the substrate saturated.
  overwater,

  /// Uses persistently humid air with poor circulation.
  highHumidity,

  /// Maintains excessive nutrient concentration.
  nutrientBurn,
}

/// Runs complete simulated grows and renders a deterministic Markdown report.
abstract final class SimBalanceHarness {
  /// Returns the light schedule used for the current plant phase.
  ///
  /// Feminized plants remain on 12/12 after entering [PlantStage.preflower].
  /// Requiring [PlantStage.vegetative] here would reset them to 18/6 and
  /// prevent the preflower phase from ever advancing.
  static double floweringHoursPerDay({
    required PlantState plant,
    required StrainDef strain,
  }) {
    if (strain.type == StrainType.auto) return 18;
    if (plant.stage == PlantStage.preflower) return 12;
    final stageStartedAt = plant.careStats['stageStartedAtSeconds'];
    final stageAge =
        plant.ageSimSeconds - (stageStartedAt is int ? stageStartedAt : 0);
    if (plant.stage == PlantStage.vegetative &&
        stageAge >= strain.vegRecommendedDays * 86400) {
      return 12;
    }
    return 18;
  }

  /// Simulates [seedCount] independent seeds for every requested strategy.
  static String run({
    required StrainCatalog catalog,
    required int seedCount,
    required List<BalanceStrategy> strategies,
  }) {
    if (seedCount < 1 || strategies.isEmpty) {
      throw ArgumentError('The balance harness requires seeds and strategies.');
    }
    final strains = catalog.availableForMvp;
    if (strains.isEmpty) {
      throw StateError('No approved MVP strains are available.');
    }
    final rows = <String>[];
    for (final strategy in strategies) {
      var completed = 0;
      var deaths = 0;
      var aliveUnfinished = 0;
      var totalDurationSeconds = 0;
      var totalHealth = 0.0;
      var totalOptimalSeconds = 0;

      for (var seed = 0; seed < seedCount; seed++) {
        final sample = _simulate(
          strain: strains[seed % strains.length],
          seed: seed,
          strategy: strategy,
        );
        if (sample.completed) {
          completed++;
          totalDurationSeconds += sample.durationSeconds;
        } else if (sample.died) {
          deaths++;
        } else {
          aliveUnfinished++;
        }
        totalHealth += sample.health;
        totalOptimalSeconds += sample.optimalSeconds;
      }

      final averageDays = completed == 0
          ? 0.0
          : totalDurationSeconds / completed / 86400;
      final averageHealth = totalHealth / seedCount;
      final averageOptimalHours = totalOptimalSeconds / seedCount / 3600;
      rows.add(
        '| ${strategy.name} | $seedCount | $completed | '
        '${(deaths / seedCount * 100).toStringAsFixed(1)}% | '
        '$aliveUnfinished | '
        '${averageDays.toStringAsFixed(1)} | '
        '${averageHealth.toStringAsFixed(1)} | '
        '${averageOptimalHours.toStringAsFixed(1)} |',
      );
    }

    const strategyHeader =
        '| Strategy | Seeds | Completed | Death rate | Alive unfinished | '
        'Avg. days | '
        'Avg. final health | Avg. optimal-care hours |';
    return [
      '# Simulation balance report',
      '',
      'Generated deterministically by tool/sim_balance.dart.',
      '',
      strategyHeader,
      '|---|---:|---:|---:|---:|---:|---:|---:|',
      ...rows,
      '',
      'The coefficients remain provisional until this report is reviewed and',
      'confirmed in docs/architecture/DECISIONS.md.',
      '',
    ].join('\n');
  }
}

({
  bool completed,
  bool died,
  int durationSeconds,
  double health,
  int optimalSeconds,
})
_simulate({
  required StrainDef strain,
  required int seed,
  required BalanceStrategy strategy,
}) {
  final rng = SeededRng(seed + strategy.index * 100000);
  final phenotype = Phenotype.generate(
    strain,
    rng,
    seedId: 'balance-$seed-${strategy.name}',
  );
  var plant = PlantState(
    id: 'balance-plant-$seed',
    strainId: strain.id,
    phenotype: phenotype.toJson(),
    stage: PlantStage.seed,
    ageSimSeconds: 0,
    size: 0.05,
    moisture: 60,
    nutrients: strategy == BalanceStrategy.perfect ? 65 : 50,
    health: 100,
    stress: 0,
    potSizeLiters: 10,
    rootHealth: 100,
    slotIndex: 0,
    careStats: const {},
  );
  final climate = switch (strategy) {
    BalanceStrategy.highHumidity => const TentClimate(
      temperatureCelsius: 24,
      relativeHumidityPercent: 92,
      airExchangeEffectiveness: 0.08,
    ),
    BalanceStrategy.solid => const TentClimate(
      temperatureCelsius: 25,
      relativeHumidityPercent: 60,
      airExchangeEffectiveness: 0.65,
    ),
    _ => const TentClimate(
      temperatureCelsius: 23,
      relativeHumidityPercent: 55,
      airExchangeEffectiveness: 0.8,
    ),
  };

  const maxMinutes = 150 * 24 * 60;
  for (var minute = 0; minute < maxMinutes; minute++) {
    final floweringSchedule = SimBalanceHarness.floweringHoursPerDay(
      plant: plant,
      strain: strain,
    );
    final hour = (plant.ageSimSeconds ~/ 3600) % 24;
    final lightOn = hour >= 6 && hour < 6 + floweringSchedule;
    final result = PlantSimulation.advanceMinute(
      plant: plant,
      strain: strain,
      climate: climate,
      lightFactor: lightOn ? 1 : 0,
      lightHoursPerDay: floweringSchedule,
      rng: rng,
      lightOn: lightOn,
    );
    plant = result.plant;
    switch (strategy) {
      case BalanceStrategy.perfect:
        plant = plant.copyWith(moisture: 60, nutrients: 65);
      case BalanceStrategy.solid:
        if (plant.moisture < 40) {
          plant = plant.copyWith(moisture: 58);
        }
        if (plant.nutrients < 35) {
          plant = plant.copyWith(nutrients: 55);
        }
      case BalanceStrategy.neglect:
        break;
      case BalanceStrategy.overwater:
        plant = plant.copyWith(moisture: 100);
      case BalanceStrategy.highHumidity:
        if (plant.moisture < 40) {
          plant = plant.copyWith(moisture: 58);
        }
      case BalanceStrategy.nutrientBurn:
        plant = plant.copyWith(moisture: 60, nutrients: 100);
    }
    if (plant.health <= 0 || plant.rootHealth <= 0) break;
    if (plant.stage == PlantStage.ripe) break;
  }

  final completed =
      plant.stage == PlantStage.ripe &&
      plant.health > 0 &&
      plant.rootHealth > 0;
  final optimalSeconds = plant.careStats.entries
      .where(
        (entry) =>
            PlantStage.values.any((stage) => stage.name == entry.key) &&
            entry.value is int,
      )
      .fold<int>(0, (total, entry) => total + (entry.value! as int));
  return (
    completed: completed,
    died: plant.health <= 0 || plant.rootHealth <= 0,
    durationSeconds: plant.ageSimSeconds,
    health: plant.health,
    optimalSeconds: optimalSeconds,
  );
}
