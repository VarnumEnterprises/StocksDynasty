/// A quoted price, stored as a whole number of eighths of a dollar.
///
/// Dataset ruling, Question 3 (Dec 6, 2026): era prices move in
/// eighths, and one eighth is 12.5 cents, which integer cents cannot
/// represent exactly. Quoted prices are therefore stored and handled
/// natively in eighths. Cash, commissions, and portfolio balances stay
/// in integer cents; only quoted prices speak eighths.
///
/// In JSON, a price encodes as the bare integer count of eighths, so a
/// pack price field reads exactly as the count of eighths per share.
///
/// Prices in the game are never negative. The arithmetic below uses
/// ordinary truncating integer division, which is exact for the
/// non-negative values the game holds.
///
/// Port of `PriceEighths.swift`; the Swift source is the specification.
library;

import 'json_codec.dart';
import 'price_unit.dart';

class PriceEighths implements Comparable<PriceEighths> {
  /// Total eighths of a dollar. 83 means 10 dollars and 3 eighths.
  final int eighths;

  const PriceEighths(this.eighths);

  /// Builds a price from whole dollars plus a remainder in eighths.
  /// The remainder is not required to be under eight; the total is
  /// what is stored.
  PriceEighths.fromDollarsAndEighths(int dollars, int remainder)
      : eighths = dollars * 8 + remainder;

  /// The zero price. Standing note (Bug Sweep N-5, Dec 19, 2026):
  /// nothing in the Dart tree reads this constant today; it stands
  /// because the Swift specification carries it (PriceEighths.zero
  /// in PriceEighths.swift), and the port keeps the surface whole.
  static const PriceEighths zero = PriceEighths(0);

  // MARK: - Codable as a bare integer

  factory PriceEighths.fromJson(Object? json) =>
      PriceEighths(asInt(json, 'PriceEighths'));

  int toJson() => eighths;

  // MARK: - Display forms

  /// Whole dollars in the price: 83 eighths gives 10.
  int get wholeDollars => eighths ~/ 8;

  /// Eighths left over after the whole dollars: 83 eighths gives 3.
  /// (Swift's `%` is the truncated remainder; Dart's `remainder`
  /// matches it, where Dart's `%` would be Euclidean.)
  int get remainderEighths => eighths.remainder(8);

  /// The remainder as a reduced fraction of a dollar. Era quotation
  /// printed halves and quarters as such: 4 eighths displays as 1/2.
  /// Numerator 0 and denominator 1 for a whole-dollar price.
  ({int numerator, int denominator}) get reducedFraction {
    final remainder = remainderEighths;
    if (remainder == 0) return (numerator: 0, denominator: 1);
    final divisor = greatestCommonDivisor(remainder, 8);
    return (numerator: remainder ~/ divisor, denominator: 8 ~/ divisor);
  }

  /// The era display form, without a currency sign: "10 3/8" for 83
  /// eighths, "10 1/2" for 84, "10" for 80, "3/8" for 3.
  String get fractionString {
    final fraction = reducedFraction;
    if (fraction.numerator == 0) return '$wholeDollars';
    if (wholeDollars == 0) {
      return '${fraction.numerator}/${fraction.denominator}';
    }
    return '$wholeDollars ${fraction.numerator}/${fraction.denominator}';
  }

  /// The era display form with a dollar sign: "$10 3/8".
  String get displayString => '\$$fractionString';

  // MARK: - Conversion to cents

  /// The exact value of one share in half-cents: eighths times 25.
  /// One eighth is exactly 25 half-cents, so this figure is always
  /// exact, where a cents figure cannot be.
  int get centsTimesTwo => eighths * 25;

  /// The exact value of one share in cents when that value is a
  /// whole number of cents, and null when it is not. Only prices in
  /// whole quarters of a dollar convert exactly.
  int? get exactCents {
    final doubled = centsTimesTwo;
    return doubled.remainder(2) == 0 ? doubled ~/ 2 : null;
  }

  /// Builds a price from a cents figure when the figure is exactly
  /// representable in eighths (a multiple of 25 cents doubled, that
  /// is, any whole number of quarters of a dollar), else null.
  static PriceEighths? exactFromCents(int cents) {
    final scaled = cents * 8;
    if (scaled.remainder(100) != 0) return null;
    return PriceEighths(scaled ~/ 100);
  }

  /// The cash settlement, in cents, for a trade of the given number
  /// of shares at this price.
  ///
  /// SETTLEMENT ROUNDING RULE (implementation choice, documented in
  /// DATA-FORMAT.md Specification v2): the exact value of a trade
  /// can land on a half-cent, because one eighth is 12.5 cents. The
  /// settlement is computed on the whole transaction, never per
  /// share, and a half-cent rounds UP (round-half-up) to the next
  /// whole cent. One share at 1 eighth therefore settles at 13
  /// cents; ten shares at 10 3/8 settle at exactly 10375 cents.
  int settlementCents({required int shares}) {
    // Exact value in cents is eighths * shares * 25 / 2.
    final numerator = eighths * shares * 25;
    return roundHalfUpDivide(numerator, 2);
  }

  /// Integer division with round-half-up for non-negative values:
  /// a remainder of exactly half the divisor rounds up.
  static int roundHalfUpDivide(int numerator, int denominator) =>
      (2 * numerator + denominator) ~/ (2 * denominator);

  // MARK: - Conversion across price units

  /// Builds an eighths price from a count in another price unit
  /// (Century Ruling 5; Specification v9), when the conversion is
  /// exact, else null. Two sixteenths are exactly one eighth, so a
  /// sixteenths count converts when it is even; a cents count
  /// converts only at whole quarters of a dollar. A count that
  /// does not convert is carried in eighths of a cent until
  /// settlement (see PriceUnit), never rounded into eighths.
  static PriceEighths? exact({required int count, required PriceUnit unit}) {
    final converted =
        PriceUnit.convert(count, from: unit, to: PriceUnit.eighths);
    return converted == null ? null : PriceEighths(converted);
  }

  /// This price expressed as a count in the given unit, when the
  /// conversion is exact, else null. Every eighths price converts
  /// to sixteenths exactly (an eighth is two sixteenths); a price
  /// converts to cents only when it lands on a whole cent — 10 3/8
  /// is 1037.5 cents, which is carried in eighths of a cent, not
  /// rounded.
  int? exactCount({required PriceUnit unit}) =>
      PriceUnit.convert(eighths, from: PriceUnit.eighths, to: unit);

  static int greatestCommonDivisor(int a, int b) {
    var x = a;
    var y = b;
    while (y != 0) {
      final remainder = x.remainder(y);
      x = y;
      y = remainder;
    }
    return x;
  }

  // MARK: - Arithmetic and comparison

  @override
  int compareTo(PriceEighths other) => eighths.compareTo(other.eighths);

  PriceEighths operator +(PriceEighths other) =>
      PriceEighths(eighths + other.eighths);

  PriceEighths operator -(PriceEighths other) =>
      PriceEighths(eighths - other.eighths);

  bool operator <(PriceEighths other) => eighths < other.eighths;
  bool operator >(PriceEighths other) => eighths > other.eighths;
  bool operator <=(PriceEighths other) => eighths <= other.eighths;
  bool operator >=(PriceEighths other) => eighths >= other.eighths;

  /// The total price of the given number of shares, still in
  /// eighths. Converting a total to cash is [settlementCents].
  int times({required int shares}) => eighths * shares;

  @override
  bool operator ==(Object other) =>
      other is PriceEighths && other.eighths == eighths;

  @override
  int get hashCode => eighths.hashCode;

  @override
  String toString() => fractionString;
}
