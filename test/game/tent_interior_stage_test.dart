import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/core/economy/growshop_equipment_mapping.dart';
import 'package:growcrafter_academy/game/equipment_frames_catalog.dart';
import 'package:growcrafter_academy/game/tent_interior_stage.dart';
import 'package:material_ui/material_ui.dart';

EquipmentMappingEntry _pendingEntry(String productId, String slot) =>
    EquipmentMappingEntry(
      productId: productId,
      placementKind: EquipmentPlacementKind.installable,
      equipmentSlots: [slot],
      maxInstalled: 1,
      consumableUnitType: 'none',
      consumableUnitsPerPack: 0,
      mvpActive: true,
      notes: '',
      useCase: 'test',
      runtimeAssetId: null,
      visualizationStatus: EquipmentVisualizationStatus.assetPending,
    );

void main() {
  testWidgets('renders installed equipment frames with safe state fallbacks', (
    tester,
  ) async {
    final frames = (await tester.runAsync(
      EquipmentFramesCatalog.loadFromBundle,
    ))!;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: TentInteriorStage(
            onZoneSelected: (_) {},
            equipmentProductIds: const {
              'tent': 'tent_t1_01',
              'lamp': 'led_t1_01',
              'exhaust': 'vent_t1_01',
              'carbon_filter': 'akf_t2_01',
              'pot_1': 'soil_t1_01',
            },
            equipmentMappingsBySlot: {
              'tent': _pendingEntry('tent_t1_01', 'tent'),
              'lamp': _pendingEntry('led_t1_01', 'lamp'),
              'exhaust': _pendingEntry('vent_t1_01', 'exhaust'),
              'carbon_filter': _pendingEntry('akf_t2_01', 'carbon_filter'),
              'pot_1': _pendingEntry('soil_t1_01', 'pot'),
            },
            slotDependencies: const {
              'exhaust': ['exhaust', 'carbon_filter'],
            },
            equipmentFrames: frames,
            equipmentFrameVariantsBySlot: const {
              'lamp': EquipmentFrameVariant.tentAlt,
            },
          ),
        ),
      ),
    );

    expect(find.byKey(const Key('tent-shell-frame-tentOff')), findsOneWidget);
    await tester.tap(find.byKey(const Key('tent-open')));
    await tester.pumpAndSettle();

    expect(
      find.byKey(const Key('tent-shell-frame-tentActive')),
      findsOneWidget,
    );
    expect(
      find.byKey(const Key('tent-equipment-frame-led_t1_01-tentAlt')),
      findsOneWidget,
    );
    expect(
      find.byKey(const Key('tent-equipment-frame-vent_t1_01-tentActive')),
      findsOneWidget,
    );
    expect(
      find.byKey(const Key('tent-equipment-frame-soil_t1_01-tentActive')),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('opens the tent before exposing the five interactive zones', (
    tester,
  ) async {
    final selected = <TentZone>[];
    var opened = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: TentInteriorStage(
            onZoneSelected: selected.add,
            onOpenTent: () => opened = true,
          ),
        ),
      ),
    );
    expect(find.byKey(const Key('tent-open')), findsOneWidget);
    expect(find.byKey(const Key('tent-zone-ceiling')), findsNothing);
    expect(opened, isFalse);
    await tester.tap(find.byKey(const Key('tent-open')));
    await tester.pumpAndSettle();
    expect(opened, isTrue);
    for (final zone in TentZone.values) {
      expect(find.byKey(Key('tent-zone-${zone.name}')), findsOneWidget);
    }
    await tester.tap(find.byKey(const Key('tent-zone-lamp')));
    expect(selected, [TentZone.lamp]);
  });

  testWidgets(
    'installed product IDs appear as neutral asset slots in their tent zones',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: TentInteriorStage(
              onZoneSelected: (_) {},
              equipmentProductIds: const {
                'tent': 'tent_t1_01',
                'lamp': 'led_t1_01',
                'exhaust': 'vent_t1_01',
                'pot_1': 'soil_t1_01',
              },
            ),
          ),
        ),
      );
      await tester.tap(find.byKey(const Key('tent-open')));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const Key('tent-asset-slot-tent_t1_01')),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('tent-asset-slot-led_t1_01')),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('tent-asset-slot-vent_t1_01')),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('tent-asset-slot-soil_t1_01')),
        findsOneWidget,
      );
    },
  );

  testWidgets('shows mapped pending artwork as a neutral visual placeholder', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: TentInteriorStage(
            onZoneSelected: (_) {},
            equipmentProductIds: const {
              'tent': 'tent_t1_01',
              'lamp': 'led_t1_01',
            },
            equipmentMappingsBySlot: {
              'tent': _pendingEntry('tent_t1_01', 'tent'),
              'lamp': _pendingEntry('led_t1_01', 'lamp'),
            },
          ),
        ),
      ),
    );
    await tester.tap(find.byKey(const Key('tent-open')));
    await tester.pumpAndSettle();

    expect(find.text('Visual folgt: tent_t1_01'), findsOneWidget);
    expect(find.text('Visual folgt: led_t1_01'), findsOneWidget);
  });

  testWidgets('closes the tent back to the bedroom view', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: TentInteriorStage(onZoneSelected: (_) {})),
      ),
    );
    await tester.tap(find.byKey(const Key('tent-open')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('tent-close')));
    await tester.pump();
    expect(find.byKey(const Key('tent-open')), findsOneWidget);
  });
  testWidgets('hides dependent exhaust slot until its filter is installed', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: TentInteriorStage(
            onZoneSelected: (_) {},
            equipmentProductIds: const {'exhaust': 'vent_t2_03'},
            slotDependencies: const {
              'exhaust': ['exhaust', 'carbon_filter'],
            },
          ),
        ),
      ),
    );
    await tester.tap(find.byKey(const Key('tent-open')));
    await tester.pumpAndSettle();
    expect(find.textContaining('vent_t2_03'), findsNothing);
  });

  testWidgets('renders multi-slot bundles once without duplicate keys', (
    tester,
  ) async {
    final frames = (await tester.runAsync(
      EquipmentFramesCatalog.loadFromBundle,
    ))!;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: TentInteriorStage(
            onZoneSelected: (_) {},
            equipmentProductIds: const {
              'tent': 'tent_t1_01',
              'exhaust': 'vent_t1_01',
              'carbon_filter': 'vent_t1_01',
              'circulation': 'vent_t1_01',
            },
            equipmentFrames: frames,
          ),
        ),
      ),
    );
    await tester.tap(find.byKey(const Key('tent-open')));
    await tester.pumpAndSettle();

    expect(
      find.byKey(const Key('tent-equipment-frame-vent_t1_01-tentActive')),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  test(
    'every equipment mapping product ID exists in the growshop catalog',
    () async {
      final catalog = jsonDecode(
        await rootBundle.loadString(
          'game_assets/runtime/data/growshop_catalog.json',
        ),
      ) as Map<String, Object?>;
      final mapping = jsonDecode(
        await rootBundle.loadString(
          'game_assets/runtime/data/growshop_equipment_mapping.json',
        ),
      ) as Map<String, Object?>;
      final catalogProducts = catalog['products']! as List<Object?>;
      final mappingEntries = mapping['entries']! as List<Object?>;
      final catalogIds = catalogProducts
          .map((product) => (product! as Map<String, Object?>)['id']! as String)
          .toSet();
      final mappingIds = mappingEntries
          .map(
            (entry) =>
                (entry! as Map<String, Object?>)['product_id']! as String,
          )
          .toSet();

      expect(mappingIds, catalogIds);
    },
  );
}
