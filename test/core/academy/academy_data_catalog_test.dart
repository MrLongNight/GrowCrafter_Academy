import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/core/academy/academy_skill_tree.dart';
import 'package:growcrafter_academy/core/economy/product_catalog.dart';

Future<Map<String, Object?>> _readObject(String path) async {
  final decoded = jsonDecode(await File(path).readAsString());
  if (decoded is! Map<String, Object?>) {
    throw const FormatException('Expected a JSON object.');
  }
  return decoded;
}

void main() {
  group('AcademySkillTree', () {
    test(
      'loads the complete versioned skill tree and preserves its data',
      () async {
        final source = await _readObject(
          'game_assets/runtime/data/skill_tree.json',
        );
        final tree = AcademySkillTree.fromJson(source);

        expect(tree.tracks, hasLength(9));
        expect(tree.stages, hasLength(27));
        expect(tree.units, hasLength(157));
        expect(tree.specialSeminars, hasLength(8));
        expect(tree.unitById('T1_E01'), isNotNull);
        expect(tree.unitById('not_a_unit'), isNull);
        expect(tree.toJson(), source);
      },
    );

    test('rejects duplicate track, stage and unit identifiers', () async {
      final source = await _readObject(
        'game_assets/runtime/data/skill_tree.json',
      );
      final tracks = source['tracks']! as List<Object?>;
      final duplicateTrack = Map<String, Object?>.from(
        tracks.first! as Map<String, Object?>,
      );
      expect(
        () => AcademySkillTree.fromJson({
          ...source,
          'tracks': [tracks.first, duplicateTrack],
        }),
        throwsFormatException,
      );

      final modified = jsonDecode(jsonEncode(source)) as Map<String, Object?>;
      final firstTrack = modified['tracks']! as List<Object?>;
      final track = firstTrack.first! as Map<String, Object?>;
      final stages = track['stages']! as List<Object?>;
      final stage = stages.first! as Map<String, Object?>;
      final units = stage['units']! as List<Object?>;
      units.add(units.first);
      expect(() => AcademySkillTree.fromJson(modified), throwsFormatException);
    });

    test('rejects malformed track and seminar structures', () async {
      final source = await _readObject(
        'game_assets/runtime/data/skill_tree.json',
      );
      expect(
        () => AcademySkillTree.fromJson({...source, 'schema_version': '2.0.0'}),
        throwsFormatException,
      );
      expect(
        () => AcademySkillTree.fromJson({...source, 'tracks': <Object?>[]}),
        throwsFormatException,
      );

      final missingTrackId =
          jsonDecode(jsonEncode(source)) as Map<String, Object?>;
      final tracks = missingTrackId['tracks']! as List<Object?>;
      final track = Map<String, Object?>.from(
        tracks.first! as Map<String, Object?>,
      )..remove('track_id');
      tracks[0] = track;
      expect(
        () => AcademySkillTree.fromJson(missingTrackId),
        throwsFormatException,
      );

      final emptyStages =
          jsonDecode(jsonEncode(source)) as Map<String, Object?>;
      final stageTracks = emptyStages['tracks']! as List<Object?>;
      final emptyTrack = Map<String, Object?>.from(
        stageTracks.first! as Map<String, Object?>,
      )..['stages'] = <Object?>[];
      stageTracks[0] = emptyTrack;
      expect(
        () => AcademySkillTree.fromJson(emptyStages),
        throwsFormatException,
      );

      final duplicateSeminar =
          jsonDecode(jsonEncode(source)) as Map<String, Object?>;
      final seminars = duplicateSeminar['special_seminars']! as List<Object?>;
      seminars.add(seminars.first);
      expect(
        () => AcademySkillTree.fromJson(duplicateSeminar),
        throwsFormatException,
      );

      final missingSeminarId =
          jsonDecode(jsonEncode(source)) as Map<String, Object?>;
      final missingSeminarList =
          missingSeminarId['special_seminars']! as List<Object?>;
      final seminarWithoutId = Map<String, Object?>.from(
        missingSeminarList.first! as Map<String, Object?>,
      )..remove('seminar_id');
      missingSeminarList[0] = seminarWithoutId;
      expect(
        () => AcademySkillTree.fromJson(missingSeminarId),
        throwsFormatException,
      );

      final invalidSeminar =
          jsonDecode(jsonEncode(source)) as Map<String, Object?>;
      final invalidSeminars =
          invalidSeminar['special_seminars']! as List<Object?>;
      final seminar = Map<String, Object?>.from(
        invalidSeminars.first! as Map<String, Object?>,
      )..['units_count'] = 0;
      invalidSeminars[0] = seminar;
      expect(
        () => AcademySkillTree.fromJson(invalidSeminar),
        throwsFormatException,
      );
    });

    test('rejects duplicate stage IDs and missing unit identifiers', () async {
      final source = await _readObject(
        'game_assets/runtime/data/skill_tree.json',
      );
      final duplicateStage =
          jsonDecode(jsonEncode(source)) as Map<String, Object?>;
      final tracks = duplicateStage['tracks']! as List<Object?>;
      final firstTrack = tracks.first! as Map<String, Object?>;
      final stages = firstTrack['stages']! as List<Object?>;
      final firstStage = stages.first! as Map<String, Object?>;
      final secondStage = Map<String, Object?>.from(
        stages[1]! as Map<String, Object?>,
      );
      secondStage['stage_id'] = firstStage['stage_id'];
      stages[1] = secondStage;
      expect(
        () => AcademySkillTree.fromJson(duplicateStage),
        throwsFormatException,
      );

      final missingUnit =
          jsonDecode(jsonEncode(source)) as Map<String, Object?>;
      final unitTracks = missingUnit['tracks']! as List<Object?>;
      final unitTrack = unitTracks.first! as Map<String, Object?>;
      final unitStages = unitTrack['stages']! as List<Object?>;
      final unitStage = unitStages.first! as Map<String, Object?>;
      final units = unitStage['units']! as List<Object?>;
      final unit = Map<String, Object?>.from(
        units.first! as Map<String, Object?>,
      )..remove('unit_id');
      units[0] = unit;
      expect(
        () => AcademySkillTree.fromJson(missingUnit),
        throwsFormatException,
      );
    });
  });

  group('ProductCatalog', () {
    test(
      'loads both external shop schemas without losing product fields',
      () async {
        final growshopSource = await _readObject(
          'game_assets/runtime/data/growshop_catalog.json',
        );
        final seedshopSource = await _readObject(
          'game_assets/runtime/data/seedshop_catalog.json',
        );
        final growshop = ProductCatalog.fromJson(growshopSource);
        final seedshop = ProductCatalog.fromJson(seedshopSource);

        expect(growshop.shopId, 'S01_growshop');
        expect(growshop.brands, hasLength(28));
        expect(growshop.products, hasLength(148));
        expect(seedshop.shopId, 'S02_seedshop');
        expect(seedshop.breeders, hasLength(6));
        expect(seedshop.products, hasLength(34));
        expect(seedshop.productById('clone_t1_01')?.unitType, 'clone');
        expect(growshop.toJson(), growshopSource);
        expect(seedshop.toJson(), seedshopSource);
      },
    );

    test(
      'applies unlock_any_of as OR without changing purchase state',
      () async {
        final source = await _readObject(
          'game_assets/runtime/data/growshop_catalog.json',
        );
        final catalog = ProductCatalog.fromJson(source);
        final product = catalog.productById('tent_t3_01')!;

        expect(product.unlockAnyOf, ['T1_X03', 'T1_X07']);
        expect(product.isUnlockedBy({}), isFalse);
        expect(product.isUnlockedBy({'T1_X03'}), isTrue);
        expect(product.isUnlockedBy({'T1_X07'}), isTrue);
        expect(product.isUnlockedBy({'unrelated_unit'}), isFalse);
      },
    );

    test('rejects unsupported catalogue schema versions', () async {
      final source = await _readObject(
        'game_assets/runtime/data/growshop_catalog.json',
      );
      expect(
        () => ProductCatalog.fromJson({...source, 'schema_version': '2.0.0'}),
        throwsFormatException,
      );
    });

    test(
      'validates product unlock references against the skill tree',
      () async {
        final tree = AcademySkillTree.fromJson(
          await _readObject('game_assets/runtime/data/skill_tree.json'),
        );
        final growshop = ProductCatalog.fromJson(
          await _readObject('game_assets/runtime/data/growshop_catalog.json'),
        );
        final seedshop = ProductCatalog.fromJson(
          await _readObject('game_assets/runtime/data/seedshop_catalog.json'),
        );

        expect(growshop.validateUnlockReferences(tree.unlockIds), isEmpty);
        expect(seedshop.validateUnlockReferences(tree.unlockIds), isEmpty);
      },
    );

    test(
      'rejects missing product IDs, empty unlock lists and missing brands',
      () async {
        final source = await _readObject(
          'game_assets/runtime/data/growshop_catalog.json',
        );

        final missingId =
            jsonDecode(jsonEncode(source)) as Map<String, Object?>;
        final idProducts = missingId['products']! as List<Object?>;
        final firstWithoutId = Map<String, Object?>.from(
          idProducts.first! as Map<String, Object?>,
        )..remove('id');
        idProducts[0] = firstWithoutId;
        expect(() => ProductCatalog.fromJson(missingId), throwsFormatException);

        final emptyUnlocks =
            jsonDecode(jsonEncode(source)) as Map<String, Object?>;
        final unlockProducts = emptyUnlocks['products']! as List<Object?>;
        final firstWithoutUnlocks = Map<String, Object?>.from(
          unlockProducts.first! as Map<String, Object?>,
        )..['unlock_any_of'] = <String>[];
        unlockProducts[0] = firstWithoutUnlocks;
        expect(
          () => ProductCatalog.fromJson(emptyUnlocks),
          throwsFormatException,
        );

        final missingBrand =
            jsonDecode(jsonEncode(source)) as Map<String, Object?>;
        final brandProducts = missingBrand['products']! as List<Object?>;
        final firstWithoutBrand = Map<String, Object?>.from(
          brandProducts.first! as Map<String, Object?>,
        )..['brand_id'] = null;
        brandProducts[0] = firstWithoutBrand;
        expect(
          () => ProductCatalog.fromJson(missingBrand),
          throwsFormatException,
        );

        final catalog = ProductCatalog.fromJson(source);
        expect(
          catalog.validateUnlockReferences({'unrelated_unlock'}),
          isNotEmpty,
        );
      },
    );

    test(
      'rejects duplicate product IDs and unknown breeder references',
      () async {
        final source = await _readObject(
          'game_assets/runtime/data/seedshop_catalog.json',
        );
        final products = source['products']! as List<Object?>;
        expect(
          () => ProductCatalog.fromJson({
            ...source,
            'products': [products.first, products.first],
          }),
          throwsFormatException,
        );

        final changed = jsonDecode(jsonEncode(source)) as Map<String, Object?>;
        final changedProducts = changed['products']! as List<Object?>;
        final product = Map<String, Object?>.from(
          changedProducts.first! as Map<String, Object?>,
        );
        product['breeder_id'] = 'missing_breeder';
        changedProducts[0] = product;
        expect(() => ProductCatalog.fromJson(changed), throwsFormatException);
      },
    );
    test(
      'rejects malformed entity collections and product references',
      () async {
        final source = await _readObject(
          'game_assets/runtime/data/growshop_catalog.json',
        );

        expect(
          () => ProductCatalog.fromJson({...source, 'brands': 'not-an-array'}),
          throwsFormatException,
        );

        final duplicateBrand =
            jsonDecode(jsonEncode(source)) as Map<String, Object?>;
        final brands = duplicateBrand['brands']! as List<Object?>;
        brands.add(brands.first);
        expect(
          () => ProductCatalog.fromJson(duplicateBrand),
          throwsFormatException,
        );

        final unknownBrand =
            jsonDecode(jsonEncode(source)) as Map<String, Object?>;
        final brandProducts = unknownBrand['products']! as List<Object?>;
        final unknownBrandProduct = Map<String, Object?>.from(
          brandProducts.first! as Map<String, Object?>,
        )..['brand_id'] = 'brand_does_not_exist';
        brandProducts[0] = unknownBrandProduct;
        expect(
          () => ProductCatalog.fromJson(unknownBrand),
          throwsFormatException,
        );

        final emptyEntities =
            jsonDecode(jsonEncode(source)) as Map<String, Object?>;
        emptyEntities['brands'] = <Object?>[];
        emptyEntities['breeders'] = <Object?>[];
        expect(
          () => ProductCatalog.fromJson(emptyEntities),
          throwsFormatException,
        );

        final malformedUnlocks =
            jsonDecode(jsonEncode(source)) as Map<String, Object?>;
        final unlockProducts = malformedUnlocks['products']! as List<Object?>;
        final malformedProduct = Map<String, Object?>.from(
          unlockProducts.first! as Map<String, Object?>,
        )..['unlock_any_of'] = 'not-an-array';
        unlockProducts[0] = malformedProduct;
        expect(
          () => ProductCatalog.fromJson(malformedUnlocks),
          throwsFormatException,
        );

        final missingBreeder = await _readObject(
          'game_assets/runtime/data/seedshop_catalog.json',
        );
        final seedProducts = missingBreeder['products']! as List<Object?>;
        final noBreeder = Map<String, Object?>.from(
          seedProducts.first! as Map<String, Object?>,
        )..['breeder_id'] = null;
        seedProducts[0] = noBreeder;
        expect(
          () => ProductCatalog.fromJson(missingBreeder),
          throwsFormatException,
        );
      },
    );
  });

  group('README data inventory', () {
    test('keeps documented counts in sync with all source data assets', () async {
      final readme = await File('README.md').readAsString();
      final inventoryMatch = RegExp(r'<!-- data-inventory: ([^>]+) -->')
          .firstMatch(readme);
      expect(inventoryMatch, isNotNull);

      final documented = <String, int>{};
      for (final entry in inventoryMatch!.group(1)!.trim().split(' ')) {
        final parts = entry.split('=');
        expect(
          parts,
          hasLength(2),
          reason: 'Invalid README inventory entry: $entry',
        );
        documented[parts[0]] = int.parse(parts[1]);
      }

      final skillTree = await _readObject(
        'game_assets/runtime/data/skill_tree.json',
      );
      final tracks = skillTree['tracks']! as List<Object?>;
      var stageCount = 0;
      var unitCount = 0;
      for (final rawTrack in tracks) {
        final track = rawTrack! as Map<String, Object?>;
        final stages = track['stages']! as List<Object?>;
        stageCount += stages.length;
        for (final rawStage in stages) {
          final stage = rawStage! as Map<String, Object?>;
          unitCount += (stage['units']! as List<Object?>).length;
        }
      }

      final growshop = await _readObject(
        'game_assets/runtime/data/growshop_catalog.json',
      );
      final seedshop = await _readObject(
        'game_assets/runtime/data/seedshop_catalog.json',
      );
      final actual = <String, int>{
        'tracks': tracks.length,
        'stages': stageCount,
        'units': unitCount,
        'seminars': (skillTree['special_seminars']! as List<Object?>).length,
        'growshop_brands': (growshop['brands']! as List<Object?>).length,
        'growshop_products': (growshop['products']! as List<Object?>).length,
        'seedshop_breeders': (seedshop['breeders']! as List<Object?>).length,
        'seedshop_products': (seedshop['products']! as List<Object?>).length,
      };

      expect(
        documented,
        equals(actual),
        reason:
            'Update the README data inventory when source asset counts change.',
      );
    });
  });
}
