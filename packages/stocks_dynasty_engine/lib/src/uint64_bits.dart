/// Helpers for values that are unsigned 64-bit in the Swift engine.
///
/// Dart has no unsigned 64-bit integer type. On the native and WASM
/// targets `int` is a wrapping signed 64-bit integer, so a Swift
/// `UInt64` is carried here as its two's-complement bit pattern in a
/// Dart `int`. These helpers convert at the boundaries (JSON text,
/// diagnostics) where the unsigned reading is what matters.
///
/// Two standing rules from WASM-PROOF-2026-12-07-v1.md, Section 6:
///  (a) bounded draws reduce the UNSIGNED value (see
///      DeterministicRandom.nextInt), and
///  (b) 64-bit hex formatting uses the two-halves treatment below —
///      `toUnsigned(64).toRadixString(16)` renders top-bit-set values
///      as sign-magnitude text, not two's-complement hex.
library;

/// The all-ones 64-bit mask. As a Dart int this is -1; `x & mask64`
/// is the identity on bit patterns and is written out anyway so the
/// port reads like the Swift source's wrapping operations.
const int mask64 = 0xFFFFFFFFFFFFFFFF;

/// Two's-complement hex of a 64-bit pattern, as two 32-bit halves.
/// Never use `toUnsigned(64).toRadixString(16)` for this (rule (b)).
///
/// Standing note (Bug Sweep N-5, Dec 19, 2026): in the Dart tree
/// this helper is exercised by the engine tests and diagnostics;
/// no production code calls it.
String hex64(int bits) {
  final hi = (bits >>> 32).toRadixString(16).padLeft(8, '0');
  final lo = (bits & 0xFFFFFFFF).toRadixString(16).padLeft(8, '0');
  return '$hi$lo';
}

/// The unsigned decimal reading of a 64-bit pattern, as text. Used by
/// the JSON encoder for UInt64 fields (Swift's JSONEncoder writes the
/// unsigned value; a save's random state routinely exceeds Int64.max).
String unsignedDecimal(int bits) =>
    BigInt.from(bits).toUnsigned(64).toString();
