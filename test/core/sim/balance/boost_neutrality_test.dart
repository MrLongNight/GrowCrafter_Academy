import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/core/random/seeded_rng.dart';
import 'package:growcrafter_academy/core/sim/genetics/strain_catalog.dart';
import 'package:growcrafter_academy/core/sim/plant_state.dart';
import 'package:growcrafter_academy/core/sim/simulation_engine.dart';
import 'package:growcrafter_academy/core/state/game_state.dart';
import 'package:growcrafter_academy/core/time/time_controller.dart';

void main() {
  test('time boosts change elapsed time, not deterministic grow outcomes', () {
    final start = DateTime.utc(2027, 1, 1);
    final catalog = StrainCatalog.fromJsonString(
      File('game_assets/runtime/data/strains.json').readAsStringSync(),
    );
    final engine = SimulationEngine(
      strains: {
        for (final strain in catalog.availableForMvp) strain.id: strain,
      },
    );
    final initial = GameState.initial(
      nowUtc: start,
      rng: SeededRng(8128),
    ).copyWith(
      plants: [
        PlantState(
          id: 'boost-neutrality-plant',
          strainId: catalog.availableForMvp.first.id,
          phenotype: const {},
          stage: PlantStage.vegetative,
          ageSimSeconds: 86400,
          size: 0.5,
          moisture: 60,
          nutrients: 60,
          health: 100,
          stress: 0,
          potSizeLiters: 10,
          slotIndex: 0,
          careStats: const {},
        ),
      ],
    );

    GameState advanceAt(SpeedFactor factor, Duration realElapsed) {
      final end = start.add(realElapsed);
      final settings = TimeSettings(
        permanentFactor: SpeedFactor.x1,
        activeBoost: factor == SpeedFactor.x1
            ? null
            : BoostState(
                factor: factor,
                startsAtUtc: start,
                endsAtUtc: end,
              ),
      );
      final simulatedElapsed = TimeController.segments(
        start,
        end,
        settings,
      ).fold<Duration>(
        Duration.zero,
        (total, segment) => total + segment.simDelta,
      );
      return engine.advance(initial, simulatedElapsed).state;
    }

    final baseline = advanceAt(SpeedFactor.x1, const Duration(hours: 1));
    final doubleSpeed = advanceAt(SpeedFactor.x2, const Duration(minutes: 30));
    final quadrupleSpeed = advanceAt(
      SpeedFactor.x4,
      const Duration(minutes: 15),
    );

    expect(doubleSpeed.toJson(), baseline.toJson());
    expect(quadrupleSpeed.toJson(), baseline.toJson());
    expect(baseline.plants.single.ageSimSeconds, 86400 + 3600);
  });
}
