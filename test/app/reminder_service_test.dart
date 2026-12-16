import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/app/reminder_service.dart';

final class _Fake implements ReminderScheduler {
  _Fake(this.grant);
  final bool grant;
  int permissionAsks = 0;
  Duration? scheduled;
  int cancels = 0;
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
