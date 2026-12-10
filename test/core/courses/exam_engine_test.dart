import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/core/courses/exam_engine.dart';
import 'package:growcrafter_academy/core/random/seeded_rng.dart';
import 'package:growcrafter_academy/core/time/clock.dart';

void main() {
  List<ExamQuestion> partPool() => List.generate(
    15,
    (index) => ExamQuestion(
      id: 'q$index',
      partId: 'part_1',
      sectionRef: 'section_$index',
      text: 'Question $index',
      answers: const ['A', 'B', 'C', 'D'],
      correctIndex: 2,
      explanation: 'Explanation $index',
      difficulty: ExamDifficulty.values[index % 3],
    ),
  );

  List<ExamQuestion> finalPool() => List.generate(
    30,
    (index) => ExamQuestion(
      id: 'final_$index',
      partId: 'part_${(index % 7) + 1}',
      sectionRef: 'section_${index % 7}',
      text: 'Final question $index',
      answers: const ['A', 'B', 'C', 'D'],
      correctIndex: 1,
      explanation: 'Final explanation $index',
      difficulty: ExamDifficulty.values[index % 3],
    ),
  );

  const finalPartIds = {
    'part_1',
    'part_2',
    'part_3',
    'part_4',
    'part_5',
    'part_6',
    'part_7',
  };

  group('ExamEngine', () {
    test(
      'selects unique questions and preserves the correct answer after shuffle',
      () {
        final engine = ExamEngine(
          random: SeededRng(7),
          clock: FakeClock(DateTime.utc(2026, 12, 10)),
        );
        final attempt = engine.startAttempt(partId: 'part_1', pool: partPool());
        expect(attempt.questions, hasLength(5));
        expect(
          attempt.questions.map((item) => item.question.id).toSet(),
          hasLength(5),
        );
        for (final item in attempt.questions) {
          expect(item.answers, containsAll(['A', 'B', 'C', 'D']));
          expect(item.answers[item.correctIndex], 'C');
        }
      },
    );

    test('same seed reproduces selection and answer order', () {
      final first = ExamEngine(
        random: SeededRng(42),
        clock: FakeClock(DateTime.utc(2026, 12, 10)),
      ).startAttempt(partId: 'part_1', pool: partPool());
      final second = ExamEngine(
        random: SeededRng(42),
        clock: FakeClock(DateTime.utc(2026, 12, 10)),
      ).startAttempt(partId: 'part_1', pool: partPool());
      expect(
        first.questions.map((item) => item.question.id).toList(),
        second.questions.map((item) => item.question.id).toList(),
      );
      for (var index = 0; index < first.questions.length; index++) {
        expect(first.questions[index].answers, second.questions[index].answers);
      }
    });

    test('rejects undersized, mixed-part and duplicate pools', () {
      final engine = ExamEngine(
        random: SeededRng(1),
        clock: FakeClock(DateTime.utc(2026, 12, 10)),
      );
      expect(
        () => engine.startAttempt(
          partId: 'part_1',
          pool: partPool().take(14).toList(),
        ),
        throwsArgumentError,
      );
      final mixed = partPool()
        ..[0] = ExamQuestion(
          id: 'other',
          partId: 'part_2',
          sectionRef: 'section',
          text: 'Other',
          answers: const ['A', 'B', 'C', 'D'],
          correctIndex: 0,
          explanation: 'Explain',
          difficulty: ExamDifficulty.easy,
        );
      expect(
        () => engine.startAttempt(partId: 'part_1', pool: mixed),
        throwsArgumentError,
      );
      final duplicate = partPool()..[1] = partPool()[0];
      expect(
        () => engine.startAttempt(partId: 'part_1', pool: duplicate),
        throwsArgumentError,
      );
    });

    test(
      'scores at the configured pass threshold and returns learning links',
      () {
        final clock = FakeClock(DateTime.utc(2026, 12, 10));
        final engine = ExamEngine(random: SeededRng(2), clock: clock);
        final attempt = engine.startAttempt(partId: 'part_1', pool: partPool());
        final answers = {
          for (var index = 0; index < attempt.questions.length; index++)
            attempt.questions[index].question.id: (index < 4
                ? attempt.questions[index].correctIndex
                : -1),
        };
        final result = engine.submit(
          attempt: attempt,
          answersByQuestionId: answers,
        );
        expect(result.scorePercent, 80);
        expect(result.passed, isTrue);
        expect(result.incorrectAnswers, hasLength(1));
        expect(
          result.incorrectAnswers.single.learningLink,
          startsWith('section_'),
        );
      },
    );

    test('times out using the injected external clock', () {
      final clock = FakeClock(DateTime.utc(2026, 12, 10));
      final engine = ExamEngine(random: SeededRng(3), clock: clock);
      final attempt = engine.startAttempt(partId: 'part_1', pool: partPool());
      clock.advance(const Duration(minutes: 3, seconds: 1));
      final result = engine.submit(
        attempt: attempt,
        answersByQuestionId: {
          for (final item in attempt.questions)
            item.question.id: item.correctIndex,
        },
      );
      expect(result.timedOut, isTrue);
      expect(result.passed, isFalse);
      expect(result.correctAnswers, 0);
    });

    test('allows unlimited retries without a penalty', () {
      final engine = ExamEngine(
        random: SeededRng(4),
        clock: FakeClock(DateTime.utc(2026, 12, 10)),
      );
      final first = engine.startAttempt(partId: 'part_1', pool: partPool());
      final second = engine.startAttempt(partId: 'part_1', pool: partPool());
      expect(
        first.questions.map((item) => item.question.id).toSet(),
        hasLength(5),
      );
      expect(
        second.questions.map((item) => item.question.id).toSet(),
        hasLength(5),
      );
    });
  });

  group('FinalExamEngine', () {
    test('requires a 30-question pool covering all seven parts', () {
      final engine = FinalExamEngine(
        random: SeededRng(9),
        clock: FakeClock(DateTime.utc(2026, 12, 10)),
      );
      final attempt = engine.startAttempt(
        pool: finalPool(),
        requiredPartIds: finalPartIds,
      );
      expect(attempt.questions, hasLength(8));
      expect(attempt.timeLimit, const Duration(minutes: 5));
      expect(
        () => engine.startAttempt(
          pool: finalPool().take(29).toList(),
          requiredPartIds: finalPartIds,
        ),
        throwsArgumentError,
      );
      expect(
        () => engine.startAttempt(
          pool: finalPool().where((item) => item.partId != 'part_7').toList(),
          requiredPartIds: finalPartIds,
        ),
        throwsArgumentError,
      );
    });

    test('final exam passes at 70 percent', () {
      final engine = FinalExamEngine(
        random: SeededRng(11),
        clock: FakeClock(DateTime.utc(2026, 12, 10)),
      );
      final attempt = engine.startAttempt(
        pool: finalPool(),
        requiredPartIds: finalPartIds,
      );
      final result = engine.submit(
        attempt: attempt,
        answersByQuestionId: {
          for (var index = 0; index < attempt.questions.length; index++)
            attempt.questions[index].question.id: (index < 6
                ? attempt.questions[index].correctIndex
                : -1),
        },
      );
      expect(result.scorePercent, 75);
      expect(result.passed, isTrue);
    });
  });
}
