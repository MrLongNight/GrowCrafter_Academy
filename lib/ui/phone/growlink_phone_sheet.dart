import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:growcrafter_academy/core/automation/smart_monitor_capabilities.dart';
import 'package:growcrafter_academy/core/automation/smart_monitor_config.dart';
import 'package:growcrafter_academy/core/sim/equipment_setup.dart';
import 'package:growcrafter_academy/ui/comic/comic_device_frames.dart';

/// GrowLink phone view. Remote readings are shown only for installed hardware.
class GrowLinkPhoneSheet extends StatelessWidget {
  const GrowLinkPhoneSheet({
    required this.equipment, required this.capabilities, required this.config,
    required this.onConfigChanged, required this.onManualReminder,
    this.remoteReadings = const {}, super.key,
  });
  final Map<String, Object?> equipment;
  final SmartMonitorCapabilities capabilities;
  final SmartMonitorConfig config;
  final ValueChanged<SmartMonitorConfig> onConfigChanged;
  final ValueChanged<int?> onManualReminder;
  final Map<String, double> remoteReadings;

  @override
  Widget build(BuildContext context) {
    final profile = capabilities.forEquipment(EquipmentSetup.fromJson(equipment));
    return ComicPhoneFrame(
      header: const Text('GrowLink', style: TextStyle(fontWeight: FontWeight.w800)),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        if (!profile.hasRemoteTelemetry)
          const ListTile(key: Key('growlink-no-sensor'), leading: Icon(Icons.sensors_off_outlined), title: Text('Kein Funksensor / Smart-Controller gekoppelt'), subtitle: Text('Zelt manuell prüfen.'))
        else ...[
          const Text('Verbundene Messwerte'),
          for (final entry in remoteReadings.entries) ListTile(dense: true, title: Text(entry.key), trailing: Text(entry.value.toStringAsFixed(1))),
          const Divider(),
          const Text('Alarmkanäle'),
          for (final channel in profile.alarmChannels)
            SwitchListTile(
              key: Key('growlink-alarm-' + channel.name), title: Text(_channelLabel(channel)),
              value: config.rules.where((rule) => rule.channel == channel).firstOrNull?.enabled ?? false,
              onChanged: (enabled) {
                final rules = config.rules.where((rule) => rule.channel != channel).toList()
                  ..add(SmartAlertRule(channel: channel, enabled: enabled, cooldownMinutes: 30));
                onConfigChanged(config.copyWith(rules: rules));
              },
            ),
        ],
        const Divider(),
        const Text('Manuelle Erinnerung'),
        DropdownButtonFormField<int?>(
          key: const Key('growlink-manual-reminder'), initialValue: config.manualCheckReminderHours,
          items: const [
            DropdownMenuItem(value: null, child: Text('Aus')),
            DropdownMenuItem(value: 6, child: Text('Alle 6 Stunden')),
            DropdownMenuItem(value: 12, child: Text('Alle 12 Stunden')),
            DropdownMenuItem(value: 24, child: Text('Täglich')),
          ],
          onChanged: onManualReminder,
        ),
      ]),
    );
  }

  String _channelLabel(SmartTelemetryChannel channel) => switch (channel) {
    SmartTelemetryChannel.tempHigh => 'Temperatur zu hoch',
    SmartTelemetryChannel.tempLow => 'Temperatur zu niedrig',
    SmartTelemetryChannel.humidityHigh => 'Luftfeuchte zu hoch',
    SmartTelemetryChannel.humidityLow => 'Luftfeuchte zu niedrig',
    SmartTelemetryChannel.vpdOutOfRange => 'VPD außerhalb des Bereichs',
    SmartTelemetryChannel.lightCycleAnomaly => 'Lichtzyklus',
    SmartTelemetryChannel.fanFailure => 'Lüfterstatus',
    SmartTelemetryChannel.substrateMoistureLow => 'Substratfeuchte',
    SmartTelemetryChannel.phDrift => 'pH-Wert',
    SmartTelemetryChannel.ecDrift => 'EC-Wert',
    SmartTelemetryChannel.leafTempAlert => 'Blatttemperatur',
    SmartTelemetryChannel.co2Warning => 'CO₂-Wert',
    SmartTelemetryChannel.powerOutage => 'Stromversorgung',
  };
}
