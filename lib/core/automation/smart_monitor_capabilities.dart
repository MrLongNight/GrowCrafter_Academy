import 'package:growcrafter_academy/core/sim/equipment_setup.dart';

/// Alarm channels that can be supplied by installed remote hardware.
enum SmartTelemetryChannel {
  /// Tent temperature exceeds its configured upper boundary.
  tempHigh,

  /// Tent temperature falls below its configured lower boundary.
  tempLow,

  /// Tent relative humidity exceeds its configured upper boundary.
  humidityHigh,

  /// Tent relative humidity falls below its configured lower boundary.
  humidityLow,

  /// Calculated vapor pressure deficit is outside its configured range.
  vpdOutOfRange,

  /// The installed light schedule reports an anomaly.
  lightCycleAnomaly,

  /// The installed ventilation device reports a fault.
  fanFailure,

  /// A remote substrate probe reports low moisture.
  substrateMoistureLow,

  /// A remote pH probe reports a value outside its configured range.
  phDrift,

  /// A remote EC probe reports a value outside its configured range.
  ecDrift,

  /// A remote leaf-temperature probe reports a value outside its range.
  leafTempAlert,

  /// A CO2 sensor reports a value outside its configured safe range.
  co2Warning,

  /// A connected power monitor reports an outage.
  powerOutage,
}

/// Capabilities declared for one catalog product.
final class SmartMonitorProductCapability {
  /// Creates a product capability record.
  SmartMonitorProductCapability({
    required this.productId,
    required this.remoteTelemetry,
    required Set<String> remoteChannels,
    required Set<SmartTelemetryChannel> alarmChannels,
  }) : remoteChannels = Set<String>.unmodifiable(remoteChannels),
       alarmChannels = Set<SmartTelemetryChannel>.unmodifiable(alarmChannels);

  /// Exact growshop catalog identifier.
  final String productId;

  /// Whether this product exposes data outside the tent.
  final bool remoteTelemetry;

  /// Names of the telemetry fields exposed by the product.
  final Set<String> remoteChannels;

  /// Alarm channels supported by the product.
  final Set<SmartTelemetryChannel> alarmChannels;
}

/// Merged remote capabilities from the equipment currently installed.
final class SmartMonitorCapabilityProfile {
  /// Creates an installed capability profile.
  SmartMonitorCapabilityProfile({
    required Set<String> remoteChannels,
    required Set<SmartTelemetryChannel> alarmChannels,
  }) : remoteChannels = Set<String>.unmodifiable(remoteChannels),
       alarmChannels = Set<SmartTelemetryChannel>.unmodifiable(alarmChannels);

  /// Available telemetry fields.
  final Set<String> remoteChannels;

  /// Alarm channels available from installed products.
  final Set<SmartTelemetryChannel> alarmChannels;

  /// Whether any installed device provides a remote feed.
  bool get hasRemoteTelemetry => remoteChannels.isNotEmpty;
}

/// Catalog-backed hardware capability registry for Smart Monitor.
final class SmartMonitorCapabilities {
  SmartMonitorCapabilities._(Map<String, SmartMonitorProductCapability> products)
    : products = Map<String, SmartMonitorProductCapability>.unmodifiable(
        products,
      );

  /// Loads product capabilities from the bundled JSON document.
  factory SmartMonitorCapabilities.fromJson(Map<String, Object?> json) {
    final rawProducts = json['products'];
    if (rawProducts is! List) {
      throw const FormatException(
        'Invalid smart monitor products collection.',
      );
    }
    final products = <String, SmartMonitorProductCapability>{};
    for (final rawProduct in rawProducts) {
      if (rawProduct is! Map) {
        throw const FormatException('Invalid smart monitor product record.');
      }
      final product = Map<String, Object?>.from(rawProduct);
      final id = product['product_id'];
      final remoteTelemetry = product['remote_telemetry'];
      if (id is! String || id.isEmpty || remoteTelemetry is! bool) {
        throw const FormatException('Invalid smart monitor product identity.');
      }
      if (products.containsKey(id)) {
        throw FormatException('Duplicate smart monitor product $id.');
      }
      products[id] = SmartMonitorProductCapability(
        productId: id,
        remoteTelemetry: remoteTelemetry,
        remoteChannels: _readStringSet(product['remote_channels']),
        alarmChannels: _readAlarmChannels(product['alarm_channels']),
      );
    }
    return SmartMonitorCapabilities._(products);
  }

  /// Product capabilities keyed by exact catalog identifier.
  final Map<String, SmartMonitorProductCapability> products;

  /// Resolves remote capabilities from the installed equipment identifiers.
  SmartMonitorCapabilityProfile forEquipment(EquipmentSetup equipment) {
    final remoteChannels = <String>{};
    final alarmChannels = <SmartTelemetryChannel>{};
    for (final entry in equipment.items.entries) {
      final item = entry.value;
      final identifiers = <String>{
        entry.key,
        item.id,
        item.type,
        if (item.attributes['productId'] is String)
          item.attributes['productId']! as String,
        if (item.attributes['product_id'] is String)
          item.attributes['product_id']! as String,
      };
      for (final identifier in identifiers) {
        final capability = products[identifier];
        if (capability == null || !capability.remoteTelemetry) continue;
        remoteChannels.addAll(capability.remoteChannels);
        alarmChannels.addAll(capability.alarmChannels);
      }
    }
    return SmartMonitorCapabilityProfile(
      remoteChannels: remoteChannels,
      alarmChannels: alarmChannels,
    );
  }
}

Set<String> _readStringSet(Object? value) {
  if (value is! List) {
    throw const FormatException('Invalid smart monitor channel list.');
  }
  final result = <String>{};
  for (final item in value) {
    if (item is! String || item.isEmpty || !result.add(item)) {
      throw const FormatException('Invalid smart monitor channel entry.');
    }
  }
  return result;
}

Set<SmartTelemetryChannel> _readAlarmChannels(Object? value) {
  final names = _readStringSet(value);
  try {
    return names.map(SmartTelemetryChannel.values.byName).toSet();
  } on ArgumentError {
    throw const FormatException('Unknown smart monitor alarm channel.');
  }
}
