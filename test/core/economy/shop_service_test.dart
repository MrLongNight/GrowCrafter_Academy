import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/core/courses/course_unlock_models.dart';
import 'package:growcrafter_academy/core/economy/shop_catalog.dart';
import 'package:growcrafter_academy/core/economy/shop_service.dart';
import 'package:growcrafter_academy/core/economy/wallet.dart';

Future<ShopCatalog> _loadCatalog() async {
  final decoded = jsonDecode(
    await File('assets/data/catalog.json').readAsString(),
  ) as Map<String, Object?>;
  return ShopCatalog.fromJson(decoded);
}

void main() {
  group('ShopService.canBuy', () {
    late ShopCatalog catalog;

    setUpAll(() async {
      catalog = await _loadCatalog();
    });

    test('rejects item IDs not present in the local catalogue', () {
      expect(
        ShopService.canBuy(
          itemId: 'not_in_catalogue',
          catalog: catalog,
          unlockState: CourseUnlockState.initial(),
          wallet: Wallet(coins: 500),
        ),
        ShopAvailability.unknownItem,
      );
    });

    test('keeps a locked category unavailable even with enough coins', () {
      expect(
        ShopService.canBuy(
          itemId: 'amber_drift_seed_pack',
          catalog: catalog,
          unlockState: CourseUnlockState.initial(),
          wallet: Wallet(coins: 500),
        ),
        ShopAvailability.categoryLocked,
      );
    });

    test('makes an unlocked affordable item available', () {
      final state = CourseUnlockState(
        unlockedCategoryIds: {'genetics'},
      );

      expect(
        ShopService.canBuy(
          itemId: 'amber_drift_seed_pack',
          catalog: catalog,
          unlockState: state,
          wallet: Wallet(coins: 15),
        ),
        ShopAvailability.available,
      );
    });

    test('rejects an unlocked item when coins are insufficient', () {
      final state = CourseUnlockState(
        unlockedCategoryIds: {'climate_tent'},
      );

      expect(
        ShopService.canBuy(
          itemId: 'grow_tent',
          catalog: catalog,
          unlockState: state,
          wallet: Wallet(coins: 89),
        ),
        ShopAvailability.insufficientCoins,
      );
    });

    test('does not mutate the wallet or unlock state', () {
      final wallet = Wallet(coins: 500);
      final unlockState = CourseUnlockState(
        unlockedCategoryIds: {'climate_tent'},
      );

      ShopService.canBuy(
        itemId: 'grow_tent',
        catalog: catalog,
        unlockState: unlockState,
        wallet: wallet,
      );

      expect(wallet.coins, 500);
      expect(wallet.ledger, isEmpty);
      expect(unlockState.unlockedCategoryIds, {'climate_tent'});
    });
  });
}
