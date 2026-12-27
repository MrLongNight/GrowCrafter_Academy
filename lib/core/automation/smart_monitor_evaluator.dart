import 'dart:math' as math;

import 'package:growcrafter_academy/core/automation/smart_monitor_capabilities.dart';
import 'package:growcrafter_academy/core/automation/smart_monitor_config.dart';
import 'package:growcrafter_academy/core/sim/climate/room_climate.dart';
import 'package:growcrafter_academy/core/sim/equipment_setup.dart';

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
    required Map<String, Object?> remoteReadings,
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
      remoteReadings: remoteReadings,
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
    SmartTelemetryChannel.leafTempAlert => value < min || value > max,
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
  required Map<String, Object?> remoteReadings,
}) {
  final values = <SmartTelemetryChannel, double>{};
  double? number(String field) {
    if (!profile.remoteChannels.contains(field)) return null;
    final value = remoteReadings[field];
    if (value is! num || !value.toDouble().isFinite) return null;
    return value.toDouble();
  }

  final temperature = number('temperatureCelsius');
  if (temperature != null) {
    values[SmartTelemetryChannel.tempHigh] = temperature;
    values[SmartTelemetryChannel.tempLow] = temperature;
  }
  final humidity = number('relativeHumidityPercent');
  if (humidity != null) {
    values[SmartTelemetryChannel.humidityHigh] = humidity;
    values[SmartTelemetryChannel.humidityLow] = humidity;
  }
  final vpd = number('vpdKpa');
  if (vpd != null) values[SmartTelemetryChannel.vpdOutOfRange] = vpd;

  final lightAnomaly = number('lightCycleAnomaly');
  if (lightAnomaly != null && lightAnomaly > 0) {
    values[SmartTelemetryChannel.lightCycleAnomaly] = lightAnomaly;
  }
  final fanFailure = number('fanFailure');
  if (fanFailure != null && fanFailure > 0) {
    values[SmartTelemetryChannel.fanFailure] = fanFailure;
  }
  final moisture = number('substrateMoisturePercent');
  if (moisture != null) {
    values[SmartTelemetryChannel.substrateMoistureLow] = moisture;
  }
  final ph = number('ph');
  if (ph != null) values[SmartTelemetryChannel.phDrift] = ph;
  final ec = number('ec');
  if (ec != null) values[SmartTelemetryChannel.ecDrift] = ec;
  final leafTemperature = number('leafTemperatureCelsius');
  if (leafTemperature != null) {
    values[SmartTelemetryChannel.leafTempAlert] = leafTemperature;
  }
  final co2 = number('co2Ppm');
  if (co2 != null) values[SmartTelemetryChannel.co2Warning] = co2;

  final powerAvailable = remoteReadings['powerAvailable'];
  final outage = remoteReadings['powerOutage'];
  if (profile.remoteChannels.contains('powerAvailable') &&
      (powerAvailable == false || outage == true || outage == 1)) {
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

bool _equipmentFlagEquals(EquipmentSetup equipment, String key, bool expected) {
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
