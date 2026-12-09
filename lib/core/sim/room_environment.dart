import 'package:growcrafter_academy/core/config/climate_config.dart';

/// Immutable baseline environment of the player's room.
final class RoomEnvironment {
  /// Creates a validated room environment.
  const RoomEnvironment({
    this.temperatureCelsius = initialRoomTemperatureCelsius,
    this.relativeHumidityPercent = initialRoomHumidityPercent,
  }) {
    if (!temperatureCelsius.isFinite ||
        temperatureCelsius < minimumRoomTemperatureCelsius ||
        temperatureCelsius > maximumRoomTemperatureCelsius) {
      throw ArgumentError.value(temperatureCelsius, 'temperatureCelsius');
    }
    if (!relativeHumidityPercent.isFinite ||
        relativeHumidityPercent < 0 ||
        relativeHumidityPercent > 100) {
      throw ArgumentError.value(
        relativeHumidityPercent,
        'relativeHumidityPercent',
      );
    }
  }

  /// Restores the room environment from JSON.
  factory fromJson(Map<String, Object?> json) {
    final temperature = json['temperatureCelsius'];
    final humidity = json['relativeHumidityPercent'];
    if (temperature is! num || humidity is! num) {
      throw const FormatException('Invalid room.environment values.');
    }
    return RoomEnvironment(
      temperatureCelsius: temperature.toDouble(),
      relativeHumidityPercent: humidity.toDouble(),
    );
  }

  /// Baseline room temperature in degrees Celsius.
  final double temperatureCelsius;
  /// Baseline relative humidity from 0 to 100 percent.
  final double relativeHumidityPercent;

  /// Returns an updated immutable environment.
  RoomEnvironment copyWith({
    double? temperatureCelsius,
    double? relativeHumidityPercent,
  }) => RoomEnvironment(
    temperatureCelsius: temperatureCelsius ?? this.temperatureCelsius,
    relativeHumidityPercent:
        relativeHumidityPercent ?? this.relativeHumidityPercent,
  );

  /// Serializes the environment.
  Map<String, Object?> toJson() => <String, Object?>{
    'temperatureCelsius': temperatureCelsius,
    'relativeHumidityPercent': relativeHumidityPercent,
  };
}
