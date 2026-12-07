/// A seeded random number generator built on the SplitMix64 algorithm.
///
/// Every random choice in the simulation (for example, the control style
/// assigned to a key client) draws from this generator. One seed plus one
/// data pack plus one sequence of player actions always produces one
/// identical result, on every platform.
///
/// Port of `DeterministicRandom.swift`; the Swift source is the
/// specification. Swift's state is a `UInt64`; here it is carried as
/// the two's-complement bit pattern in a Dart `int`, with explicit
/// masking after every multiply/add and the unsigned shift operator
/// (`>>>`), per FLUTTER-RESCOPE-PLAN-2026-12-07-v1.md Section 1.1.
/// The transcription is the one proven bit-identical against the
/// Swift semantics in WASM-PROOF-2026-12-07-v1.md.
library;

import 'json_codec.dart';
import 'uint64_bits.dart';

class DeterministicRandom {
  int _state;

  /// The current generator state, as a 64-bit pattern.
  int get state => _state;

  DeterministicRandom({required int seed}) : _state = seed;

  DeterministicRandom._withState(this._state);

  factory DeterministicRandom.fromJson(Object? json) {
    final map = asObject(json, 'DeterministicRandom');
    return DeterministicRandom._withState(asUInt64Bits(map['state'], 'state'));
  }

  Map<String, Object?> toJson() => {'state': UnsignedInt64(_state)};

  int nextUInt64() {
    _state = (_state + 0x9E3779B97F4A7C15) & mask64;
    var z = _state;
    z = ((z ^ (z >>> 30)) * 0xBF58476D1CE4E5B9) & mask64;
    z = ((z ^ (z >>> 27)) * 0x94D049BB133111EB) & mask64;
    return (z ^ (z >>> 31)) & mask64;
  }

  /// Returns a value in the range 0 ..< bound. Bound must be positive.
  ///
  /// STANDING RULE (WASM-PROOF-2026-12-07-v1.md, Section 6, finding
  /// 1): Swift computes `nextUInt64() % UInt64(bound)` — an UNSIGNED
  /// modulo. Transcribing it as a signed remainder of the same bits
  /// diverges on about 48.5% of draws, on every Dart target. This
  /// implementation reduces the unsigned value: when the drawn
  /// pattern reads negative as a signed int, the unsigned value is
  /// `v + 2^64`, and `(v + 2^64) % bound` is computed from Dart's
  /// Euclidean `%` plus a precomputed `2^64 % bound`.
  int nextInt({required int below}) {
    assert(below > 0, 'Bound must be positive');
    if (below <= 0) {
      throw ArgumentError.value(below, 'below', 'Bound must be positive');
    }
    final v = nextUInt64();
    if (v >= 0) return v % below;
    var pow2_64mod = 1 % below;
    for (var i = 0; i < 64; i++) {
      pow2_64mod = (pow2_64mod * 2) % below;
    }
    return (v % below + pow2_64mod) % below;
  }

  /// Picks one element from a non-empty list.
  T pick<T>(List<T> elements) {
    if (elements.isEmpty) {
      throw ArgumentError('Cannot pick from an empty array');
    }
    return elements[nextInt(below: elements.length)];
  }

  @override
  bool operator ==(Object other) =>
      other is DeterministicRandom && other._state == _state;

  @override
  int get hashCode => _state.hashCode;
}
