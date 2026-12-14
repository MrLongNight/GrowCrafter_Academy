import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/app/game_session.dart';
import 'package:growcrafter_academy/core/random/seeded_rng.dart';
import 'package:growcrafter_academy/core/state/game_state.dart';
import 'package:growcrafter_academy/l10n/generated/app_localizations.dart';
import 'package:growcrafter_academy/ui/shop/shop_screen.dart';
import 'package:growcrafter_academy/ui/theme/academy_theme.dart';
import 'package:material_ui/material_ui.dart';

class _TestGameSession extends GameSession {
  @override
  GameState? build() => GameState.initial(
    nowUtc: DateTime.utc(2026, 1, 1),
    rng: SeededRng(1),
  );
}

void main() {
  Future<void> pumpShop(WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          gameSessionProvider.overrideWith(_TestGameSession.new),
        ],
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
    await tester.pumpAndSettle();
  }

  testWidgets('catalogue displays locked categories and their course part', (
    tester,
  ) async {
    await pumpShop(tester);

    expect(find.text('Growshop'), findsOneWidget);
    expect(find.text('Kursteil 4 abschließen'), findsOneWidget);
    expect(find.text('Grow-Zelt'), findsOneWidget);

    await tester.tap(find.byKey(const Key('shop-category-genetics')));
    await tester.pumpAndSettle();

    expect(find.text('Kursteil 1 abschließen'), findsOneWidget);
    expect(find.text('Amber Drift – Samenpackung'), findsOneWidget);
    expect(
      tester.widget<FilledButton>(
        find.byKey(const Key('shop-buy-amber_drift_seed_pack')),
      ).onPressed,
      isNull,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('inventory tab explains how to obtain the first items', (
    tester,
  ) async {
    await pumpShop(tester);

    await tester.tap(find.byKey(const Key('shop-inventory-tab')));
    await tester.pumpAndSettle();

    expect(
      find.text('Dein Inventar ist noch leer. Kaufe Artikel im Katalog.'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });
}
