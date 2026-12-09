import 'package:growcrafter_academy/core/config/climate_config.dart';
import 'package:growcrafter_academy/core/events/game_event.dart';
import 'package:growcrafter_academy/core/config/plant_config.dart';
import 'package:growcrafter_academy/core/sim/climate/tent_climate.dart';
import 'package:growcrafter_academy/core/sim/genetics/strain_def.dart';
import 'package:growcrafter_academy/core/sim/plant_state.dart';

/// Deterministic risk calculations for plant health and disease pressure.
final class PlantHealthRules {
  /// Returns per-minute mold probability under the supplied conditions.
  static double moldProbability({
    required PlantStage stage,
    required StrainDef strain,
    required TentClimate climate,
    double? susceptibilityOverride,
  }) {
    if (stage != PlantStage.flowering ||
        climate.relativeHumidityPercent <= moldHumidityThresholdPercent ||
        climate.airExchangeEffectiveness >= moldMaximumAirExchangeForRisk) {
      return 0;
    }
    final humidityPressure =
        (climate.relativeHumidityPercent - moldHumidityThresholdPercent) /
        (100 - moldHumidityThresholdPercent);
    final airflowPressure =
        (moldMaximumAirExchangeForRisk -
            climate.airExchangeEffectiveness) /
        moldMaximumAirExchangeForRisk;
    final susceptibility = susceptibilityOverride ?? strain.moldSusceptibility;
    if (!susceptibility.isFinite || susceptibility < 0 || susceptibility > 1) {
      throw ArgumentError.value(susceptibility, 'susceptibilityOverride');
    }
    return (susceptibility *
            humidityPressure *
            airflowPressure *
            moldMaximumProbabilityPerMinute)
        .clamp(0, moldMaximumProbabilityPerMinute)
        .toDouble();
  }

  /// Maps the first fatal condition to its stable event cause.
  static PlantDeathCause deathCause({
    required bool mold,
    required double rootHealth,
    required double nutrients,
    required double temperatureCelsius,
  }) {
    if (mold) return PlantDeathCause.mold;
    if (rootHealth <= 0) return PlantDeathCause.rootRot;
    if (nutrients > 92) return PlantDeathCause.nutrientBurn;
    if (temperatureCelsius < plantLowTemperatureStressCelsius) {
      return PlantDeathCause.cold;
    }
    if (temperatureCelsius > plantHighTemperatureStressCelsius) {
      return PlantDeathCause.heat;
    }
    return PlantDeathCause.neglect;
  }
}
