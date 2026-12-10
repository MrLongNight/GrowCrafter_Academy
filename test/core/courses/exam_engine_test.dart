import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/core/courses/course_models.dart';
import 'package:growcrafter_academy/core/courses/exam_engine.dart';
import 'package:growcrafter_academy/core/random/seeded_rng.dart';
import 'package:growcrafter_academy/core/time/clock.dart';

void main() {
  ExamPool partPool() => ExamPool(
    id: 'part_1',
    questions: List.generate(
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
        sources: const ['source_a', 'source_b'],
        reviewStatus: ContentReviewStatus.approved,
    ),
    ),
  );

  ExamPool finalPool() => ExamPool(
    id: 'indoor_basics_final',
    questions: List.generate(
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
        sources: const ['source_a', 'source_b'],
        reviewStatus: ContentReviewStatus.approved,
    ),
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

  group('ExamPool', () {
    test('round-trips sourced questions and validates the pool', () {
      final restored = ExamPool.fromJson(partPool().toJson());
      expect(restored.id, 'part_1');
      expect(restored.questions.map((question) => question.id), [
        for (var index = 0; index < 15; index++) 'q$index',
      ]);
    });
  });

  group('ExamEngine', () {
    test(
      'selects unique questions and shuffles answer order deterministically',
      () {
        final clock = FakeClock(DateTime.utc(2026, 12, 10));
        final first = ExamEngine(
          rng: SeededRng(7),
          clock: clock,
        ).startAttempt(partId: 'part_1', pool: partPool(), attemptNumber: 1);
        final repeated = ExamEngine(
          rng: SeededRng(7),
          clock: clock,
        ).startAttempt(partId: 'part_1', pool: partPool(), attemptNumber: 1);

        expect(first.questions, hasLength(5));
        expect(
          first.questions.map((item) => item.question.id).toSet(),
          hasLength(5),
        );
        expect(
          first.questions.map((item) => item.question.id),
          repeated.questions.map((item) => item.question.id),
        );
        for (var index = 0; index < first.questions.length; index++) {
          final item = first.questions[index];
          expect(item.answers, containsAll(['A', 'B', 'C', 'D']));
          expect(item.answers[item.correctIndex], 'C');
          expect(item.answers, repeated.questions[index].answers);
        }
      },
    );

    test('rejects undersized, mixed-part, duplicate and unapproved pools', () {
      final engine = ExamEngine(
        rng: SeededRng(1),
        clock: FakeClock(DateTime.utc(2026, 12, 10)),
      );
      expect(
        () => engine.startAttempt(
          partId: 'part_1',
          pool: ExamPool(
            id: 'small',
            questions: partPool().questions.take(14).toList(),
          ),
          attemptNumber: 1,
        ),
        throwsArgumentError,
      );
      final mixed = partPool().questions.toList()
        ..[0] = ExamQuestion(
          id: 'other',
          partId: 'part_2',
          sectionRef: 'section',
          text: 'Other',
          answers: const ['A', 'B', 'C', 'D'],
          correctIndex: 0,
          explanation: 'Explain',
          difficulty: ExamDifficulty.easy,
          sources: const ['source_a', 'source_b'],
          reviewStatus: ContentReviewStatus.approved,
        );
      expect(
        () => engine.startAttempt(
          partId: 'part_1',
          pool: ExamPool(id: 'mixed', questions: mixed),
          attemptNumber: 1,
        ),
        throwsArgumentError,
      );
      final duplicate = partPool().questions.toList()
        ..[1] = partPool().questions[0];
      expect(
        () => engine.startAttempt(
          partId: 'part_1',
          pool: duplicate,
          attemptNumber: 1,
        ),
        throwsArgumentError,
      );
      final unapproved = partPool().questions.toList()
        ..[0] = ExamQuestion(
          id: 'draft',
          partId: 'part_1',
          sectionRef: 'section',
          text: 'Draft',
          answers: const ['A', 'B', 'C', 'D'],
          correctIndex: 0,
          explanation: 'Explain',
          difficulty: ExamDifficulty.easy,
          sources: const ['source_a', 'source_b'],
          reviewStatus: ContentReviewStatus.needsReview,
        );
      expect(
        () => engine.startAttempt(
          partId: 'part_1',
          pool: ExamPool(id: 'unapproved', questions: unapproved),
          attemptNumber: 1,
        ),
        throwsStateError,
      );
    });

    test('scores at 70 percent threshold and returns learning links', () {
      final clock = FakeClock(DateTime.utc(2026, 12, 10));
      final engine = ExamEngine(rng: SeededRng(1), clock: clock);
      final attempt = engine.startAttempt(
        partId: 'part_1',
        pool: partPool(),
        attemptNumber: 1,
      );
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
    });

    test('times out at the exact wall-clock deadline', () {
      final clock = FakeClock(DateTime.utc(2026, 12, 10));
      final engine = ExamEngine(rng: SeededRng(2), clock: clock);
      final attempt = engine.startAttempt(
        partId: 'part_1',
        pool: partPool(),
        attemptNumber: 1,
      );
      clock.advance(const Duration(minutes: 3));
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

    test('a new attempt number produces a new deterministic shuffle', () {
      final clock = FakeClock(DateTime.utc(2026, 12, 10));
      final engine = ExamEngine(rng: SeededRng(3), clock: clock);
      final first = engine.startAttempt(
        partId: 'part_1',
        pool: partPool(),
        attemptNumber: 1,
      );
      final second = engine.startAttempt(
        partId: 'part_1',
        pool: partPool(),
        attemptNumber: 2,
      );

      expect(
        first.questions.map((item) => item.question.id),
        isNot(second.questions.map((item) => item.question.id)),
      );
    });
  });

  group('FinalExamEngine', () {
    test('selects eight questions covering all seven parts', () {
      final engine = FinalExamEngine(
        rng: SeededRng(9),
        clock: FakeClock(DateTime.utc(2026, 12, 10)),
      );
      final attempt = engine.startAttempt(
        pool: finalPool(),
        requiredPartIds: finalPartIds,
        attemptNumber: 1,
      );

      expect(attempt.questions, hasLength(8));
      expect(attempt.timeLimit, const Duration(minutes: 5));
      expect(
        attempt.questions.map((item) => item.question.partId).toSet(),
        containsAll(finalPartIds),
      );
    });

    test('requires a pool of at least 30 questions', () {
      final engine = FinalExamEngine(
        rng: SeededRng(10),
        clock: FakeClock(DateTime.utc(2026, 12, 10)),
      );
      expect(
        () => engine.startAttempt(
          pool: finalPool().take(29).toList(),
          requiredPartIds: finalPartIds,
          attemptNumber: 1,
        ),
        throwsArgumentError,
      );
    });

    test('passes at 70 percent or higher', () {
      final engine = FinalExamEngine(
        rng: SeededRng(11),
        clock: FakeClock(DateTime.utc(2026, 12, 10)),
      );
      final attempt = engine.startAttempt(
        pool: finalPool(),
        requiredPartIds: finalPartIds,
        attemptNumber: 1,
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
