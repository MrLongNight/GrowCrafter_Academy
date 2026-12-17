import 'dart:async';
import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:growcrafter_academy/app/audio_service.dart';
import 'package:growcrafter_academy/app/game_session.dart';
import 'package:growcrafter_academy/app/orientation_controller.dart';
import 'package:growcrafter_academy/core/academy/academy_progress.dart';
import 'package:growcrafter_academy/core/academy/academy_progress_service.dart';
import 'package:growcrafter_academy/core/academy/academy_skill_tree.dart';
import 'package:growcrafter_academy/core/courses/exam_attempt.dart';
import 'package:growcrafter_academy/core/courses/exam_engine.dart';
import 'package:growcrafter_academy/core/courses/exam_question.dart';
import 'package:growcrafter_academy/core/random/seeded_rng.dart';
import 'package:growcrafter_academy/core/state/game_state.dart';
import 'package:growcrafter_academy/l10n/generated/app_localizations.dart';
import 'package:growcrafter_academy/ui/comic/comic_device_frames.dart';
import 'package:material_ui/material_ui.dart';

/// Loaded learning content for one skill-tree unit (from Gemini Markdown/JSON).
final class UnitLearningContent {
  /// Creates unit learning content.
  const UnitLearningContent({
    required this.unitId,
    required this.baseMarkdown,
    this.deepDiveMarkdown,
    this.examPool,
  });

  /// Skill-tree unit identifier (for example `T1_E01`).
  final String unitId;

  /// Verified mandatory base knowledge text.
  final String baseMarkdown;

  /// Optional deep-dive text.
  final String? deepDiveMarkdown;

  /// Optional verified question pool for the unit exam.
  final ExamPool? examPool;
}

/// Academy navigation (`T1`, `T8`, `T9`), eBook-Reader (M8.4) & Exam UI (M8.5).
///
/// Displays zero fabricated lessons or dummy questions: units without verified
/// Gemini content show an explicit pending-content state.
class AcademyScreen extends ConsumerStatefulWidget {
  /// Creates the Academy screen.
  const new({
    required this.onBack,
    this.contentResolver,
    this.initialFocusId,
    this.onPlayAudio,
    super.key,
  });

  /// Returns to the dashboard.
  final VoidCallback onBack;

  /// Optional injected content loader (used for Gemini content and widget tests).
  final Future<UnitLearningContent?> Function(String unitId, String language)?
  contentResolver;

  /// Optional unit or learning-link ID to highlight on open.
  final String? initialFocusId;

  /// Optional audio cue hook triggered on learning completion and exams.
  final ValueChanged<AudioCue>? onPlayAudio;

  @override
  ConsumerState<AcademyScreen> createState() => _AcademyScreenState();
}

class _AcademyScreenState extends ConsumerState<AcademyScreen> {
  late final Future<AcademySkillTree> _treeFuture = _loadTree();
  final Map<String, Future<UnitLearningContent?>> _contentFutures = {};
  AcademySkillUnit? _selectedUnit;
  AcademySkillStage? _selectedStage;
  final AppOrientationController _orientation = AppOrientationController();
  bool _darkReader = false;
  double _fontScale = 1.0;

  Future<AcademySkillTree> _loadTree() async {
    final raw = jsonDecode(
      await rootBundle.loadString('game_assets/runtime/data/skill_tree.json'),
    ) as Map<String, Object?>;
    return AcademySkillTree.fromJson(raw);
  }

  Future<UnitLearningContent?> _resolveContent(String unitId, String lang) {
    final key = '$unitId::$lang';
    return _contentFutures.putIfAbsent(key, () async {
      if (widget.contentResolver != null) {
        return widget.contentResolver!(unitId, lang);
      }
      return null;
    });
  }

  void _completeUnit({
    required AcademySkillTree tree,
    required AcademySkillStage stage,
    required AcademySkillUnit unit,
    required bool examPassed,
  }) {
    final session = ref.read(gameSessionProvider.notifier);
    final current = session.currentState;
    if (current == null) return;
    var progress = AcademyProgressService.markSectionUnderstood(
      progress: current.academyProgress,
      unitId: unit.id,
      sectionId: 'base',
    );
    final unitRes = AcademyProgressService.completeUnit(
      tree: tree,
      unitId: unit.id,
      progress: progress,
      examsEnabled: current.settings.examsEnabled,
      examPassed: examPassed,
      allBaseSectionsUnderstood: true,
    );
    progress = unitRes.progress;
    final stageRes = AcademyProgressService.completeStage(
      tree: tree,
      stageId: stage.id,
      progress: progress,
      examsEnabled: current.settings.examsEnabled,
      examPassed: examPassed || !current.settings.examsEnabled,
    );
    progress = stageRes.progress;
    session
      ..currentState = current.copyWith(academyProgress: progress)
      ..scheduleSave();
    if (stageRes.events.isNotEmpty) {
      session.pendingEvents = stageRes.events;
    }
    if (!examPassed) {
      widget.onPlayAudio?.call(AudioCue.uiConfirm);
    }
  }

  @override
  void dispose() {
    if (_selectedUnit != null) {
      unawaited(_orientation.restoreLandscapeAfterEbook());
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final game = ref.watch(gameSessionProvider);
    final progress = game?.academyProgress ?? AcademyProgressState.empty;
    final examsEnabled = game?.settings.examsEnabled ?? true;
    final lang = Localizations.localeOf(context).languageCode;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          key: const Key('academy-back'),
          tooltip: MaterialLocalizations.of(context).backButtonTooltip,
          onPressed: () {
            if (_selectedUnit != null) {
              setState(() {
                _selectedUnit = null;
                _selectedStage = null;
                unawaited(_orientation.restoreLandscapeAfterEbook());
              });
            } else {
              widget.onBack();
            }
          },
          icon: const Icon(Icons.arrow_back),
        ),
        title: Text(
          _selectedUnit?.title ??
              AppLocalizations.of(context)!.academy_ui_academy_mvp_core,
        ),
        actions: [
          if (_selectedUnit != null) ...[
            IconButton(
              key: const Key('reader-font-toggle'),
              tooltip: AppLocalizations.of(context)!.academy_ui_font_size,
              onPressed: () => setState(
                () => _fontScale = _fontScale >= 1.3 ? 1.0 : _fontScale + 0.15,
              ),
              icon: const Icon(Icons.text_fields),
            ),
            IconButton(
              key: const Key('reader-theme-toggle'),
              tooltip: AppLocalizations.of(context)!
                  .academy_ui_light_dark_reader,
              onPressed: () => setState(() => _darkReader = !_darkReader),
              icon: Icon(
                _darkReader
                    ? Icons.light_mode_outlined
                    : Icons.dark_mode_outlined,
              ),
            ),
          ],
        ],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) => ComicTabletFrame(
          child: SizedBox(
            height: constraints.maxHeight - 46,
            child: FutureBuilder<AcademySkillTree>(
              future: _treeFuture,
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Center(
                    // l10n-ignore: diagnostic asset load error
                    child: Text('${snapshot.error}'),
                  );
                }
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                final tree = snapshot.data!;
                if (_selectedUnit != null && _selectedStage != null) {
                  return _buildUnitReader(
                    context,
                    tree,
                    _selectedStage!,
                    _selectedUnit!,
                    progress,
                    examsEnabled,
                    lang,
                    game,
                  );
                }
                return _buildTrackOverview(context, tree, progress);
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTrackOverview(
    BuildContext context,
    AcademySkillTree tree,
    AcademyProgressState progress,
  ) {
    final mvpTracks = AcademyProgressService.mvpCoreTracks(tree);
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          key: const Key('academy-grow-mode-banner'),
          child: ListTile(
            leading: Icon(
              progress.growModeUnlocked
                  ? Icons.verified_outlined
                  : Icons.school_outlined,
            ),
            title: Text(
              progress.growModeUnlocked
                  ? AppLocalizations.of(context)!.academy_ui_grow_mode_unlocked
                  : AppLocalizations.of(context)!
                        .academy_ui_complete_tier_1_in_t1,
            ),
            subtitle: Text(
              AppLocalizations.of(context)!
                  .academy_ui_completed_units(progress.completedUnitIds.length),
            ),
          ),
        ),
        const SizedBox(height: 12),
        for (final track in mvpTracks)
          Card(
            key: Key('academy-track-${track.id}'),
            margin: const EdgeInsets.only(bottom: 12),
            child: ExpansionTile(
              initiallyExpanded: track.id == 'T1',
              // l10n-ignore: track id and title from skill_tree.json
              title: Text('${track.id} · ${track.title}'),
              subtitle: Text(
                AppLocalizations.of(context)!
                    .academy_ui_stages(track.stages.length, track.shopDomain),
              ),
              children: [
                for (final stage in track.stages)
                  _buildStageSection(context, stage, progress),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildStageSection(
    BuildContext context,
    AcademySkillStage stage,
    AcademyProgressState progress,
  ) {
    final unlocked = AcademyProgressService.isStageUnlocked(stage, progress);
    final completed = progress.completedStageIds.contains(stage.id);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                completed
                    ? Icons.check_circle
                    : unlocked
                    ? Icons.lock_open_outlined
                    : Icons.lock_outline,
                size: 18,
              ),
              const SizedBox(width: 8),
              Expanded(
                // l10n-ignore: stage id and tier label from skill_tree.json
                child: Text(
                  '${stage.id} · Tier ${stage.tier} (${stage.tierLabel})',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          for (final unit in stage.units)
            ListTile(
              key: Key('academy-unit-${unit.id}'),
              dense: true,
              enabled: unlocked,
              leading: Icon(
                progress.completedUnitIds.contains(unit.id)
                    ? Icons.check_box
                    : Icons.menu_book_outlined,
              ),
              // l10n-ignore: unit id and title from skill_tree.json
              title: Text('${unit.id} · ${unit.title}'),
              subtitle: Text(unit.unlocksCategories.join(', ')),
              trailing: const Icon(Icons.chevron_right),
              onTap: unlocked
                  ? () => setState(() {
                      _selectedStage = stage;
                      _selectedUnit = unit;
                      unawaited(_orientation.allowPortraitForEbook());
                    })
                  : null,
            ),
        ],
      ),
    );
  }

  Widget _buildUnitReader(
    BuildContext context,
    AcademySkillTree tree,
    AcademySkillStage stage,
    AcademySkillUnit unit,
    AcademyProgressState progress,
    bool examsEnabled,
    String lang,
    GameState? game,
  ) {
    final bg = _darkReader ? const Color(0xFF161B19) : null;
    final fg = _darkReader ? Colors.white : null;
    return Container(
      color: bg,
      child: FutureBuilder<UnitLearningContent?>(
        future: _resolveContent(unit.id, lang),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final content = snapshot.data;
          if (content == null) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.hourglass_empty, size: 42, color: fg),
                    const SizedBox(height: 12),
                    Text(
                      AppLocalizations.of(context)!
                          .academy_ui_content_for_is_pending_verified(
                            unit.id,
                            unit.title,
                          ),
                      key: const Key('reader-content-pending'),
                      textAlign: TextAlign.center,
                      style: TextStyle(color: fg),
                    ),
                  ],
                ),
              ),
            );
          }

          final isDone = progress.completedUnitIds.contains(unit.id);
          return DefaultTabController(
            length: content.deepDiveMarkdown == null ? 1 : 2,
            child: Column(
              children: [
                TabBar(
                  tabs: [
                    Tab(
                      text: AppLocalizations.of(context)!.academy_ui_essentials,
                    ),
                    if (content.deepDiveMarkdown != null)
                      Tab(
                        text: AppLocalizations.of(context)!
                            .academy_ui_deep_dive,
                      ),
                  ],
                ),
                Expanded(
                  child: TabBarView(
                    children: [
                      _readerBody(content.baseMarkdown, fg),
                      if (content.deepDiveMarkdown != null)
                        _readerBody(content.deepDiveMarkdown!, fg),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Wrap(
                    spacing: 12,
                    runSpacing: 8,
                    children: [
                      if (!examsEnabled)
                        FilledButton.icon(
                          key: const Key('reader-mark-understood'),
                          onPressed: isDone
                              ? null
                              : () => _completeUnit(
                                  tree: tree,
                                  stage: stage,
                                  unit: unit,
                                  examPassed: false,
                                ),
                          icon: const Icon(Icons.check),
                          label: Text(
                            AppLocalizations.of(context)!.academy_ui_understood,
                          ),
                        ),
                      if (examsEnabled &&
                          content.examPool != null &&
                          game != null)
                        FilledButton.icon(
                          key: const Key('reader-start-exam'),
                          onPressed: () => _openExamDialog(
                            context,
                            tree,
                            stage,
                            unit,
                            content.examPool!,
                            game,
                          ),
                          icon: const Icon(Icons.quiz_outlined),
                          label: Text(
                            AppLocalizations.of(context)!.academy_ui_start_exam,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _readerBody(String markdown, Color? fg) => SingleChildScrollView(
    padding: const EdgeInsets.all(16),
    child: SelectableText(
      markdown,
      key: const Key('reader-markdown-body'),
      style: TextStyle(fontSize: 15 * _fontScale, height: 1.5, color: fg),
    ),
  );

  Future<void> _openExamDialog(
    BuildContext context,
    AcademySkillTree tree,
    AcademySkillStage stage,
    AcademySkillUnit unit,
    ExamPool pool,
    GameState game,
  ) async {
    final clock = ref.read(clockProvider);
    final engine = ExamEngine(rng: SeededRng.fromJson(game.rng), clock: clock);
    final attempt = engine.startAttempt(
      partId: pool.questions.first.partId,
      pool: pool,
      attemptNumber: 1,
    );
    final passed = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => _ExamDialog(
        attempt: attempt,
        engine: engine,
        onResult: (ok) =>
            widget.onPlayAudio?.call(ok ? AudioCue.levelUp : AudioCue.uiError),
      ),
    );
    if (passed == true && mounted) {
      _completeUnit(tree: tree, stage: stage, unit: unit, examPassed: true);
    }
  }
}

class _ExamDialog extends StatefulWidget {
  const _ExamDialog({
    required this.attempt,
    required this.engine,
    this.onResult,
  });

  final ExamAttempt attempt;
  final ExamEngine engine;
  final ValueChanged<bool>? onResult;

  @override
  State<_ExamDialog> createState() => _ExamDialogState();
}

class _ExamDialogState extends State<_ExamDialog> {
  final Map<String, int> _answers = <String, int>{};
  int _index = 0;
  ExamResult? _result;

  @override
  Widget build(BuildContext context) {
    final result = _result;
    if (result != null) {
      return AlertDialog(
        title: Text(
          result.passed
              ? AppLocalizations.of(context)!.academy_ui_exam_passed
              : AppLocalizations.of(context)!.academy_ui_not_passed_yet,
        ),
        content: Text(
          AppLocalizations.of(context)!.academy_ui_correct(
            result.correctAnswers,
            result.totalQuestions,
            result.scorePercent,
          ),
          key: const Key('exam-result-summary'),
        ),
        actions: [
          FilledButton(
            key: const Key('exam-finish-button'),
            onPressed: () => Navigator.of(context).pop(result.passed),
            child: Text(AppLocalizations.of(context)!.legal_notice_continue),
          ),
        ],
      );
    }

    final question = widget.attempt.questions[_index];
    final questionId = question.question.id;
    final selected = _answers[questionId];
    return AlertDialog(
      // l10n-ignore: question prompt from localized exam pool
      title: Text(
        '${_index + 1}/${widget.attempt.questions.length} · '
        '${question.question.text}',
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < question.answers.length; i++)
            ListTile(
              key: Key('exam-option-$i'),
              selected: selected == i,
              leading: Icon(
                selected == i
                    ? Icons.radio_button_checked
                    : Icons.radio_button_off,
              ),
              title: Text(question.answers[i]),
              onTap: () => setState(() => _answers[questionId] = i),
            ),
        ],
      ),
      actions: [
        if (_index + 1 < widget.attempt.questions.length)
          FilledButton(
            key: const Key('exam-next-question'),
            onPressed: selected == null ? null : () => setState(() => _index++),
            child: Text(AppLocalizations.of(context)!.academy_ui_next_question),
          )
        else
          FilledButton(
            key: const Key('exam-submit'),
            onPressed: selected == null
                ? null
                : () {
                    final examResult = widget.engine.submit(
                      attempt: widget.attempt,
                      answersByQuestionId: _answers,
                    );
                    widget.onResult?.call(examResult.passed);
                    setState(() => _result = examResult);
                  },
            child: Text(AppLocalizations.of(context)!.academy_ui_submit),
          ),
      ],
    );
  }
}
