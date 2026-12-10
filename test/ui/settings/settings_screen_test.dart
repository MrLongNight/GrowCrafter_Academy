import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/l10n/generated/app_localizations.dart';
import 'package:growcrafter_academy/ui/settings/settings_screen.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('shows the exam-disabled completion hint and persists changes', (
    tester,
  ) async {
    final locale = ValueNotifier<Locale?>(const Locale('de'));
    final examsEnabled = ValueNotifier(false);
    bool? changedValue;

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('de'),
        localizationsDelegates: const [
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: SettingsScreen(
          selectedLocale: locale,
          onLocaleChanged: (_) {},
          examsEnabled: examsEnabled,
          onExamsEnabledChanged: (value) {
            changedValue = value;
            examsEnabled.value = value;
          },
        ),
      ),
    );

    const hint =
        'Wenn deaktiviert, wird ein Kursteil erst abgeschlossen, wenn alle Basisabschnitte geöffnet und als verstanden markiert sind. Bereits freigeschaltete Kategorien bleiben erhalten.';
    expect(find.text(hint), findsOneWidget);
    await tester.tap(find.byKey(const Key('settings-exams-enabled')));
    await tester.pump();

    expect(changedValue, isTrue);
    expect(examsEnabled.value, isTrue);
    expect(find.text(hint), findsNothing);

    locale.dispose();
    examsEnabled.dispose();
  });
}
