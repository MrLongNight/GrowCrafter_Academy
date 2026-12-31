import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/core/sim/climate/climate_equipment.dart';
import 'package:growcrafter_academy/core/sim/climate/room_climate.dart';
import 'package:growcrafter_academy/core/sim/climate/tent_climate.dart';
import 'package:growcrafter_academy/core/sim/equipment_setup.dart';

void main() {
  const room = RoomClimate(
    temperatureCelsius: 22,
    relativeHumidityPercent: 55,
  );
  const equipment = ClimateEquipmentSetup(
    tentVolumeCubicMeters: 1,
    lamp: LedLamp(
      powerWatts: 100,
      efficiency: 0.4,
      distanceCentimeters: 30,
    ),
    exhaust: ExhaustFan(airflowCubicMetersPerHour: 30),
    filter: CarbonFilter(resistance: 0.15),
    circulation: CirculationFan(airMovement: 0.35),
    sensor: ClimateSensor(),
    timer: LightTimer(onHour: 6, offHour: 18),
  );

  test('samples the active phase and preserves the other phase', () {
    final day = TentClimate.advanceMinute(
      room: room,
      equipment: equipment,
      simTimeUtc: DateTime.utc(2026, 12, 31, 12),
      plantTranspirationLoad: 0,
    );
    expect(day.dayTempCelsius, day.temperatureCelsius);
    expect(day.nightTempCelsius, isNull);
    expect(day.difCelsius, isNull);

    final night = TentClimate.advanceMinute(
      room: room,
      equipment: equipment,
      simTimeUtc: DateTime.utc(2026, 12, 31, 20),
      plantTranspirationLoad: 0,
      previous: day,
    );
    expect(night.dayTempCelsius, day.dayTempCelsius);
    expect(night.nightTempCelsius, night.temperatureCelsius);
    expect(
      night.difCelsius,
      day.dayTempCelsius! - night.nightTempCelsius!,
    );
  });

  test('legacy JSON defaults phase samples to null', () {
    final legacy = TentClimate(
      temperatureCelsius: 22,
      relativeHumidityPercent: 55,
      airExchangeEffectiveness: 0.5,
    ).toJson()
      ..remove('dayTempCelsius')
      ..remove('nightTempCelsius');

    final restored = TentClimate.fromJson(legacy);
    expect(restored.dayTempCelsius, isNull);
    expect(restored.nightTempCelsius, isNull);
    expect(restored.difCelsius, isNull);
  });

  test('copyWith updates and explicitly clears phase samples', () {
    final climate = TentClimate(
      temperatureCelsius: 22,
      relativeHumidityPercent: 55,
      airExchangeEffectiveness: 0.5,
      dayTempCelsius: 24,
      nightTempCelsius: 20,
    );
    final copied = climate.copyWith(
      dayTempCelsius: 25,
      clearNightTempCelsius: true,
    );
    expect(copied.dayTempCelsius, 25);
    expect(copied.nightTempCelsius, isNull);
    expect(copied.difCelsius, isNull);
  });
}
