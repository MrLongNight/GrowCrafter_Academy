import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/l10n/generated/app_localizations.dart';
import 'package:growcrafter_academy/ui/onboarding/age_gate_screen.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('requires explicit adult confirmation and handles decline', (
    tester,
  ) async {
    var confirmed = false;
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('de'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [
          ...GlobalMaterialLocalizations.delegates,
          AppLocalizations.delegate,
        ],
        home: AgeGateScreen(onConfirm: () => confirmed = true),
      ),
    );

    expect(find.text('Altersbestätigung'), findsOneWidget);
    expect(confirmed, isFalse);
    await tester.tap(find.byKey(const Key('age-decline')));
    await tester.pumpAndSettle();

    expect(
      find.text('GrowCrafter Academy ist erst ab 18 Jahren verfügbar.'),
      findsOneWidget,
    );
    expect(
      find.text('Es wurden keine Altersdaten gespeichert.'),
      findsOneWidget,
    );
    expect(confirmed, isFalse);

    await tester.tap(find.text('Zurück'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('age-confirm-18')));
    expect(confirmed, isTrue);
  });


  testWidgets(
    'age gate controls fit phone and tablet viewports',
    (tester) async {
      for (final size in [const Size(360, 800), const Size(1280, 720)]) {
        await tester.binding.setSurfaceSize(size);
        await tester.pumpWidget(
          MaterialApp(
            locale: const Locale('de'),
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: const [
              ...GlobalMaterialLocalizations.delegates,
              AppLocalizations.delegate,
            ],
            home: AgeGateScreen(onConfirm: () {}),
          ),
        );
        await tester.pumpAndSettle();
  
        final confirm = find.byKey(const Key('age-confirm-18'));
        final decline = find.byKey(const Key('age-decline'));
        expect(tester.getSize(confirm).height, greaterThanOrEqualTo(48));
        expect(tester.getSize(decline).height, greaterThanOrEqualTo(48));
        expect(tester.takeException(), isNull);
      }
      await tester.binding.setSurfaceSize(null);
    },
  );
}
