import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/app/game_session.dart';
import 'package:growcrafter_academy/core/random/seeded_rng.dart';
import 'package:growcrafter_academy/core/state/game_state.dart';
import 'package:growcrafter_academy/data/save/save_repository.dart';
import 'package:growcrafter_academy/game/character/character_wardrobe_models.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('selected outfit survives a game save and restore', () async {
    final directory = await Directory.systemTemp.createTemp(
      'character_appearance_persistence_',
    );
    final repository = SaveRepository(directory: directory);
    final firstContainer = ProviderContainer();
    addTearDown(firstContainer.dispose);
    addTearDown(() => directory.delete(recursive: true));

    final session = firstContainer.read(gameSessionProvider.notifier);
    session.currentState = GameState.initial(
      nowUtc: DateTime.utc(2027, 1, 2),
      rng: SeededRng(42),
    );

    firstContainer
        .read(characterAppearanceProvider.notifier)
        .update(
          const CharacterAppearanceProfile(
            selectedItemIds: {WardrobeSlot.top: 'top_hoodie_black'},
            topColor: 0xFF202020,
          ),
        );

    final selectedState = session.currentState!;
    expect(
      selectedState.player.appearance['modular'],
      containsPair('topColor', 0xFF202020),
    );
    expect(
      (selectedState.player.appearance['modular']! as Map)['selectedItemIds'],
      {'top': 'top_hoodie_black'},
    );

    await repository.save(selectedState);
    final restored = await repository.load();
    expect(restored, isNotNull);

    final restoredContainer = ProviderContainer();
    addTearDown(restoredContainer.dispose);
    restoredContainer.read(gameSessionProvider.notifier).currentState =
        restored!;

    final restoredAppearance = restoredContainer.read(
      characterAppearanceProvider,
    );
    expect(
      restoredAppearance.selectedItemIds[WardrobeSlot.top],
      'top_hoodie_black',
    );
    expect(restoredAppearance.topColor, 0xFF202020);
  });
}
