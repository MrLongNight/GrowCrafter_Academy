import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/core/sim/equipment_setup.dart';
import 'package:growcrafter_academy/core/sim/room_environment.dart';

void main() {
  test('round-trips typed equipment setup', () {
    final setup = EquipmentSetup(
      items: {
        'lamp': EquipmentItemState(
          id: 'lamp',
          type: 'ledLamp',
          tier: 'basic',
          attributes: {'enabled': true},
        ),
      },
    );

    final restored = EquipmentSetup.fromJson(setup.toJson());

    expect(restored.items['lamp']?.type, 'ledLamp');
    expect(restored.items['lamp']?.attributes['enabled'], true);
    expect(restored.toJson(), setup.toJson());
  });

  test('rejects equipment key and item identifier mismatches', () {
    expect(
      () => EquipmentSetup(
        items: {
          'wrong-key': EquipmentItemState(
            id: 'lamp',
            type: 'ledLamp',
            tier: 'basic',
          ),
        },
      ),
      throwsArgumentError,
    );
  });

  test('room environment validates physical input bounds', () {
    final environment = RoomEnvironment();
    expect(environment.temperatureCelsius, 22);
    expect(environment.relativeHumidityPercent, 55);
    expect(
      () => environment.copyWith(relativeHumidityPercent: 101),
      throwsArgumentError,
    );
    expect(
      () => RoomEnvironment.fromJson({
        'temperatureCelsius': 22,
        'relativeHumidityPercent': -1,
      }),
      throwsArgumentError,
    );
  });
}
