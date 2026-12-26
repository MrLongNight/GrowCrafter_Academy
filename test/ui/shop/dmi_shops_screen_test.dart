import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/app/game_session.dart';
import 'package:growcrafter_academy/core/academy/academy_progress.dart';
import 'package:growcrafter_academy/core/economy/inventory.dart';
import 'package:growcrafter_academy/core/economy/wallet.dart';
import 'package:growcrafter_academy/core/random/seeded_rng.dart';
import 'package:growcrafter_academy/core/state/game_state.dart';
import 'package:growcrafter_academy/core/time/clock.dart';
import 'package:growcrafter_academy/game/seedshop_scene_stage.dart';
import 'package:growcrafter_academy/game/walker_character.dart';
import 'package:growcrafter_academy/l10n/generated/app_localizations.dart';
import 'package:growcrafter_academy/ui/shop/dmi_growshop_screen.dart';
import 'package:growcrafter_academy/ui/shop/seedshop_screen.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  final nowUtc = DateTime.utc(2026, 12, 16, 10);

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await rootBundle.loadString('game_assets/runtime/manifest.json');
    await rootBundle.loadString(
      'game_assets/scenes/S10_entsorgung/S10_processed_index.json',
    );
    await rootBundle.loadString(
      'game_assets/runtime/data/growshop_catalog.json',
    );
    await rootBundle.loadString(
      'game_assets/runtime/data/growshop_equipment_mapping.json',
    );
    await rootBundle.loadString(
      'game_assets/sprites/equipment/equipment_frames_index.json',
    );
    await rootBundle.load(
      'game_assets/sprites/equipment/frames/tent_t1_01_shop_card_trans_QA.webp',
    );
    await rootBundle.loadString('game_assets/runtime/data/starter_setup.json');
    await rootBundle.loadString(
      'game_assets/runtime/data/seedshop_catalog.json',
    );
    await rootBundle.loadString(
      'game_assets/runtime/data/seedshop_strain_mapping.json',
    );
    await rootBundle.loadString(
      'game_assets/scenes/S01_growshop/S01_growshop_layout.json',
    );
  });

  GameState buildFundedState({
    int extraCoins = 0,
    Set<String> completedUnitIds = const {},
  }) {
    final base = GameState.initial(nowUtc: nowUtc, rng: SeededRng(11));
    var wallet = base.wallet;
    if (extraCoins > 0) {
      final credited = base.wallet.credit(
        amount: extraCoins,
        reason: WalletReason.achievement,
        atUtc: nowUtc,
      );
      if (credited is WalletTransactionApplied) {
        wallet = credited.wallet;
      }
    }
    return base.copyWith(
      wallet: wallet,
      academyProgress: AcademyProgressState(completedUnitIds: completedUnitIds),
    );
  }

  Widget wrapScreen(ProviderContainer container, Widget home) =>
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          localizationsDelegates: const [
            ...GlobalMaterialLocalizations.delegates,
            AppLocalizations.delegate,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('de'),
          home: home,
        ),
      );

  Future<void> pumpUntilFound(WidgetTester tester, Finder finder) async {
    for (var attempt = 0; attempt < 250; attempt++) {
      await tester.pump(const Duration(milliseconds: 20));
      if (finder.evaluate().isNotEmpty) {
        await tester.pump(const Duration(milliseconds: 350));
        return;
      }
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
    }
    await tester.pump(const Duration(milliseconds: 350));
  }

  Future<void> pumpAfterAssets(WidgetTester tester, Finder readyFinder) async {
    await tester.pump();
    await pumpUntilFound(tester, readyFinder);
  }

  testWidgets('DmiGrowshopScreen enforces unlocks, buys and equips items', (
    tester,
  ) async {
    var seedshopOpened = false;
    final interactionEvents = <String>[];
    final container = ProviderContainer(
      overrides: [clockProvider.overrideWithValue(FakeClock(nowUtc))],
    );
    addTearDown(container.dispose);
    container.read(gameSessionProvider.notifier).currentState =
        buildFundedState(completedUnitIds: const {'T1_E02', 'T1_E04'});

    await tester.pumpWidget(
      wrapScreen(
        container,
        DmiGrowshopScreen(
          onBack: () {},
          onOpenSeedshop: () => seedshopOpened = true,
          onGameplayInteraction: (event) {
            interactionEvents.add(event.actionId);
            return true;
          },
          animateScene: false,
        ),
      ),
    );
    await pumpAfterAssets(tester, find.byKey(const Key('s01-growshop-stage')));

    // S01_growshop visual stage renders inside the Growshop screen.
    expect(find.byKey(const Key('s01-growshop-stage')), findsOneWidget);
    expect(find.text('Sortiment'), findsNothing);

    // Seedshop is entered through its in-scene door hotspot.
    await tester.tap(
      find.byKey(
        const ValueKey<String>('walker-hotspot-growshop-seedshop-door'),
      ),
    );
    await tester.pumpAndSettle();
    expect(seedshopOpened, isTrue);

    await tester.tap(
      find.byKey(const ValueKey<String>('walker-hotspot-s01-hotspot-terminal')),
    );
    await pumpUntilFound(tester, find.text('GROW EQUIPMENT'));
    expect(find.text('GROW EQUIPMENT'), findsOneWidget);

    // Product cards open catalogue-backed details inside the terminal display.
    final tentCard = find.byKey(const Key('dmi-growshop-item-tent_t1_01'));
    await tester.scrollUntilVisible(
      tentCard,
      300,
      scrollable: find.byType(Scrollable).last,
    );
    final tentCardFrame = find.byKey(const Key('shop-frame-tent_t1_01'));
    expect(tentCardFrame, findsOneWidget);
    expect(
      (tester.widget<Image>(tentCardFrame).image as AssetImage).assetName,
      contains('tent_t1_01_shop_card_trans_QA.webp'),
    );
    await tester.tap(tentCard);
    await tester.pumpAndSettle();
    expect(find.text('Produkt-ID: tent_t1_01'), findsOneWidget);
    await tester.tap(find.byType(TextButton).last);
    await tester.pumpAndSettle();

    // Starter item tent_t1_01 is unlocked via T1_E02 and can be purchased.
    final buyTent = find.byKey(const Key('dmi-growshop-buy-tent_t1_01'));
    await tester.scrollUntilVisible(
      buyTent,
      300,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.pumpAndSettle();
    expect(tester.widget<FilledButton>(buyTent).onPressed, isNotNull);
    await tester.tap(buyTent);
    await tester.pumpAndSettle();

    final afterBuy = container.read(gameSessionProvider)!;
    expect(interactionEvents, contains('shop.purchase'));
    expect(afterBuy.wallet.coins, lessThan(500));
    expect(
      parseInventory(afterBuy.inventory).any((e) => e.itemId == 'tent_t1_01'),
      isTrue,
    );

    await tester.tap(find.byKey(const Key('dmi-terminal-close')));
    await tester.pumpAndSettle();

    // Dismiss purchase SnackBar so it does not cover the bottom-right HUD tab.
    ScaffoldMessenger.of(
      tester.element(find.byKey(const Key('dmi-shop-inventory-tab'))),
    ).clearSnackBars();
    await tester.pumpAndSettle();

    // Switch to Inventory tab and equip the purchased tent.
    await tester.tap(find.byKey(const Key('dmi-shop-inventory-tab')));
    await tester.pumpAndSettle();
    final equipTent = find.byKey(const Key('dmi-equip-tent_t1_01'));
    expect(equipTent, findsOneWidget);
    await tester.tap(equipTent);
    await tester.pumpAndSettle();

    final afterEquip = container.read(gameSessionProvider)!;
    expect(afterEquip.room.tent, 'tent_t1_01');
    expect(interactionEvents, contains('shop.equip'));

    // The inventory action changes to Remove immediately after equip.
    final removeTent = find.byKey(const Key('dmi-unequip-tent_t1_01'));
    expect(removeTent, findsOneWidget);
    await tester.tap(removeTent);
    await tester.pumpAndSettle();

    final afterUnequip = container.read(gameSessionProvider)!;
    expect(afterUnequip.room.tent, isNull);
    expect(afterUnequip.room.equipment.items.containsKey('tent'), isFalse);
    expect(interactionEvents, contains('shop.unequip'));
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'S01 counter terminal opens fullscreen equipment and returns to same scene',
    (tester) async {
      final interactions = <String>[];
      final container = ProviderContainer(
        overrides: [clockProvider.overrideWithValue(FakeClock(nowUtc))],
      );
      addTearDown(container.dispose);
      container.read(gameSessionProvider.notifier).currentState =
          buildFundedState();

      await tester.pumpWidget(
        wrapScreen(
          container,
          DmiGrowshopScreen(
            onBack: () {},
            animateScene: false,
            onGameplayInteraction: (event) {
              interactions.add(event.actionId);
              return true;
            },
          ),
        ),
      );
      await pumpAfterAssets(
        tester,
        find.byKey(const Key('s01-growshop-stage')),
      );

      expect(find.byKey(const Key('s01-l3-ordering-terminal')), findsOneWidget);
      expect(find.byType(DraggableScrollableSheet), findsNothing);
      await tester.tap(
        find.byKey(
          const ValueKey<String>('walker-hotspot-s01-hotspot-terminal'),
        ),
      );
      await pumpUntilFound(tester, find.text('GROW EQUIPMENT'));

      expect(interactions, contains('shop.open_terminal'));
      expect(find.text('GROW EQUIPMENT'), findsOneWidget);
      expect(find.byKey(const Key('dmi-terminal-close')), findsOneWidget);

      await tester.tap(find.byKey(const Key('dmi-terminal-close')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('s01-growshop-stage')), findsOneWidget);
      expect(find.byKey(const Key('dmi-terminal-close')), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('Growshop allows installing multiple pots from one soil bundle', (
    tester,
  ) async {
    final interactionEvents = <String>[];
    final container = ProviderContainer(
      overrides: [clockProvider.overrideWithValue(FakeClock(nowUtc))],
    );
    addTearDown(container.dispose);
    container.read(gameSessionProvider.notifier).currentState =
        buildFundedState(completedUnitIds: const {'T1_E04'});

    await tester.pumpWidget(
      wrapScreen(
        container,
        DmiGrowshopScreen(
          onBack: () {},
          animateScene: false,
          onGameplayInteraction: (event) {
            interactionEvents.add(event.actionId);
            return true;
          },
        ),
      ),
    );
    await pumpAfterAssets(tester, find.byKey(const Key('s01-growshop-stage')));

    await tester.tap(
      find.byKey(const ValueKey<String>('walker-hotspot-s01-hotspot-terminal')),
    );
    await pumpUntilFound(tester, find.text('GROW EQUIPMENT'));

    final buySoil = find.byKey(const Key('dmi-growshop-buy-soil_t1_01'));
    await tester.scrollUntilVisible(
      buySoil,
      300,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(buySoil);
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('dmi-terminal-close')));
    await tester.pumpAndSettle();
    ScaffoldMessenger.of(
      tester.element(find.byKey(const Key('dmi-shop-inventory-tab'))),
    ).clearSnackBars();
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('dmi-shop-inventory-tab')));
    await tester.pumpAndSettle();
    final installSoil = find.byKey(const Key('dmi-equip-soil_t1_01'));
    expect(installSoil, findsOneWidget);
    await tester.tap(installSoil);
    await tester.pumpAndSettle();

    final afterFirstPot = container.read(gameSessionProvider)!;
    expect(afterFirstPot.room.equipment.items.keys, contains('pot_1'));

    // A placed pot must not hide the action to add another pot from the same
    // purchased soil bundle; removal remains available independently.
    final installAnotherPot = find.byKey(const Key('dmi-equip-soil_t1_01'));
    final removePots = find.byKey(const Key('dmi-unequip-soil_t1_01'));
    expect(installAnotherPot, findsOneWidget);
    expect(removePots, findsOneWidget);
    await tester.tap(installAnotherPot);
    await tester.pumpAndSettle();

    final afterSecondPot = container.read(gameSessionProvider)!;
    expect(
      afterSecondPot.room.equipment.items.keys,
      containsAll(['pot_1', 'pot_2']),
    );
    expect(interactionEvents.where((id) => id == 'shop.equip'), hasLength(2));
    expect(tester.takeException(), isNull);
  });

  testWidgets('SeedshopScreen buys unlocked seeds and disables all clones', (
    tester,
  ) async {
    final interactionEvents = <String>[];
    final container = ProviderContainer(
      overrides: [clockProvider.overrideWithValue(FakeClock(nowUtc))],
    );
    addTearDown(container.dispose);
    container
        .read(gameSessionProvider.notifier)
        .currentState = buildFundedState(
      completedUnitIds: const {'T1_E04', 'T8_E01', 'T8_E03'},
    );

    await tester.pumpWidget(
      wrapScreen(
        container,
        SeedshopScreen(
          onBack: () {},
          animateScene: false,
          onGameplayInteraction: (event) {
            interactionEvents.add(event.actionId);
            return true;
          },
        ),
      ),
    );
    await pumpAfterAssets(tester, find.byKey(const Key('s02-seedshop-stage')));

    expect(find.byKey(const Key('s02-seedshop-stage')), findsOneWidget);

    final walker = tester.widget<WalkerCharacter>(
      find.byKey(const Key('seedshop-walker')),
    );
    expect(
      walker.walkablePolygon,
      const <Offset>[
        Offset(0.08, 0.68),
        Offset(0.92, 0.68),
        Offset(0.98, 0.78),
        Offset(0.02, 0.78),
      ],
    );
    expect(walker.initialPosition, const Offset(0.50, 0.76));
    expect(walker.foregroundBuilder, isNotNull);

    final stage = tester.widget<SeedshopSceneStage>(
      find.byType(SeedshopSceneStage),
    );
    expect(stage.layoutConfig?.sceneId, 'S02_seedshop');
    expect(stage.variationSeed, isNotNull);
    final foreground = walker.foregroundBuilder!(walker.initialPosition.dy);
    expect(foreground, isA<SeedshopSceneForeground>());
    final foregroundStage = foreground as SeedshopSceneForeground;
    expect(foregroundStage.layoutConfig.sceneId, 'S02_seedshop');
    expect(foregroundStage.variationSeed, stage.variationSeed);

    final offersSheet = tester.widget<DraggableScrollableSheet>(
      find.byType(DraggableScrollableSheet),
    );
    expect(offersSheet.initialChildSize, 0.20);
    expect(offersSheet.minChildSize, 0.14);
    expect(offersSheet.maxChildSize, 0.84);

    // Expand the compact offers sheet so offer cards are within the viewport.
    offersSheet.controller!.jumpTo(0.82);
    await tester.pumpAndSettle();

    // Offer cards expose catalogue-backed breeder and pack details.
    final seedCard = find.byKey(const Key('seedshop-item-seed_t1_01'));
    await tester.ensureVisible(seedCard);
    await tester.pumpAndSettle();
    await tester.tap(seedCard);
    await tester.pumpAndSettle();
    expect(find.text('Produkt-ID: seed_t1_01'), findsOneWidget);
    await tester.tap(find.byType(TextButton).last);
    await tester.pumpAndSettle();

    // Unlocked feminized seed pack can be purchased.
    final buySeed = find.byKey(const Key('seedshop-buy-seed_t1_01'));
    expect(buySeed, findsOneWidget);
    expect(tester.widget<FilledButton>(buySeed).onPressed, isNotNull);
    await tester.tap(buySeed);
    await tester.pumpAndSettle();

    final afterBuy = container.read(gameSessionProvider)!;
    final seedEntry = parseInventory(afterBuy.inventory)
        .firstWhere((e) => e.itemId == 'seed_t1_01');
    expect(interactionEvents, contains('seedshop.purchase_pack'));
    expect(seedEntry.remainingUnits, greaterThanOrEqualTo(3));

    // Clones remain strictly disabled even when T8_E01 & T8_E03 are complete.
    final buyClone = find.byKey(const Key('seedshop-buy-clone_t1_01'));
    await tester.scrollUntilVisible(
      buyClone,
      400,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    expect(tester.widget<FilledButton>(buyClone).onPressed, isNull);
    expect(tester.takeException(), isNull);
  });
}
