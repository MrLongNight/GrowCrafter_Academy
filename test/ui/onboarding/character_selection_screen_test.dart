import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/game/asset_registry.dart';
import 'package:growcrafter_academy/game/c01_character_sprite.dart';
import 'package:growcrafter_academy/l10n/generated/app_localizations.dart';
import 'package:growcrafter_academy/ui/onboarding/character_selection_screen.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test(
    'all C01 character runtime frames are approved in the asset manifest',
    () async {
      final rawManifest = await rootBundle.loadString(
        'game_assets/runtime/manifest.json',
      );
      final registry = AssetRegistry.fromJsonString(rawManifest);
      final characterEntries = registry.entries
          .where((entry) => entry.file.contains('/C01_character-male/'))
          .toList();

      expect(characterEntries, hasLength(81));
      expect(characterEntries.every((entry) => entry.isApproved), isTrue);
    },
  );

  testWidgets('returns the single MVP character id on continue', (
    tester,
  ) async {
    Map<String, Object?>? selectedAppearance;
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('de'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: CharacterSelectionScreen(
          initialAppearance: const {},
          onComplete: (appearance) => selectedAppearance = appearance,
        ),
      ),
    );

    final continueButton = find.byKey(
      const Key('character-selection-continue'),
    );
    expect(continueButton, findsOneWidget);
    await tester.ensureVisible(continueButton);
    await tester.tap(continueButton);
    await tester.pump();

    expect(selectedAppearance, {'characterId': 'mvp_grower'});
    expect(find.byType(C01CharacterSprite), findsOneWidget);
    expect(find.byKey(const Key('c01-character-preview')), findsOneWidget);
    expect(find.byKey(const ValueKey<String>('c01-head')), findsOneWidget);
    expect(find.byKey(const ValueKey<String>('c01-torso')), findsOneWidget);
    expect(
      find.byKey(const ValueKey<String>('c01-eyes-neutral')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey<String>('c01-mouth-smile')),
      findsOneWidget,
    );
  });

  testWidgets('preserves existing appearance fields and renders English copy', (
    tester,
  ) async {
    Map<String, Object?>? selectedAppearance;
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: CharacterSelectionScreen(
          initialAppearance: const {'characterId': 'plant_lover', 'hat': 'cap'},
          onComplete: (appearance) => selectedAppearance = appearance,
        ),
      ),
    );

    final continueButton = find.byKey(
      const Key('character-selection-continue'),
    );
    await tester.ensureVisible(continueButton);
    await tester.tap(continueButton);
    await tester.pump();
    expect(selectedAppearance, {'characterId': 'mvp_grower', 'hat': 'cap'});
    expect(find.text('Your character'), findsOneWidget);
  });
}
