/// A local wall-clock representation using an explicitly supplied UTC offset.
///
/// The resulting [dateTime] is a UTC DateTime whose fields represent the
/// local wall-clock value. It is deliberately not converted using the device
/// timezone; callers must supply the offset applicable to the represented
/// instant. This makes daylight-saving transitions deterministic and testable.
final class LocalTimeView {
  /// Creates a local-time view of [utcDateTime] using [utcOffset].
  LocalTimeView(DateTime utcDateTime, this.utcOffset)
      : dateTime = utcDateTime.toUtc().add(utcOffset);

  /// Local wall-clock fields represented in a UTC DateTime container.
  final DateTime dateTime;

  /// Offset applied to the UTC instant.
  final Duration utcOffset;
}
