import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:growcrafter_academy/app/game_session.dart';
import 'package:growcrafter_academy/core/academy/academy_progress_service.dart';
import 'package:growcrafter_academy/core/economy/inventory.dart';
import 'package:growcrafter_academy/core/economy/product_catalog.dart';
import 'package:growcrafter_academy/core/economy/seedshop_service.dart';
import 'package:growcrafter_academy/core/economy/seedshop_strain_mapping.dart';
import 'package:growcrafter_academy/core/state/game_state.dart';
import 'package:growcrafter_academy/game/asset_registry.dart';
import 'package:growcrafter_academy/game/seedshop_scene_stage.dart';
import 'package:growcrafter_academy/l10n/generated/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// Seedshop (`S02_seedshop`) backed by `seedshop_catalog.json` (`D-065`).
///
/// Allows buying unlocked feminized/autoflower seed packs while strictly
/// disabling all 15 clone offers until Phase F1 + Legal Review.
class SeedshopScreen extends ConsumerStatefulWidget {
  /// Creates the Seedshop screen.
  const new({required this.onBack, this.animateScene = true, super.key});

  /// Returns to the previous screen.
  final VoidCallback onBack;

  /// Enables periodic sprite animation inside the `S02_seedshop` visual stage.
  final bool animateScene;

  @override
  ConsumerState<SeedshopScreen> createState() => _SeedshopScreenState();
}

class _SeedshopScreenState extends ConsumerState<SeedshopScreen> {
  late final Future<({SeedshopService service, AssetRegistry registry})>
  _dataFuture = _loadData();

  Future<({SeedshopService service, AssetRegistry registry})>
  _loadData() async {
    final catalogJson = jsonDecode(
      await rootBundle.loadString('assets/data/seedshop_catalog.json'),
    ) as Map<String, Object?>;
    final mappingJson = jsonDecode(
      await rootBundle.loadString('assets/data/seedshop_strain_mapping.json'),
    ) as Map<String, Object?>;
    final registry = await AssetRegistry.loadFromBundle();
    return (
      service: SeedshopService(
        catalog: ProductCatalog.fromJson(catalogJson),
        mapping: SeedshopStrainMapping.fromJson(mappingJson),
      ),
      registry: registry,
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
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(
        SnackBar(content: Text(_failureText(context, result.failure))),
      );
      return;
    }
    ref.read(gameSessionProvider.notifier)
      ..currentState = result.state
      ..scheduleSave();
    ScaffoldMessenger.maybeOf(context)?.showSnackBar(
      SnackBar(
        content: Text(
          _t(
            context,
            'Saatgut-Pack gekauft: ${product.name}',
            'Purchased seed pack: ${product.name}',
          ),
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
          onPressed: widget.onBack,
          icon: const Icon(Icons.arrow_back),
        ),
        title: Text(_t(context, 'Seedshop (S02)', 'Seed shop (S02)')),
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
                _t(context, 'Spielstand wird geladen.', 'Loading savegame.'),
              ),
            )
          : FutureBuilder<({SeedshopService service, AssetRegistry registry})>(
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
                final service = snapshot.data!.service;
                final registry = snapshot.data!.registry;
                final seeds = service.catalog.products
                    .where((p) => p.unitType == 'seeds')
                    .toList();
                final clones = service.catalog.products
                    .where((p) => p.unitType == 'clone')
                    .toList();
                final inventory = parseInventory(game.inventory);
                return ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxHeight: 200),
                      child: Center(
                        child: SeedshopSceneStage(
                          registry: registry,
                          animate: widget.animateScene,
                          counterViewLabel: _t(
                            context,
                            'Sichtfenster · Zur Tresen-Nahansicht wechseln',
                            'Viewing window · Switch to counter close-up',
                          ),
                          cleanroomViewLabel: _t(
                            context,
                            'Zurück zur Reinraum-Ansicht',
                            'Back to cleanroom view',
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      _t(
                        context,
                        'Saatgut (${seeds.length} Angebote)',
                        'Seeds (${seeds.length} offers)',
                      ),
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    for (final product in seeds)
                      _buildOfferCard(
                        context,
                        service,
                        game,
                        product,
                        inventory,
                      ),
                    const SizedBox(height: 16),
                    Text(
                      _t(
                        context,
                        'Stecklinge (${clones.length} · erst ab Phase F1)',
                        'Clones (${clones.length} · available from Phase F1)',
                      ),
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    for (final product in clones)
                      _buildOfferCard(
                        context,
                        service,
                        game,
                        product,
                        inventory,
                      ),
                  ],
                );
              },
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
        ? _t(
            context,
            'In MVP deaktiviert (Phase F1 & Legal Review ausstehend)',
            'Disabled in MVP (Phase F1 & legal review pending)',
          )
        : entry?.mvpPlayable == false
        ? _t(
            context,
            'Reguläre Samen erst in späterer Phase spielbar',
            'Regular seeds available in a later phase',
          )
        : !unlocked
        ? _t(
            context,
            'Freischaltung über: ${product.unlockAnyOf.join(', ')}',
            'Unlock via: ${product.unlockAnyOf.join(', ')}',
          )
        : owned != null
        ? _t(
            context,
            'Im Inventar: ${(owned.remainingUnits ?? owned.quantity).round()} Samen',
            'In inventory: ${(owned.remainingUnits ?? owned.quantity).round()} seeds',
          )
        : _t(context, '$packSize Samen pro Pack', '$packSize seeds per pack');

    return Card(
      key: Key('seedshop-item-${product.id}'),
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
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
        SeedshopFailure.cloneDisabledForMvp => _t(
          context,
          'Stecklinge sind im MVP gesperrt.',
          'Clones are disabled in the MVP.',
        ),
        SeedshopFailure.notPlayableInMvp => _t(
          context,
          'Diese Saatgut-Art ist erst nach dem MVP spielbar.',
          'This seed type is not playable in the MVP yet.',
        ),
        SeedshopFailure.unlockRequired => _t(
          context,
          'Bitte schließe zuerst die zugehörige Kurs-Einheit ab.',
          'Complete the required academy unit first.',
        ),
        SeedshopFailure.insufficientCoins => _t(
          context,
          'Nicht genügend Coins vorhanden.',
          'Insufficient coins.',
        ),
        _ => _t(context, 'Kauf nicht möglich.', 'Purchase unavailable.'),
      };
}

String _t(BuildContext context, String de, String en) =>
    Localizations.localeOf(context).languageCode == 'de' ? de : en;
