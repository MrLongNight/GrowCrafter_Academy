import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/core/time/sim_time.dart';

void main() {
  test('simulation uses a fixed one-minute step', () {
    expect(kSimStep, const Duration(minutes: 1));
  });
}
