import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/l10n/generated/app_localizations.dart';
import 'package:growcrafter_academy/ui/onboarding/legal_notice_screen.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('requires legal acknowledgement and applies selected language', (
    tester,
  ) async {
    final locale = ValueNotifier<Locale?>(const Locale('de'));
    var accepted = false;

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('de'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [
          ...GlobalMaterialLocalizations.delegates,
          AppLocalizations.delegate,
        ],
        home: LegalNoticeScreen(
          onAccept: () => accepted = true,
          selectedLocale: locale,
        ),
      ),
    );

    final continueButton = find.byKey(const Key('legal-notice-continue'));
    expect(tester.widget<FilledButton>(continueButton).onPressed, isNull);
    expect(find.textContaining('2026-12-10'), findsOneWidget);

    await tester.tap(find.byType(DropdownButton<Locale>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('English').last);
    await tester.pumpAndSettle();
    expect(locale.value?.languageCode, 'en');

    final acknowledgement = find.byKey(
      const Key('legal-notice-acknowledgement'),
    );
    await tester.ensureVisible(acknowledgement);
    await tester.tap(acknowledgement);
    await tester.pump();
    expect(tester.widget<FilledButton>(continueButton).onPressed, isNotNull);

    await tester.ensureVisible(continueButton);
    await tester.tap(continueButton);
    expect(accepted, isTrue);
    locale.dispose();
  });
}
