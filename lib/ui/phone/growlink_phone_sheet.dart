import 'package:collection/collection.dart';
import 'package:growcrafter_academy/core/automation/smart_monitor_capabilities.dart';
import 'package:growcrafter_academy/core/automation/smart_monitor_config.dart';
import 'package:growcrafter_academy/core/sim/equipment_setup.dart';
import 'package:growcrafter_academy/l10n/generated/app_localizations.dart';
import 'package:growcrafter_academy/ui/comic/comic_device_frames.dart';
import 'package:material_ui/material_ui.dart';

/// GrowLink phone view. Remote readings are shown only for installed hardware.
class GrowLinkPhoneSheet extends StatelessWidget {
  const GrowLinkPhoneSheet({
    required this.equipment,
    required this.capabilities,
    required this.config,
    required this.onConfigChanged,
    required this.onManualReminder,
    required this.onEnableSmartAlerts,
    this.remoteReadings = const {},
    super.key,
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
    final l10n = AppLocalizations.of(context)!;
    final profile = capabilities.forEquipment(
      EquipmentSetup.fromJson(equipment),
    );
    final supportedReadings = remoteReadings.entries
        .where((entry) => profile.remoteChannels.contains(entry.key))
        .toList();
    return ComicPhoneFrame(
      header: const Text(
        // l10n-ignore: fictional in-game companion app brand name
        'GrowLink',
        style: TextStyle(fontWeight: FontWeight.w800),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (!profile.hasRemoteTelemetry)
            ListTile(
              key: const Key('growlink-no-sensor'),
              leading: const Icon(Icons.sensors_off_outlined),
              title: Text(l10n.growlink_no_sensor_title),
              subtitle: Text(l10n.growlink_no_sensor_body),
            )
          else ...[
            Text(l10n.growlink_readings_title),
            if (supportedReadings.isEmpty)
              ListTile(title: Text(l10n.growlink_no_readings))
            else
              for (final entry in supportedReadings)
                ListTile(
                  dense: true,
                  title: Text(entry.key),
                  trailing: Text(entry.value.toStringAsFixed(1)),
                ),
            const Divider(),
            Text(l10n.growlink_alarm_channels),
            for (final channel in profile.alarmChannels)
              _channelControls(l10n, channel),
            const Divider(),
            Text(l10n.growlink_quiet_hours),
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<int>(
                    key: const Key('growlink-quiet-start'),
                    initialValue: config.quietHoursStartHour,
                    decoration: InputDecoration(labelText: l10n.growlink_from),
                    items: [
                      for (var hour = 0; hour < 24; hour++)
                        DropdownMenuItem(
                          value: hour,
                          // l10n-ignore: 24-hour clock format
                          child: Text('${hour.toString().padLeft(2, '0')}:00'),
                        ),
                    ],
                    onChanged: (hour) {
                      if (hour != null) {
                        onConfigChanged(
                          config.copyWith(quietHoursStartHour: hour),
                        );
                      }
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: DropdownButtonFormField<int>(
                    key: const Key('growlink-quiet-end'),
                    initialValue: config.quietHoursEndHour,
                    decoration: InputDecoration(labelText: l10n.growlink_until),
                    items: [
                      for (var hour = 0; hour < 24; hour++)
                        DropdownMenuItem(
                          value: hour,
                          // l10n-ignore: 24-hour clock format
                          child: Text('${hour.toString().padLeft(2, '0')}:00'),
                        ),
                    ],
                    onChanged: (hour) {
                      if (hour != null) {
                        onConfigChanged(
                          config.copyWith(quietHoursEndHour: hour),
                        );
                      }
                    },
                  ),
                ),
              ],
            ),
          ],
          const Divider(),
          Text(l10n.growlink_manual_reminder),
          DropdownButtonFormField<int?>(
            key: const Key('growlink-manual-reminder'),
            initialValue: config.manualCheckReminderHours,
            items: [
              DropdownMenuItem(
                value: null,
                child: Text(l10n.growlink_reminder_off),
              ),
              DropdownMenuItem(
                value: 6,
                child: Text(l10n.growlink_reminder_every_six_hours),
              ),
              DropdownMenuItem(
                value: 12,
                child: Text(l10n.growlink_reminder_every_twelve_hours),
              ),
              DropdownMenuItem(
                value: 24,
                child: Text(l10n.growlink_reminder_daily),
              ),
            ],
            onChanged: (hours) async {
              await onManualReminder(hours);
            },
          ),
        ],
      ),
    );
  }

  Widget _channelControls(
    AppLocalizations l10n,
    SmartTelemetryChannel channel,
  ) {
    final current = config.rules
        .where((rule) => rule.channel == channel)
        .firstOrNull;
    final enabled = current?.enabled ?? false;
    final cooldown = current?.cooldownMinutes ?? 30;
    final minValue = current?.minThreshold;
    final maxValue = current?.maxThreshold;
    void saveRule({
      bool? nextEnabled,
      double? min,
      double? max,
      int? nextCooldown,
    }) {
      final nextMin = min ?? minValue;
      final nextMax = max ?? maxValue;
      if (nextMin != null && nextMax != null && nextMin > nextMax) return;
      final rules =
          config.rules.where((rule) => rule.channel != channel).toList()..add(
            SmartAlertRule(
              channel: channel,
              enabled: nextEnabled ?? enabled,
              minThreshold: nextMin,
              maxThreshold: nextMax,
              cooldownMinutes: nextCooldown ?? cooldown,
            ),
          );
      onConfigChanged(config.copyWith(rules: rules));
    }

    return ExpansionTile(
      key: Key('growlink-rule-${channel.name}'),
      title: SwitchListTile(
        contentPadding: EdgeInsets.zero,
        key: Key('growlink-alarm-${channel.name}'),
        title: Text(_channelLabel(l10n, channel)),
        value: enabled,
        onChanged: (value) async {
          if (value && !await onEnableSmartAlerts()) return;
          saveRule(nextEnabled: value);
        },
      ),
      children: [
        Row(
          children: [
            Expanded(
              child: TextFormField(
                key: Key('growlink-min-${channel.name}'),
                initialValue: minValue?.toString() ?? '',
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: InputDecoration(labelText: l10n.growlink_minimum),
                onFieldSubmitted: (value) =>
                    saveRule(min: double.tryParse(value)),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: TextFormField(
                key: Key('growlink-max-${channel.name}'),
                initialValue: maxValue?.toString() ?? '',
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: InputDecoration(labelText: l10n.growlink_maximum),
                onFieldSubmitted: (value) =>
                    saveRule(max: double.tryParse(value)),
              ),
            ),
          ],
        ),
        DropdownButtonFormField<int>(
          key: Key('growlink-cooldown-${channel.name}'),
          initialValue: [15, 30, 60, 120].contains(cooldown) ? cooldown : 30,
          decoration: InputDecoration(labelText: l10n.growlink_cooldown),
          items: [
            DropdownMenuItem(value: 15, child: Text(l10n.growlink_minutes(15))),
            DropdownMenuItem(value: 30, child: Text(l10n.growlink_minutes(30))),
            DropdownMenuItem(value: 60, child: Text(l10n.growlink_minutes(60))),
            DropdownMenuItem(
              value: 120,
              child: Text(l10n.growlink_minutes(120)),
            ),
          ],
          onChanged: (value) {
            if (value != null) saveRule(nextCooldown: value);
          },
        ),
      ],
    );
  }

  String _channelLabel(AppLocalizations l10n, SmartTelemetryChannel channel) =>
      switch (channel) {
        SmartTelemetryChannel.tempHigh => l10n.growlink_channel_temp_high,
        SmartTelemetryChannel.tempLow => l10n.growlink_channel_temp_low,
        SmartTelemetryChannel.humidityHigh =>
          l10n.growlink_channel_humidity_high,
        SmartTelemetryChannel.humidityLow => l10n.growlink_channel_humidity_low,
        SmartTelemetryChannel.vpdOutOfRange => l10n.growlink_channel_vpd,
        SmartTelemetryChannel.lightCycleAnomaly =>
          l10n.growlink_channel_light_cycle,
        SmartTelemetryChannel.fanFailure => l10n.growlink_channel_fan,
        SmartTelemetryChannel.substrateMoistureLow =>
          l10n.growlink_channel_substrate_moisture,
        SmartTelemetryChannel.phDrift => l10n.growlink_channel_ph,
        SmartTelemetryChannel.ecDrift => l10n.growlink_channel_ec,
        SmartTelemetryChannel.leafTempAlert => l10n.growlink_channel_leaf_temp,
        SmartTelemetryChannel.co2Warning => l10n.growlink_channel_co2,
        SmartTelemetryChannel.powerOutage => l10n.growlink_channel_power,
      };
}
