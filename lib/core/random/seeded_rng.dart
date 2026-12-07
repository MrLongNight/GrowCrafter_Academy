import 'dart:convert';
import 'dart:math' as math;

/// Deterministic PCG32 random number generator for all Core randomness.
///
/// The algorithm and serialized state are versioned. Do not replace this
/// generator or change its seeding/forking rules without a save migration.
final class SeededRng {
  /// Creates a reproducible random stream from a non-negative, web-safe seed.
  ///
  /// The same seed always produces the same sequence on every supported
  /// platform. Use [fork] to derive independent streams for separate systems.
  factory SeededRng(int seed) {
    if (seed < 0 || seed > _maxSafeInteger) {
      throw ArgumentError.value(
        seed,
        'seed',
        'Must be a non-negative safe integer.',
      );
    }

    final seedValue = BigInt.from(seed);
    return SeededRng._seeded(
      seedValue,
      BigInt.from(54),
      seedValue,
      BigInt.zero,
    );
  }

  SeededRng._seeded(
    BigInt seed,
    BigInt sequence,
    this._rootSeed,
    this._streamKey,
  ) : _state = BigInt.zero,
      _increment = (sequence << 1) | BigInt.one {
    _nextUint32();
    _state = (_state + seed) & _mask64;
    _nextUint32();
  }

  SeededRng._restore({
    required BigInt state,
    required BigInt increment,
    required this._rootSeed,
    required this._streamKey,
    required double? gaussianSpare,
  }) : _state = state,
       _increment = increment,
       _gaussianSpare = gaussianSpare;

  static final BigInt _mask64 = (BigInt.one << 64) - BigInt.one;
  static final BigInt _maxSequence = (BigInt.one << 63) - BigInt.one;
  static final BigInt _fnvOffset = BigInt.parse('cbf29ce484222325', radix: 16);
  static final BigInt _fnvPrime = BigInt.parse('100000001b3', radix: 16);
  static const int _maxSafeInteger = 9007199254740991;
  static const int _twoTo53 = 9007199254740992;
  static final BigInt _multiplier = BigInt.from(6364136223846793005);

  BigInt _state;
  final BigInt _increment;
  final BigInt _rootSeed;
  final BigInt _streamKey;
  double? _gaussianSpare;

  /// Returns the next unsigned 32-bit value from this stream.
  int nextUint32() {
    final oldState = _state;
    _state = (oldState * _multiplier + _increment) & _mask64;

    final shifted = ((((oldState >> 18) ^ oldState) >> 27).toInt()) &\n        0xffffffff;
    final rotation = (oldState >> 59).toInt();
    return ((shifted >> rotation) |
            (shifted << ((-rotation) & 31))) &
        0xffffffff;
  }

  /// Returns a uniformly distributed double in the inclusive-exclusive range
  /// [0, 1), using 53 bits of precision.
  double nextDouble() => _next53Bits() / _twoTo53;

  /// Returns a uniformly distributed integer in [0, [max]).
  ///
  /// Rejection sampling avoids modulo bias. [max] must be a positive,
  /// JavaScript-safe integer.
  int nextInt(int max) {
    if (max < 1 || max > _maxSafeInteger) {
      throw ArgumentError.value(
        max,
        'max',
        'Must be a positive safe integer.',
      );
    }

    final limit = (_twoTo53 ~/ max) * max;
    while (true) {
      final value = _next53Bits();
      if (value < limit) {
        return value % max;
      }
    }
  }

  /// Returns true with probability [probability].
  ///
  /// Values outside the inclusive range [0, 1], including non-finite values,
  /// are rejected.
  bool chance(double probability) {
    if (!probability.isFinite || probability < 0 || probability > 1) {
      throw ArgumentError.value(
        probability,
        'probability',
        'Must be finite and between 0 and 1.',
      );
    }
    if (probability == 0) return false;
    if (probability == 1) return true;
    return nextDouble() < probability;
  }

  /// Returns a normally distributed value with mean 0 and standard deviation
  /// 1, using the Box-Muller transform.
  ///
  /// One generated companion value is cached and included in [toJson].
  double gaussian() {
    final cached = _gaussianSpare;
    if (cached != null) {
      _gaussianSpare = null;
      return cached;
    }

    var first = nextDouble();
    while (first == 0) {
      first = nextDouble();
    }
    final second = nextDouble();
    final radius = math.sqrt(-2 * math.log(first));
    final angle = 2 * math.pi * second;

    _gaussianSpare = radius * math.sin(angle);
    return radius * math.cos(angle);
  }

  /// Derives a deterministic independent stream for [label].
  ///
  /// Fork identity depends on the original seed, the current stream identity,
  /// and the UTF-8 label—not on how many values this stream has consumed.
  SeededRng fork(String label) {
    if (label.isEmpty) {
      throw ArgumentError.value(label, 'label', 'Must not be empty.');
    }

    var hash = _fnvOffset;
    hash = _hashBigInt(hash, _rootSeed);
    hash = _hashBigInt(hash, _streamKey);
    for (final byte in utf8.encode(label)) {
      hash = ((hash ^ BigInt.from(byte)) * _fnvPrime) & _mask64;
    }

    final childSeed = hash & BigInt.from(_maxSafeInteger);
    final childSequence = (hash >> 1) & _maxSequence;
    return SeededRng._seeded(
      childSeed,
      childSequence,
      _rootSeed,
      hash,
    );
  }

  /// Serializes the complete generator state for exact continuation.
  ///
  /// The returned map contains only JSON-compatible values.
  Map<String, Object?> toJson() => <String, Object?>{
    'algorithm': 'pcg32-xsh-rr-64/32',
    'version': 1,
    'state': _toHex(_state),
    'increment': _toHex(_increment),
    'rootSeed': _toHex(_rootSeed),
    'streamKey': _toHex(_streamKey),
    'gaussianSpare': _gaussianSpare,
  };

  /// Restores a generator created by [toJson].
  ///
  /// Unsupported versions, algorithms, or malformed state throw
  /// [FormatException].
  factory SeededRng.fromJson(Map<String, Object?> json) {
    if (json['algorithm'] != 'pcg32-xsh-rr-64/32' ||
        json['version'] != 1) {
      throw const FormatException('Unsupported random generator state.');
    }

    final state = _parseHex(json['state'], 'state');
    final increment = _parseHex(json['increment'], 'increment');
    final rootSeed = _parseHex(json['rootSeed'], 'rootSeed');
    final streamKey = _parseHex(json['streamKey'], 'streamKey');
    if (increment.isEven) {
      throw const FormatException('PCG increment must be odd.');
    }

    final spareValue = json['gaussianSpare'];
    double? spare;
    if (spareValue != null) {
      if (spareValue is! num || !spareValue.isFinite) {
        throw const FormatException('Invalid cached Gaussian value.');
      }
      spare = spareValue.toDouble();
    }

    return SeededRng._restore(
      state: state,
      increment: increment,
      rootSeed: rootSeed,
      streamKey: streamKey,
      gaussianSpare: spare,
    );
  }

  int _next53Bits() {
    final high = nextUint32() >> 5;
    final low = nextUint32() >> 6;
    return high * 67108864 + low;
  }

  static BigInt _hashBigInt(BigInt hash, BigInt value) {
    var result = hash;
    for (var byteIndex = 0; byteIndex < 8; byteIndex++) {
      final byte = (value >> (byteIndex * 8)) & BigInt.from(0xff);
      result = ((result ^ byte) * _fnvPrime) & _mask64;
    }
    return result;
  }

  static String _toHex(BigInt value) =>
      value.toRadixString(16).padLeft(16, '0');

  static BigInt _parseHex(Object? value, String field) {
    if (value is! String || !RegExp(r'^[0-9a-fA-F]{16}$').hasMatch(value)) {
      throw FormatException('Invalid $field in random generator state.');
    }
    return BigInt.parse(value, radix: 16);
  }
}
