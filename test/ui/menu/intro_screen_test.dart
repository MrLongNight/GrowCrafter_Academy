import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/l10n/generated/app_localizations.dart';
import 'package:growcrafter_academy/ui/menu/intro_screen.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('shows the official GrowCrafter Academy logo', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('de'),
        localizationsDelegates: const [
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: IntroScreen(onComplete: () {}),
      ),
    );
    await tester.pumpAndSettle();
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('GrowCrafter Academy Logo'), findsOneWidget);
  });

  testWidgets('intro can be skipped', (tester) async {
    var completed = false;
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('de'),
        localizationsDelegates: const [
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: IntroScreen(onComplete: () => completed = true),
      ),
    );
    await tester.pump();
    await tester.tap(find.text('Überspringen'));
    await tester.pump();
    expect(completed, isTrue);
  });

  testWidgets('intro pauses while app is backgrounded and resumes on return', (
    tester,
  ) async {
    var completed = false;
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('de'),
        localizationsDelegates: const [
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: IntroScreen(onComplete: () => completed = true),
      ),
    );
    await tester.pump(const Duration(milliseconds: 900));

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    await tester.pump(const Duration(seconds: 3));
    expect(completed, isFalse);

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
    expect(completed, isTrue);
  });

  testWidgets('reduced motion completes intro without waiting', (tester) async {
    var completed = false;
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('de'),
        localizationsDelegates: const [
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: IntroScreen(onComplete: () => completed = true),
      ),
    );
    await tester.pump();
    expect(completed, isTrue);
  });
}
