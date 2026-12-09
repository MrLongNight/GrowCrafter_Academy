import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/core/random/seeded_rng.dart';
import 'package:growcrafter_academy/core/sim/genetics/seed_germination.dart';

void main() {
  test('germination probability responds to condition quality', () {
    final poor = SeedGermination.attempt(
      rng: SeededRng(1),
      conditionQuality: 0,
    );
    final ideal = SeedGermination.attempt(
      rng: SeededRng(1),
      conditionQuality: 1,
    );

    expect(poor.probability, 0.85);
    expect(ideal.probability, 0.95);
  });

  test('equal seeds and conditions produce equal outcomes', () {
    final first = SeedGermination.attempt(
      rng: SeededRng(991),
      conditionQuality: 0.6,
    );
    final second = SeedGermination.attempt(
      rng: SeededRng(991),
      conditionQuality: 0.6,
    );

    expect(first.germinated, second.germinated);
    expect(first.probability, second.probability);
  });

  test('rejects invalid condition quality', () {
    expect(
      () => SeedGermination.attempt(
        rng: SeededRng(1),
        conditionQuality: 1.1,
      ),
      throwsArgumentError,
    );
  });
}
