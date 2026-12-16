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
    required this.onEnableSmartAlerts,
    this.remoteReadings = const {}, super.key,
  });
  final Map<String, Object?> equipment;
  final SmartMonitorCapabilities capabilities;
  final SmartMonitorConfig config;
  final ValueChanged<SmartMonitorConfig> onConfigChanged;
  final Future<bool> Function(int?) onManualReminder;
  final Future<bool> Function() onEnableSmartAlerts;
  final Map<String, double> remoteReadings;

  @override
  Widget build(BuildContext context) {
    final profile = capabilities.forEquipment(EquipmentSetup.fromJson(equipment));
    final supportedReadings = remoteReadings.entries
        .where((entry) => profile.remoteChannels.contains(entry.key))
        .toList();
    return ComicPhoneFrame(
      header: const Text('GrowLink', style: TextStyle(fontWeight: FontWeight.w800)),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        if (!profile.hasRemoteTelemetry)
          const ListTile(key: Key('growlink-no-sensor'), leading: Icon(Icons.sensors_off_outlined), title: Text('Kein Funksensor / Smart-Controller gekoppelt'), subtitle: Text('Zelt manuell prüfen.'))
        else ...[
          const Text('Verbundene Messwerte'),
          if (supportedReadings.isEmpty)
            const ListTile(title: Text('Noch keine Messwerte empfangen'))
          else
            for (final entry in supportedReadings)
              ListTile(dense: true, title: Text(entry.key), trailing: Text(entry.value.toStringAsFixed(1))),
          const Divider(),
          const Text('Alarmkanäle'),
          for (final channel in profile.alarmChannels)
            _channelControls(channel),
          const Divider(),
          const Text('Ruhezeit (UTC)'),
          Row(children: [
            Expanded(child: DropdownButtonFormField<int>(
              key: const Key('growlink-quiet-start'),
              initialValue: config.quietHoursStartHour,
              decoration: const InputDecoration(labelText: 'Von'),
              items: [for (var hour = 0; hour < 24; hour++) DropdownMenuItem(value: hour, child: Text(hour.toString().padLeft(2, '0') + ':00'))],
              onChanged: (hour) { if (hour != null) onConfigChanged(config.copyWith(quietHoursStartHour: hour)); },
            )),
            const SizedBox(width: 12),
            Expanded(child: DropdownButtonFormField<int>(
              key: const Key('growlink-quiet-end'),
              initialValue: config.quietHoursEndHour,
              decoration: const InputDecoration(labelText: 'Bis'),
              items: [for (var hour = 0; hour < 24; hour++) DropdownMenuItem(value: hour, child: Text(hour.toString().padLeft(2, '0') + ':00'))],
              onChanged: (hour) { if (hour != null) onConfigChanged(config.copyWith(quietHoursEndHour: hour)); },
            )),
          ]),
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
          onChanged: (hours) async {
            await onManualReminder(hours);
          },
        ),
      ]),
    );
  }

  Widget _channelControls(SmartTelemetryChannel channel) {
    final current = config.rules.where((rule) => rule.channel == channel).firstOrNull;
    final enabled = current?.enabled ?? false;
    final cooldown = current?.cooldownMinutes ?? 30;
    final minValue = current?.minThreshold;
    final maxValue = current?.maxThreshold;
    void saveRule({bool? nextEnabled, double? min, double? max, int? nextCooldown}) {
      final nextMin = min ?? minValue;
      final nextMax = max ?? maxValue;
      if (nextMin != null && nextMax != null && nextMin > nextMax) return;
      final rules = config.rules.where((rule) => rule.channel != channel).toList()
        ..add(SmartAlertRule(
          channel: channel,
          enabled: nextEnabled ?? enabled,
          minThreshold: nextMin,
          maxThreshold: nextMax,
          cooldownMinutes: nextCooldown ?? cooldown,
        ));
      onConfigChanged(config.copyWith(rules: rules));
    }
    return ExpansionTile(
      key: Key('growlink-rule-' + channel.name),
      title: SwitchListTile(
        contentPadding: EdgeInsets.zero,
        key: Key('growlink-alarm-' + channel.name),
        title: Text(_channelLabel(channel)),
        value: enabled,
        onChanged: (value) async {
          if (value && !await onEnableSmartAlerts()) return;
          saveRule(nextEnabled: value);
        },
      ),
      children: [
        Row(children: [
          Expanded(child: TextFormField(
            key: Key('growlink-min-' + channel.name),
            initialValue: minValue?.toString() ?? '',
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(labelText: 'Minimum'),
            onFieldSubmitted: (value) => saveRule(min: double.tryParse(value)),
          )),
          const SizedBox(width: 12),
          Expanded(child: TextFormField(
            key: Key('growlink-max-' + channel.name),
            initialValue: maxValue?.toString() ?? '',
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(labelText: 'Maximum'),
            onFieldSubmitted: (value) => saveRule(max: double.tryParse(value)),
          )),
        ]),
        DropdownButtonFormField<int>(
          key: Key('growlink-cooldown-' + channel.name),
          initialValue: [15, 30, 60, 120].contains(cooldown) ? cooldown : 30,
          decoration: const InputDecoration(labelText: 'Cooldown'),
          items: const [
            DropdownMenuItem(value: 15, child: Text('15 Minuten')),
            DropdownMenuItem(value: 30, child: Text('30 Minuten')),
            DropdownMenuItem(value: 60, child: Text('60 Minuten')),
            DropdownMenuItem(value: 120, child: Text('120 Minuten')),
          ],
          onChanged: (value) { if (value != null) saveRule(nextCooldown: value); },
        ),
      ],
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
