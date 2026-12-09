// coverage: declaration-only
/// Maximum real-time interval simulated after an offline session.
const Duration maxCatchUpDuration = Duration(days: 60);

/// Maximum real-time length of one simulation chunk.
const Duration maxCatchUpChunkRealTime = Duration(hours: 6);

/// Offline intervals at least this long are moved to a worker isolate.
const Duration catchUpIsolateThreshold = Duration(hours: 1);

/// Maximum fixed one-minute steps between fallback event-loop yields.
const int catchUpYieldEverySimulationSteps = 5000;
