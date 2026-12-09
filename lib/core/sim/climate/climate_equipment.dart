import 'package:growcrafter_academy/core/config/climate_config.dart';
import 'package:growcrafter_academy/core/sim/climate/climate_equipment_profile.dart';

/// LED lamp settings used by the basic equipment tier.
final class LedLamp {
  /// Creates a validated LED lamp.
  const LedLamp({
    required this.powerWatts,
    required this.efficiency,
    required this.distanceCentimeters,
  });

  /// Electrical power in watts.
  final double powerWatts;

  /// Fraction of electrical power converted to useful light, from 0 to 1.
  final double efficiency;

  /// Distance from the canopy in centimeters.
  final double distanceCentimeters;

  /// Relative light factor derived from power and distance.
  double get lightFactor =>
      (powerWatts / 100) * (30 / distanceCentimeters) * (efficiency / 0.4);
}

/// Exhaust fan capacity.
final class ExhaustFan {
  /// Creates an exhaust fan.
  const ExhaustFan({required this.airflowCubicMetersPerHour});

  /// Nominal air flow in cubic meters per hour.
  final double airflowCubicMetersPerHour;
}

/// Carbon filter airflow resistance.
final class CarbonFilter {
  /// Creates a filter with normalized resistance.
  const CarbonFilter({required this.resistance});

  /// Pressure loss factor from 0 to 1.
  final double resistance;
}

/// Internal circulation fan.
final class CirculationFan {
  /// Creates a circulation fan.
  const CirculationFan({required this.airMovement});

  /// Relative air movement from 0 to 1.
  final double airMovement;
}

/// Sensor accuracy for the in-game thermometer and hygrometer.
final class ClimateSensor {
  /// Creates a climate sensor.
  const ClimateSensor({
    this.temperatureErrorCelsius = 0,
    this.humidityErrorPercent = 0,
  });

  /// Signed temperature measurement offset.
  final double temperatureErrorCelsius;

  /// Signed relative humidity measurement offset.
  final double humidityErrorPercent;
}

/// Timer that controls the lamp using simulation-hour values.
final class LightTimer {
  /// Creates a validated daily timer.
  const LightTimer({required this.onHour, required this.offHour});

  /// Hour at which the lamp turns on.
  final int onHour;

  /// Hour at which the lamp turns off.
  final int offHour;

  /// Whether the lamp is on at [hour] in the simulation day.
  bool isOnAt(int hour) {
    if (hour < 0 ||
        hour > 23 ||
        onHour < 0 ||
        onHour > 23 ||
        offHour < 0 ||
        offHour > 23 ||
        onHour == offHour) {
      throw ArgumentError('Invalid light timer hours.');
    }
    if (onHour < offHour) return hour >= onHour && hour < offHour;
    return hour >= onHour || hour < offHour;
  }

  /// Number of daily lamp hours.
  int get hoursOn => (offHour - onHour + 24) % 24;
}

/// Complete immutable set of basic-tier climate equipment.
final class ClimateEquipmentSetup {
  /// Creates a validated equipment setup.
  const ClimateEquipmentSetup({
    required this.tentVolumeCubicMeters,
    required this.lamp,
    required this.exhaust,
    required this.filter,
    required this.circulation,
    required this.sensor,
    required this.timer,
  });

  /// Tent volume in cubic meters.
  final double tentVolumeCubicMeters;

  /// Installed LED lamp.
  final LedLamp lamp;

  /// Installed exhaust fan.
  final ExhaustFan exhaust;

  /// Installed carbon filter.
  final CarbonFilter filter;

  /// Installed circulation fan.
  final CirculationFan circulation;

  /// Installed thermometer and hygrometer.
  final ClimateSensor sensor;

  /// Installed timer.
  final LightTimer timer;

  /// Basic starter equipment with provisional balancing values.
  static const ClimateEquipmentSetup basic = ClimateEquipmentSetup(
    tentVolumeCubicMeters: 1,
    lamp: LedLamp(powerWatts: 100, efficiency: 0.4, distanceCentimeters: 30),
    exhaust: ExhaustFan(airflowCubicMetersPerHour: 30),
    filter: CarbonFilter(resistance: 0.15),
    circulation: CirculationFan(airMovement: 0.35),
    sensor: ClimateSensor(
      temperatureErrorCelsius: 0.2,
      humidityErrorPercent: -1,
    ),
    timer: LightTimer(onHour: 6, offHour: 0),
  );

  /// Returns a sensor reading with its configured, bounded measurement offsets.
  ClimateMeasurement measure({
    required double temperatureCelsius,
    required double relativeHumidityPercent,
  }) {
    _validate();
    return ClimateMeasurement(
      temperatureCelsius: (temperatureCelsius + sensor.temperatureErrorCelsius)
          .clamp(-10, 60)
          .toDouble(),
      relativeHumidityPercent:
          (relativeHumidityPercent + sensor.humidityErrorPercent)
              .clamp(0, 100)
              .toDouble(),
    );
  }

  /// Converts physical equipment values to the climate solver's normalized
  /// inputs.
  ClimateEquipmentProfile toClimateProfile() {
    _validate();
    final airExchange =
        exhaust.airflowCubicMetersPerHour /
        (tentVolumeCubicMeters * climateTargetAirExchangesPerHour);
    return ClimateEquipmentProfile(
      tentVolumeCubicMeters: tentVolumeCubicMeters,
      lampHeatLoad: lamp.powerWatts *
          (1 - lamp.efficiency) *
          climateLampHeatPerWattScale,
      exhaustEffectiveness: airExchange.clamp(0, 1).toDouble(),
      circulationEffectiveness: circulation.airMovement,
      filterResistance: filter.resistance,
    );
  }

  void _validate() {
    if (!tentVolumeCubicMeters.isFinite ||
        tentVolumeCubicMeters <= 0 ||
        !lamp.powerWatts.isFinite ||
        lamp.powerWatts <= 0 ||
        !lamp.efficiency.isFinite ||
        lamp.efficiency <= 0 ||
        lamp.efficiency > 1 ||
        !lamp.distanceCentimeters.isFinite ||
        lamp.distanceCentimeters <= 0 ||
        !exhaust.airflowCubicMetersPerHour.isFinite ||
        exhaust.airflowCubicMetersPerHour < 0 ||
        !filter.resistance.isFinite ||
        filter.resistance < 0 ||
        filter.resistance > 1 ||
        !circulation.airMovement.isFinite ||
        circulation.airMovement < 0 ||
        circulation.airMovement > 1 ||
        !sensor.temperatureErrorCelsius.isFinite ||
        sensor.temperatureErrorCelsius.abs() > thermometerMaximumErrorCelsius ||
        !sensor.humidityErrorPercent.isFinite ||
        sensor.humidityErrorPercent.abs() > hygrometerMaximumErrorPercent) {
      throw ArgumentError('Invalid climate equipment setup.');
    }
    timer.isOnAt(0);
  }
}

/// Measured climate values, including the sensor's configured offset.
final class ClimateMeasurement {
  /// Creates a climate measurement.
  const ClimateMeasurement({
    required this.temperatureCelsius,
    required this.relativeHumidityPercent,
  });

  /// Measured temperature in degrees Celsius.
  final double temperatureCelsius;

  /// Measured relative humidity in percent.
  final double relativeHumidityPercent;
}
