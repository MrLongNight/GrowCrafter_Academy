import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:growcrafter_academy/app/audio_service.dart';
import 'package:growcrafter_academy/app/game_session.dart';
import 'package:growcrafter_academy/core/academy/academy_progress_service.dart';
import 'package:growcrafter_academy/core/economy/inventory.dart';
import 'package:growcrafter_academy/core/economy/product_catalog.dart';
import 'package:growcrafter_academy/core/economy/seedshop_service.dart';
import 'package:growcrafter_academy/core/economy/seedshop_strain_mapping.dart';
import 'package:growcrafter_academy/core/state/game_state.dart';
import 'package:growcrafter_academy/game/asset_registry.dart';
import 'package:growcrafter_academy/game/debug/scene_inspector_controller.dart';
import 'package:growcrafter_academy/game/gameplay_interaction.dart';
import 'package:growcrafter_academy/game/scene_layout_config.dart';
import 'package:growcrafter_academy/game/scene_manager.dart';
import 'package:growcrafter_academy/game/seedshop_scene_stage.dart';
import 'package:growcrafter_academy/game/walker_character.dart';
import 'package:growcrafter_academy/l10n/generated/app_localizations.dart';
import 'package:growcrafter_academy/ui/game/scene_inspector_drawer.dart';
import 'package:material_ui/material_ui.dart';

/// Seedshop (`S02_seedshop`) backed by `seedshop_catalog.json` (`D-065`).
///
/// Allows buying unlocked feminized/autoflower seed packs while strictly
/// disabling all 15 clone offers until Phase F1 + Legal Review.
class SeedshopScreen extends ConsumerStatefulWidget {
  /// Creates the Seedshop screen.
  const new({
    required this.onBack,
    this.animateScene = true,
    this.onPlayAudio,
    this.onGameplayInteraction,
    this.variationSeed,
    super.key,
  });

  /// Returns to the previous screen.
  final VoidCallback onBack;

  /// Enables periodic sprite animation inside the `S02_seedshop` visual stage.
  final bool animateScene;

  /// Optional audio cue hook triggered on seed-pack purchase actions.
  final ValueChanged<AudioCue>? onPlayAudio;

  /// Validates and forwards stable gameplay events to the host integration.
  final bool Function(GameplayInteraction interaction)? onGameplayInteraction;

  /// Optional deterministic seed for scene prop variation (tests).
  final int? variationSeed;

  @override
  ConsumerState<SeedshopScreen> createState() => _SeedshopScreenState();
}

class _SeedshopScreenState extends ConsumerState<SeedshopScreen> {
  final DraggableScrollableController _offersSheetController =
      DraggableScrollableController();

  late final int _variationSeed;
  bool _airlockOpen = true;
  final SceneInspectorController _inspectorController =
      SceneInspectorController(sceneId: 'S02_seedshop');

  void _toggleAirlock() {
    setState(() => _airlockOpen = !_airlockOpen);
  }

  @override
  void initState() {
    super.initState();
    _variationSeed = widget.variationSeed ?? math.Random().nextInt(0x7fffffff);
  }

  @override
  void dispose() {
    _inspectorController.dispose();
    _offersSheetController.dispose();
    super.dispose();
  }

  void _expandOffers() {
    if (_offersSheetController.isAttached) {
      _offersSheetController.animateTo(
        0.82,
        duration: const Duration(milliseconds: 260),
        curve: Curves.easeOutCubic,
      );
    }
  }

  late final Future<
    ({
      SeedshopService service,
      AssetRegistry registry,
      SceneLayoutConfig layoutConfig,
    })
  >
  _dataFuture = _loadData();

  Future<
    ({
      SeedshopService service,
      AssetRegistry registry,
      SceneLayoutConfig layoutConfig,
    })
  >
  _loadData() async {
    final loaded = await Future.wait<Object>([
      rootBundle.loadString('game_assets/runtime/data/seedshop_catalog.json'),
      rootBundle.loadString(
        'game_assets/runtime/data/seedshop_strain_mapping.json',
      ),
      AssetRegistry.loadFromBundle(),
      SceneLayoutConfig.loadFromBundle(SceneLayoutConfig.seedshopAssetPath),
    ]);
    final catalogJson = jsonDecode(loaded[0] as String) as Map<String, Object?>;
    final mappingJson = jsonDecode(loaded[1] as String) as Map<String, Object?>;
    final registry = loaded[2] as AssetRegistry;
    final layoutConfig = loaded[3] as SceneLayoutConfig;
    return (
      service: SeedshopService(
        catalog: ProductCatalog.fromJson(catalogJson),
        mapping: SeedshopStrainMapping.fromJson(mappingJson),
      ),
      registry: registry,
      layoutConfig: layoutConfig,
    );
  }

  void _buyPack(
    BuildContext context,
    SeedshopService service,
    GameState game,
    ProductCatalogProduct product,
  ) {
    final result = service.purchase(
      state: game,
      productId: product.id,
      occurredAtUtc: ref.read(clockProvider).nowUtc(),
    );
    if (!result.succeeded) {
      widget.onPlayAudio?.call(AudioCue.uiError);
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(
        SnackBar(content: Text(_failureText(context, result.failure))),
      );
      return;
    }
    final accepted = widget.onGameplayInteraction?.call(
      GameplayInteraction(
        actionId: 'seedshop.purchase_pack',
        targetId: product.id,
        sceneId: 'S02_seedshop',
        requirementIds: product.unlockAnyOf,
        resultId: 'inventory.seeds_added',
        saveMutationId: 'wallet.debit_inventory.add',
        audioEventId: 'ui.confirm',
        characterAnimationActionId: 'inspect',
      ),
    );
    if (accepted == false) {
      widget.onPlayAudio?.call(AudioCue.uiError);
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(
        SnackBar(
          content: Text(
            AppLocalizations.of(context)!.seedshop_purchase_unavailable,
          ),
        ),
      );
      return;
    }
    widget.onPlayAudio?.call(AudioCue.uiConfirm);
    ref.read(gameSessionProvider.notifier)
      ..currentState = result.state
      ..scheduleSave();
    ScaffoldMessenger.maybeOf(context)?.showSnackBar(
      SnackBar(
        content: Text(
          AppLocalizations.of(context)!
              .seedshop_purchased_seed_pack(product.name),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final game = ref.watch(gameSessionProvider);
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          key: const Key('seedshop-back'),
          tooltip: MaterialLocalizations.of(context).backButtonTooltip,
          onPressed: widget.onBack,
          icon: const Icon(Icons.arrow_back),
        ),
        title: Text(AppLocalizations.of(context)!.seedshop_seed_shop_s02),
        actions: [
          if (game != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Center(
                child: Chip(
                  avatar: const Icon(Icons.toll_outlined, size: 18),
                  label: Text(l10n.academy_shell_coins(game.wallet.coins)),
                ),
              ),
            ),
        ],
      ),
      body: game == null
          ? Center(
              child: Text(
                AppLocalizations.of(context)!.dmi_growshop_loading_savegame,
              ),
            )
          : FutureBuilder<
              ({
                SeedshopService service,
                AssetRegistry registry,
                SceneLayoutConfig layoutConfig,
              })
            >(
              future: _dataFuture,
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Center(
                    // l10n-ignore: diagnostic asset load error
                    child: Text('${snapshot.error}'),
                  );
                }
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                final data = snapshot.data!;
                final service = data.service;
                final registry = data.registry;
                _inspectorController.attachLayout(data.layoutConfig);
                final seeds = service.catalog.products
                    .where((p) => p.unitType == 'seeds')
                    .toList();
                final clones = service.catalog.products
                    .where((p) => p.unitType == 'clone')
                    .toList();
                final inventory = parseInventory(game.inventory);
                return Stack(
                  fit: StackFit.expand,
                  children: [
                    Center(
                      child: AspectRatio(
                        aspectRatio: 16 / 9,
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            AnimatedBuilder(
                              animation: _inspectorController,
                              builder: (context, _) => WalkerCharacter(
                                key: const Key('seedshop-walker'),
                                editorModeActive: _inspectorController.isOpen,
                                walkablePolygon: const [
                                  Offset(0.08, 0.68),
                                  Offset(0.92, 0.68),
                                  Offset(0.98, 0.78),
                                  Offset(0.02, 0.78),
                                ],
                                initialPosition: const Offset(0.50, 0.76),
                                foregroundBuilder: _airlockOpen
                                    ? (playerY) => SeedshopSceneForeground(
                                        registry: registry,
                                        layoutConfig: data.layoutConfig,
                                        variationSeed: _variationSeed,
                                        animate: widget.animateScene,
                                        playerY: playerY,
                                      )
                                    : null,
                                characterLabel: l10n.seedshop_seed_shop_s02,
                                onInteraction: (interaction) =>
                                    widget.onGameplayInteraction?.call(
                                      interaction,
                                    ) ??
                                    true,
                                hotspots: [
                                  WalkerHotspot(
                                    id: 'seedshop-exit-map',
                                    bounds: const Rect.fromLTWH(
                                      0.02,
                                      0.22,
                                      0.14,
                                      0.56,
                                    ),
                                    destination: const Offset(0.12, 0.76),
                                    label: l10n.world_hud_map,
                                    onArrive: widget.onBack,
                                  ),
                                  WalkerHotspot(
                                    id: 'seedshop-counter',
                                    bounds: const Rect.fromLTWH(
                                      0.34,
                                      0.22,
                                      0.32,
                                      0.42,
                                    ),
                                    destination: const Offset(0.50, 0.76),
                                    label: l10n
                                        .seedshop_viewing_window_switch_to_counter,
                                    interaction: const GameplayInteraction(
                                      actionId: 'seedshop.open_offers',
                                      targetId: 'seedshop-counter',
                                      sceneId: 'S02_seedshop',
                                      resultId: 'offers.open',
                                      characterAnimationActionId: 'inspect',
                                    ),
                                    onArrive: _expandOffers,
                                  ),
                                ],
                                child: SeedshopSceneStage(
                                  registry: registry,
                                  layoutConfig: data.layoutConfig,
                                  variationSeed: _variationSeed,
                                  animate: widget.animateScene,
                                  enableCounterHotspot: false,
                                  enableAirlockHotspot: false,
                                  airlockOpenOverride: _airlockOpen,
                                  inspector: _inspectorController,
                                  counterViewLabel: l10n
                                      .seedshop_viewing_window_switch_to_counter,
                                  cleanroomViewLabel:
                                      l10n.seedshop_back_to_cleanroom_view,
                                ),
                              ),
                              LayoutBuilder(
                                builder: (context, constraints) {
                                  final stageRect =
                                      SceneViewport.fitReferenceRect(
                                        constraints.biggest,
                                      );
                                  final box =
                                      SceneViewport.resolveNormalizedRect(
                                        stageRect,
                                        const Rect.fromLTWH(
                                          0.12,
                                          0.25,
                                          0.17,
                                          0.60,
                                        ),
                                      );
                                  final width = math.max(box.width, 48.0);
                                  final height = math.max(box.height, 48.0);
                                  var left = box.center.dx - width / 2;
                                  var top = box.center.dy - height / 2;
                                  if (stageRect.width >= width) {
                                    left = left
                                        .clamp(
                                          stageRect.left,
                                          stageRect.right - width,
                                        )
                                        .toDouble();
                                  }
                                  if (stageRect.height >= height) {
                                    top = top
                                        .clamp(
                                          stageRect.top,
                                          stageRect.bottom - height,
                                        )
                                        .toDouble();
                                  }
                                  return Stack(
                                    fit: StackFit.expand,
                                    children: [
                                      Positioned.fromRect(
                                        rect: Rect.fromLTWH(
                                          left,
                                          top,
                                          width,
                                          height,
                                        ),
                                        child: Semantics(
                                          container: true,
                                          button: true,
                                          label: 'Mother plant room airlock',
                                          excludeSemantics: true,
                                          child: Tooltip(
                                            message:
                                                'Mother plant room airlock',
                                            child: Material(
                                              color: Colors.transparent,
                                              child: InkWell(
                                                key: const Key(
                                                  's02-hotspot-airlock',
                                                ),
                                                onTap: _toggleAirlock,
                                                borderRadius:
                                                    BorderRadius.circular(8),
                                                splashColor: Colors.white24,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  );
                                },
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    DraggableScrollableSheet(
                      controller: _offersSheetController,
                      initialChildSize: 0.20,
                      minChildSize: 0.14,
                      maxChildSize: 0.84,
                      builder: (context, scrollController) => Material(
                        key: const Key('seedshop-offers-sheet'),
                        elevation: 10,
                        color: Theme.of(context).colorScheme.surface,
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(20),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: SafeArea(
                          top: false,
                          child: Column(
                            children: [
                              const SizedBox(height: 8),
                              Container(
                                width: 42,
                                height: 4,
                                decoration: BoxDecoration(
                                  color: Theme.of(context)
                                      .colorScheme
                                      .outlineVariant,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                              ),
                              Expanded(
                                child: ListView.builder(
                                  controller: scrollController,
                                  padding: const EdgeInsets.fromLTRB(
                                    12,
                                    12,
                                    12,
                                    20,
                                  ),
                                  itemCount: seeds.length + clones.length + 2,
                                  itemBuilder: (context, index) {
                                    if (index == 0) {
                                      return Padding(
                                        padding: const EdgeInsets.symmetric(
                                          vertical: 8,
                                        ),
                                        child: Text(
                                          l10n.seedshop_seeds_offers(
                                            seeds.length,
                                          ),
                                          style: Theme.of(context)
                                              .textTheme
                                              .titleMedium,
                                        ),
                                      );
                                    }
                                    if (index <= seeds.length) {
                                      return _buildOfferCard(
                                        context,
                                        service,
                                        game,
                                        seeds[index - 1],
                                        inventory,
                                      );
                                    }
                                    if (index == seeds.length + 1) {
                                      return Padding(
                                        padding: const EdgeInsets.symmetric(
                                          vertical: 8,
                                        ),
                                        child: Text(
                                          l10n.seedshop_clones_available_from_phase_f1(
                                            clones.length,
                                          ),
                                          style: Theme.of(context)
                                              .textTheme
                                              .titleMedium,
                                        ),
                                      );
                                    }
                                    return _buildOfferCard(
                                      context,
                                      service,
                                      game,
                                      clones[index - seeds.length - 2],
                                      inventory,
                                    );
                                  },
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    SceneInspectorDrawer(controller: _inspectorController),
                  ],
                );
              },
            ),
    );
  }

  void _showOfferDetails(
    BuildContext context,
    SeedshopService service,
    GameState game,
    ProductCatalogProduct product,
    InventoryEntry? owned,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final breeder = service.catalog.breeders
        .where((entry) => entry['breeder_id'] == product.breederId)
        .firstOrNull;
    final failure = service.canBuy(product.id, game);
    final specs = product.agronomicSpecs;
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(product.name),
        content: SizedBox(
          width: 480,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                // l10n-ignore: Seedshop catalog detail label pending ARB extraction
                Text('Produkt-ID: ${product.id}'),
                // l10n-ignore: Seedshop catalog detail label pending ARB extraction
                Text('Tier: ${product.tier}'),
                // l10n-ignore: Seedshop catalog detail label pending ARB extraction
                Text('Packungsgröße: ${product.packSize ?? 1}'),
                if (breeder?['name'] is String)
                  // l10n-ignore: Seedshop catalog detail label pending ARB extraction
                  Text('Breeder: ${breeder!['name']}'),
                Text(l10n.academy_shell_coins(product.priceCoins)),
                if (owned != null)
                  Text(
                    l10n.seedshop_in_inventory_seeds(
                      (owned.remainingUnits ?? owned.quantity).round(),
                    ),
                  ),
                if (specs.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  for (final entry in specs.entries)
                    // l10n-ignore: Seedshop catalog detail label pending ARB extraction
                    Text('${entry.key}: ${entry.value}'),
                ],
                if (failure != null) ...[
                  const SizedBox(height: 8),
                  Text(_failureText(context, failure)),
                ],
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(
              MaterialLocalizations.of(dialogContext).closeButtonLabel,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOfferCard(
    BuildContext context,
    SeedshopService service,
    GameState game,
    ProductCatalogProduct product,
    List<InventoryEntry> inventory,
  ) {
    final entry = service.mapping.entryForProduct(product.id);
    final failure = service.canBuy(product.id, game);
    final owned = inventory.where((e) => e.itemId == product.id).firstOrNull;
    final unlocked = AcademyProgressService.isProductUnlocked(
      product,
      game.academyProgress,
    );
    final isClone = product.unitType == 'clone';
    final packSize = product.packSize ?? 1;
    final statusNote = isClone
        ? AppLocalizations.of(context)!.seedshop_disabled_in_mvp_phase_f1
        : entry?.mvpPlayable == false
        ? AppLocalizations.of(context)!.seedshop_regular_seeds_available_in_a
        : !unlocked
        ? AppLocalizations.of(context)!
              .seedshop_unlock_via(product.unlockAnyOf.join(', '))
        : owned != null
        ? AppLocalizations.of(context)!.seedshop_in_inventory_seeds(
            (owned.remainingUnits ?? owned.quantity).round(),
          )
        : AppLocalizations.of(context)!.seedshop_seeds_per_pack(packSize);

    return Card(
      key: Key('seedshop-item-${product.id}'),
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        onTap: () => _showOfferDetails(context, service, game, product, owned),
        leading: Icon(isClone ? Icons.lock_clock_outlined : Icons.spa_outlined),
        // l10n-ignore: product name and tier from seedshop_catalog.json
        title: Text('${product.name} (Tier ${product.tier})'),
        subtitle: Text(statusNote),
        trailing: FilledButton(
          key: Key('seedshop-buy-${product.id}'),
          onPressed: failure == null
              ? () => _buyPack(context, service, game, product)
              : null,
          child: Text(
            AppLocalizations.of(context)!
                .academy_shell_coins(product.priceCoins),
          ),
        ),
      ),
    );
  }

  String _failureText(BuildContext context, SeedshopFailure? failure) =>
      switch (failure) {
        SeedshopFailure.cloneDisabledForMvp => AppLocalizations.of(
          context,
        )!.seedshop_clones_are_disabled_in_the,
        SeedshopFailure.notPlayableInMvp => AppLocalizations.of(
          context,
        )!.seedshop_this_seed_type_is_not,
        SeedshopFailure.unlockRequired => AppLocalizations.of(
          context,
        )!.seedshop_complete_the_required_academy_unit,
        SeedshopFailure.insufficientCoins => AppLocalizations.of(
          context,
        )!.dmi_growshop_insufficient_coins,
        _ => AppLocalizations.of(context)!.seedshop_purchase_unavailable,
      };
}
