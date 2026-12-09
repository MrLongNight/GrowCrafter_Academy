import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/core/random/seeded_rng.dart';
import 'package:growcrafter_academy/core/sim/genetics/phenotype.dart';
import 'package:growcrafter_academy/core/sim/genetics/strain_catalog.dart';
import 'package:growcrafter_academy/core/sim/genetics/strain_def.dart';
import 'package:growcrafter_academy/core/sim/genetics/strain_def.dart';

void main() {
  late StrainCatalog catalog;

  setUp(() {
    catalog = StrainCatalog.fromJsonString(
      File('assets/data/strains.json').readAsStringSync(),
    );
  });

  test('catalog contains six approved fictional MVP varieties', () {
    final available = catalog.availableForMvp;

    expect(available, hasLength(6));
    expect(available.where((strain) => strain.type == StrainType.auto), hasLength(2));
    expect(available.where((strain) => strain.type == StrainType.feminized), hasLength(4));
    expect(
      available.every(
        (strain) =>
            strain.status == StrainReviewStatus.approved &&
            strain.type != StrainType.regular &&
            strain.reviewNote.isNotEmpty,
      ),
      isTrue,
    );
    expect(available.map((strain) => strain.id).toSet(), hasLength(6));
    expect(catalog.selectableById(available.first.id), same(available.first));
    expect(() => catalog.selectableById('missing'), throwsStateError);
  });

  test('same seed and strain produce an identical phenotype', () {
    final strain = catalog.availableForMvp.first;
    final first = Phenotype.generate(
      strain,
      SeededRng(4242),
      seedId: 'seed-1',
    );
    final second = Phenotype.generate(
      strain,
      SeededRng(4242),
      seedId: 'seed-1',
    );

    expect(first.toJson(), second.toJson());
  });

  test('phenotype traits stay inside documented variation bands', () {
    final strain = catalog.availableForMvp.first;

    final generatedHeights = <double>{};
    for (var seed = 0; seed < 1000; seed++) {
      final phenotype = Phenotype.generate(
        strain,
        SeededRng(seed),
        seedId: 'seed-$seed',
      );
      expect(phenotype.heightFactor, inInclusiveRange(0.88, 1.12));
      expect(phenotype.yieldFactor, inInclusiveRange(0.9, 1.1));
      expect(phenotype.potencyFactor, inInclusiveRange(0.92, 1.08));
      expect(phenotype.stressTolerance, inInclusiveRange(0, 1));
      expect(phenotype.moldSusceptibility, inInclusiveRange(0, 1));
      generatedHeights.add(phenotype.heightFactor);
    }
    expect(generatedHeights.length, greaterThan(900));
  });

  test('rejects pending and regular strains from player selection', () {
    final pendingJson = catalog.strains.first.toJson()
      ..['status'] = 'pending';
    final pending = StrainDef.fromJson(pendingJson);
    final pendingCatalog = StrainCatalog([pending]);
    expect(pendingCatalog.availableForMvp, isEmpty);
    expect(() => pendingCatalog.selectableById(pending.id), throwsStateError);

    final regularJson = catalog.strains.first.toJson()
      ..['type'] = 'regular';
    final regular = StrainDef.fromJson(regularJson);
    expect(StrainCatalog([regular]).availableForMvp, isEmpty);
  });

  test('phenotype JSON round-trips and validates ratio bounds', () {
    final phenotype = Phenotype.generate(
      catalog.availableForMvp.first,
      SeededRng(7),
      seedId: 'phenotype-roundtrip',
    );
    final restored = Phenotype.fromJson(phenotype.toJson());

    expect(restored.toJson(), phenotype.toJson());
    expect(
      () => Phenotype.fromJson({
        ...phenotype.toJson(),
        'moldSusceptibility': 1.1,
      }),
      throwsFormatException,
    );
    expect(
      () => Phenotype.generate(
        catalog.availableForMvp.first,
        SeededRng(7),
        seedId: '',
      ),
      throwsArgumentError,
    );
  });

  test('rejects invalid strain fields and duplicate identifiers', () {
    expect(
      () => StrainCatalog.fromJsonString('{"strains":[{"id":"bad"}]}'),
      throwsFormatException,
    );
    final duplicate = catalog.strains.take(2).toList()
      ..[1] = catalog.strains.first;
    expect(() => StrainCatalog(duplicate), throwsArgumentError);
    expect(
      () => StrainCatalog.fromJsonString(
        '{"schemaVersion":2,"strains":[]}',
      ),
      throwsFormatException,
    );
  });
}
