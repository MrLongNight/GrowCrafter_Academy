import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/l10n/generated/app_localizations.dart';
import 'package:growcrafter_academy/main.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('falls back to German when the system locale is unsupported', (
    tester,
  ) async {
    tester.binding.platformDispatcher.localesTestValue = const [Locale('fr')];
    addTearDown(tester.binding.platformDispatcher.clearLocalesTestValue);

    await tester.pumpWidget(
      const ProviderScope(child: MyApp(enableLifecycle: false)),
    );
    await tester.pumpAndSettle();

    final homeContext = tester.element(find.byType(Scaffold).first);
    expect(Localizations.localeOf(homeContext).languageCode, 'de');
  });

  testWidgets('follows the system locale and switches language at runtime', (
    tester,
  ) async {
    tester.binding.platformDispatcher.localesTestValue = const [Locale('de')];
    addTearDown(tester.binding.platformDispatcher.clearLocalesTestValue);

    await tester.pumpWidget(
      const ProviderScope(child: MyApp(enableLifecycle: false)),
    );
    await tester.pumpAndSettle();

    final homeContext = tester.element(find.byType(Scaffold).first);
    expect(Localizations.localeOf(homeContext).languageCode, 'de');

    await tester.tap(find.byTooltip('Einstellungen'));
    await tester.pumpAndSettle();

    expect(find.text('Sprache'), findsOneWidget);
    final settingsContext = tester.element(find.byType(Scaffold).last);
    expect(Localizations.localeOf(settingsContext).languageCode, 'de');

    await tester.tap(find.text('Englisch'));
    await tester.pumpAndSettle();

    expect(find.text('Language'), findsOneWidget);
    expect(find.text('System default'), findsOneWidget);
    final englishSettingsContext = tester.element(find.byType(Scaffold).last);
    expect(Localizations.localeOf(englishSettingsContext).languageCode, 'en');

    await tester.pageBack();
    await tester.pumpAndSettle();

    final englishHomeContext = tester.element(find.byType(Scaffold).first);
    expect(Localizations.localeOf(englishHomeContext).languageCode, 'en');
    expect(find.byTooltip('Settings'), findsOneWidget);
  });

  testWidgets(
    'home and settings stay constrained in landscape and split view',
    (tester) async {
      tester.binding.platformDispatcher.localesTestValue = const [Locale('de')];
      addTearDown(tester.binding.platformDispatcher.clearLocalesTestValue);
      tester.view.physicalSize = const Size(1920, 1080);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        const ProviderScope(child: MyApp(enableLifecycle: false)),
      );
      await tester.pumpAndSettle();

      final homeConstraints = tester.widget<ConstrainedBox>(
        find.byKey(const Key('home-content-constraints')),
      );
      expect(homeConstraints.constraints.maxWidth, 1200);
      expect(
        find.ancestor(
          of: find.byKey(const Key('home-content-constraints')),
          matching: find.byType(SafeArea),
        ),
        findsOneWidget,
      );

      await tester.tap(find.byTooltip('Einstellungen'));
      await tester.pumpAndSettle();

      final settingsConstraints = tester.widget<ConstrainedBox>(
        find.byKey(const Key('settings-content-constraints')),
      );
      expect(settingsConstraints.constraints.maxWidth, 720);

      tester.view.physicalSize = const Size(520, 800);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    },
  );

  test(
    'generates German and English plural messages with placeholders',
    () async {
      final german = await AppLocalizations.delegate.load(const Locale('de'));
      final english = await AppLocalizations.delegate.load(const Locale('en'));

      expect(german.home_screen_active_plants(2), '2 aktive Pflanzen');
      expect(english.home_screen_active_plants(2), '2 active plants');
    },
  );
}
