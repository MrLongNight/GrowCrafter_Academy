import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/app/game_session.dart';
import 'package:growcrafter_academy/core/random/seeded_rng.dart';
import 'package:growcrafter_academy/core/state/game_state.dart';
import 'package:growcrafter_academy/l10n/generated/app_localizations.dart';
import 'package:growcrafter_academy/main.dart';
import 'package:growcrafter_academy/ui/home/home_screen.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('dashboard displays live room and simulation state', (
    tester,
  ) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final now = DateTime.utc(2026, 12, 10, 9);
    container.read(gameSessionProvider.notifier).currentState =
        GameState.initial(nowUtc: now, rng: SeededRng(7));

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          locale: const Locale('de'),
          localizationsDelegates: const [
            ...GlobalMaterialLocalizations.delegates,
            AppLocalizations.delegate,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: HomeScreen(onOpenSettings: (_) {}, onOpenGame: (_) {}),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Status deines Grow-Raums'), findsOneWidget);
    expect(find.text('Kein Zelt installiert'), findsOneWidget);
    expect(find.text('Installierte Geräte'), findsOneWidget);
    expect(find.text('500'), findsOneWidget);
    expect(find.text('22.0 °C'), findsOneWidget);
    expect(find.text('55 %'), findsOneWidget);
    expect(find.text('x1'), findsOneWidget);
  });

  testWidgets('falls back to German when the system locale is unsupported', (
    tester,
  ) async {
    tester.binding.platformDispatcher.localesTestValue = const [Locale('fr')];
    addTearDown(tester.binding.platformDispatcher.clearLocalesTestValue);

    await tester.pumpWidget(
      const ProviderScope(
        child: MyApp(
          enableLifecycle: false,
          showMainMenu: false,
          enableIntro: false,
        ),
      ),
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
      const ProviderScope(
        child: MyApp(
          enableLifecycle: false,
          showMainMenu: false,
          enableIntro: false,
        ),
      ),
    );
    await tester.pumpAndSettle();

    final homeContext = tester.element(find.byType(Scaffold).first);
    expect(Localizations.localeOf(homeContext).languageCode, 'de');

    await tester.tap(
      find.byKey(const Key('city-map-destination-s03Wohnzimmer')),
    );
    await tester.pump();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 7001));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.byKey(const Key('world-hud-settings')));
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
    expect(find.byKey(const Key('world-stage-S03_wohnzimmer')), findsOneWidget);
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
        ProviderScope(
          child: MaterialApp(
            locale: const Locale('de'),
            localizationsDelegates: const [
              ...GlobalMaterialLocalizations.delegates,
              AppLocalizations.delegate,
            ],
            supportedLocales: AppLocalizations.supportedLocales,
            home: HomeScreen(onOpenSettings: (_) {}, onOpenGame: (_) {}),
          ),
        ),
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

      await tester.pumpWidget(
        const ProviderScope(
          child: MyApp(
            enableLifecycle: false,
            showMainMenu: false,
            enableIntro: false,
          ),
        ),
      );
      await tester.pumpAndSettle();

      tester.view.physicalSize = const Size(360, 800);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      tester.view.physicalSize = const Size(1920, 1080);
      await tester.pumpAndSettle();

      await tester.tap(
        find.byKey(const Key('city-map-destination-s03Wohnzimmer')),
      );
      await tester.pump();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 7001));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      await tester.tap(find.byKey(const Key('world-hud-settings')));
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
