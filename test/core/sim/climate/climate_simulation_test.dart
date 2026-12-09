import 'package:flutter_test/flutter_test.dart';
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

  test('tent climate remains bounded and rejects invalid equipment values', () {
    final room = RoomClimate.at(
      baseline: baseline,
      simTimeUtc: DateTime.utc(2026, 1, 1),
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
