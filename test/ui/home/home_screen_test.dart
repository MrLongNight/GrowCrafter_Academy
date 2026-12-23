import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/l10n/generated/app_localizations.dart';
import 'package:growcrafter_academy/ui/home/home_screen.dart';
import 'package:material_ui/material_ui.dart';

Widget _wrapHome({Locale locale = const Locale('de')}) => ProviderScope(
  child: MaterialApp(
    locale: locale,
    localizationsDelegates: const [
      ...GlobalMaterialLocalizations.delegates,
      AppLocalizations.delegate,
    ],
    supportedLocales: AppLocalizations.supportedLocales,
    home: HomeScreen(onOpenSettings: (_) {}, onOpenGame: (_) {}),
  ),
);

void main() {
  testWidgets(
    'shows a live empty garden dashboard instead of a fixed plant count',
    (tester) async {
      await tester.pumpWidget(_wrapHome());
      await tester.pumpAndSettle();

      expect(find.text('Dein Grow-Raum'), findsOneWidget);
      expect(find.text('Willkommen in deinem Grow-Raum'), findsOneWidget);
      expect(find.text('Freier Pflanzplatz'), findsNWidgets(3));
      expect(find.text('2 aktive Pflanzen'), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('keeps the garden dashboard usable on a narrow screen', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(_wrapHome());
    await tester.pumpAndSettle();

    expect(find.text('Dein Grow-Raum'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('supports 1.3x text scaling and labels the grow-room action', (
    tester,
  ) async {
    tester.binding.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(
      tester.binding.platformDispatcher.clearTextScaleFactorTestValue,
    );
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(_wrapHome());
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('home-open-grow-room')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
