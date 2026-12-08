import 'package:growcrafter_academy/core/events/game_event.dart';
import 'package:growcrafter_academy/core/state/game_state.dart';

/// Checks save timestamps after an Android backup restore.
abstract final class SaveRestoreValidator {
  /// Maximum clock skew accepted for timestamps restored to another device.
  static const futureClockSkew = Duration(minutes: 5);

  /// Returns typed warnings for timestamps that are not plausible.
  ///
  /// Timestamps are compared in UTC, so changing the device time zone alone
  /// does not produce a warning. Device identity is deliberately not stored.
  static List<SaveRestoreWarningReason> inspect({
    required GameState state,
    required DateTime nowUtc,
  }) {
    final latestAllowed = nowUtc.toUtc().add(futureClockSkew);
    final warnings = <SaveRestoreWarningReason>[];

    if (state.createdAtUtc.isAfter(latestAllowed)) {
      warnings.add(SaveRestoreWarningReason.createdAtInFuture);
    }
    if (state.lastSeenUtc.isAfter(latestAllowed)) {
      warnings.add(SaveRestoreWarningReason.lastSeenInFuture);
    }
    if (state.lastSeenUtc.isBefore(state.createdAtUtc)) {
      warnings.add(SaveRestoreWarningReason.lastSeenBeforeCreation);
    }

    return List<SaveRestoreWarningReason>.unmodifiable(warnings);
  }
}
