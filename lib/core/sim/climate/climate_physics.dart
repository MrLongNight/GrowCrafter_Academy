import 'dart:math' as math;

/// Saturation vapor pressure in kPa using the simulation reference Magnus
/// constants (17.2694 and 238.3 °C).
double saturationVaporPressureKpa(double temperatureCelsius) {
  _requireFinite(temperatureCelsius, 'temperatureCelsius');
  return 0.61078 *
      math.exp(17.2694 * temperatureCelsius / (temperatureCelsius + 238.3));
}

/// Vapor pressure deficit of room air in kPa.
double airVaporPressureDeficitKpa({
  required double airTemperatureCelsius,
  required double relativeHumidityPercent,
}) {
  _requireHumidity(relativeHumidityPercent);
  return saturationVaporPressureKpa(airTemperatureCelsius) *
      (1 - relativeHumidityPercent / 100);
}

/// Leaf VPD in kPa, accounting for leaf-surface temperature separately.
double leafVaporPressureDeficitKpa({
  required double airTemperatureCelsius,
  required double leafTemperatureCelsius,
  required double relativeHumidityPercent,
}) {
  _requireHumidity(relativeHumidityPercent);
  return saturationVaporPressureKpa(leafTemperatureCelsius) -
      saturationVaporPressureKpa(airTemperatureCelsius) *
          relativeHumidityPercent /
          100;
}

/// Dew point in °C for room air, using the same Magnus constants as SVP.
double dewPointCelsius({
  required double airTemperatureCelsius,
  required double relativeHumidityPercent,
}) {
  _requireHumidity(relativeHumidityPercent);
  final gamma = math.log(relativeHumidityPercent / 100) +
      17.2694 * airTemperatureCelsius /
          (airTemperatureCelsius + 238.3);
  return 238.3 * gamma / (17.2694 - gamma);
}

/// Whether a leaf surface is at or below the calculated dew point.
bool isLeafCondensationRisk({
  required double airTemperatureCelsius,
  required double leafTemperatureCelsius,
  required double relativeHumidityPercent,
}) =>
    leafTemperatureCelsius <=
    dewPointCelsius(
      airTemperatureCelsius: airTemperatureCelsius,
      relativeHumidityPercent: relativeHumidityPercent,
    );

void _requireHumidity(double value) {
  _requireFinite(value, 'relativeHumidityPercent');
  if (value <= 0 || value > 100) {
    throw ArgumentError.value(value, 'relativeHumidityPercent');
  }
}

void _requireFinite(double value, String name) {
  if (!value.isFinite) throw ArgumentError.value(value, name);
}
