import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/core/events/game_event.dart';
import 'package:growcrafter_academy/l10n/generated/app_localizations.dart';
import 'package:growcrafter_academy/ui/events/offline_summary_dialog.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('shows offline time, phase, earnings and warnings', (
    tester,
  ) async {
    const summary = OfflineSummary(
      realTime: Duration(hours: 3, minutes: 20),
      simulatedTime: Duration(days: 1, hours: 2),
      coinsEarned: 45,
      phaseChanges: 2,
      warnings: [CatchUpWarningReason.catchUpCapped],
      deaths: [PlantDeathCause.mold],
    );

    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: const [
          ...GlobalMaterialLocalizations.delegates,
          AppLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('de'),
        home: Builder(
          builder: (context) => Scaffold(
            body: FilledButton(
              onPressed: () => showDialog<void>(
                context: context,
                builder: (_) => const OfflineSummaryDialog(summary: summary),
              ),
              child: const Text('Open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();

    expect(find.text('Während du weg warst'), findsOneWidget);
    expect(find.text('3 h 20 min'), findsOneWidget);
    expect(find.text('26 h 0 min'), findsOneWidget);
    expect(find.text('45 Coins'), findsOneWidget);
    expect(find.text('Hinweise'), findsOneWidget);
    expect(find.byKey(const Key('offline-summary-continue')), findsOneWidget);

    await tester.tap(find.byKey(const Key('offline-summary-continue')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('offline-summary-dialog')), findsNothing);
  });
}
