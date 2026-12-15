import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/ui/onboarding/character_selection_screen.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('requires a character preset and returns its stable id', (
    tester,
  ) async {
    Map<String, Object?>? selectedAppearance;
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('de'),
        home: CharacterSelectionScreen(
          initialAppearance: const {},
          onComplete: (appearance) => selectedAppearance = appearance,
        ),
      ),
    );

    final continueButton = find.byKey(
      const Key('character-selection-continue'),
    );
    expect(tester.widget<FilledButton>(continueButton).onPressed, isNull);

    await tester.tap(find.byKey(const Key('character-preset-technician')));
    await tester.pump();
    expect(tester.widget<FilledButton>(continueButton).onPressed, isNotNull);
    await tester.tap(continueButton);
    await tester.pump();

    expect(selectedAppearance, {'characterId': 'technician'});
  });

  testWidgets('restores a previously selected character', (tester) async {
    Map<String, Object?>? selectedAppearance;
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        home: CharacterSelectionScreen(
          initialAppearance: const {'characterId': 'plant_lover'},
          onComplete: (appearance) => selectedAppearance = appearance,
        ),
      ),
    );

    await tester.tap(
      find.byKey(const Key('character-selection-continue')),
    );
    await tester.pump();
    expect(selectedAppearance, {'characterId': 'plant_lover'});
    expect(find.text('Choose your character'), findsOneWidget);
  });
}
