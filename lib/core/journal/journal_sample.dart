/// One validated environmental sample used by grow-journal charts.
final class JournalSample {
  /// Creates one environmental sample.
  factory JournalSample({
    required int timeSeconds,
    required double moisturePercent,
    required double temperatureCelsius,
    required double humidityPercent,
    required double stressPercent,
  }) {
    if (timeSeconds < 0 ||
        !_isPercent(moisturePercent) ||
        !_isPercent(humidityPercent) ||
        !_isPercent(stressPercent) ||
        !temperatureCelsius.isFinite) {
      throw ArgumentError('Invalid journal sample.');
    }
    return JournalSample._(
      timeSeconds: timeSeconds,
      moisturePercent: moisturePercent,
      temperatureCelsius: temperatureCelsius,
      humidityPercent: humidityPercent,
      stressPercent: stressPercent,
    );
  }

  /// Restores a validated sample.
  factory JournalSample.fromJson(Map<String, Object?> json) => JournalSample(
    timeSeconds: _readInt(json, 'timeSeconds'),
    moisturePercent: _readNumber(json, 'moisturePercent'),
    temperatureCelsius: _readNumber(json, 'temperatureCelsius'),
    humidityPercent: _readNumber(json, 'humidityPercent'),
    stressPercent: _readNumber(json, 'stressPercent'),
  );

  const JournalSample._({
    required this.timeSeconds,
    required this.moisturePercent,
    required this.temperatureCelsius,
    required this.humidityPercent,
    required this.stressPercent,
  });

  /// Simulation timestamp.
  final int timeSeconds;

  /// Substrate moisture percentage.
  final double moisturePercent;

  /// Room temperature in Celsius.
  final double temperatureCelsius;

  /// Relative humidity percentage.
  final double humidityPercent;

  /// Plant stress percentage.
  final double stressPercent;

  /// Serializes this sample.
  Map<String, Object?> toJson() => {
    'timeSeconds': timeSeconds,
    'moisturePercent': moisturePercent,
    'temperatureCelsius': temperatureCelsius,
    'humidityPercent': humidityPercent,
    'stressPercent': stressPercent,
  };


}

bool _isPercent(double value) => value.isFinite && value >= 0 && value <= 100;

int _readInt(Map<String, Object?> json, String key) {
  final value = json[key];
  if (value is! int) throw FormatException('Invalid journal field: $key.');
  return value;
}

double _readNumber(Map<String, Object?> json, String key) {
  final value = json[key];
  if (value is! num || !value.toDouble().isFinite) {
    throw FormatException('Invalid journal field: $key.');
  }
  return value.toDouble();
}
