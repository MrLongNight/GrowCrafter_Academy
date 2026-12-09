import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/core/random/seeded_rng.dart';
import 'package:growcrafter_academy/core/sim/genetics/seed_germination.dart';

void main() {
  test('germination probability responds to warmth and moisture', () {
    final poor = SeedGermination.attempt(
      rng: SeededRng(1),
      temperatureCelsius: 12,
      moisturePercent: 20,
    );
    final ideal = SeedGermination.attempt(
      rng: SeededRng(1),
      temperatureCelsius: 24,
      moisturePercent: 75,
    );

    expect(poor.probability, 0.85);
    expect(ideal.probability, 0.95);
  });

  test('equal seed and conditions produce equal outcomes', () {
    final first = SeedGermination.attempt(
      rng: SeededRng(991),
      temperatureCelsius: 23,
      moisturePercent: 70,
    );
    final second = SeedGermination.attempt(
      rng: SeededRng(991),
      temperatureCelsius: 23,
      moisturePercent: 70,
    );

    expect(first.germinated, second.germinated);
    expect(first.probability, second.probability);
  });

  test('observed success rate stays in the configured range', () {
    var successes = 0;
    for (var seed = 0; seed < 1000; seed++) {
      if (SeedGermination.attempt(
        rng: SeededRng(seed),
        temperatureCelsius: 24,
        moisturePercent: 75,
      ).germinated) {
        successes++;
      }
    }

    expect(successes / 1000, inInclusiveRange(0.92, 0.98));
  });

  test('rejects invalid temperature and moisture', () {
    expect(
      () => SeedGermination.attempt(
        rng: SeededRng(1),
        temperatureCelsius: double.nan,
        moisturePercent: 75,
      ),
      throwsArgumentError,
    );
    expect(
      () => SeedGermination.attempt(
        rng: SeededRng(1),
        temperatureCelsius: 24,
        moisturePercent: 101,
      ),
      throwsArgumentError,
    );
  });
}
