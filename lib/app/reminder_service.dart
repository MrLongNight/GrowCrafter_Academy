import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:growcrafter_academy/core/automation/smart_monitor_evaluator.dart';

/// Platform scheduler abstraction (fakeable in tests).
abstract interface class ReminderScheduler {
  /// Asks the OS for notification permission; returns whether it is granted.
  Future<bool> requestPermission();

  /// Replaces any scheduled reminder with a repeating one.
  Future<void> scheduleRepeating({
    required Duration interval,
    required String title,
    required String body,
  });

  /// Cancels the scheduled reminder.
  Future<void> cancel();
}

/// Optional notification channel for explicit hardware-alert opt-in.
abstract interface class SmartAlertScheduler {
  /// Displays one hardware-backed event after notification permission was granted.
  Future<void> showSmartAlert(SmartAlertEvent event);
}

/// Separate scheduler lane for optional manual tent-check reminders.
abstract interface class ManualReminderScheduler {
  /// Schedules a manual check without replacing the general reminder.
  Future<void> scheduleManualRepeating({
    required Duration interval,
    required String title,
    required String body,
  });

  /// Cancels only the manual tent-check reminder.
  Future<void> cancelManual();
}

/// Reminder interval used when the player configured none.
const Duration defaultReminderInterval = Duration(hours: 24);

/// Resolves the repeat interval from the optional player setting.
Duration reminderIntervalFor(int? hours) => hours == null || hours < 1
    ? defaultReminderInterval
    : Duration(hours: hours);

/// Opt-in reminder logic: permission is requested only when enabling.
class ReminderController {
  /// Creates the controller.
  ReminderController(this._scheduler);

  final ReminderScheduler _scheduler;
  bool _smartAlertsEnabled = false;

  /// Whether explicit smart-alert permission has been granted in this session.
  bool get smartAlertsEnabled => _smartAlertsEnabled;

  /// Requests notification permission only after the player enables alerts.
  Future<bool> enableSmartAlerts() async {
    _smartAlertsEnabled = await _scheduler.requestPermission();
    return _smartAlertsEnabled;
  }

  /// Stops future hardware-backed notifications for this controller.
  void disableSmartAlerts() {
    _smartAlertsEnabled = false;
  }

  /// Delivers an alert only after explicit opt-in and on a capable scheduler.
  Future<void> showSmartAlert(SmartAlertEvent event) async {
    if (!_smartAlertsEnabled || _scheduler is! SmartAlertScheduler) return;
    await (_scheduler as SmartAlertScheduler).showSmartAlert(event);
  }

  /// Schedules or cancels the optional tent-check reminder independently of
  /// the general app reminder. Permission is requested only when enabling.
  Future<bool> setManualReminder({
    required int? intervalHours,
    required String title,
    required String body,
  }) async {
    if (_scheduler is! ManualReminderScheduler) return false;
    final scheduler = _scheduler as ManualReminderScheduler;
    if (intervalHours == null) {
      await scheduler.cancelManual();
      return true;
    }
    if (!await _scheduler.requestPermission()) {
      await scheduler.cancelManual();
      return false;
    }
    await scheduler.scheduleManualRepeating(
      interval: reminderIntervalFor(intervalHours),
      title: title,
      body: body,
    );
    return true;
  }

  /// Restores a previously configured manual reminder without prompting.
  Future<void> refreshManualReminder({
    required int? intervalHours,
    required String title,
    required String body,
  }) async {
    if (_scheduler is! ManualReminderScheduler) return;
    final scheduler = _scheduler as ManualReminderScheduler;
    if (intervalHours == null) {
      await scheduler.cancelManual();
      return;
    }
    await scheduler.scheduleManualRepeating(
      interval: reminderIntervalFor(intervalHours),
      title: title,
      body: body,
    );
  }

  /// Enables or disables reminders. Returns the resulting enabled state
  /// (false when the player denied the permission).
  Future<bool> setEnabled({
    required bool enabled,
    required int? intervalHours,
    required String title,
    required String body,
  }) async {
    if (!enabled) {
      await _scheduler.cancel();
      return false;
    }
    if (!await _scheduler.requestPermission()) {
      await _scheduler.cancel();
      return false;
    }
    await _scheduler.scheduleRepeating(
      interval: reminderIntervalFor(intervalHours),
      title: title,
      body: body,
    );
    return true;
  }

  /// Re-applies an already enabled reminder (for example after a language
  /// change or app start) without prompting for permission.
  Future<void> refresh({
    required int? intervalHours,
    required String title,
    required String body,
  }) => _scheduler.scheduleRepeating(
    interval: reminderIntervalFor(intervalHours),
    title: title,
    body: body,
  );
}

/// `flutter_local_notifications` backed scheduler (Android).
final class LocalNotificationsScheduler
    implements ReminderScheduler, SmartAlertScheduler, ManualReminderScheduler {
  /// Creates the scheduler.
  LocalNotificationsScheduler([FlutterLocalNotificationsPlugin? plugin])
    : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  static const int _id = 4201;
  static const int _manualReminderId = 4202;
  static const String _channelId = 'reminders';
  static const String _manualReminderChannelId = 'manual_tent_checks';
  static const String _smartChannelId = 'smart_alerts';

  final FlutterLocalNotificationsPlugin _plugin;
  bool _initialized = false;

  Future<void> _init() async {
    if (_initialized) return;
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('ic_launcher'),
      ),
    );
    _initialized = true;
  }

  @override
  Future<bool> requestPermission() async {
    await _init();
    final android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    return await android?.requestNotificationsPermission() ?? false;
  }

  @override
  Future<void> scheduleRepeating({
    required Duration interval,
    required String title,
    required String body,
  }) async {
    await _init();
    await _plugin.periodicallyShowWithDuration(
      id: _id,
      repeatDurationInterval: interval,
      title: title,
      body: body,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          _channelId,
          'Reminders',
          importance: Importance.low,
          priority: Priority.low,
        ),
      ),
    );
  }

  @override
  Future<void> scheduleManualRepeating({
    required Duration interval,
    required String title,
    required String body,
  }) async {
    await _init();
    await _plugin.periodicallyShowWithDuration(
      id: _manualReminderId,
      repeatDurationInterval: interval,
      title: title,
      body: body,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          _manualReminderChannelId,
          'Manuelle Zeltkontrolle',
          importance: Importance.low,
          priority: Priority.low,
        ),
      ),
    );
  }

  @override
  Future<void> cancelManual() async {
    await _init();
    await _plugin.cancel(id: _manualReminderId);
  }

  @override
  Future<void> showSmartAlert(SmartAlertEvent event) async {
    await _init();
    await _plugin.show(
      id: 7310 + event.channel.index,
      title: 'GrowLink · ' + event.channel.name,
      body: event.observedValue.toStringAsFixed(1),
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          _smartChannelId,
          'GrowLink-Alarme',
          importance: Importance.defaultImportance,
          priority: Priority.defaultPriority,
        ),
      ),
    );
  }

  @override
  Future<void> cancel() async {
    await _init();
    await _plugin.cancel(id: _id);
  }
}
