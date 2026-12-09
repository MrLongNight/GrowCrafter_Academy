import 'package:growcrafter_academy/core/config/climate_config.dart';
import 'package:growcrafter_academy/core/sim/climate/climate_equipment.dart';
import 'package:growcrafter_academy/core/sim/climate/room_climate.dart';

/// Abstract equipment inputs for the tent climate simulation.
final class ClimateEquipmentProfile {
  /// Creates a validated equipment profile.
  const ClimateEquipmentProfile({
    required this.tentVolumeCubicMeters,
    required this.lampHeatLoad,
    required this.exhaustEffectiveness,
    required this.circulationEffectiveness,
    required this.filterResistance,
  });

  /// Relative tent size; must be positive.
  final double tentVolumeCubicMeters;

  /// Lamp heat load in normalized game units.
  final double lampHeatLoad;

  /// Exhaust effectiveness from 0 to 1.
  final double exhaustEffectiveness;

  /// Internal circulation effectiveness from 0 to 1.
  final double circulationEffectiveness;

  /// Filter airflow resistance from 0 to 1.
  final double filterResistance;

  /// Baseline equipment profile used before upgrades are installed.
  static const ClimateEquipmentProfile basic = ClimateEquipmentProfile(
    tentVolumeCubicMeters: 1.0,
    lampHeatLoad: 0.55,
    exhaustEffectiveness: 0.55,
    circulationEffectiveness: 0.35,
    filterResistance: 0.15,
  );
}

/// Calculated tent conditions after equipment and plant load are applied.
final class TentClimate {
  /// Creates a calculated tent climate.
  const TentClimate({
    required this.temperatureCelsius,
    required this.relativeHumidityPercent,
    required this.airExchangeEffectiveness,
  });

  /// Tent temperature in degrees Celsius.
  final double temperatureCelsius;

  /// Tent relative humidity from 0 to 100 percent.
  final double relativeHumidityPercent;

  /// Effective air exchange after filter resistance.
  final double airExchangeEffectiveness;

  /// Serializes the current climate for deterministic minute smoothing.
  Map<String, Object?> toJson() => {
    'temperatureCelsius': temperatureCelsius,
    'relativeHumidityPercent': relativeHumidityPercent,
    'airExchangeEffectiveness': airExchangeEffectiveness,
  };

  /// Restores a previously persisted climate snapshot.
  factory TentClimate.fromJson(Map<String, Object?> json) {
    double read(String key, double minimum, double maximum) {
      final value = json[key];
      if (value is! num ||
          !value.toDouble().isFinite ||
          value < minimum ||
          value > maximum) {
        throw FormatException('Invalid tent climate.$key.');
      }
      return value.toDouble();
    }

    return TentClimate(
      temperatureCelsius: read(
        'temperatureCelsius',
        minimumClimateTemperatureCelsius,
        maximumClimateTemperatureCelsius,
      ),
      relativeHumidityPercent: read(
        'relativeHumidityPercent',
        minimumClimateHumidityPercent,
        maximumClimateHumidityPercent,
      ),
      airExchangeEffectiveness: read('airExchangeEffectiveness', 0, 1),
    );
  }

  /// Advances tent climate by one minute without overshooting its target.
  static TentClimate advanceMinute({
    required RoomClimate room,
    required ClimateEquipmentSetup equipment,
    required DateTime simTimeUtc,
    required double plantTranspirationLoad,
    TentClimate? previous,
  }) {
    final target = TentClimate.calculate(
      room: room,
      equipment: equipment.toClimateProfile(),
      lampOn: equipment.timer.isOnAt(simTimeUtc.toUtc().hour),
      plantTranspirationLoad: plantTranspirationLoad,
    );
    if (previous == null) return target;
    return TentClimate(
      temperatureCelsius:
          previous.temperatureCelsius +
          (target.temperatureCelsius - previous.temperatureCelsius) *
              climateSmoothingFactor,
      relativeHumidityPercent:
          previous.relativeHumidityPercent +
          (target.relativeHumidityPercent - previous.relativeHumidityPercent) *
              climateSmoothingFactor,
      airExchangeEffectiveness: target.airExchangeEffectiveness,
    );
  }

  /// Calculates tent climate from the room and equipment profile.
  factory TentClimate.calculate({
    required RoomClimate room,
    required ClimateEquipmentProfile equipment,
    required bool lampOn,
    required double plantTranspirationLoad,
  }) {
    _validateEquipment(equipment);
    if (!plantTranspirationLoad.isFinite ||
        plantTranspirationLoad < 0 ||
        plantTranspirationLoad > 1) {
      throw ArgumentError.value(
        plantTranspirationLoad,
        'plantTranspirationLoad',
      );
    }

    final exchange =
        (equipment.exhaustEffectiveness * (1 - equipment.filterResistance))
            .clamp(0, 1)
            .toDouble();
    final heat = lampOn ? equipment.lampHeatLoad : 0.0;
    final retainedHeat =
        heat *
        (1 - exchange * climateVentilationHeatRelief) /
        equipment.tentVolumeCubicMeters;
    final circulationCooling =
        equipment.circulationEffectiveness * climateCirculationCooling;
    final humidityLoad =
        plantTranspirationLoad *
        (1 - exchange * climateVentilationHumidityRelief);
    final humidityRelief =
        exchange *
        (room.relativeHumidityPercent - climateTargetHumidityPercent) *
        climateVentilationHumidityRelief;

    return TentClimate(
      temperatureCelsius:
          (room.temperatureCelsius + retainedHeat - circulationCooling)
              .clamp(
                minimumClimateTemperatureCelsius,
                maximumClimateTemperatureCelsius,
              )
              .toDouble(),
      relativeHumidityPercent:
          (room.relativeHumidityPercent +
                  humidityLoad * climateTranspirationHumidityGain -
                  humidityRelief)
              .clamp(
                minimumClimateHumidityPercent,
                maximumClimateHumidityPercent,
              )
              .toDouble(),
      airExchangeEffectiveness: exchange,
    );
  }
}

void _validateEquipment(ClimateEquipmentProfile equipment) {
  if (!equipment.tentVolumeCubicMeters.isFinite ||
      equipment.tentVolumeCubicMeters <= 0 ||
      !equipment.lampHeatLoad.isFinite ||
      equipment.lampHeatLoad < 0) {
    throw ArgumentError('Invalid climate equipment profile.');
  }
  for (final value in [
    equipment.exhaustEffectiveness,
    equipment.circulationEffectiveness,
    equipment.filterResistance,
  ]) {
    if (!value.isFinite || value < 0 || value > 1) {
      throw ArgumentError('Climate equipment effectiveness must be 0..1.');
    }
  }
}
