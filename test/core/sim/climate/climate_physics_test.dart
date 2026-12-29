import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/core/sim/climate/climate_physics.dart';

void main() {
  test('Magnus SVP and air VPD match the reference example', () {
    expect(
      saturationVaporPressureKpa(26),
      closeTo(3.36, 0.03),
    );
    expect(
      airVaporPressureDeficitKpa(
        airTemperatureCelsius: 26,
        relativeHumidityPercent: 60,
      ),
      closeTo(1.34, 0.03),
    );
  });

  test('leaf VPD distinguishes a cooler LED leaf from room air', () {
    expect(
      leafVaporPressureDeficitKpa(
        airTemperatureCelsius: 26,
        leafTemperatureCelsius: 24,
        relativeHumidityPercent: 60,
      ),
      closeTo(0.96, 0.03),
    );
  });

  test('dew point and leaf condensation use leaf surface temperature', () {
    final dewPoint = dewPointCelsius(
      airTemperatureCelsius: 24,
      relativeHumidityPercent: 53,
    );
    expect(dewPoint, closeTo(14.1, 0.3));
    expect(
      isLeafCondensationRisk(
        airTemperatureCelsius: 24,
        leafTemperatureCelsius: dewPoint,
        relativeHumidityPercent: 53,
      ),
      isTrue,
    );
    expect(
      isLeafCondensationRisk(
        airTemperatureCelsius: 24,
        leafTemperatureCelsius: dewPoint + 2,
        relativeHumidityPercent: 53,
      ),
      isFalse,
    );
  });

  test('invalid humidity is rejected instead of producing infinities', () {
    expect(
      () => dewPointCelsius(
        airTemperatureCelsius: 24,
        relativeHumidityPercent: 0,
      ),
      throwsArgumentError,
    );
  });
}
