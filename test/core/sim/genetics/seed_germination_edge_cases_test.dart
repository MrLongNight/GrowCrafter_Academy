import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/core/random/seeded_rng.dart';
import 'package:growcrafter_academy/core/sim/genetics/seed_germination.dart';

void main() {
  test('accepts inclusive extreme temperature boundaries', () {
    final cold = SeedGermination.attempt(
      rng: SeededRng(17),
      temperatureCelsius: -10,
      moisturePercent: 75,
    );
    final hot = SeedGermination.attempt(
      rng: SeededRng(17),
      temperatureCelsius: 60,
      moisturePercent: 75,
    );

    expect(cold.probability, closeTo(0.90, 1e-12));
    expect(hot.probability, closeTo(0.90, 1e-12));
  });

  test('rejects temperatures outside the supported range', () {
    for (final temperature in [-10.01, 60.01]) {
      expect(
        () => SeedGermination.attempt(
          rng: SeededRng(1),
          temperatureCelsius: temperature,
          moisturePercent: 75,
        ),
        throwsArgumentError,
      );
    }
  });

  test('reproduces extreme-condition outcomes for the same seed', () {
    GerminationResult attempt() => SeedGermination.attempt(
      rng: SeededRng(20270102),
      temperatureCelsius: -10,
      moisturePercent: 0,
    );

    final first = attempt();
    final second = attempt();

    expect(second.germinated, first.germinated);
    expect(second.probability, first.probability);
  });

  test('rejects non-finite temperature and moisture', () {
    expect(
      () => SeedGermination.attempt(
        rng: SeededRng(1),
        temperatureCelsius: double.infinity,
        moisturePercent: 75,
      ),
      throwsArgumentError,
    );
    expect(
      () => SeedGermination.attempt(
        rng: SeededRng(1),
        temperatureCelsius: 24,
        moisturePercent: double.nan,
      ),
      throwsArgumentError,
    );
  });
}
