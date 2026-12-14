import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/core/jobs/job_def.dart';

void main() {
  test('accepts a daytime job definition', () {
    final job = JobDef(
      id: 'grower',
      shiftStart: const Duration(hours: 9),
      shiftEnd: const Duration(hours: 17),
      payPerShift: 100,
    );

    expect(job.id, 'grower');
    expect(job.isOvernight, isFalse);
  });

  test('accepts an overnight job definition', () {
    final job = JobDef(
      id: 'night',
      shiftStart: const Duration(hours: 22),
      shiftEnd: const Duration(hours: 6),
      payPerShift: 150,
    );

    expect(job.isOvernight, isTrue);
  });

  test('serializes a job definition for offline worker execution', () {
    final original = JobDef(
      id: 'night',
      shiftStart: const Duration(hours: 22),
      shiftEnd: const Duration(hours: 6),
      payPerShift: 150,
    );

    final restored = JobDef.fromJson(original.toJson());

    expect(restored.id, original.id);
    expect(restored.shiftStart, original.shiftStart);
    expect(restored.shiftEnd, original.shiftEnd);
    expect(restored.payPerShift, original.payPerShift);
    expect(restored.isOvernight, isTrue);
  });

  test('rejects malformed serialized job definitions', () {
    expect(
      () => JobDef.fromJson({'id': 'job', 'payPerShift': 10}),
      throwsFormatException,
    );
  });

  test('rejects equal start and end times', () {
    expect(
      () => JobDef(
        id: 'invalid',
        shiftStart: const Duration(hours: 9),
        shiftEnd: const Duration(hours: 9),
        payPerShift: 100,
      ),
      throwsArgumentError,
    );
  });

  test('rejects negative pay', () {
    expect(
      () => JobDef(
        id: 'invalid',
        shiftStart: const Duration(hours: 9),
        shiftEnd: const Duration(hours: 17),
        payPerShift: -1,
      ),
      throwsArgumentError,
    );
  });

  test('rejects times outside the local calendar day', () {
    expect(
      () => JobDef(
        id: 'invalid',
        shiftStart: const Duration(days: 1),
        shiftEnd: const Duration(hours: 17),
        payPerShift: 100,
      ),
      throwsArgumentError,
    );
  });
}
