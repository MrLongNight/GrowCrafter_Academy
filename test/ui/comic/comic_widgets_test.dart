import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/l10n/generated/app_localizations.dart';
import 'package:growcrafter_academy/ui/comic/comic_button.dart';
import 'package:growcrafter_academy/ui/comic/comic_device_frames.dart';
import 'package:growcrafter_academy/ui/comic/comic_panel.dart';
import 'package:growcrafter_academy/ui/comic/comic_speech_bubble.dart';
import 'package:growcrafter_academy/ui/onboarding/character_selection_screen.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('MVP character selection returns the one stable character id', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    Map<String, Object?>? appearance;
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('de'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        home: CharacterSelectionScreen(
          initialAppearance: const {},
          onComplete: (value) => appearance = value,
          characterName: 'MVP Grower',
          futureCharacterLabel: 'More characters in version 1.1',
        ),
      ),
    );

    expect(
      find.byKey(const Key('c01-character-preview')),
      findsOneWidget,
    );
    expect(find.text('More characters in version 1.1'), findsOneWidget);
    final continueButton = find.byKey(
      const Key('character-selection-continue'),
    );
    await tester.ensureVisible(continueButton);
    await tester.tap(continueButton);
    expect(appearance, {'characterId': 'mvp_grower'});
  });

  testWidgets('comic panel renders its child with an ink outline', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: ComicPanel(child: Text('Panel content'))),
      ),
    );

    expect(find.text('Panel content'), findsOneWidget);
    final panel = tester.widget<Container>(
      find
          .descendant(
            of: find.byType(ComicPanel),
            matching: find.byType(Container),
          )
          .first,
    );
    final decoration = panel.decoration! as BoxDecoration;
    expect(decoration.border, isNotNull);
    expect(decoration.boxShadow, isNotEmpty);
  });

  testWidgets('comic button exposes a touch target and invokes its action', (
    tester,
  ) async {
    var pressed = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: ComicButton(
              onPressed: () => pressed = true,
              child: const Text('Go'),
            ),
          ),
        ),
      ),
    );

    final button = find.byType(ComicButton);
    expect(tester.getSize(button).height, greaterThanOrEqualTo(48));
    await tester.tap(button);
    expect(pressed, isTrue);
  });

  testWidgets('speech bubble and device frames render localized content', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: ComicTabletFrame(
            child: ComicSpeechBubble(child: Text('Hello')),
          ),
        ),
      ),
    );

    expect(find.text('Hello'), findsOneWidget);
    expect(find.byType(ComicTabletFrame), findsOneWidget);
    expect(find.byType(ComicSpeechBubble), findsOneWidget);
  });
}
