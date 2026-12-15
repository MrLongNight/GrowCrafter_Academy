import 'package:flutter_localizations/flutter_localizations.dart' as flutter_localizations;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' as material_ui;
import 'package:growcrafter_academy/core/legal/cang_rules.dart';
import 'package:growcrafter_academy/ui/onboarding/legal_notice_screen.dart';
import 'package:flutter/material.dart';

void main() {
  testWidgets('requires acknowledgement before continuing', (tester) async {
    var accepted = false;
    final selectedLocale = ValueNotifier<Locale?>(const Locale('de'));
    addTearDown(selectedLocale.dispose);
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('de'),
        supportedLocales: const [Locale('de'), Locale('en')],
        localizationsDelegates:
            flutter_localizations.GlobalMaterialLocalizations.delegates,
        home: LegalNoticeScreen(
          onAccept: () => accepted = true,
          selectedLocale: selectedLocale,
        ),
      ),
    );

    expect(find.text('Rechtlicher Hinweis'), findsOneWidget);
    expect(find.textContaining(legalStatusDate), findsOneWidget);
    expect(find.byKey(const Key('legal-notice-continue')), findsOneWidget);
    expect(tester.widget<material_ui.FilledButton>(find.byKey(
      const Key('legal-notice-continue'),
    )).onPressed, isNull);
    expect(accepted, isFalse);

    await tester.ensureVisible(
      find.byKey(const Key('legal-notice-acknowledgement')),
    );
    await tester.tap(find.byKey(const Key('legal-notice-acknowledgement')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('legal-notice-continue')));
    expect(accepted, isTrue);
  });
}
