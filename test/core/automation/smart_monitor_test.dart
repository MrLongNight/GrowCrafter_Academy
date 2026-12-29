import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/core/automation/smart_monitor_capabilities.dart';
import 'package:growcrafter_academy/core/automation/smart_monitor_config.dart';
import 'package:growcrafter_academy/core/automation/smart_monitor_evaluator.dart';
import 'package:growcrafter_academy/core/sim/climate/room_climate.dart';
import 'package:growcrafter_academy/core/sim/equipment_setup.dart';

Map<String, Object?> _capabilitiesJson() => jsonDecode(
  File('game_assets/runtime/data/smart_monitor_capabilities.json')
      .readAsStringSync(),
) as Map<String, Object?>;

EquipmentSetup _equipment(
  String productId, {
  Map<String, Object?> attributes = const {},
}) => EquipmentSetup(
  items: {
    productId: EquipmentItemState(
      id: productId,
      type: productId,
      tier: 'basic',
      attributes: attributes,
    ),
  },
);

EquipmentSetup _remoteClimateEquipment() => EquipmentSetup(
  items: {
    'met_t1_03': EquipmentItemState(
      id: 'met_t1_03',
      type: 'met_t1_03',
      tier: 'basic',
    ),
    'met_t3_02': EquipmentItemState(
      id: 'met_t3_02',
      type: 'met_t3_02',
      tier: 'advanced',
    ),
  },
);

RoomClimate _room() =>
    const RoomClimate(temperatureCelsius: 22, relativeHumidityPercent: 55);

void main() {
  late SmartMonitorCapabilities capabilities;
  late SmartMonitorEvaluator evaluator;

  setUpAll(() {
    capabilities = SmartMonitorCapabilities.fromJson(_capabilitiesJson());
    evaluator = SmartMonitorEvaluator(capabilities: capabilities);
  });

  test(
    'simulated climate cannot trigger remote alerts without GrowLink data',
    () {
      final events = evaluator.evaluate(
        nowUtc: DateTime.utc(2026, 12, 16, 12),
        equipment: _equipment('met_t1_03'),
        roomClimate: _room(),
        remoteReadings: const {},
        config: SmartMonitorConfig(
          rules: [
            SmartAlertRule(
              channel: SmartTelemetryChannel.tempHigh,
              enabled: true,
              maxThreshold: 25,
            ),
          ],
          quietHoursStartHour: 0,
          quietHoursEndHour: 0,
        ),
      );
      expect(events, isEmpty);
    },
  );

  test('local-only meters never create a remote feed or an alert', () {
    final config = SmartMonitorConfig(
      rules: [
        SmartAlertRule(
          channel: SmartTelemetryChannel.tempHigh,
          enabled: true,
          maxThreshold: 25,
        ),
      ],
      quietHoursStartHour: 0,
      quietHoursEndHour: 0,
    );
    final events = evaluator.evaluate(
      nowUtc: DateTime.utc(2026, 12, 16, 12),
      equipment: _equipment('met_t1_01'),
      roomClimate: _room(),
      remoteReadings: const {},
      config: config,
    );

    expect(
      capabilities.forEquipment(_equipment('met_t1_01')).hasRemoteTelemetry,
      isFalse,
    );
    expect(events, isEmpty);
  });

  test('radio sensor alerts respect user limits, cooldown and quiet hours', () {
    final equipment = _equipment('met_t1_03');
    final config = SmartMonitorConfig(
      rules: [
        SmartAlertRule(
          channel: SmartTelemetryChannel.tempHigh,
          enabled: true,
          maxThreshold: 25,
          cooldownMinutes: 45,
        ),
        SmartAlertRule(
          channel: SmartTelemetryChannel.humidityLow,
          enabled: true,
          minThreshold: 40,
          cooldownMinutes: 0,
        ),
      ],
    );
    final now = DateTime.utc(2026, 12, 16, 12);
    final events = evaluator.evaluate(
      nowUtc: now,
      equipment: equipment,
      roomClimate: _room(),
      remoteReadings: const {
        'temperatureCelsius': 29,
        'relativeHumidityPercent': 75,
      },
      config: config,
    );
    expect(events.map((event) => event.channel), [
      SmartTelemetryChannel.tempHigh,
    ]);

    final coolingDown = evaluator.evaluate(
      nowUtc: now,
      equipment: equipment,
      roomClimate: _room(),
      remoteReadings: const {
        'temperatureCelsius': 29,
        'relativeHumidityPercent': 75,
      },
      config: config,
      lastFiredAt: {
        SmartTelemetryChannel.tempHigh: now.subtract(
          const Duration(minutes: 5),
        ),
      },
    );
    expect(coolingDown, isEmpty);

    final quiet = evaluator.evaluate(
      nowUtc: DateTime.utc(2026, 12, 16, 23),
      equipment: equipment,
      roomClimate: _room(),
      remoteReadings: const {
        'temperatureCelsius': 29,
        'relativeHumidityPercent': 75,
      },
      config: config,
    );
    expect(quiet, isEmpty);
  });

  test('remote air VPD is calculated when the feed omits a VPD value', () {
    final events = evaluator.evaluate(
      nowUtc: DateTime.utc(2026, 12, 16, 12),
      equipment: _remoteClimateEquipment(),
      roomClimate: _room(),
      remoteReadings: const {
        'temperatureCelsius': 26,
        'relativeHumidityPercent': 60,
      },
      config: SmartMonitorConfig(
        rules: [
          SmartAlertRule(
            channel: SmartTelemetryChannel.vpdOutOfRange,
            enabled: true,
            minThreshold: 0.8,
            maxThreshold: 1.2,
          ),
        ],
        quietHoursStartHour: 0,
        quietHoursEndHour: 0,
      ),
    );

    expect(events, hasLength(1));
    expect(events.single.channel, SmartTelemetryChannel.vpdOutOfRange);
    expect(events.single.observedValue, closeTo(1.34, 0.03));
  });

  test('leaf VPD is preferred when remote leaf temperature exists', () {
    final events = evaluator.evaluate(
      nowUtc: DateTime.utc(2026, 12, 16, 12),
      equipment: _remoteClimateEquipment(),
      roomClimate: _room(),
      remoteReadings: const {
        'temperatureCelsius': 26,
        'relativeHumidityPercent': 60,
        'leafTemperatureCelsius': 24,
      },
      config: SmartMonitorConfig(
        rules: [
          SmartAlertRule(
            channel: SmartTelemetryChannel.vpdOutOfRange,
            enabled: true,
            minThreshold: 1,
            maxThreshold: 2,
          ),
        ],
        quietHoursStartHour: 0,
        quietHoursEndHour: 0,
      ),
    );

    expect(events, hasLength(1));
    expect(events.single.observedValue, closeTo(0.96, 0.03));
  });

  test('leaf condensation risk triggers a leaf temperature alert', () {
    final events = evaluator.evaluate(
      nowUtc: DateTime.utc(2026, 12, 16, 12),
      equipment: _remoteClimateEquipment(),
      roomClimate: _room(),
      remoteReadings: const {
        'temperatureCelsius': 24,
        'relativeHumidityPercent': 85,
        'leafTemperatureCelsius': 21,
      },
      config: SmartMonitorConfig(
        rules: [
          SmartAlertRule(
            channel: SmartTelemetryChannel.leafTempAlert,
            enabled: true,
            minThreshold: 15,
            maxThreshold: 32,
          ),
        ],
        quietHoursStartHour: 0,
        quietHoursEndHour: 0,
      ),
    );

    expect(events, hasLength(1));
    expect(events.single.channel, SmartTelemetryChannel.leafTempAlert);
    expect(events.single.observedValue, 21);
  });

  test('controller and sensor modules expose only their declared channels', () {
    final equipment = EquipmentSetup(
      items: {
        'sem01_01': EquipmentItemState(
          id: 'sem01_01',
          type: 'sem01_01',
          tier: 'advanced',
          attributes: const {'fanFailure': true, 'lightCycleAnomaly': true},
        ),
        'met_t3_02': EquipmentItemState(
          id: 'met_t3_02',
          type: 'met_t3_02',
          tier: 'advanced',
        ),
      },
    );
    final profile = capabilities.forEquipment(equipment);
    expect(profile.hasRemoteTelemetry, isTrue);
    expect(
      profile.alarmChannels,
      contains(SmartTelemetryChannel.vpdOutOfRange),
    );
    expect(
      profile.alarmChannels,
      contains(SmartTelemetryChannel.leafTempAlert),
    );
    expect(profile.alarmChannels, contains(SmartTelemetryChannel.fanFailure));

    final config = SmartMonitorConfig(
      rules: [
        SmartAlertRule(
          channel: SmartTelemetryChannel.fanFailure,
          enabled: true,
        ),
        SmartAlertRule(
          channel: SmartTelemetryChannel.lightCycleAnomaly,
          enabled: true,
        ),
      ],
      quietHoursStartHour: 0,
      quietHoursEndHour: 0,
    );
    final events = evaluator.evaluate(
      nowUtc: DateTime.utc(2026, 12, 16, 12),
      equipment: equipment,
      roomClimate: _room(),
      remoteReadings: const {'fanFailure': 1, 'lightCycleAnomaly': 1},
      config: config,
    );
    expect(events.map((event) => event.channel).toSet(), {
      SmartTelemetryChannel.fanFailure,
      SmartTelemetryChannel.lightCycleAnomaly,
    });
  });

  test(
    'sensor readings support moisture, pH, EC, leaf temperature and CO2',
    () {
      final equipment = EquipmentSetup(
        items: {
          'met_t3_02': EquipmentItemState(
            id: 'met_t3_02',
            type: 'met_t3_02',
            tier: 'advanced',
            attributes: const {'ec': 3.2},
          ),
          'sem06_03': EquipmentItemState(
            id: 'sem06_03',
            type: 'sem06_03',
            tier: 'advanced',
            attributes: const {'co2Ppm': 1800},
          ),
        },
      );
      final config = SmartMonitorConfig(
        rules: [
          SmartAlertRule(
            channel: SmartTelemetryChannel.substrateMoistureLow,
            enabled: true,
            minThreshold: 25,
          ),
          SmartAlertRule(
            channel: SmartTelemetryChannel.phDrift,
            enabled: true,
            minThreshold: 5.5,
            maxThreshold: 6.5,
          ),
          SmartAlertRule(
            channel: SmartTelemetryChannel.ecDrift,
            enabled: true,
            minThreshold: 0.5,
            maxThreshold: 2.5,
          ),
          SmartAlertRule(
            channel: SmartTelemetryChannel.leafTempAlert,
            enabled: true,
            maxThreshold: 32,
          ),
          SmartAlertRule(
            channel: SmartTelemetryChannel.co2Warning,
            enabled: true,
            maxThreshold: 1200,
          ),
        ],
        quietHoursStartHour: 0,
        quietHoursEndHour: 0,
      );
      final events = evaluator.evaluate(
        nowUtc: DateTime.utc(2026, 12, 16, 12),
        equipment: equipment,
        roomClimate: _room(),
        remoteReadings: const {
          'substrateMoisturePercent': 18,
          'ph': 7.1,
          'ec': 3.2,
          'leafTemperatureCelsius': 35,
          'co2Ppm': 1800,
        },
        config: config,
      );
      expect(events.map((event) => event.channel).toSet(), {
        SmartTelemetryChannel.substrateMoistureLow,
        SmartTelemetryChannel.phDrift,
        SmartTelemetryChannel.ecDrift,
        SmartTelemetryChannel.leafTempAlert,
        SmartTelemetryChannel.co2Warning,
      });
    },
  );

  test('power monitoring emits only when a reported outage exists', () {
    final config = SmartMonitorConfig(
      rules: [
        SmartAlertRule(
          channel: SmartTelemetryChannel.powerOutage,
          enabled: true,
        ),
      ],
      quietHoursStartHour: 0,
      quietHoursEndHour: 0,
    );
    final online = evaluator.evaluate(
      nowUtc: DateTime.utc(2026, 12, 16, 12),
      equipment: _equipment(
        'ha_t3_02',
        attributes: const {'powerAvailable': true},
      ),
      roomClimate: _room(),
      remoteReadings: const {'powerAvailable': true},
      config: config,
    );
    final offline = evaluator.evaluate(
      nowUtc: DateTime.utc(2026, 12, 16, 12),
      equipment: _equipment(
        'ha_t3_02',
        attributes: const {'powerAvailable': false},
      ),
      roomClimate: _room(),
      remoteReadings: const {'powerAvailable': false},
      config: config,
    );
    expect(online, isEmpty);
    expect(offline, hasLength(1));
  });

  test('configuration JSON round-trip and validation', () {
    final config = SmartMonitorConfig(
      rules: [
        SmartAlertRule(
          channel: SmartTelemetryChannel.tempLow,
          enabled: true,
          minThreshold: 19,
          cooldownMinutes: 15,
        ),
      ],
      quietHoursStartHour: 21,
      quietHoursEndHour: 6,
      manualCheckReminderHours: 24,
    );
    expect(
      SmartMonitorConfig.fromJson(config.toJson()).toJson(),
      config.toJson(),
    );
    expect(
      () => SmartMonitorConfig(
        rules: [
          SmartAlertRule(channel: SmartTelemetryChannel.tempLow, enabled: true),
          SmartAlertRule(
            channel: SmartTelemetryChannel.tempLow,
            enabled: false,
          ),
        ],
      ),
      throwsArgumentError,
    );
    expect(
      () => SmartAlertRule(
        channel: SmartTelemetryChannel.tempLow,
        enabled: true,
        minThreshold: 25,
        maxThreshold: 20,
      ),
      throwsArgumentError,
    );
    expect(
      () => SmartMonitorConfig.fromJson({'rules': 'broken'}),
      throwsFormatException,
    );
  });
}
