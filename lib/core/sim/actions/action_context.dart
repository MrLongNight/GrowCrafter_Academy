import 'package:growcrafter_academy/core/jobs/job_def.dart';
import 'package:growcrafter_academy/core/jobs/job_schedule.dart';
import 'package:growcrafter_academy/core/state/game_state.dart';
import 'package:growcrafter_academy/core/time/local_time_view.dart';

/// Real-world context required to validate a player action.
final class ActionContext {
  /// Creates an action context with an explicit local UTC offset.
  const ActionContext({
    required this.realNowUtc,
    required this.utcOffset,
    this.currentJob,
  });

  /// Current real-world UTC instant.
  final DateTime realNowUtc;

  /// UTC offset applicable to [realNowUtc].
  final Duration utcOffset;

  /// Selected job definition, if the player has one.
  final JobDef? currentJob;

  /// Whether the current job context matches the selected job.
  bool hasValidJob(GameState state) =>
      state.player.jobId == null || currentJob?.id == state.player.jobId;

  /// Whether the player is at home according to the real local work schedule.
  bool isAtHome(GameState state) {
    final selectedJobId = state.player.jobId;
    if (selectedJobId == null) return true;
    final job = currentJob;
    if (job == null || job.id != selectedJobId) return false;
    final localTime = LocalTimeView(realNowUtc, utcOffset);
    return JobSchedule(currentJob: job).availability(localTime) ==
        PlayerAvailability.atHome;
  }
}
