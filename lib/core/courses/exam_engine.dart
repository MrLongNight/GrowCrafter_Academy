import 'package:growcrafter_academy/core/config/exam_config.dart';
import 'package:growcrafter_academy/core/courses/exam_attempt.dart';
import 'package:growcrafter_academy/core/courses/exam_question.dart';
import 'package:growcrafter_academy/core/random/seeded_rng.dart';
import 'package:growcrafter_academy/core/time/clock.dart';

export 'package:growcrafter_academy/core/courses/exam_attempt.dart';
export 'package:growcrafter_academy/core/courses/exam_question.dart';

/// Creates and evaluates course exams using injected time and seeded randomness.
final class ExamEngine {
  /// Creates an exam engine with explicit deterministic dependencies.
  ExamEngine({
    required SeededRng rng,
    required Clock clock,
    this.questionCount = examPartQuestionCount,
    this.minimumPoolSize = examPartMinimumPoolSize,
    this.timeLimit = const Duration(seconds: examPartTimeLimitSeconds),
    this.passingPercent = examPassingPercent,
  }) : _rng = rng,
       _clock = clock {
    if (questionCount < 3 ||
        questionCount > examFinalQuestionCount ||
        minimumPoolSize < examPartMinimumPoolSize ||
        questionCount > minimumPoolSize ||
        timeLimit <= Duration.zero ||
        passingPercent < 1 ||
        passingPercent > 100) {
      throw ArgumentError('Invalid exam configuration.');
    }
  }

  final SeededRng _rng;
  final Clock _clock;

  /// Number of questions selected for each attempt.
  final int questionCount;

  /// Minimum number of questions required in the supplied pool.
  final int minimumPoolSize;

  /// Wall-clock limit for the attempt.
  final Duration timeLimit;

  /// Percentage required to pass.
  final int passingPercent;

  /// Selects unique approved questions and shuffles their answer order.
  ExamAttempt startAttempt({
    required String partId,
    required ExamPool pool,
    required int attemptNumber,
    Set<String> requiredPartIds = const {},
  }) {
    if (attemptNumber < 1 || pool.questions.length < minimumPoolSize) {
      throw ArgumentError(
        'Invalid attempt number or undersized question pool.',
      );
    }
    if (pool.any(
      (question) => question.reviewStatus != ContentReviewStatus.approved,
    )) {
      throw StateError('Unapproved questions cannot be used in an exam.');
    }
    if (pool.questions.map((question) => question.id).toSet().length !=
        pool.questions.length) {
      throw ArgumentError('Question pool contains duplicate IDs.');
    }
    if (requiredPartIds.isEmpty &&
        pool.questions.any((question) => question.partId != partId)) {
      throw ArgumentError('Question pool contains another course part.');
    }
    if (requiredPartIds.isNotEmpty &&
        (requiredPartIds.length > questionCount ||
            !pool
                .map((question) => question.partId)
                .toSet()
                .containsAll(requiredPartIds))) {
      throw ArgumentError('Question pool does not cover the required parts.');
    }

    final questionRng = _rng.fork('exam/$partId/$attemptNumber/questions');
    final answerRng = _rng.fork('exam/$partId/$attemptNumber/answers');
    final selected = <ExamQuestion>[];
    if (requiredPartIds.isEmpty) {
      selected.addAll(_takeRandom(pool.questions, questionCount, questionRng));
    } else {
      for (final requiredPartId in requiredPartIds.toList()..sort()) {
        final candidates = pool.questions
            .where((question) => question.partId == requiredPartId)
            .toList();
        selected.addAll(_takeRandom(candidates, 1, questionRng));
      }
      final selectedIds = selected.map((question) => question.id).toSet();
      final remaining = pool.questions
          .where((question) => !selectedIds.contains(question.id))
          .toList();
      selected.addAll(
        _takeRandom(remaining, questionCount - selected.length, questionRng),
      );
      _shuffle(selected, questionRng);
    }

    final presented = selected
        .map((question) {
          final answers = List<String>.of(question.answers);
          _shuffle(answers, answerRng);
          return ExamAttemptQuestion(
            question: question,
            answers: answers,
            correctIndex: answers.indexOf(
              question.answers[question.correctIndex],
            ),
          );
        })
        .toList(growable: false);

    return ExamAttempt._(
      questions: List.unmodifiable(presented),
      startedAtUtc: _clock.nowUtc(),
      timeLimit: timeLimit,
      attemptNumber: attemptNumber,
    );
  }

  /// Scores submitted answer indexes; missing or invalid answers count as wrong.
  ExamResult submit({
    required ExamAttempt attempt,
    required Map<String, int> answersByQuestionId,
  }) {
    final deadline = attempt.startedAtUtc.add(attempt.timeLimit);
    final timedOut = !_clock.nowUtc().isBefore(deadline);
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
}

/// Dedicated Indoor Basics final exam covering all seven course parts.
final class FinalExamEngine {
  /// Creates the five-minute, eight-question final exam engine.
  FinalExamEngine({required SeededRng rng, required Clock clock})
    : _engine = ExamEngine(
        rng: rng,
        clock: clock,
        questionCount: examFinalQuestionCount,
        minimumPoolSize: examFinalMinimumPoolSize,
        timeLimit: const Duration(seconds: examFinalTimeLimitSeconds),
      );

  final ExamEngine _engine;

  /// Starts an attempt with at least one question from each required part.
  ExamAttempt startAttempt({
    required ExamPool pool,
    required Set<String> requiredPartIds,
    required int attemptNumber,
  }) {
    if (requiredPartIds.length != 7) {
      throw ArgumentError('Final exam must include all seven course parts.');
    }
    final coveredPartIds = pool.questions
        .map((question) => question.partId)
        .toSet();
    if (pool.id != 'indoor_basics_final') {
      throw ArgumentError('Final exam pool has an unexpected ID.');
    }
    if (coveredPartIds.length != 7 ||
        !coveredPartIds.containsAll(requiredPartIds)) {
      throw ArgumentError('Final exam pool must cover all seven course parts.');
    }
    return _engine.startAttempt(
      partId: 'indoor_basics_final',
      pool: pool,
      attemptNumber: attemptNumber,
      requiredPartIds: requiredPartIds,
    );
  }

  /// Scores the final exam with the standard remediation feedback.
  ExamResult submit({
    required ExamAttempt attempt,
    required Map<String, int> answersByQuestionId,
  }) => _engine.submit(
    attempt: attempt,
    answersByQuestionId: answersByQuestionId,
  );
}

String _readString(Map<String, Object?> json, String key) {
  final value = json[key];
  if (value is! String || value.trim().isEmpty) {
    throw FormatException('Invalid exam question field: $key.');
  }
  return value;
}

List<ExamQuestion> _takeRandom(
  List<ExamQuestion> pool,
  int count,
  SeededRng rng,
) {
  final available = List<ExamQuestion>.of(pool);
  final selected = <ExamQuestion>[];
  for (var index = 0; index < count; index++) {
    selected.add(available.removeAt(rng.nextInt(available.length)));
  }
  return selected;
}

void _shuffle<T>(List<T> values, SeededRng rng) {
  for (var index = values.length - 1; index > 0; index--) {
    final other = rng.nextInt(index + 1);
    final value = values[index];
    values[index] = values[other];
    values[other] = value;
  }
}
