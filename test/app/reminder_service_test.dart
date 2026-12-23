import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/app/reminder_service.dart';
import 'package:growcrafter_academy/core/automation/smart_monitor_capabilities.dart';
import 'package:growcrafter_academy/core/automation/smart_monitor_evaluator.dart';

final class _Fake
    implements ReminderScheduler, SmartAlertScheduler, ManualReminderScheduler {
  _Fake(this.grant);
  final bool grant;
  int permissionAsks = 0;
  Duration? scheduled;
  int cancels = 0;
  int smartAlerts = 0;
  Duration? manualScheduled;
  int manualCancels = 0;
  @override
  Future<bool> requestPermission() async {
    permissionAsks++;
    return grant;
  }

  @override
  Future<void> scheduleRepeating({
    required Duration interval,
    required String title,
    required String body,
  }) async => scheduled = interval;

  @override
  Future<void> scheduleManualRepeating({
    required Duration interval,
    required String title,
    required String body,
  }) async => manualScheduled = interval;

  @override
  Future<void> cancelManual() async => manualCancels++;

  @override
  Future<void> showSmartAlert(SmartAlertEvent event) async {
    smartAlerts++;
  }

  @override
  Future<void> cancel() async => cancels++;
}

void main() {
  test('interval defaults to 24 h and honours setting', () {
    expect(reminderIntervalFor(null), const Duration(hours: 24));
    expect(reminderIntervalFor(0), const Duration(hours: 24));
    expect(reminderIntervalFor(6), const Duration(hours: 6));
  });

  test('enable asks permission then schedules', () async {
    final f = _Fake(true);
    final ok = await ReminderController(f)
        .setEnabled(enabled: true, intervalHours: 12, title: 't', body: 'b');
    expect(
      (ok, f.permissionAsks, f.scheduled),
      (true, 1, const Duration(hours: 12)),
    );
  });

  test('denied permission stays off and nothing is scheduled', () async {
    final f = _Fake(false);
    final ok = await ReminderController(f)
        .setEnabled(enabled: true, intervalHours: null, title: 't', body: 'b');
    expect((ok, f.scheduled, f.cancels), (false, null, 1));
  });

  test(
    'manual reminder uses a separate schedule and asks permission',
    () async {
      final fake = _Fake(true);
      final controller = ReminderController(fake);
      expect(
        await controller.setManualReminder(
          intervalHours: 8,
          title: 'check',
          body: 'tent',
        ),
        isTrue,
      );
      expect(fake.manualScheduled, const Duration(hours: 8));
      expect(fake.scheduled, isNull);
      expect(fake.permissionAsks, 1);
      expect(
        await controller.setManualReminder(
          intervalHours: null,
          title: '',
          body: '',
        ),
        isTrue,
      );
      expect(fake.manualCancels, 1);
      expect(fake.cancels, 0);
    },
  );

  test('saved manual reminder restores without prompting', () async {
    final fake = _Fake(true);
    final controller = ReminderController(fake);
    await controller.refreshManualReminder(
      intervalHours: 6,
      title: 'check',
      body: 'tent',
    );
    expect(fake.manualScheduled, const Duration(hours: 6));
    expect(fake.permissionAsks, 0);
    expect(fake.scheduled, isNull);
  });

  test(
    'denied manual reminder permission cancels only manual schedule',
    () async {
      final fake = _Fake(false);
      final controller = ReminderController(fake);
      expect(
        await controller.setManualReminder(
          intervalHours: 8,
          title: 'check',
          body: 'tent',
        ),
        isFalse,
      );
      expect(fake.manualScheduled, isNull);
      expect(fake.manualCancels, 1);
      expect(fake.cancels, 0);
    },
  );

  test('hardware alerts require explicit notification opt-in', () async {
    final fake = _Fake(true);
    final controller = ReminderController(fake);
    final event = SmartAlertEvent(
      channel: SmartTelemetryChannel.tempHigh,
      observedValue: 31,
      occurredAtUtc: DateTime.utc(2026, 12, 16),
      roomTemperatureCelsius: 22,
      roomRelativeHumidityPercent: 50,
    );
    await controller.showSmartAlert(event);
    expect(fake.smartAlerts, 0);
    expect(await controller.enableSmartAlerts(), isTrue);
    await controller.showSmartAlert(event);
    expect(fake.smartAlerts, 1);
    controller.disableSmartAlerts();
    await controller.showSmartAlert(event);
    expect(fake.smartAlerts, 1);
  });

  test('disable cancels without prompting; refresh never prompts', () async {
    final f = _Fake(true);
    final c = ReminderController(f);
    expect(
      await c.setEnabled(
        enabled: false,
        intervalHours: null,
        title: '',
        body: '',
      ),
      isFalse,
    );
    expect(f.permissionAsks, 0);
    await c.refresh(intervalHours: 3, title: 't', body: 'b');
    expect((f.permissionAsks, f.scheduled), (0, const Duration(hours: 3)));
  });
}
