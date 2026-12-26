import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/core/config/economy_config.dart';
import 'package:growcrafter_academy/core/courses/course_unlock_models.dart';
import 'package:growcrafter_academy/core/economy/shop_catalog.dart';

Future<Map<String, Object?>> _readObject(String path) async {
  final decoded = jsonDecode(await File(path).readAsString());
  if (decoded is! Map<String, Object?>) {
    throw const FormatException('Expected a JSON object.');
  }
  return decoded;
}

Future<ShopCatalog> _loadCatalog() async => ShopCatalog.fromJson(
  await _readObject('game_assets/runtime/data/catalog.json'),
);

Future<CourseUnlockMap> _loadUnlockMap() async => CourseUnlockMap.fromJson(
  await _readObject('game_assets/runtime/data/course_unlock_map.json'),
);

void main() {
  group('ShopCatalog', () {
    test('loads the versioned local catalogue with unique item IDs', () async {
      final catalog = await _loadCatalog();

      expect(catalog.items, hasLength(23));
      expect(catalog.itemById('grow_tent')?.basePrice, 90);
      expect(catalog.itemById('amber_drift_seed_pack')?.categoryId, 'genetics');
      expect(catalog.itemById('missing_item'), isNull);
      expect(
        catalog.items.map((item) => item.id).toSet(),
        hasLength(catalog.items.length),
      );
    });

    test(
      'covers exactly the seven categories in the indoor unlock map',
      () async {
        final catalog = await _loadCatalog();
        final unlockMap = await _loadUnlockMap();

        expect(catalog.validateAgainstUnlockMap(unlockMap), isEmpty);
        expect(
          catalog.items.map((item) => item.categoryId).toSet(),
          unlockMap.partToCategory.values.toSet(),
        );
      },
    );

    test(
      'keeps the mandatory starter setup inside the 500 coin budget',
      () async {
        final catalog = await _loadCatalog();

        expect(catalog.starterSetupTotal, 457);
        expect(catalog.starterSetupTotal, lessThanOrEqualTo(startingCoins));
        expect(startingCoins - catalog.starterSetupTotal, 43);
        expect(catalog.itemById('amber_drift_seed_pack')?.basePrice, 15);
      },
    );

    test(
      'round-trips catalogue and unknown metadata without losing fields',
      () async {
        final source = await _readObject(
          'game_assets/runtime/data/catalog.json',
        );
        source['futureField'] = {'flag': true};
        final restored = ShopCatalog.fromJson(source);

        expect(restored.toJson()['futureField'], {'flag': true});
        expect(restored.toJson()['items'], source['items']);
      },
    );

    test('rejects unsupported schema versions and empty catalogues', () {
      expect(
        () => ShopCatalog.fromJson({'schemaVersion': 2, 'items': <Object?>[]}),
        throwsFormatException,
      );
      expect(
        () => ShopCatalog.fromJson({'schemaVersion': 1, 'items': <Object?>[]}),
        throwsFormatException,
      );
    });

    test('rejects duplicate IDs and malformed item values', () async {
      final source = await _readObject('game_assets/runtime/data/catalog.json');
      final items = source['items']! as List<Object?>;
      source['items'] = [items.first, items.first];

      expect(() => ShopCatalog.fromJson(source), throwsFormatException);
      expect(
        () => ShopItem.fromJson({
          'id': 'Invalid-ID',
          'categoryId': 'genetics',
          'nameKey': 'shopItemInvalid',
          'basePrice': 1,
          'starterSetup': false,
          'specs': <String, Object?>{},
        }),
        throwsFormatException,
      );
      expect(
        () => ShopItem.fromJson({
          'id': 'invalid_price',
          'categoryId': 'genetics',
          'nameKey': 'shopItemInvalid',
          'basePrice': 0,
          'starterSetup': false,
          'specs': <String, Object?>{},
        }),
        throwsFormatException,
      );
    });

    test('detects an unmapped category', () async {
      final catalog = await _loadCatalog();
      final item = catalog.items.first;
      final modified = ShopCatalog.fromJson({
        'schemaVersion': 1,
        'items': [
          ...catalog.items.skip(1).map((entry) => entry.toJson()),
          {...item.toJson(), 'categoryId': 'future_category'},
        ],
      });
      final unlockMap = await _loadUnlockMap();

      expect(
        modified.validateAgainstUnlockMap(unlockMap),
        contains('Shop catalogue contains unmapped categories.'),
      );
    });
  });
}
