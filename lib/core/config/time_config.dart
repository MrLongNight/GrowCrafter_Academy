/// Maximum real-time interval simulated after an offline session.
const Duration maxCatchUpDuration = Duration(days: 60);

/// Maximum real-time length of one offline simulation chunk.
const Duration maxCatchUpChunkRealTime = Duration(hours: 6);

/// Offline intervals longer than this yield between simulation chunks.
const Duration catchUpCooperativeYieldThreshold = Duration(days: 1);

/// Number of offline chunks processed between cooperative yields.
const int catchUpYieldEveryChunks = 8;
