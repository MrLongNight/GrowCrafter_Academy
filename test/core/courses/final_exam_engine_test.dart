import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/core/courses/course_models.dart';
import 'package:growcrafter_academy/core/courses/exam_engine.dart';
import 'package:growcrafter_academy/core/random/seeded_rng.dart';
import 'package:growcrafter_academy/core/time/clock.dart';

void main() {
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
          pool: ExamPool(
            id: 'indoor_basics_final',
            questions: finalPool().questions.take(29).toList(),
          ),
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
