import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/game/character/character_wardrobe_models.dart';
import 'package:growcrafter_academy/game/character/modular_3d_character_sprite.dart';

void main() {
  test('maps legacy onboarding IDs to GLB catalog IDs', () {
    final resolved = resolveWardrobeSelection(const {
      WardrobeSlot.top: 'grower_hoodie',
      WardrobeSlot.shoes: 'boots',
      WardrobeSlot.accessory: 'cap',
    });

    expect(resolved['top'], 'top_hoodie');
    expect(resolved['shoes'], 'shoes_boots');
    expect(resolved['hair'], 'hat_cap');
    expect(resolved.containsKey('accessory'), isFalse);
  });

  test('hides the chest badge while the character faces away', () {
    expect(chestBadgeAnchor(0), isNotNull);
    expect(chestBadgeAnchor(180), isNull);
  });
}
