import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/app/game_session.dart';
import 'package:growcrafter_academy/core/random/seeded_rng.dart';
import 'package:growcrafter_academy/core/state/game_state.dart';
import 'package:growcrafter_academy/l10n/generated/app_localizations.dart';
import 'package:growcrafter_academy/ui/shop/dmi_growshop_screen.dart';
import 'package:growcrafter_academy/ui/theme/academy_theme.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<void> pumpUntilFound(WidgetTester tester, Finder finder) async {
    for (var attempt = 0; attempt < 250; attempt++) {
      await tester.pump(const Duration(milliseconds: 20));
      if (finder.evaluate().isNotEmpty) {
        await tester.pump(const Duration(milliseconds: 350));
        return;
      }
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
    }
    await tester.pump(const Duration(milliseconds: 350));
  }

  testWidgets(
    'growshop terminal filters categories and keeps locked items disabled',
    (tester) async {
      final container = ProviderContainer(
        overrides: [gameSessionProvider.overrideWith(GameSession.new)],
      );
      addTearDown(container.dispose);
      container.read(gameSessionProvider.notifier).currentState =
          GameState.initial(nowUtc: DateTime.utc(2027), rng: SeededRng(24));

      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      for (final viewport in [const Size(960, 540), const Size(2402, 1082)]) {
        tester.view
          ..physicalSize = viewport
          ..devicePixelRatio = 1;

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
              home: DmiGrowshopScreen(terminalMode: true, onBack: () {}),
            ),
          ),
        );
        await tester.pumpAndSettle();
        await pumpUntilFound(tester, find.byType(ChoiceChip));

        final chipScroll = find.byWidgetPredicate(
          (widget) =>
              widget is Scrollable &&
              widget.axisDirection == AxisDirection.right,
        );
        final tentCategory = find.text('tents_structures');
        await tester.scrollUntilVisible(
          tentCategory,
          150,
          scrollable: chipScroll,
        );
        await tester.ensureVisible(tentCategory);
        await tester.pumpAndSettle();
        await tester.tap(tentCategory);
        await tester.pumpAndSettle();

        expect(
          find.byKey(const Key('dmi-growshop-item-tent_t1_01')),
          findsOneWidget,
        );
        expect(
          find.byKey(const Key('dmi-growshop-item-sec_t1_01')),
          findsNothing,
        );

        final lockedBuyButton = tester.widget<FilledButton>(
          find.byKey(const Key('dmi-growshop-buy-tent_t1_01')),
        );
        expect(lockedBuyButton.onPressed, isNull);

        final allChip = find.textContaining('Alle MVP');
        await tester.scrollUntilVisible(allChip, -150, scrollable: chipScroll);
        await tester.ensureVisible(allChip);
        await tester.pumpAndSettle();
        await tester.tap(allChip);
        await tester.pumpAndSettle();
        expect(
          find.byKey(const Key('dmi-growshop-item-sec_t1_01')),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);
      }
    },
  );
}
