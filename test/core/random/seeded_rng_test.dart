import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/core/random/seeded_rng.dart';

void main() {
  group('SeededRng', () {
    test('matches the PCG32 reference sequence for seed 42', () {
      final rng = SeededRng(42);

      expect(
        List<int>.generate(4, (_) => rng.nextUint32()),
        <int>[0xa15c02b7, 0x7b47f409, 0xba1d3330, 0x83d2f293],
      );
    });

    test('equal seeds produce equal sequences', () {
      final first = SeededRng(123456);
      final second = SeededRng(123456);

      for (var i = 0; i < 100; i++) {
        expect(first.nextUint32(), second.nextUint32());
      }
    });

    test('different seeds produce different sequences', () {
      final first = SeededRng(1);
      final second = SeededRng(2);

      expect(
        List<int>.generate(8, (_) => first.nextUint32()),
        isNot(List<int>.generate(8, (_) => second.nextUint32())),
      );
    });

    test('nextDouble is in [0, 1)', () {
      final rng = SeededRng(7);

      for (var i = 0; i < 1000; i++) {
        final value = rng.nextDouble();
        expect(value, greaterThanOrEqualTo(0));
        expect(value, lessThan(1));
      }
    });

    test('nextInt is bounded and rejects invalid bounds', () {
      final rng = SeededRng(9);

      for (var i = 0; i < 1000; i++) {
        expect(rng.nextInt(7), inInclusiveRange(0, 6));
        expect(rng.nextInt(1), 0);
      }

      expect(() => rng.nextInt(0), throwsArgumentError);
      expect(() => rng.nextInt(-1), throwsArgumentError);
    });

    test('chance handles boundaries and validates its probability', () {
      final rng = SeededRng(11);

      expect(
        List<bool>.generate(20, (_) => rng.chance(0)),
        everyElement(false),
      );
      expect(
        List<bool>.generate(20, (_) => rng.chance(1)),
        everyElement(true),
      );
      expect(() => rng.chance(-0.1), throwsArgumentError);
      expect(() => rng.chance(1.1), throwsArgumentError);
      expect(() => rng.chance(double.nan), throwsArgumentError);
    });

    test('fork is reproducible and independent of parent consumption', () {
      final firstParent = SeededRng(99);
      final secondParent = SeededRng(99);
      final firstFork = firstParent.fork('plant/1');
      secondParent.nextUint32();
      secondParent.nextUint32();
      final secondFork = secondParent.fork('plant/1');

      expect(
        List<int>.generate(20, (_) => firstFork.nextUint32()),
        List<int>.generate(20, (_) => secondFork.nextUint32()),
      );

      expect(
        firstParent.fork('plant/1').nextUint32(),
        isNot(firstParent.fork('plant/2').nextUint32()),
      );
    });

    test('JSON round-trip resumes the exact sequence', () {
      final rng = SeededRng(2026);
      for (var i = 0; i < 17; i++) {
        rng.nextUint32();
      }

      final restored = SeededRng.fromJson(rng.toJson());

      expect(
        List<int>.generate(100, (_) => rng.nextUint32()),
        List<int>.generate(100, (_) => restored.nextUint32()),
      );
    });

    test('JSON round-trip preserves the cached Gaussian sample', () {
      final rng = SeededRng(314);
      rng.gaussian();
      final restored = SeededRng.fromJson(rng.toJson());

      expect(rng.gaussian(), restored.gaussian());
    });

    test(
      'Gaussian values are deterministic with approximately normal moments',
      () {
        final first = SeededRng(808);
        final second = SeededRng(808);
        const sampleCount = 20000;
        var sum = 0.0;
        var sumOfSquares = 0.0;

        for (var i = 0; i < sampleCount; i++) {
          final value = first.gaussian();
          expect(value, second.gaussian());
          sum += value;
          sumOfSquares += value * value;
        }

        final mean = sum / sampleCount;
        final variance = sumOfSquares / sampleCount - mean * mean;

        expect(mean.abs(), lessThan(0.04));
        expect((variance - 1).abs(), lessThan(0.06));
        expect(mean.isNaN, isFalse);
      },
    );

    test('fromJson rejects unsupported or malformed state', () {
      expect(
        () => SeededRng.fromJson(<String, Object?>{'version': 999}),
        throwsFormatException,
      );
      expect(
        () => SeededRng.fromJson(<String, Object?>{}),
        throwsFormatException,
      );
    });
  });
}
