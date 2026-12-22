import 'package:growcrafter_academy/core/automation/smart_monitor_capabilities.dart';
import 'package:growcrafter_academy/core/state/json_value.dart';

/// One player-configured rule for a supported remote alarm channel.
final class SmartAlertRule {

  /// Creates a validated alert rule.
  SmartAlertRule({
    required this.channel,
    required this.enabled,
    this.minThreshold,
    this.maxThreshold,
    this.cooldownMinutes = 30,
  }) {
    if (cooldownMinutes < 0 ||
        (minThreshold != null && !minThreshold!.isFinite) ||
        (maxThreshold != null && !maxThreshold!.isFinite) ||
        (minThreshold != null &&
            maxThreshold != null &&
            minThreshold! > maxThreshold!)) {
      throw ArgumentError('Invalid smart alert rule boundaries.');
    }
  }
  /// Restores a rule from JSON.
  factory SmartAlertRule.fromJson(Map<String, Object?> json) {
    final channel = json['channel'];
    final enabled = json['enabled'];
    final cooldown = json['cooldownMinutes'] ?? 30;
    final min = json['minThreshold'];
    final max = json['maxThreshold'];
    if (channel is! String ||
        enabled is! bool ||
        cooldown is! int ||
        (min != null && min is! num) ||
        (max != null && max is! num)) {
      throw const FormatException('Invalid smart alert rule.');
    }
    try {
      return SmartAlertRule(
        channel: SmartTelemetryChannel.values.byName(channel),
        enabled: enabled,
        minThreshold: (min as num?)?.toDouble(),
        maxThreshold: (max as num?)?.toDouble(),
        cooldownMinutes: cooldown,
      );
    } on ArgumentError {
      throw const FormatException('Unknown smart alert channel.');
    }
  }

  /// Hardware-backed channel evaluated by this rule.
  final SmartTelemetryChannel channel;

  /// Whether this rule is active.
  final bool enabled;

  /// Optional lower boundary for range-based channels.
  final double? minThreshold;

  /// Optional upper boundary for range-based channels.
  final double? maxThreshold;

  /// Minimum minutes between two alerts for this channel.
  final int cooldownMinutes;

  /// Serializes the rule.
  Map<String, Object?> toJson() => <String, Object?>{
    'channel': channel.name,
    'enabled': enabled,
    'minThreshold': minThreshold,
    'maxThreshold': maxThreshold,
    'cooldownMinutes': cooldownMinutes,
  };
}

/// Persisted Smart Monitor preferences and quiet-hour settings.
final class SmartMonitorConfig {

  /// Creates a validated monitor configuration.
  SmartMonitorConfig({
    List<SmartAlertRule> rules = const [],
    this.quietHoursStartHour = 22,
    this.quietHoursEndHour = 7,
    this.manualCheckReminderHours,
  }) : rules = List<SmartAlertRule>.unmodifiable(rules) {
    if (quietHoursStartHour < 0 ||
        quietHoursStartHour > 23 ||
        quietHoursEndHour < 0 ||
        quietHoursEndHour > 23 ||
        (manualCheckReminderHours != null && manualCheckReminderHours! < 1)) {
      throw ArgumentError('Invalid smart monitor schedule.');
    }
    final channels = <SmartTelemetryChannel>{};
    for (final rule in this.rules) {
      if (!channels.add(rule.channel)) {
        throw ArgumentError('Smart monitor rules must use unique channels.');
      }
    }
  }
  /// Restores the monitor configuration from JSON.
  factory SmartMonitorConfig.fromJson(Map<String, Object?> json) {
    final rawRules = json['rules'] ?? const <Object?>[];
    final start = json['quietHoursStartHour'] ?? 22;
    final end = json['quietHoursEndHour'] ?? 7;
    final reminder = json['manualCheckReminderHours'];
    if (rawRules is! List ||
        start is! int ||
        end is! int ||
        (reminder != null && reminder is! int)) {
      throw const FormatException('Invalid smart monitor configuration.');
    }
    final rules = <SmartAlertRule>[];
    for (final rawRule in rawRules) {
      rules.add(
        SmartAlertRule.fromJson(
          readJsonObject(rawRule, 'smartMonitor.rules[]'),
        ),
      );
    }
    try {
      return SmartMonitorConfig(
        rules: rules,
        quietHoursStartHour: start,
        quietHoursEndHour: end,
        manualCheckReminderHours: reminder as int?,
      );
    } on ArgumentError {
      throw const FormatException('Invalid smart monitor schedule.');
    }
  }

  /// Default empty configuration used for fresh games and migrations.
  static final SmartMonitorConfig empty = SmartMonitorConfig();

  /// One rule per channel.
  final List<SmartAlertRule> rules;

  /// First quiet hour in UTC game time.
  final int quietHoursStartHour;

  /// Last quiet hour in UTC game time.
  final int quietHoursEndHour;

  /// Optional interval for a manually configured tent-check reminder.
  final int? manualCheckReminderHours;

  /// Returns a copy with selected values replaced.
  SmartMonitorConfig copyWith({
    List<SmartAlertRule>? rules,
    int? quietHoursStartHour,
    int? quietHoursEndHour,
    int? manualCheckReminderHours,
    bool clearManualCheckReminderHours = false,
  }) => SmartMonitorConfig(
    rules: rules ?? this.rules,
    quietHoursStartHour: quietHoursStartHour ?? this.quietHoursStartHour,
    quietHoursEndHour: quietHoursEndHour ?? this.quietHoursEndHour,
    manualCheckReminderHours: clearManualCheckReminderHours
        ? null
        : manualCheckReminderHours ?? this.manualCheckReminderHours,
  );

  /// Serializes all monitor preferences.
  Map<String, Object?> toJson() => <String, Object?>{
    'rules': rules.map((rule) => rule.toJson()).toList(),
    'quietHoursStartHour': quietHoursStartHour,
    'quietHoursEndHour': quietHoursEndHour,
    'manualCheckReminderHours': manualCheckReminderHours,
  };
}
