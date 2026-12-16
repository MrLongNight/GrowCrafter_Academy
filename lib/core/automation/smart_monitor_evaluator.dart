import 'dart:math' as math;

import 'package:growcrafter_academy/core/automation/smart_monitor_capabilities.dart';
import 'package:growcrafter_academy/core/automation/smart_monitor_config.dart';
import 'package:growcrafter_academy/core/sim/climate/room_climate.dart';
import 'package:growcrafter_academy/core/sim/climate/tent_climate.dart';
import 'package:growcrafter_academy/core/sim/equipment_setup.dart';
import 'package:growcrafter_academy/core/sim/plant_state.dart';

/// One deterministic alert emitted by Smart Monitor.
final class SmartAlertEvent {
  /// Creates an alert event.
  const SmartAlertEvent({
    required this.channel,
    required this.observedValue,
    required this.occurredAtUtc,
    required this.roomTemperatureCelsius,
    required this.roomRelativeHumidityPercent,
  });

  /// Channel that crossed its configured boundary.
  final SmartTelemetryChannel channel;

  /// Measured value that triggered the rule.
  final double observedValue;

  /// UTC instant at which the rule was evaluated.
  final DateTime occurredAtUtc;

  /// Room temperature included as environmental context.
  final double roomTemperatureCelsius;

  /// Room humidity included as environmental context.
  final double roomRelativeHumidityPercent;
}

/// Pure evaluator for hardware-backed remote alert rules.
final class SmartMonitorEvaluator {
  /// Creates an evaluator from the bundled capability registry.
  const SmartMonitorEvaluator({required this.capabilities});

  /// Product capabilities loaded from smart_monitor_capabilities.json.
  final SmartMonitorCapabilities capabilities;

  /// Evaluates configured rules without side effects or notification access.
  List<SmartAlertEvent> evaluate({
    required DateTime nowUtc,
    required EquipmentSetup equipment,
    required RoomClimate roomClimate,
    required TentClimate tentClimate,
    required List<PlantState> plants,
    required SmartMonitorConfig config,
    Map<SmartTelemetryChannel, DateTime> lastFiredAt = const {},
  }) {
    final instant = nowUtc.toUtc();
    if (_isQuietHour(instant.hour, config)) return const [];
    final profile = capabilities.forEquipment(equipment);
    if (!profile.hasRemoteTelemetry || profile.alarmChannels.isEmpty) {
      return const [];
    }

    final readings = _readings(
      profile: profile,
      equipment: equipment,
      tentClimate: tentClimate,
      plants: plants,
    );
    final events = <SmartAlertEvent>[];
    for (final rule in config.rules) {
      if (!rule.enabled || !profile.alarmChannels.contains(rule.channel)) {
        continue;
      }
      final value = readings[rule.channel];
      if (value == null || !_crossedBoundary(rule, value)) continue;
      if (_isCoolingDown(
        instant,
        lastFiredAt[rule.channel],
        rule.cooldownMinutes,
      )) {
        continue;
      }
      events.add(
        SmartAlertEvent(
          channel: rule.channel,
          observedValue: value,
          occurredAtUtc: instant,
          roomTemperatureCelsius: roomClimate.temperatureCelsius,
          roomRelativeHumidityPercent: roomClimate.relativeHumidityPercent,
        ),
      );
    }
    return List<SmartAlertEvent>.unmodifiable(events);
  }
}

bool _isQuietHour(int hour, SmartMonitorConfig config) {
  final start = config.quietHoursStartHour;
  final end = config.quietHoursEndHour;
  if (start == end) return false;
  if (start < end) return hour >= start && hour < end;
  return hour >= start || hour < end;
}

bool _isCoolingDown(DateTime nowUtc, DateTime? lastFiredAt, int minutes) {
  if (lastFiredAt == null || minutes == 0) return false;
  final elapsed = nowUtc.difference(lastFiredAt.toUtc());
  return elapsed.isNegative || elapsed.inMinutes < minutes;
}

bool _crossedBoundary(SmartAlertRule rule, double value) {
  final min = rule.minThreshold ?? _defaultMinimum(rule.channel);
  final max = rule.maxThreshold ?? _defaultMaximum(rule.channel);
  return switch (rule.channel) {
    SmartTelemetryChannel.tempHigh ||
    SmartTelemetryChannel.humidityHigh ||
    SmartTelemetryChannel.co2Warning => value > max,
    SmartTelemetryChannel.tempLow ||
    SmartTelemetryChannel.humidityLow ||
    SmartTelemetryChannel.substrateMoistureLow => value < min,
    SmartTelemetryChannel.lightCycleAnomaly ||
    SmartTelemetryChannel.fanFailure ||
    SmartTelemetryChannel.powerOutage => value > 0,
    SmartTelemetryChannel.vpdOutOfRange ||
    SmartTelemetryChannel.phDrift ||
    SmartTelemetryChannel.ecDrift ||
    SmartTelemetryChannel.leafTempAlert =>
      value < min || value > max,
  };
}

double _defaultMinimum(SmartTelemetryChannel channel) => switch (channel) {
  SmartTelemetryChannel.tempHigh => -10,
  SmartTelemetryChannel.tempLow => 17,
  SmartTelemetryChannel.humidityHigh => 0,
  SmartTelemetryChannel.humidityLow => 35,
  SmartTelemetryChannel.vpdOutOfRange => 0.8,
  SmartTelemetryChannel.lightCycleAnomaly => 0,
  SmartTelemetryChannel.fanFailure => 0,
  SmartTelemetryChannel.substrateMoistureLow => 30,
  SmartTelemetryChannel.phDrift => 5.5,
  SmartTelemetryChannel.ecDrift => 0.5,
  SmartTelemetryChannel.leafTempAlert => 15,
  SmartTelemetryChannel.co2Warning => 0,
  SmartTelemetryChannel.powerOutage => 0,
};

double _defaultMaximum(SmartTelemetryChannel channel) => switch (channel) {
  SmartTelemetryChannel.tempHigh => 30,
  SmartTelemetryChannel.tempLow => 60,
  SmartTelemetryChannel.humidityHigh => 70,
  SmartTelemetryChannel.humidityLow => 100,
  SmartTelemetryChannel.vpdOutOfRange => 1.6,
  SmartTelemetryChannel.lightCycleAnomaly => 1,
  SmartTelemetryChannel.fanFailure => 1,
  SmartTelemetryChannel.substrateMoistureLow => 100,
  SmartTelemetryChannel.phDrift => 6.5,
  SmartTelemetryChannel.ecDrift => 2.5,
  SmartTelemetryChannel.leafTempAlert => 32,
  SmartTelemetryChannel.co2Warning => 1200,
  SmartTelemetryChannel.powerOutage => 1,
};

Map<SmartTelemetryChannel, double> _readings({
  required SmartMonitorCapabilityProfile profile,
  required EquipmentSetup equipment,
  required TentClimate tentClimate,
  required List<PlantState> plants,
}) {
  final values = <SmartTelemetryChannel, double>{};
  bool supports(String field) => profile.remoteChannels.contains(field);
  if (supports('temperatureCelsius')) {
    values[SmartTelemetryChannel.tempHigh] = tentClimate.temperatureCelsius;
    values[SmartTelemetryChannel.tempLow] = tentClimate.temperatureCelsius;
  }
  if (supports('relativeHumidityPercent')) {
    values[SmartTelemetryChannel.humidityHigh] =
        tentClimate.relativeHumidityPercent;
    values[SmartTelemetryChannel.humidityLow] =
        tentClimate.relativeHumidityPercent;
  }
  if (supports('vpdKpa')) {
    final saturation = 0.6108 *
        math.exp(
          (17.27 * tentClimate.temperatureCelsius) /
              (tentClimate.temperatureCelsius + 237.3),
        );
    final vpd = saturation *
        (1 - tentClimate.relativeHumidityPercent / 100);
    values[SmartTelemetryChannel.vpdOutOfRange] = vpd;
  }
  if (supports('lightStatus') &&
      _equipmentFlag(equipment, const ['lightCycleAnomaly'])) {
    values[SmartTelemetryChannel.lightCycleAnomaly] = 1;
  }
  if (supports('fanStatus') &&
      _equipmentFlag(equipment, const ['fanFailure', 'failed'])) {
    values[SmartTelemetryChannel.fanFailure] = 1;
  }
  if (supports('substrateMoisturePercent') && plants.isNotEmpty) {
    values[SmartTelemetryChannel.substrateMoistureLow] =
        plants.map((plant) => plant.moisture).reduce((a, b) => a < b ? a : b);
  }
  if (supports('ph') && plants.isNotEmpty) {
    values[SmartTelemetryChannel.phDrift] = plants
            .map((plant) => plant.substratePh)
            .reduce((a, b) => a + b) /
        plants.length;
  }
  if (supports('ec')) {
    final reading = _equipmentNumber(equipment, const ['substrateEc', 'ec']);
    if (reading != null) values[SmartTelemetryChannel.ecDrift] = reading;
  }
  if (supports('leafTemperatureCelsius')) {
    final reading = _plantNumber(
      plants,
      const ['leafTemperatureCelsius', 'leafTempCelsius'],
    );
    if (reading != null) values[SmartTelemetryChannel.leafTempAlert] = reading;
  }
  if (supports('co2Ppm')) {
    final reading = _equipmentNumber(equipment, const ['co2Ppm']);
    if (reading != null) values[SmartTelemetryChannel.co2Warning] = reading;
  }
  if (supports('powerAvailable') &&
      _equipmentFlag(equipment, const ['powerOutage'])) {
    values[SmartTelemetryChannel.powerOutage] = 1;
  } else if (supports('powerAvailable') &&
      _equipmentFlagEquals(equipment, 'powerAvailable', false)) {
    values[SmartTelemetryChannel.powerOutage] = 1;
  }
  return values;
}

bool _equipmentFlag(EquipmentSetup equipment, List<String> keys) {
  for (final item in equipment.items.values) {
    for (final key in keys) {
      if (item.attributes[key] == true) return true;
    }
  }
  return false;
}

bool _equipmentFlagEquals(
  EquipmentSetup equipment,
  String key,
  bool expected,
) {
  for (final item in equipment.items.values) {
    if (item.attributes[key] == expected) return true;
  }
  return false;
}

double? _equipmentNumber(EquipmentSetup equipment, List<String> keys) {
  for (final item in equipment.items.values) {
    for (final key in keys) {
      final value = item.attributes[key];
      if (value is num && value.toDouble().isFinite) return value.toDouble();
    }
  }
  return null;
}

double? _plantNumber(List<PlantState> plants, List<String> keys) {
  for (final plant in plants) {
    for (final key in keys) {
      final value = plant.additionalFields[key];
      if (value is num && value.toDouble().isFinite) return value.toDouble();
    }
  }
  return null;
}
