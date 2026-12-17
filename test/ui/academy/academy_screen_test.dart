import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/app/game_session.dart';
import 'package:growcrafter_academy/core/courses/course_models.dart';
import 'package:growcrafter_academy/core/courses/exam_question.dart';
import 'package:growcrafter_academy/core/random/seeded_rng.dart';
import 'package:growcrafter_academy/core/state/game_state.dart';
import 'package:growcrafter_academy/core/time/clock.dart';
import 'package:growcrafter_academy/l10n/generated/app_localizations.dart';
import 'package:growcrafter_academy/ui/academy/academy_screen.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  final nowUtc = DateTime.utc(2026, 12, 16, 10);

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await rootBundle.loadString('game_assets/runtime/data/skill_tree.json');
  });

  ExamPool buildSyntheticPool(String partId) => ExamPool(
    id: 'pool_$partId',
    questions: List.generate(
      15,
      (i) => ExamQuestion(
        id: 'q_${partId}_$i',
        partId: partId,
        sectionRef: '$partId#sec-1',
        text: 'Testfrage $i zu $partId?',
        answers: const ['Korrekte Antwort', 'Option B', 'Option C', 'Option D'],
        correctIndex: 0,
        explanation: 'Synthetische Test-Erklärung $i.',
        difficulty: ExamDifficulty.easy,
        sources: const ['Testquelle A', 'Testquelle B'],
        reviewStatus: ContentReviewStatus.approved,
      ),
    ),
  );

  Widget wrapScreen(ProviderContainer container, Widget home) =>
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          localizationsDelegates: const [
            ...GlobalMaterialLocalizations.delegates,
            AppLocalizations.delegate,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('de'),
          home: home,
        ),
      );

  Future<void> pumpAfterAssets(WidgetTester tester) async {
    await tester.pump();
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 100)),
    );
    await tester.pump();
    await tester.pumpAndSettle();
  }

  testWidgets(
    'shows MVP tracks and explicit pending state when content absent',
    (tester) async {
      final container = ProviderContainer(
        overrides: [clockProvider.overrideWithValue(FakeClock(nowUtc))],
      );
      addTearDown(container.dispose);
      container.read(gameSessionProvider.notifier).currentState =
          GameState.initial(nowUtc: nowUtc, rng: SeededRng(3));

      await tester.pumpWidget(
        wrapScreen(container, AcademyScreen(onBack: () {})),
      );
      await pumpAfterAssets(tester);

      expect(find.byKey(const Key('academy-track-T1')), findsOneWidget);
      await tester.scrollUntilVisible(
        find.byKey(const Key('academy-track-T8')),
        400,
      );
      expect(find.byKey(const Key('academy-track-T8')), findsOneWidget);
      await tester.scrollUntilVisible(
        find.byKey(const Key('academy-track-T9')),
        400,
      );
      expect(find.byKey(const Key('academy-track-T9')), findsOneWidget);

      await tester.ensureVisible(find.byKey(const Key('academy-unit-T1_E01')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('academy-unit-T1_E01')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('reader-content-pending')), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('completes unit via Understood button when exams are disabled', (
    tester,
  ) async {
    final container = ProviderContainer(
      overrides: [clockProvider.overrideWithValue(FakeClock(nowUtc))],
    );
    addTearDown(container.dispose);
    final initial = GameState.initial(nowUtc: nowUtc, rng: SeededRng(4));
    container.read(gameSessionProvider.notifier).currentState = initial
        .copyWith(settings: initial.settings.copyWith(examsEnabled: false));

    await tester.pumpWidget(
      wrapScreen(
        container,
        AcademyScreen(
          onBack: () {},
          contentResolver: (unitId, _) async => UnitLearningContent(
            unitId: unitId,
            baseMarkdown: '# Basiswissen für $unitId\n\nRecht & Grundlagen.',
            deepDiveMarkdown: '## Vertiefung\n\nDetails für $unitId.',
          ),
        ),
      ),
    );
    await pumpAfterAssets(tester);

    await tester.tap(find.byKey(const Key('academy-unit-T1_E01')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('reader-markdown-body')), findsOneWidget);

    // Font and dark-mode toggles work without error.
    await tester.tap(find.byKey(const Key('reader-font-toggle')));
    await tester.tap(find.byKey(const Key('reader-theme-toggle')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('reader-mark-understood')));
    await tester.pumpAndSettle();

    final progress = container.read(gameSessionProvider)!.academyProgress;
    expect(progress.completedUnitIds.contains('T1_E01'), isTrue);
    expect(tester.takeException(), isNull);
  });

  testWidgets('runs ExamEngine dialog and unlocks unit on passing score', (
    tester,
  ) async {
    final container = ProviderContainer(
      overrides: [clockProvider.overrideWithValue(FakeClock(nowUtc))],
    );
    addTearDown(container.dispose);
    container.read(gameSessionProvider.notifier).currentState =
        GameState.initial(nowUtc: nowUtc, rng: SeededRng(5));

    await tester.pumpWidget(
      wrapScreen(
        container,
        AcademyScreen(
          onBack: () {},
          contentResolver: (unitId, _) async => UnitLearningContent(
            unitId: unitId,
            baseMarkdown: 'Basiswissen $unitId',
            examPool: buildSyntheticPool(unitId),
          ),
        ),
      ),
    );
    await pumpAfterAssets(tester);

    await tester.tap(find.byKey(const Key('academy-unit-T1_E01')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('reader-start-exam')));
    await tester.pumpAndSettle();

    // Answer every question with "Korrekte Antwort" (always correct).
    for (var step = 0; step < 5; step++) {
      await tester.tap(find.text('Korrekte Antwort'));
      await tester.pump();
      if (step < 4) {
        await tester.tap(find.byKey(const Key('exam-next-question')));
      } else {
        await tester.tap(find.byKey(const Key('exam-submit')));
      }
      await tester.pumpAndSettle();
    }

    expect(find.byKey(const Key('exam-result-summary')), findsOneWidget);
    expect(find.text('Prüfung bestanden!'), findsOneWidget);

    await tester.tap(find.byKey(const Key('exam-finish-button')));
    await tester.pumpAndSettle();

    final progress = container.read(gameSessionProvider)!.academyProgress;
    expect(progress.completedUnitIds.contains('T1_E01'), isTrue);
    expect(tester.takeException(), isNull);
  });
}
