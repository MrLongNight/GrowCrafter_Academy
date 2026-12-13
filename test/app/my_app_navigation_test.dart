import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/main.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('new game, settings and return-to-menu navigation work', (
    tester,
  ) async {
    tester.binding.platformDispatcher.localesTestValue = const [Locale('de')];
    addTearDown(tester.binding.platformDispatcher.clearLocalesTestValue);

    await tester.pumpWidget(
      const ProviderScope(
        child: MyApp(
          enableLifecycle: false,
          showMainMenu: true,
          enableIntro: false,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('menu-new-game')));
    await tester.pumpAndSettle();
    expect(find.text('Dein Grow-Raum'), findsOneWidget);

    await tester.tap(find.byKey(const Key('academy-open-settings')));
    await tester.pumpAndSettle();
    expect(find.text('Einstellungen'), findsOneWidget);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('Dein Grow-Raum'), findsOneWidget);

    await tester.tap(find.byKey(const Key('academy-nav-menu')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('menu-new-game')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
