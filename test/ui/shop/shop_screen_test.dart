import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/app/game_session.dart';
import 'package:growcrafter_academy/core/random/seeded_rng.dart';
import 'package:growcrafter_academy/core/state/game_state.dart';
import 'package:growcrafter_academy/l10n/generated/app_localizations.dart';
import 'package:growcrafter_academy/ui/shop/shop_screen.dart';
import 'package:growcrafter_academy/ui/theme/academy_theme.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await rootBundle.loadString('game_assets/runtime/data/catalog.json');
    await rootBundle.loadString(
      'game_assets/runtime/data/course_unlock_map.json',
    );
  });

  Future<void> pumpShop(WidgetTester tester) async {
    final initialState = GameState.initial(
      nowUtc: DateTime.utc(2026, 1),
      rng: SeededRng(1),
    );
    final container = ProviderContainer(
      overrides: [gameSessionProvider.overrideWith(GameSession.new)],
    );
    addTearDown(container.dispose);
    container.read(gameSessionProvider.notifier).currentState = initialState
        .copyWith(
          unlocks: initialState.unlocks.copyWith(categories: ['climate_tent']),
          wallet: initialState.wallet.copyWith(coins: 500),
        );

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
          home: ShopScreen(onBack: () {}),
        ),
      ),
    );
    await tester.pump();
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 100)),
    );
    await tester.pump();
    expect(find.byKey(const Key('shop-catalogue')), findsOneWidget);
  }

  testWidgets('catalogue displays locked categories and their course part', (
    tester,
  ) async {
    await pumpShop(tester);

    expect(find.text('Growshop'), findsOneWidget);
    expect(find.text('Grow-Zelt'), findsOneWidget);

    await tester.tap(find.byKey(const Key('shop-category-genetics')));
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('Kursteil 1 abschließen'), findsOneWidget);
    expect(find.text('Amber Drift – Samenpackung'), findsOneWidget);
    expect(
      tester
          .widget<FilledButton>(
            find.byKey(const Key('shop-buy-amber_drift_seed_pack')),
          )
          .onPressed,
      isNull,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('purchase and equipment placement update the saved inventory', (
    tester,
  ) async {
    await pumpShop(tester);

    // climate_tent is the first category and is selected by default.
    expect(find.text('Grow-Zelt'), findsOneWidget);
    final buyButton = find.byKey(const Key('shop-buy-grow_tent'));
    await tester.ensureVisible(buyButton);
    await tester.pump();
    await tester.tap(buyButton);
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Grow-Zelt für 90 Coins kaufen?'), findsOneWidget);

    await tester.tap(find.byKey(const Key('shop-confirm-purchase')));
    await tester.pump(const Duration(milliseconds: 500));

    tester.widget<TabBar>(find.byType(TabBar)).controller!.index = 1;
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.byKey(const Key('shop-equip-grow_tent')), findsOneWidget);

    await tester.tap(find.byKey(const Key('shop-equip-grow_tent')));
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('Platziert'), findsOneWidget);
    expect(find.text('Im Grow-Raum platziert'), findsOneWidget);
    expect(find.text('Keine weiteren Artikel im Inventar.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('inventory tab explains how to obtain the first items', (
    tester,
  ) async {
    await pumpShop(tester);

    tester.widget<TabBar>(find.byType(TabBar)).controller!.index = 1;
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(
      find.text('Dein Inventar ist noch leer. Kaufe Artikel im Katalog.'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });
  testWidgets('catalogue remains usable with 1.3x text scaling', (
    tester,
  ) async {
    tester.binding.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(
      tester.binding.platformDispatcher.clearTextScaleFactorTestValue,
    );
    await pumpShop(tester);
    expect(find.byKey(const Key('shop-catalogue')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
