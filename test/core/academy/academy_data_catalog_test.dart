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
    test('loads the complete versioned skill tree and preserves its data', () async {
      final source = await _readObject('assets/data/skill_tree.json');
      final tree = AcademySkillTree.fromJson(source);

      expect(tree.tracks, hasLength(9));
      expect(tree.stages, hasLength(27));
      expect(tree.units, hasLength(157));
      expect(tree.specialSeminars, hasLength(8));
      expect(tree.unitById('T1_E01'), isNotNull);
      expect(tree.unitById('not_a_unit'), isNull);
      expect(tree.toJson(), source);
    });

    test('rejects duplicate track, stage and unit identifiers', () async {
      final source = await _readObject('assets/data/skill_tree.json');
      final tracks = source['tracks']! as List<Object?>;
      final duplicateTrack = Map<String, Object?>.from(
        tracks.first! as Map<String, Object?>,
      );
      expect(
        () => AcademySkillTree.fromJson({...source, 'tracks': [tracks.first, duplicateTrack]}),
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
  });

  group('ProductCatalog', () {
    test('loads both external shop schemas without losing product fields', () async {
      final growshopSource = await _readObject('assets/data/growshop_catalog.json');
      final seedshopSource = await _readObject('assets/data/seedshop_catalog.json');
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
    });

    test('validates product unlock references against the skill tree', () async {
      final tree = AcademySkillTree.fromJson(
        await _readObject('assets/data/skill_tree.json'),
      );
      final growshop = ProductCatalog.fromJson(
        await _readObject('assets/data/growshop_catalog.json'),
      );
      final seedshop = ProductCatalog.fromJson(
        await _readObject('assets/data/seedshop_catalog.json'),
      );

      expect(growshop.validateUnlockReferences(tree.unlockIds), isEmpty);
      expect(seedshop.validateUnlockReferences(tree.unlockIds), isEmpty);
    });

    test('rejects duplicate product IDs and unknown breeder references', () async {
      final source = await _readObject('assets/data/seedshop_catalog.json');
      final products = source['products']! as List<Object?>;
      expect(
        () => ProductCatalog.fromJson({...source, 'products': [products.first, products.first]}),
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
    });
  });
}
