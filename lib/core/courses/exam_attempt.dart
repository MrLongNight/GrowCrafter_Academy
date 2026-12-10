import 'package:growcrafter_academy/core/courses/exam_question.dart';

/// One immutable exam attempt with shuffled question and answer order.
final class ExamAttempt {
  ExamAttempt._({
    required this.questions,
    required this.startedAtUtc,
    required this.timeLimit,
    required this.attemptNumber,
  });

  /// Questions selected and ordered for this attempt.
  final List<ExamAttemptQuestion> questions;

  /// UTC timestamp supplied by the injected clock.
  final DateTime startedAtUtc;

  /// Wall-clock duration allowed for the attempt.
  final Duration timeLimit;

  /// One-based attempt number used in deterministic RNG fork labels.
  final int attemptNumber;
}

/// A question as presented to the player.
final class ExamAttemptQuestion {
  /// Creates the randomized presentation of a question.
  ExamAttemptQuestion({
    required this.question,
    required List<String> answers,
    required this.correctIndex,
  }) : answers = List.unmodifiable(answers);

  /// Source question.
  final ExamQuestion question;

  /// Shuffled answer choices.
  final List<String> answers;

  /// Correct answer index in the shuffled [answers].
  final int correctIndex;
}

/// Feedback for an incorrectly answered question.
final class ExamIncorrectAnswer {
  /// Creates incorrect-answer feedback.
  const ExamIncorrectAnswer({
    required this.questionId,
    required this.explanation,
    required this.learningLink,
  });

  /// Question identifier.
  final String questionId;

  /// Explanation of the correct answer.
  final String explanation;

  /// Section reference to revisit.
  final String learningLink;
}

/// Immutable result of a submitted exam.
final class ExamResult {
  /// Creates an exam result.
  ExamResult({
    required this.correctAnswers,
    required this.totalQuestions,
    required this.scorePercent,
    required this.passed,
    required this.timedOut,
    required List<ExamIncorrectAnswer> incorrectAnswers,
  }) : incorrectAnswers = List.unmodifiable(incorrectAnswers);

  /// Number of correct answers.
  final int correctAnswers;

  /// Number of questions in the attempt.
  final int totalQuestions;

  /// Rounded-down score percentage.
  final int scorePercent;

  /// Whether the passing threshold was reached before timeout.
  final bool passed;

  /// Whether the injected clock reached the time limit.
  final bool timedOut;

  /// Wrong answers and their learning references.
  final List<ExamIncorrectAnswer> incorrectAnswers;
}
