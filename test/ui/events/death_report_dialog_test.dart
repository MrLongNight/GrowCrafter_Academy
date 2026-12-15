import 'package:flutter_localizations/flutter_localizations.dart'
    as flutter_localizations;
import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/core/events/game_event.dart';
import 'package:growcrafter_academy/core/sim/harvest/death_report.dart';
import 'package:growcrafter_academy/l10n/generated/app_localizations.dart';
import 'package:growcrafter_academy/ui/events/death_report_dialog.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('shows the cause, timeline and learning links', (tester) async {
    final report = DeathReport.create(
      event: const PlantDied(
        cause: PlantDeathCause.mold,
        contributingFactors: ['moldPressure', 'highHumidity'],
        plantId: 'plant-1',
        timeSeconds: 1000,
      ),
      deathTimeSeconds: 1000,
      timeline: [
        DeathTimelinePoint(
          timeSeconds: 800,
          moisturePercent: 50,
          temperatureCelsius: 24,
          humidityPercent: 80,
          stressPercent: 25,
        ),
        DeathTimelinePoint(
          timeSeconds: 900,
          moisturePercent: 55,
          temperatureCelsius: 25,
          humidityPercent: 85,
          stressPercent: 40,
        ),
      ],
    );
    String? openedContent;

    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: [
          ...flutter_localizations.GlobalMaterialLocalizations.delegates,
          ...AppLocalizations.localizationsDelegates,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('de'),
        home: Builder(
          builder: (context) => Scaffold(
            body: FilledButton(
              onPressed: () => showDialog<void>(
                context: context,
                builder: (_) => DeathReportDialog(
                  report: report,
                  onOpenLearningContent: (id) => openedContent = id,
                  onNewGrow: () {},
                ),
              ),
              child: const Text('Open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();

    expect(find.text('Pflanze verloren'), findsOneWidget);
    expect(find.text('Ursache: Schimmel'), findsOneWidget);
    expect(find.text('Begünstigende Faktoren'), findsOneWidget);
    expect(find.byType(CustomPaint), findsWidgets);
    final lesson = find.byKey(
      const Key('death-learning-indoor_basics_climate_weather'),
    );
    expect(lesson, findsOneWidget);
    await tester.tap(lesson);
    expect(openedContent, DeathLearningIds.climate);
  });

  testWidgets('offers a new-grow action from the death report', (tester) async {
    final report = DeathReport.create(
      event: const PlantDied(cause: PlantDeathCause.neglect),
      deathTimeSeconds: 100,
    );
    var startedNewGrow = false;

    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: [
          ...AppLocalizations.localizationsDelegates,
          flutter_localizations.GlobalMaterialLocalizations.delegate,
          flutter_localizations.GlobalWidgetsLocalizations.delegate,
          flutter_localizations.GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('de'),
        home: Builder(
          builder: (context) => Scaffold(
            body: FilledButton(
              onPressed: () => showDialog<void>(
                context: context,
                builder: (_) => DeathReportDialog(
                  report: report,
                  onOpenLearningContent: (_) {},
                  onNewGrow: () => startedNewGrow = true,
                ),
              ),
              child: const Text('Open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('death-report-new-grow')));

    expect(startedNewGrow, isTrue);
  });
}
