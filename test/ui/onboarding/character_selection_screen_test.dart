import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/game/character/modular_3d_character_sprite.dart';
import 'package:growcrafter_academy/l10n/generated/app_localizations.dart';
import 'package:growcrafter_academy/ui/onboarding/character_selection_screen.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('returns the single MVP character id on continue', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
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

    expect(
      tester
          .getSize(find.byKey(const Key('c01-character-preview-viewport')))
          .height,
      190,
    );
    final continueButton = find.byKey(
      const Key('character-selection-continue'),
    );
    expect(continueButton, findsOneWidget);
    await tester.ensureVisible(continueButton);
    await tester.tap(continueButton);
    await tester.pump();

    expect(selectedAppearance, {'characterId': 'mvp_grower'});
    expect(
      find.descendant(
        of: find.byKey(const Key('c01-character-preview-viewport')),
        matching: find.byType(Modular3DCharacterSprite),
      ),
      findsOneWidget,
    );
    expect(find.byKey(const Key('open-c01-rig-editor')), findsNothing);
  });

  testWidgets('preserves existing appearance fields and renders English copy', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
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
