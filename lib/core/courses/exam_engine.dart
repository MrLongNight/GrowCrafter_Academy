import 'package:growcrafter_academy/core/random/seeded_rng.dart';
import 'package:growcrafter_academy/core/time/clock.dart';

/// Difficulty level of a course exam question.
enum ExamDifficulty {
  /// Introductory question.
  easy,

  /// Standard question.
  medium,

  /// Challenging question.
  hard,
}

/// A validated, sourced question in a course-part pool.
final class ExamQuestion {
  /// Creates a validated multiple-choice question.
  ExamQuestion({
    required this.id,
    required this.partId,
    required this.sectionRef,
    required this.text,
    required List<String> answers,
    required this.correctIndex,
    required this.explanation,
    required this.difficulty,
  }) : answers = List<String>.unmodifiable(answers) {
    if (id.trim().isEmpty ||
        partId.trim().isEmpty ||
        sectionRef.trim().isEmpty ||
        text.trim().isEmpty ||
        explanation.trim().isEmpty ||
        this.answers.length != 4 ||
        this.answers.any((answer) => answer.trim().isEmpty) ||
        this.answers.toSet().length != 4 ||
        correctIndex < 0 ||
        correctIndex >= this.answers.length) {
      throw ArgumentError('Invalid exam question.');
    }
  }

  /// Stable question identifier.
  final String id;

  /// Course part this question belongs to.
  final String partId;

  /// Stable section identifier used for learning feedback.
  final String sectionRef;

  /// Question prompt.
  final String text;

  /// Four answer options in source order.
  final List<String> answers;

  /// Correct answer index in the source order.
  final int correctIndex;

  /// Explanation shown after an incorrect answer.
  final String explanation;

  /// Question difficulty.
  final ExamDifficulty difficulty;
}

/// One immutable exam attempt with shuffled question and answer order.
final class ExamAttempt {
  ExamAttempt._({
    required this.questions,
    required this.startedAtUtc,
    required this.timeLimit,
  });

  /// Questions as presented in this attempt.
  final List<ExamAttemptQuestion> questions;

  /// UTC instant when the attempt started.
  final DateTime startedAtUtc;

  /// Maximum allowed attempt duration.
  final Duration timeLimit;
}

/// A question as presented to the player.
final class ExamAttemptQuestion {
  ExamAttemptQuestion({
    required this.question,
    required List<String> answers,
    required this.correctIndex,
  }) : answers = List<String>.unmodifiable(answers);

  /// Original question metadata.
  final ExamQuestion question;

  /// Shuffled answer options.
  final List<String> answers;

  /// Correct index in the shuffled answer list.
  final int correctIndex;
}

/// Feedback for an incorrectly answered question.
final class ExamIncorrectAnswer {
  /// Creates feedback for one incorrect answer.
  const ExamIncorrectAnswer({
    required this.questionId,
    required this.explanation,
    required this.learningLink,
  });

  /// Identifier of the missed question.
  final String questionId;

  /// Explanation of the correct answer.
  final String explanation;

  /// Stable learning-section identifier for review.
  final String learningLink;
}

/// Immutable result of a submitted exam.
final class ExamResult {
  /// Creates a completed exam result.
  ExamResult({
    required this.correctAnswers,
    required this.totalQuestions,
    required this.scorePercent,
    required this.passed,
    required this.timedOut,
    required List<ExamIncorrectAnswer> incorrectAnswers,
  }) : incorrectAnswers = List<ExamIncorrectAnswer>.unmodifiable(
         incorrectAnswers,
       );

  /// Number of correctly answered questions.
  final int correctAnswers;

  /// Number of questions in the attempt.
  final int totalQuestions;

  /// Rounded-down score from 0 to 100.
  final int scorePercent;

  /// Whether the attempt reached the configured passing threshold.
  final bool passed;

  /// Whether the attempt exceeded its time limit.
  final bool timedOut;

  /// Incorrect answers and their learning links.
  final List<ExamIncorrectAnswer> incorrectAnswers;
}

/// Creates and evaluates deterministic course exams using an injected clock.
final class ExamEngine {
  /// Creates an exam engine with deterministic randomness and external time.
  ExamEngine({
    required SeededRng random,
    required Clock clock,
    this.questionCount = 5,
    this.minimumPoolSize = 15,
    this.allowMixedParts = false,
    this.timeLimit = const Duration(minutes: 3),
    this.passingPercent = 70,
  }) : _random = random,
       _clock = clock {
    final maximumQuestionCount = allowMixedParts ? 8 : 5;
    if (questionCount < 3 ||
        questionCount > maximumQuestionCount ||
        minimumPoolSize < 15 ||
        questionCount > minimumPoolSize ||
        timeLimit <= Duration.zero ||
        passingPercent < 1 ||
        passingPercent > 100) {
      throw ArgumentError('Invalid exam configuration.');
    }
  }

  final SeededRng _random;
  final Clock _clock;

  /// Number of questions presented in one attempt.
  final int questionCount;

  /// Minimum validated question-pool size.
  final int minimumPoolSize;

  /// Whether a pool may contain questions from multiple course parts.
  final bool allowMixedParts;

  /// Maximum duration of one attempt.
  final Duration timeLimit;

  /// Minimum percentage required to pass.
  final int passingPercent;

  /// Selects unique questions and independently shuffles each answer list.
  ExamAttempt startAttempt({
    required String partId,
    required List<ExamQuestion> pool,
  }) {
    if (partId.trim().isEmpty || pool.length < minimumPoolSize) {
      throw ArgumentError(
        'Question pool requires a part ID and at least $minimumPoolSize questions.',
      );
    }
    if (!allowMixedParts && pool.any((question) => question.partId != partId)) {
      throw ArgumentError('Question pool contains another course part.');
    }
    if (pool.map((question) => question.id).toSet().length != pool.length) {
      throw ArgumentError('Question pool contains duplicate IDs.');
    }

    final selected = _shuffle(pool);
    final presented = selected
        .take(questionCount)
        .map((question) {
          final answers = _shuffle(question.answers);
          final correctAnswer = question.answers[question.correctIndex];
          return ExamAttemptQuestion(
            question: question,
            answers: answers,
            correctIndex: answers.indexOf(correctAnswer),
          );
        })
        .toList(growable: false);

    return ExamAttempt._(
      questions: List<ExamAttemptQuestion>.unmodifiable(presented),
      startedAtUtc: _clock.nowUtc(),
      timeLimit: timeLimit,
    );
  }

  /// Scores submitted answer indexes; missing or invalid answers count as wrong.
  ExamResult submit({
    required ExamAttempt attempt,
    required Map<String, int> answersByQuestionId,
  }) {
    final elapsed = _clock.nowUtc().difference(attempt.startedAtUtc);
    final timedOut = elapsed >= attempt.timeLimit || elapsed.isNegative;
    var correct = 0;
    final incorrect = <ExamIncorrectAnswer>[];
    for (final item in attempt.questions) {
      final selected = answersByQuestionId[item.question.id];
      if (!timedOut && selected == item.correctIndex) {
        correct++;
      } else {
        incorrect.add(
          ExamIncorrectAnswer(
            questionId: item.question.id,
            explanation: item.question.explanation,
            learningLink: item.question.sectionRef,
          ),
        );
      }
    }
    final score = (correct * 100 / attempt.questions.length).floor();
    return ExamResult(
      correctAnswers: correct,
      totalQuestions: attempt.questions.length,
      scorePercent: score,
      passed: !timedOut && score >= passingPercent,
      timedOut: timedOut,
      incorrectAnswers: incorrect,
    );
  }

  List<T> _shuffle<T>(List<T> source) {
    final result = List<T>.of(source);
    for (var index = result.length - 1; index > 0; index--) {
      final swapIndex = _random.nextInt(index + 1);
      final current = result[index];
      result[index] = result[swapIndex];
      result[swapIndex] = current;
    }
    return result;
  }
}

/// Dedicated indoor-basics final exam with a seven-part mixed question pool.
final class FinalExamEngine {
  /// Creates the eight-question, five-minute final exam engine.
  FinalExamEngine({required SeededRng random, required Clock clock})
    : _engine = ExamEngine(
        random: random,
        clock: clock,
        questionCount: 8,
        minimumPoolSize: 30,
        timeLimit: const Duration(minutes: 5),
        passingPercent: 70,
        allowMixedParts: true,
      );

  final ExamEngine _engine;

  /// Starts the final exam after validating coverage of all seven course parts.
  ExamAttempt startAttempt({
    required List<ExamQuestion> pool,
    required Set<String> requiredPartIds,
  }) {
    final coveredPartIds = pool.map((question) => question.partId).toSet();
    if (requiredPartIds.length != 7 ||
        coveredPartIds.length != 7 ||
        !coveredPartIds.containsAll(requiredPartIds)) {
      throw ArgumentError('Final exam pool must cover all seven course parts.');
    }
    return _engine.startAttempt(partId: 'indoor_basics_final', pool: pool);
  }

  /// Scores the final exam with the same feedback format as part exams.
  ExamResult submit({
    required ExamAttempt attempt,
    required Map<String, int> answersByQuestionId,
  }) => _engine.submit(
    attempt: attempt,
    answersByQuestionId: answersByQuestionId,
  );
}
