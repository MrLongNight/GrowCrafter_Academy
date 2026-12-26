import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/core/economy/growshop_equipment_mapping.dart';
import 'package:growcrafter_academy/game/equipment_frames_catalog.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('all MVP mapping entries resolve their shop and tent frames', () async {
    final indexJson = jsonDecode(
      await rootBundle.loadString(EquipmentFramesCatalog.assetIndexPath),
    ) as Map<String, Object?>;
    final mappingJson = jsonDecode(
      await rootBundle.loadString(
        'game_assets/runtime/data/growshop_equipment_mapping.json',
      ),
    ) as Map<String, Object?>;
    final frames = EquipmentFramesCatalog.fromJson(indexJson);
    final mapping = GrowshopEquipmentMapping.fromJson(mappingJson);
    final activeEntries = mapping.entries.where((entry) => entry.mvpActive);

    expect(frames.itemCount, 128);
    expect(frames.sourceSheetCount, 128);
    expect(frames.generatedWebpCount, 514);
    for (final entry in activeEntries) {
      expect(
        frames.frameFor(entry.productId, EquipmentFrameVariant.shopCard),
        isNotNull,
        reason: 'Missing shop_card for ${entry.productId}',
      );
      if (!entry.isEquipable) continue;
      for (final variant in const [
        EquipmentFrameVariant.tentActive,
        EquipmentFrameVariant.tentOff,
        EquipmentFrameVariant.tentAlt,
      ]) {
        expect(
          frames.frameFor(entry.productId, variant),
          isNotNull,
          reason: 'Missing ${variant.indexKey} for ${entry.productId}',
        );
      }
    }
  });

  test(
    'missing products and explicitly unkeyed frames use the fallback',
    () async {
      final frames = await EquipmentFramesCatalog.loadFromBundle();

      expect(
        frames.frameFor('sem01_01', EquipmentFrameVariant.shopCard),
        isNull,
      );
      for (final variant in EquipmentFrameVariant.values) {
        expect(frames.frameFor('out_sh_t3_02', variant), isNotNull);
      }

      final unkeyed = EquipmentFramesCatalog.fromJson({
        'keyer_notes': ['demo_item/shop_card: UNKEYED (manual QA needed)'],
        'items': [
          {
            'product_id': 'demo_item',
            'name': 'Demo item',
            'mvp': false,
            'zone': 'zone_floor_utility',
            'anchor': 'bottom_center',
            'frames': {
              'shop_card': {
                'file': 'sprites/equipment/frames/demo_item_shop_card.webp',
                'size': [64, 64],
              },
            },
          },
        ],
      });
      expect(
        unkeyed.frameFor('demo_item', EquipmentFrameVariant.shopCard),
        isNull,
      );
    },
  );

  test('tent variants fall back only to another tent presentation', () {
    final frames = EquipmentFramesCatalog.fromJson({
      'items': [
        {
          'product_id': 'demo_lamp',
          'name': 'Demo lamp',
          'mvp': true,
          'zone': 'zone_lamp',
          'anchor': 'top_center',
          'frames': {
            'tent_active': {
              'file':
                  'sprites/equipment/frames/' +
                  'demo_lamp_tent_active_trans_QA.webp',
              'size': [64, 32],
            },
          },
        },
      ],
    });

    expect(
      frames.frameFor('demo_lamp', EquipmentFrameVariant.tentOff)?.assetPath,
      'game_assets/sprites/equipment/frames/' +
          'demo_lamp_tent_active_trans_QA.webp',
    );
    expect(
      frames.frameFor('demo_lamp', EquipmentFrameVariant.shopCard),
      isNull,
    );
  });
}
