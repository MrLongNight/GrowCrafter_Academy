import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/core/config/job_config.dart';

Map<String, Object?> _readCatalog(String path) =>
    jsonDecode(File(path).readAsStringSync()) as Map<String, Object?>;

List<Map<String, Object?>> _products(Map<String, Object?> catalog) =>
    (catalog['products']! as List<Object?>)
        .cast<Map<String, Object?>>();

void main() {
  final growshop = _readCatalog(
    'game_assets/runtime/data/growshop_catalog.json',
  );
  final seedshop = _readCatalog(
    'game_assets/runtime/data/seedshop_catalog.json',
  );

  test('default warehouse pay matches the starter economy baseline', () {
    expect(kDefaultWarehousePayPerShift, 100);
  });

  test('budget indoor starter set and first seeds stay within 500 coins', () {
    const starterProductIds = <String>[
      'sec_t1_01',
      'tent_t1_01',
      'led_t1_01',
      'led_acc_t1_01',
      'vent_t1_01',
      'soil_t1_01',
      'nut_t1_01',
      'met_t1_01',
      'ph_t1_01',
    ];

    final growProducts = _products(growshop);
    final starterCosts = starterProductIds.map((id) {
      final product = growProducts.singleWhere(
        (entry) => entry['id'] == id,
      );
      expect(product['tier'], 1, reason: '$id must be a tier-1 item');
      expect(
        product['tier_slot'],
        'budget_pick',
        reason: '$id must be the budget starter option',
      );
      return product['price_coins']! as int;
    });

    final firstSeedCost = _products(seedshop)
        .where(
          (product) =>
              product['tier'] == 1 && product['unit_type'] == 'seeds',
        )
        .map((product) => product['price_coins']! as int)
        .reduce((left, right) => left < right ? left : right);

    final total = starterCosts.fold<int>(0, (sum, price) => sum + price) +
        firstSeedCost;

    expect(total, lessThanOrEqualTo(500));
  });

  test('a tier-1 seed pack for the second grow costs at most two shifts', () {
    final secondGrowSeedCost = _products(seedshop)
        .where(
          (product) =>
              product['tier'] == 1 && product['unit_type'] == 'seeds',
        )
        .map((product) => product['price_coins']! as int)
        .reduce((left, right) => left < right ? left : right);

    expect(
      secondGrowSeedCost,
      lessThanOrEqualTo(2 * kDefaultWarehousePayPerShift),
    );
  });
}
