import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/core/automation/smart_monitor_capabilities.dart';
import 'package:growcrafter_academy/core/automation/smart_monitor_config.dart';
import 'package:growcrafter_academy/core/automation/smart_monitor_evaluator.dart';
import 'package:growcrafter_academy/core/sim/climate/room_climate.dart';
import 'package:growcrafter_academy/core/sim/equipment_setup.dart';
import 'package:growcrafter_academy/l10n/generated/app_localizations.dart';
import 'package:growcrafter_academy/ui/phone/growlink_phone_sheet.dart';
import 'package:material_ui/material_ui.dart';

SmartMonitorCapabilities _capabilities() => SmartMonitorCapabilities.fromJson({
  'products': [
    {
      'product_id': 'remote_controller',
      'remote_telemetry': true,
      'remote_channels': [
        'lightStatus',
        'lightCycleAnomaly',
        'temperatureCelsius',
      ],
      'alarm_channels': ['lightCycleAnomaly', 'tempHigh'],
    },
  ],
});

EquipmentSetup _equipment({required int onHour, required int offHour}) =>
    EquipmentSetup(
      items: {
        'remote_controller': EquipmentItemState(
          id: 'remote_controller',
          type: 'remote_controller',
          tier: 'advanced',
        ),
        'timer_01': EquipmentItemState(
          id: 'timer_01',
          type: 'timer',
          tier: 'basic',
          attributes: {'onHour': onHour, 'offHour': offHour},
        ),
      },
    );

void main() {
  test('remote telemetry triggers configured temperature alarms', () {
    final evaluator = SmartMonitorEvaluator(capabilities: _capabilities());
    final remoteTelemetry = <String, Object?>{'temperatureCelsius': 35};
    final events = evaluator.evaluate(
      nowUtc: DateTime.utc(2026, 12, 31, 12),
      equipment: _equipment(onHour: 6, offHour: 18),
      roomClimate: const RoomClimate(
        temperatureCelsius: 22,
        relativeHumidityPercent: 55,
      ),
      remoteReadings: remoteTelemetry,
      config: SmartMonitorConfig(
        rules: [
          SmartAlertRule(
            channel: SmartTelemetryChannel.tempHigh,
            enabled: true,
          ),
        ],
        quietHoursStartHour: 0,
        quietHoursEndHour: 0,
      ),
    );

    expect(events, hasLength(1));
    expect(events.single.channel, SmartTelemetryChannel.tempHigh);
    expect(events.single.observedValue, 35);
    expect(events.single.occurredAtUtc, DateTime.utc(2026, 12, 31, 12));
  });

  test('timer feedback detects a light that contradicts its schedule', () {
    final evaluator = SmartMonitorEvaluator(capabilities: _capabilities());
    final events = evaluator.evaluate(
      nowUtc: DateTime.utc(2026, 12, 31, 12),
      equipment: _equipment(onHour: 6, offHour: 18),
      roomClimate: const RoomClimate(
        temperatureCelsius: 22,
        relativeHumidityPercent: 55,
      ),
      remoteReadings: const {'lightStatus': false},
      config: SmartMonitorConfig(
        rules: [
          SmartAlertRule(
            channel: SmartTelemetryChannel.lightCycleAnomaly,
            enabled: true,
          ),
        ],
        quietHoursStartHour: 0,
        quietHoursEndHour: 0,
      ),
    );

    expect(events, hasLength(1));
    expect(events.single.channel, SmartTelemetryChannel.lightCycleAnomaly);
    expect(events.single.observedValue, 1);
  });

  test('timer feedback respects overnight schedules and matching status', () {
    final evaluator = SmartMonitorEvaluator(capabilities: _capabilities());
    final config = SmartMonitorConfig(
      rules: [
        SmartAlertRule(
          channel: SmartTelemetryChannel.lightCycleAnomaly,
          enabled: true,
        ),
      ],
      quietHoursStartHour: 0,
      quietHoursEndHour: 0,
    );
    final expectedOn = evaluator.evaluate(
      nowUtc: DateTime.utc(2026, 12, 31, 23),
      equipment: _equipment(onHour: 20, offHour: 6),
      roomClimate: const RoomClimate(
        temperatureCelsius: 22,
        relativeHumidityPercent: 55,
      ),
      remoteReadings: const {'lightStatus': true},
      config: config,
    );
    final expectedOff = evaluator.evaluate(
      nowUtc: DateTime.utc(2026, 12, 31, 12),
      equipment: _equipment(onHour: 20, offHour: 6),
      roomClimate: const RoomClimate(
        temperatureCelsius: 22,
        relativeHumidityPercent: 55,
      ),
      remoteReadings: const {'lightStatus': false},
      config: config,
    );

    expect(expectedOn, isEmpty);
    expect(expectedOff, isEmpty);
  });

  test('remote alarms ignore unsupported readings and respect cooldown', () {
    final evaluator = SmartMonitorEvaluator(capabilities: _capabilities());
    final config = SmartMonitorConfig(
      rules: [
        SmartAlertRule(
          channel: SmartTelemetryChannel.tempHigh,
          enabled: true,
          cooldownMinutes: 30,
        ),
      ],
      quietHoursStartHour: 0,
      quietHoursEndHour: 0,
    );
    final equipment = _equipment(onHour: 6, offHour: 18);
    const climate = RoomClimate(
      temperatureCelsius: 22,
      relativeHumidityPercent: 55,
    );

    final unsupportedOnly = evaluator.evaluate(
      nowUtc: DateTime.utc(2026, 12, 31, 12),
      equipment: equipment,
      roomClimate: climate,
      remoteReadings: const {'privateTemperature': 40},
      config: config,
    );
    final coolingDown = evaluator.evaluate(
      nowUtc: DateTime.utc(2026, 12, 31, 12, 15),
      equipment: equipment,
      roomClimate: climate,
      remoteReadings: const {'temperatureCelsius': 35},
      config: config,
      lastFiredAt: {
        SmartTelemetryChannel.tempHigh: DateTime.utc(2026, 12, 31, 12),
      },
    );

    expect(unsupportedOnly, isEmpty);
    expect(coolingDown, isEmpty);
  });

  testWidgets('GrowLink feed displays only supported remote readings', (
    tester,
  ) async {
    final capabilities = _capabilities();
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('de'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: GrowLinkPhoneSheet(
            equipment: const {
              'remote_controller': {
                'id': 'remote_controller',
                'type': 'remote_controller',
                'tier': 'advanced',
                'attributes': <String, Object?>{},
              },
            },
            capabilities: capabilities,
            config: SmartMonitorConfig.empty,
            remoteReadings: const {
              'temperatureCelsius': 24,
              'unsupportedPrivateField': 999,
            },
            onConfigChanged: (_) {},
            onManualReminder: (_) async => true,
            onEnableSmartAlerts: () async => true,
          ),
        ),
      ),
    );

    expect(find.text('temperatureCelsius'), findsOneWidget);
    expect(find.text('24.0'), findsOneWidget);
    expect(find.text('unsupportedPrivateField'), findsNothing);
    expect(find.text('999.0'), findsNothing);
  });
}
