import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/core/sim/climate/climate_equipment.dart';
import 'package:growcrafter_academy/core/sim/climate/room_climate.dart';
import 'package:growcrafter_academy/core/sim/climate/tent_climate.dart';
import 'package:growcrafter_academy/core/sim/room_environment.dart';

void main() {
  final baseline = RoomEnvironment();

  test('room daily cycle is deterministic and remains within bounds', () {
    final instant = DateTime.utc(2026, 6, 21, 14);
    final first = RoomClimate.at(baseline: baseline, simTimeUtc: instant);
    final second = RoomClimate.at(baseline: baseline, simTimeUtc: instant);

    expect(first.temperatureCelsius, second.temperatureCelsius);
    expect(first.relativeHumidityPercent, second.relativeHumidityPercent);
    expect(first.temperatureCelsius, inInclusiveRange(-10, 60));
    expect(first.relativeHumidityPercent, inInclusiveRange(0, 100));
    final early = RoomClimate.at(
      baseline: baseline,
      simTimeUtc: DateTime.utc(2026, 6, 21, 3),
    );
    expect(first.temperatureCelsius, greaterThan(early.temperatureCelsius));
  });

  test('seasonal room cycle is deterministic and shifts temperature', () {
    final spring = RoomClimate.at(
      baseline: baseline,
      simTimeUtc: DateTime.utc(2026, 4, 1, 14),
      includeSeasonalCycle: true,
    );
    final autumn = RoomClimate.at(
      baseline: baseline,
      simTimeUtc: DateTime.utc(2026, 10, 1, 14),
      includeSeasonalCycle: true,
    );

    expect(spring.temperatureCelsius, greaterThan(autumn.temperatureCelsius));
    expect(spring.relativeHumidityPercent, inInclusiveRange(0, 100));
    expect(autumn.temperatureCelsius, inInclusiveRange(-10, 60));
  });

  test('lamp heat increases tent temperature and ventilation reduces it', () {
    final room = RoomClimate.at(
      baseline: baseline,
      simTimeUtc: DateTime.utc(2026, 6, 21, 14),
    );
    const weakExhaust = ClimateEquipmentProfile(
      tentVolumeCubicMeters: 1,
      lampHeatLoad: 0.8,
      exhaustEffectiveness: 0.1,
      circulationEffectiveness: 0.1,
      filterResistance: 0.1,
    );
    const strongExhaust = ClimateEquipmentProfile(
      tentVolumeCubicMeters: 1,
      lampHeatLoad: 0.8,
      exhaustEffectiveness: 0.9,
      circulationEffectiveness: 0.1,
      filterResistance: 0.1,
    );

    final hot = TentClimate.calculate(
      room: room,
      equipment: weakExhaust,
      lampOn: true,
      plantTranspirationLoad: 0.2,
    );
    final ventilated = TentClimate.calculate(
      room: room,
      equipment: strongExhaust,
      lampOn: true,
      plantTranspirationLoad: 0.2,
    );
    final lampOff = TentClimate.calculate(
      room: room,
      equipment: weakExhaust,
      lampOn: false,
      plantTranspirationLoad: 0.2,
    );

    expect(hot.temperatureCelsius, greaterThan(ventilated.temperatureCelsius));
    expect(hot.temperatureCelsius, greaterThan(lampOff.temperatureCelsius));
  });

  test('higher exhaust effectiveness lowers humidity from plant load', () {
    final room = RoomClimate.at(
      baseline: baseline,
      simTimeUtc: DateTime.utc(2026, 6, 21, 12),
    );
    final low = TentClimate.calculate(
      room: room,
      equipment: const ClimateEquipmentProfile(
        tentVolumeCubicMeters: 1,
        lampHeatLoad: 0.5,
        exhaustEffectiveness: 0.1,
        circulationEffectiveness: 0.2,
        filterResistance: 0.1,
      ),
      lampOn: true,
      plantTranspirationLoad: 0.9,
    );
    final high = TentClimate.calculate(
      room: room,
      equipment: const ClimateEquipmentProfile(
        tentVolumeCubicMeters: 1,
        lampHeatLoad: 0.5,
        exhaustEffectiveness: 0.9,
        circulationEffectiveness: 0.2,
        filterResistance: 0.1,
      ),
      lampOn: true,
      plantTranspirationLoad: 0.9,
    );

    expect(high.relativeHumidityPercent, lessThan(low.relativeHumidityPercent));
  });

  test('tent climate snapshot round-trips with bounded values', () {
    const climate = TentClimate(
      temperatureCelsius: 24,
      relativeHumidityPercent: 58,
      airExchangeEffectiveness: 0.72,
    );

    expect(TentClimate.fromJson(climate.toJson()).toJson(), climate.toJson());
    const phased = TentClimate(
      temperatureCelsius: 25,
      relativeHumidityPercent: 55,
      airExchangeEffectiveness: 0.72,
      dayTempCelsius: 27,
      nightTempCelsius: 21,
    );
    expect(phased.difCelsius, 6);
    expect(TentClimate.fromJson(phased.toJson()).difCelsius, 6);
    expect(
      TentClimate.fromJson({
        'temperatureCelsius': 24,
        'relativeHumidityPercent': 58,
        'airExchangeEffectiveness': 0.72,
      }).difCelsius,
      isNull,
    );
    expect(
      () => TentClimate.fromJson({
        'temperatureCelsius': 80,
        'relativeHumidityPercent': 55,
        'airExchangeEffectiveness': 0.5,
      }),
      throwsFormatException,
    );
  });

  test('basic equipment maps physical values and smooths minute updates', () {
    const equipment = ClimateEquipmentSetup.basic;
    expect(equipment.lamp.lightFactor, 1);
    expect(equipment.timer.hoursOn, 18);
    expect(equipment.timer.isOnAt(12), isTrue);
    expect(equipment.timer.isOnAt(2), isFalse);

    final room = RoomClimate.at(
      baseline: baseline,
      simTimeUtc: DateTime.utc(2026, 6, 21, 12),
    );
    final target = TentClimate.calculate(
      room: room,
      equipment: equipment.toClimateProfile(),
      lampOn: true,
      plantTranspirationLoad: 0.2,
    );
    const previous = TentClimate(
      temperatureCelsius: 20,
      relativeHumidityPercent: 50,
      airExchangeEffectiveness: 0.2,
    );
    final smoothed = TentClimate.advanceMinute(
      room: room,
      equipment: equipment,
      simTimeUtc: DateTime.utc(2026, 6, 21, 12),
      plantTranspirationLoad: 0.2,
      previous: previous,
    );

    expect(
      smoothed.temperatureCelsius,
      inInclusiveRange(20, target.temperatureCelsius),
    );
    expect(
      smoothed.relativeHumidityPercent,
      inInclusiveRange(50, target.relativeHumidityPercent),
    );
    expect(smoothed.dayTempCelsius, smoothed.temperatureCelsius);
    expect(smoothed.nightTempCelsius, isNull);
    final night = TentClimate.advanceMinute(
      room: room,
      equipment: equipment,
      simTimeUtc: DateTime.utc(2026, 6, 21, 2),
      plantTranspirationLoad: 0.2,
      previous: smoothed,
    );
    expect(night.dayTempCelsius, smoothed.temperatureCelsius);
    expect(night.nightTempCelsius, night.temperatureCelsius);
    expect(night.difCelsius, isNotNull);
    final measurement = equipment.measure(
      temperatureCelsius: target.temperatureCelsius,
      relativeHumidityPercent: target.relativeHumidityPercent,
    );
    expect(measurement.temperatureCelsius, target.temperatureCelsius + 0.2);
    expect(
      measurement.relativeHumidityPercent,
      target.relativeHumidityPercent - 1,
    );
  });

  test('tent climate remains bounded and rejects invalid equipment values', () {
    final room = RoomClimate.at(
      baseline: baseline,
      simTimeUtc: DateTime.utc(2026),
    );
    expect(
      () => TentClimate.calculate(
        room: room,
        equipment: const ClimateEquipmentProfile(
          tentVolumeCubicMeters: 0,
          lampHeatLoad: 1,
          exhaustEffectiveness: 0.5,
          circulationEffectiveness: 0.5,
          filterResistance: 0.2,
        ),
        lampOn: true,
        plantTranspirationLoad: 0.5,
      ),
      throwsArgumentError,
    );
    final result = TentClimate.calculate(
      room: room,
      equipment: ClimateEquipmentProfile.basic,
      lampOn: true,
      plantTranspirationLoad: 1,
    );
    expect(result.temperatureCelsius, inInclusiveRange(-10, 60));
    expect(result.relativeHumidityPercent, inInclusiveRange(0, 100));
  });
}
