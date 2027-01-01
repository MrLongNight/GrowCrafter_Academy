import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/app/game_session.dart';
import 'package:growcrafter_academy/core/random/seeded_rng.dart';
import 'package:growcrafter_academy/core/sim/plant_state.dart';
import 'package:growcrafter_academy/core/state/game_state.dart';
import 'package:growcrafter_academy/l10n/generated/app_localizations.dart';
import 'package:growcrafter_academy/ui/shell/academy_shell_screen.dart';
import 'package:growcrafter_academy/ui/theme/academy_theme.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test('Academy theme defines focus, hover, pressed and disabled states', () {
    final theme = AcademyTheme.light();

    expect(theme.focusColor, AcademyTheme.accentBlue.withValues(alpha: 0.18));
    expect(theme.hoverColor, AcademyTheme.darkGreen.withValues(alpha: 0.08));
    expect(
      theme.splashColor,
      AcademyTheme.accentOrange.withValues(alpha: 0.18),
    );
    expect(
      theme.highlightColor,
      AcademyTheme.darkGreen.withValues(alpha: 0.05),
    );
    expect(
      theme.filledButtonTheme.style?.minimumSize?.resolve({}),
      const Size(48, 48),
    );
    expect(
      theme.outlinedButtonTheme.style?.minimumSize?.resolve({}),
      const Size(48, 48),
    );
    expect(
      theme.iconButtonTheme.style?.minimumSize?.resolve({}),
      const Size(48, 48),
    );
    expect(
      theme.iconButtonTheme.style?.tapTargetSize,
      MaterialTapTargetSize.padded,
    );
  });

  test('theme text and primary action colors meet WCAG AA contrast', () {
    final scheme = AcademyTheme.light().colorScheme;
    double ratio(Color foreground, Color background) {
      final first = foreground.computeLuminance();
      final second = background.computeLuminance();
      return (first > second ? first + 0.05 : second + 0.05) /
          (first > second ? second + 0.05 : first + 0.05);
    }

    expect(ratio(scheme.onSurface, scheme.surface), greaterThanOrEqualTo(4.5));
    expect(ratio(scheme.primary, scheme.surface), greaterThanOrEqualTo(4.5));
    expect(ratio(scheme.onPrimary, scheme.primary), greaterThanOrEqualTo(4.5));
    expect(
      ratio(scheme.onSecondary, scheme.secondary),
      greaterThanOrEqualTo(4.5),
    );
  });

  Future<void> pumpShell(
    WidgetTester tester, {
    required VoidCallback onReturnToMenu,
    required VoidCallback onOpenGame,
    required VoidCallback onOpenSettings,
    VoidCallback? onOpenShop,
    GameState? gameState,
  }) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    if (gameState != null) {
      container.read(gameSessionProvider.notifier).currentState = gameState;
    }
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          locale: const Locale('de'),
          theme: AcademyTheme.light(),
          localizationsDelegates: const [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: AcademyShellScreen(
            onReturnToMenu: onReturnToMenu,
            onOpenGame: onOpenGame,
            onOpenSettings: onOpenSettings,
            onOpenShop: onOpenShop,
          ),
        ),
      ),
    );
  }

  testWidgets('wide layout exposes a labeled side navigation', (tester) async {
    tester.view.physicalSize = const Size(1920, 1080);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await pumpShell(
      tester,
      onReturnToMenu: () {},
      onOpenGame: () {},
      onOpenSettings: () {},
    );

    expect(find.text('Zuhause'), findsOneWidget);
    expect(find.text('Lernen'), findsOneWidget);
    expect(find.text('Shop'), findsOneWidget);
    expect(find.text('Tagebuch'), findsOneWidget);
    expect(find.text('Menü'), findsOneWidget);
    expect(find.byKey(const Key('academy-open-grow-room')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('HUD shows real time, speed and diagnosed plant attention', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1920, 1080);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final initial = GameState.initial(
      nowUtc: DateTime.utc(2026, 12, 15, 12, 34),
      rng: SeededRng(42),
    );
    final plant = PlantState(
      id: 'hud-test-plant',
      strainId: 'test-strain',
      phenotype: const {},
      stage: PlantStage.vegetative,
      ageSimSeconds: 60,
      size: 0.2,
      moisture: 10,
      nutrients: 50,
      health: 90,
      stress: 10,
      potSizeLiters: 11,
      careStats: const {},
      slotIndex: 0,
    );

    await pumpShell(
      tester,
      onReturnToMenu: () {},
      onOpenGame: () {},
      onOpenSettings: () {},
      gameState: initial.copyWith(plants: [plant]),
    );

    expect(find.byKey(const Key('academy-hud-real-time')), findsOneWidget);
    expect(find.byKey(const Key('academy-hud-time-factor')), findsOneWidget);
    expect(find.byKey(const Key('academy-hud-attention')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('unavailable destinations are disabled, not dead actions', (
    tester,
  ) async {
    await pumpShell(
      tester,
      onReturnToMenu: () {},
      onOpenGame: () {},
      onOpenSettings: () {},
    );

    for (final key in ['academy-nav-learning', 'academy-nav-shop']) {
      expect(tester.widget<InkWell>(find.byKey(Key(key))).onTap, isNull);
    }
    expect(find.byKey(const Key('academy-nav-diary')), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('menu and grow room entries invoke their real destinations', (
    tester,
  ) async {
    var returnedToMenu = false;
    var openedGame = false;
    await pumpShell(
      tester,
      onReturnToMenu: () => returnedToMenu = true,
      onOpenGame: () => openedGame = true,
      onOpenSettings: () {},
    );

    await tester.tap(find.byKey(const Key('academy-nav-menu')));
    await tester.pump();
    expect(returnedToMenu, isTrue);

    await tester.tap(find.byKey(const Key('academy-open-grow-room')));
    await tester.pump();
    expect(openedGame, isTrue);
  });

  testWidgets('shop navigation opens the real shop destination', (
    tester,
  ) async {
    var openedShop = false;
    await pumpShell(
      tester,
      onReturnToMenu: () {},
      onOpenGame: () {},
      onOpenSettings: () {},
      onOpenShop: () => openedShop = true,
    );

    final shopEntry = tester.widget<InkWell>(
      find.byKey(const Key('academy-nav-shop')),
    );
    expect(shopEntry.onTap, isNotNull);
    await tester.tap(find.byKey(const Key('academy-nav-shop')));
    await tester.pump();
    expect(openedShop, isTrue);
    expect(tester.takeException(), isNull);
  });

  testWidgets('arrow keys move focus through available navigation entries', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1920, 1080);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await pumpShell(
      tester,
      onReturnToMenu: () {},
      onOpenGame: () {},
      onOpenSettings: () {},
    );

    FocusNode navigationFocusNode(String label) {
      return tester
          .widgetList<Focus>(find.byType(Focus))
          .map((focus) => focus.focusNode)
          .whereType<FocusNode>()
          .firstWhere((node) => node.debugLabel == label);
    }

    final homeFocusNode = navigationFocusNode('academy-nav-home');
    homeFocusNode.requestFocus();
    await tester.pump();
    expect(homeFocusNode.hasPrimaryFocus, isTrue);

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pump();

    final menuFocusNode = navigationFocusNode('academy-nav-menu');
    expect(menuFocusNode.hasPrimaryFocus, isTrue);
  });

  testWidgets(
    'compact layout switches to a bottom navigation without overflow',
    (tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await pumpShell(
        tester,
        onReturnToMenu: () {},
        onOpenGame: () {},
        onOpenSettings: () {},
      );

      expect(
        find.byKey(const Key('academy-bottom-navigation')),
        findsOneWidget,
      );
      expect(find.byKey(const Key('academy-side-navigation')), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets('compact navigation remains usable at 1.3x text scaling', (
    tester,
  ) async {
    tester.binding.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(
      tester.binding.platformDispatcher.clearTextScaleFactorTestValue,
    );
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await pumpShell(
      tester,
      onReturnToMenu: () {},
      onOpenGame: () {},
      onOpenSettings: () {},
    );
    expect(find.byKey(const Key('academy-bottom-navigation')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
