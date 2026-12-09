import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/core/events/game_event.dart';
import 'package:growcrafter_academy/core/sim/climate/tent_climate.dart';
import 'package:growcrafter_academy/core/sim/genetics/strain_catalog.dart';
import 'package:growcrafter_academy/core/sim/plant/plant_health_rules.dart';
import 'package:growcrafter_academy/core/sim/plant_state.dart';

void main() {
  final strain = StrainCatalog.fromJsonString('''
    {"schemaVersion":1,"strains":[{
      "id":"test","nameKey":"test","type":"feminized",
      "floweringDays":60,"vegRecommendedDays":28,
      "yieldFactor":1,"potencyFactor":1,"terpeneProfile":{"fresh":1},
      "heightFactor":1,"stressTolerance":0.7,"moldSusceptibility":0.8,
      "priceTier":"standard","status":"approved","reviewNote":"test"
    }]}
  ''').strains.first;

  TentClimate climate({required double humidity, required double airflow}) =>
      TentClimate(
        temperatureCelsius: 24,
        relativeHumidityPercent: humidity,
        airExchangeEffectiveness: airflow,
      );

  test('mold risk requires flowering, high humidity and poor air exchange', () {
    expect(
      PlantHealthRules.moldProbability(
        stage: PlantStage.vegetative,
        strain: strain,
        climate: climate(humidity: 95, airflow: 0.05),
      ),
      0,
    );
    expect(
      PlantHealthRules.moldProbability(
        stage: PlantStage.flowering,
        strain: strain,
        climate: climate(humidity: 60, airflow: 0.05),
      ),
      0,
    );
    expect(
      PlantHealthRules.moldProbability(
        stage: PlantStage.flowering,
        strain: strain,
        climate: climate(humidity: 95, airflow: 0.9),
      ),
      0,
    );
    final risk = PlantHealthRules.moldProbability(
      stage: PlantStage.flowering,
      strain: strain,
      climate: climate(humidity: 95, airflow: 0.05),
    );
    expect(risk, greaterThan(0));
    expect(risk, lessThanOrEqualTo(0.1));
  });

  test('death causes are classified in deterministic priority order', () {
    expect(
      PlantHealthRules.deathCause(
        mold: true,
        rootHealth: 0,
        nutrients: 99,
        temperatureCelsius: 45,
      ),
      PlantDeathCause.mold,
    );
    expect(
      PlantHealthRules.deathCause(
        mold: false,
        rootHealth: 0,
        nutrients: 99,
        temperatureCelsius: 45,
      ),
      PlantDeathCause.rootRot,
    );
    expect(
      PlantHealthRules.deathCause(
        mold: false,
        rootHealth: 20,
        nutrients: 99,
        temperatureCelsius: 24,
      ),
      PlantDeathCause.nutrientBurn,
    );
    expect(
      PlantHealthRules.deathCause(
        mold: false,
        rootHealth: 20,
        nutrients: 40,
        temperatureCelsius: 45,
      ),
      PlantDeathCause.heat,
    );
    expect(
      PlantHealthRules.deathCause(
        mold: false,
        rootHealth: 20,
        nutrients: 40,
        temperatureCelsius: 5,
      ),
      PlantDeathCause.cold,
    );
  });
}
