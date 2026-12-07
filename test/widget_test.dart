import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show Locale;

import 'package:growcrafter_academy/main.dart';

void main() {
  testWidgets('falls back to German when the system locale is unsupported', (
    tester,
  ) async {
    tester.binding.platformDispatcher.localeTestValue = const Locale('fr');
    addTearDown(tester.binding.platformDispatcher.clearLocaleTestValue);

    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    expect(find.text('2 aktive Pflanzen'), findsOneWidget);
  });

  testWidgets('follows the system locale and switches language at runtime', (
    tester,
  ) async {
    tester.binding.platformDispatcher.localeTestValue = const Locale('de');
    addTearDown(tester.binding.platformDispatcher.clearLocaleTestValue);

    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    expect(find.text('2 aktive Pflanzen'), findsOneWidget);

    await tester.tap(find.byTooltip('Einstellungen'));
    await tester.pumpAndSettle();

    expect(find.text('Sprache'), findsOneWidget);

    await tester.tap(find.text('Englisch'));
    await tester.pumpAndSettle();

    expect(find.text('Language'), findsOneWidget);
    expect(find.text('System default'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();

    expect(find.text('2 active plants'), findsOneWidget);
  });
}
