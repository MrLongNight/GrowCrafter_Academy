// ignore_for_file: sort_constructors_first

import 'dart:math' as math;

import 'package:growcrafter_academy/core/config/climate_config.dart';
import 'package:growcrafter_academy/core/sim/room_environment.dart';

/// Calculated room conditions at one deterministic simulation instant.
final class RoomClimate {
  /// Creates a validated climate snapshot.
  const RoomClimate({
    required this.temperatureCelsius,
    required this.relativeHumidityPercent,
  });

  /// Room temperature in degrees Celsius.
  final double temperatureCelsius;

  /// Room relative humidity from 0 to 100 percent.
  final double relativeHumidityPercent;

  /// Calculates a repeatable daily room cycle from the saved baseline.
  factory RoomClimate.at({
    required RoomEnvironment baseline,
    required DateTime simTimeUtc,
    bool includeSeasonalCycle = false,
  }) {
    final instant = simTimeUtc.toUtc();
    final hour = instant.hour + instant.minute / 60;
    final dailyAngle = 2 * math.pi * (hour - 9) / 24;
    final dailyTemperature =
        math.sin(dailyAngle) * roomDailyTemperatureAmplitudeCelsius;
    final dailyHumidity =
        -math.sin(dailyAngle) * roomDailyHumidityAmplitudePercent;
    final seasonalTemperature = includeSeasonalCycle
        ? math.sin(
                2 *
                    math.pi *
                    (instant
                            .difference(DateTime.utc(instant.year, 1, 1))
                            .inDays /
                        365.25),
              ) *
              roomSeasonalTemperatureAmplitudeCelsius
        : 0.0;

    return RoomClimate(
      temperatureCelsius:
          (baseline.temperatureCelsius + dailyTemperature + seasonalTemperature)
              .clamp(
                minimumClimateTemperatureCelsius,
                maximumClimateTemperatureCelsius,
              )
              .toDouble(),
      relativeHumidityPercent:
          (baseline.relativeHumidityPercent + dailyHumidity)
              .clamp(
                minimumClimateHumidityPercent,
                maximumClimateHumidityPercent,
              )
              .toDouble(),
    );
  }
}
