// coverage: declaration-only
/// Balancing values for the work calendar and job changes.
/// Percentage of shift pay awarded for a mid-shift job change.
const int kMidShiftJobChangePayoutPercent = 50;

/// Default pay for one complete warehouse shift in the starter game.
const int kDefaultWarehousePayPerShift = 100;

/// Cooldown applied after a mid-shift job change.
const Duration kJobChangeCooldown = Duration(hours: 48);
