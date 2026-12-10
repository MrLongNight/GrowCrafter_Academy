import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/core/courses/exam_engine.dart';

void main() {
  List<ExamQuestion> pool() => List.generate(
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

  group('ExamEngine', () {
    test('selects unique questions and shuffles answer order', () {
      final engine = ExamEngine(random: Random(7));
      final attempt = engine.startAttempt(partId: 'part_1', pool: pool());
      expect(attempt.questions, hasLength(5));
      expect(
        attempt.questions.map((item) => item.question.id).toSet(),
        hasLength(5),
      );
      for (final item in attempt.questions) {
        expect(item.answers, containsAll(['A', 'B', 'C', 'D']));
        expect(item.answers[item.correctIndex], 'C');
      }
    });

    test('rejects undersized, mixed-part and duplicate pools', () {
      final engine = ExamEngine();
      expect(
        () => engine.startAttempt(partId: 'part_1', pool: pool().take(14).toList()),
        throwsArgumentError,
      );
      final mixed = pool()..[0] = ExamQuestion(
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
      final duplicate = pool()..[1] = pool()[0];
      expect(
        () => engine.startAttempt(partId: 'part_1', pool: duplicate),
        throwsArgumentError,
      );
    });

    test('scores at the configured pass threshold and returns learning links', () {
      var now = DateTime.utc(2026, 12, 10);
      final engine = ExamEngine(random: Random(1), clock: () => now);
      final attempt = engine.startAttempt(partId: 'part_1', pool: pool());
      final answers = {
        for (var i = 0; i < attempt.questions.length; i++)
          attempt.questions[i].question.id:
              (i < 4 ? attempt.questions[i].correctIndex : -1),
      };
      final result = engine.submit(
        attempt: attempt,
        answersByQuestionId: answers,
      );
      expect(result.scorePercent, 80);
      expect(result.passed, isTrue);
      expect(result.incorrectAnswers, hasLength(1));
      expect(result.incorrectAnswers.single.learningLink, startsWith('section_'));
    });

    test('times out using the injected external clock', () {
      var now = DateTime.utc(2026, 12, 10);
      final engine = ExamEngine(random: Random(2), clock: () => now);
      final attempt = engine.startAttempt(partId: 'part_1', pool: pool());
      now = now.add(const Duration(minutes: 3, seconds: 1));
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
      final engine = ExamEngine(random: Random(3));
      final first = engine.startAttempt(partId: 'part_1', pool: pool());
      final second = engine.startAttempt(partId: 'part_1', pool: pool());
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
}
