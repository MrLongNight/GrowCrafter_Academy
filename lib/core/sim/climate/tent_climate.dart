// Climate factories stay grouped with their calculation and JSON behavior.
// ignore_for_file: sort_constructors_first

import 'package:growcrafter_academy/core/config/climate_config.dart';
import 'package:growcrafter_academy/core/sim/climate/climate_equipment.dart';
import 'package:growcrafter_academy/core/sim/climate/climate_equipment_profile.dart';
import 'package:growcrafter_academy/core/sim/climate/room_climate.dart';

export 'package:growcrafter_academy/core/sim/climate/climate_equipment_profile.dart';

/// Calculated tent conditions after equipment and plant load are applied.
final class TentClimate {
  /// Creates a calculated tent climate.
  const TentClimate({
    required this.temperatureCelsius,
    required this.relativeHumidityPercent,
    required this.airExchangeEffectiveness,
    this.dayTempCelsius,
    this.nightTempCelsius,
  });

  /// Tent temperature in degrees Celsius.
  final double temperatureCelsius;

  /// Tent relative humidity from 0 to 100 percent.
  final double relativeHumidityPercent;

  /// Effective air exchange after filter resistance.
  final double airExchangeEffectiveness;

  final double? dayTempCelsius;
  final double? nightTempCelsius;

  /// Day minus night temperature, unavailable until both phases are sampled.
  double? get difCelsius => dayTempCelsius == null || nightTempCelsius == null
      ? null
      : dayTempCelsius! - nightTempCelsius!;

  /// Copies this snapshot, optionally clearing either phase sample.
  TentClimate copyWith({
    double? temperatureCelsius,
    double? relativeHumidityPercent,
    double? airExchangeEffectiveness,
    double? dayTempCelsius,
    bool clearDayTempCelsius = false,
    double? nightTempCelsius,
    bool clearNightTempCelsius = false,
  }) => TentClimate(
    temperatureCelsius: temperatureCelsius ?? this.temperatureCelsius,
    relativeHumidityPercent:
        relativeHumidityPercent ?? this.relativeHumidityPercent,
    airExchangeEffectiveness:
        airExchangeEffectiveness ?? this.airExchangeEffectiveness,
    dayTempCelsius: clearDayTempCelsius
        ? null
        : dayTempCelsius ?? this.dayTempCelsius,
    nightTempCelsius: clearNightTempCelsius
        ? null
        : nightTempCelsius ?? this.nightTempCelsius,
  );

  /// Serializes the current climate for deterministic minute smoothing.
  Map<String, Object?> toJson() => {
    'temperatureCelsius': temperatureCelsius,
    'relativeHumidityPercent': relativeHumidityPercent,
    'airExchangeEffectiveness': airExchangeEffectiveness,
    'dayTempCelsius': dayTempCelsius,
    'nightTempCelsius': nightTempCelsius,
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

    double? optionalTemperature(String key) {
      final value = json[key];
      if (value == null) return null;
      if (value is! num ||
          !value.toDouble().isFinite ||
          value < minimumClimateTemperatureCelsius ||
          value > maximumClimateTemperatureCelsius) {
        throw FormatException('Invalid tent climate.$key.');
      }
      return value.toDouble();
    }

    return TentClimate(
      dayTempCelsius: optionalTemperature('dayTempCelsius'),
      nightTempCelsius: optionalTemperature('nightTempCelsius'),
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
  factory TentClimate.advanceMinute({
    required RoomClimate room,
    required ClimateEquipmentSetup equipment,
    required DateTime simTimeUtc,
    required double plantTranspirationLoad,
    TentClimate? previous,
  }) {
    final lampOn = equipment.timer.isOnAt(simTimeUtc.toUtc().hour);
    final target = TentClimate.calculate(
      room: room,
      equipment: equipment.toClimateProfile(),
      lampOn: lampOn,
      plantTranspirationLoad: plantTranspirationLoad,
    );
    final temperature = previous == null
        ? target.temperatureCelsius
        : previous.temperatureCelsius +
              (target.temperatureCelsius - previous.temperatureCelsius) *
                  climateSmoothingFactor;
    return TentClimate(
      temperatureCelsius: temperature,
      dayTempCelsius: lampOn ? temperature : previous?.dayTempCelsius,
      nightTempCelsius: lampOn ? previous?.nightTempCelsius : temperature,
      relativeHumidityPercent:
          (previous?.relativeHumidityPercent ??
                  target.relativeHumidityPercent) +
              (target.relativeHumidityPercent -
                      (previous?.relativeHumidityPercent ??
                          target.relativeHumidityPercent)) *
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
          (room.temperatureCelsius + retainedHeat - circulationCooling).clamp(
            minimumClimateTemperatureCelsius,
            maximumClimateTemperatureCelsius,
          ),
      relativeHumidityPercent:
          (room.relativeHumidityPercent +
                  humidityLoad * climateTranspirationHumidityGain -
                  humidityRelief)
              .clamp(
                minimumClimateHumidityPercent,
                maximumClimateHumidityPercent,
              ),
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
