import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/core/legal/cang_rules.dart';
import 'package:growcrafter_academy/core/legal/possession_policy.dart';

void main() {
  group('KCanG possession boundaries', () {
    test('public possession limit is exactly 25 grams', () {
      expect(maximumPublicPossessionGrams, 25.0);
      expect(maximumPublicPossessionGrams < 25.1, isTrue);
    });

    test('residence possession boundary is inclusive at 50 grams', () {
      expect(assessPossession(49.9).status, PossessionStatus.legal);
      expect(assessPossession(50.0).status, PossessionStatus.legal);
      expect(
        assessPossession(50.1).status,
        PossessionStatus.administrativeOffense,
      );
    });

    test('plant limit is three living plants', () {
      expect(maximumLivingPlants, 3);
    });

    test('criminal residence threshold remains strictly above 60 grams', () {
      expect(
        assessPossession(criminalResidencePossessionThresholdGrams).status,
        PossessionStatus.administrativeOffense,
      );
      expect(assessPossession(60.1).status, PossessionStatus.criminal);
    });
  });
}
