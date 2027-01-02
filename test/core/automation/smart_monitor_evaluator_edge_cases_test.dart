import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/core/automation/smart_monitor_capabilities.dart';
import 'package:growcrafter_academy/core/automation/smart_monitor_config.dart';
import 'package:growcrafter_academy/core/automation/smart_monitor_evaluator.dart';
import 'package:growcrafter_academy/core/sim/climate/room_climate.dart';
import 'package:growcrafter_academy/core/sim/equipment_setup.dart';

void main() {
  final capabilities = SmartMonitorCapabilities.fromJson({
    'products': [
      {
        'product_id': 'remote-temp-probe',
        'remote_telemetry': true,
        'remote_channels': ['temperatureCelsius'],
        'alarm_channels': ['tempHigh'],
      },
    ],
  });
  final equipment = EquipmentSetup(
    items: {
      'probe': EquipmentItemState(
        id: 'probe',
        type: 'remote-temp-probe',
        tier: 'basic',
      ),
    },
  );
  final climate = RoomClimate(
    temperatureCelsius: 22,
    relativeHumidityPercent: 50,
  );
  final now = DateTime.utc(2027, 1, 2, 12);
  const channel = SmartTelemetryChannel.tempHigh;

  SmartMonitorEvaluator evaluator() =>
      SmartMonitorEvaluator(capabilities: capabilities);

  SmartMonitorConfig config({bool enabled = true, int cooldownMinutes = 0}) =>
      SmartMonitorConfig(
        quietHoursStartHour: 0,
        quietHoursEndHour: 0,
        rules: [
          SmartAlertRule(
            channel: channel,
            enabled: enabled,
            maxThreshold: 30,
            cooldownMinutes: cooldownMinutes,
          ),
        ],
      );

  List<SmartAlertEvent> evaluate(
    Map<String, Object?> readings, {
    SmartMonitorConfig? monitorConfig,
    Map<SmartTelemetryChannel, DateTime> lastFiredAt = const {},
  }) => evaluator().evaluate(
    nowUtc: now,
    equipment: equipment,
    roomClimate: climate,
    remoteReadings: readings,
    config: monitorConfig ?? config(),
    lastFiredAt: lastFiredAt,
  );

  test('does not alert at the exact upper threshold', () {
    expect(evaluate({'temperatureCelsius': 30}), isEmpty);
  });

  test('alerts immediately above the upper threshold', () {
    final events = evaluate({'temperatureCelsius': 30.01});
    expect(events, hasLength(1));
    expect(events.single.channel, channel);
    expect(events.single.observedValue, 30.01);
  });

  test('does not alert when the rule is disabled', () {
    expect(
      evaluate({
        'temperatureCelsius': 35,
      }, monitorConfig: config(enabled: false)),
      isEmpty,
    );
  });

  test('does not alert when telemetry is missing or non-numeric', () {
    expect(evaluate({}), isEmpty);
    expect(evaluate({'temperatureCelsius': '35'}), isEmpty);
  });

  test('suppresses alerts during the configured cooldown', () {
    expect(
      evaluate(
        {'temperatureCelsius': 35},
        monitorConfig: config(cooldownMinutes: 30),
        lastFiredAt: {channel: now.subtract(const Duration(minutes: 29))},
      ),
      isEmpty,
    );
  });

  test('allows an alert when the cooldown has elapsed', () {
    expect(
      evaluate(
        {'temperatureCelsius': 35},
        monitorConfig: config(cooldownMinutes: 30),
        lastFiredAt: {channel: now.subtract(const Duration(minutes: 30))},
      ),
      hasLength(1),
    );
  });
}
