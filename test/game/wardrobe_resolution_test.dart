import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/game/character/character_wardrobe_models.dart';
import 'package:growcrafter_academy/game/character/glb_character_model.dart';
import 'package:growcrafter_academy/game/character/modular_3d_character_sprite.dart';

GlbCharacterPrimitive _dummyPrimitive(String name, {bool isDefault = false}) =>
    GlbCharacterPrimitive(
      name: name,
      positions: const [
        GlbPosition(0, 0, 0),
        GlbPosition(1, 0, 0),
        GlbPosition(0, 1, 0),
      ],
      indices: const [0, 1, 2],
      outlineIndices: const [],
      isDefault: isDefault,
      nodeIndex: 0,
      skinIndex: null,
      jointIndices: const [],
      jointWeights: const [],
    );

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

  test('falls back to starter outfit meshes when selection is empty', () {
    expect(_dummyPrimitive('hair_short_messy').isVisibleFor(const {}), isTrue);
    expect(_dummyPrimitive('top_tshirt-0').isVisibleFor(const {}), isTrue);
    expect(_dummyPrimitive('bottom_jeans').isVisibleFor(const {}), isTrue);
    expect(_dummyPrimitive('shoes_sneakers-1').isVisibleFor(const {}), isTrue);
    expect(_dummyPrimitive('top_hoodie').isVisibleFor(const {}), isFalse);
  });

  test('matches exact item names without prefix/substring collisions', () {
    final hoodie = _dummyPrimitive('top_hoodie-0');
    final masterHoodie = _dummyPrimitive('top_master_grower_hoodie-0');
    final cap = _dummyPrimitive('hair_hat_cap-0');

    expect(hoodie.isVisibleFor(const {'top': 'top_hoodie'}), isTrue);
    expect(masterHoodie.isVisibleFor(const {'top': 'top_hoodie'}), isFalse);
    expect(cap.isVisibleFor(const {'hair': 'hat_cap'}), isTrue);
  });
}
