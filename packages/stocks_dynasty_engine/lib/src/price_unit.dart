/// The quotation unit a pack's prices are counted in.
///
/// Century Ruling 5 (Dec 8, 2026; DATA-DECISIONS-2026-12-08-v21.md):
/// each era stores prices in the unit its exchange actually quoted.
/// The New York Stock Exchange quoted in eighths until June 24,
/// 1997, in sixteenths from that date, and in decimal cents from
/// January 29, 2001. A pack declares its unit in the pack-level
/// priceUnit field (Specification v9); a pack with no field reads
/// as eighths, so every pack written before Specification v9
/// decodes unchanged.
///
/// One pack carries one unit, and the unit must be the unit in
/// force for every date the pack prices: a span crossing a switch
/// date is split into two packs at the switch (DATA-FORMAT.md,
/// Price Units). The price fields of a point hold counts of the
/// pack's unit; their names (closeEighths and its companions) are
/// historical, from the era when every pack was an eighths pack.
///
/// Conversions between units are exact, through eighths of a
/// cent — the exact sub-cent unit of Post-Walk Ruling 7. One
/// eighth is 100 eighths of a cent, one sixteenth is 50, and one
/// cent is 8, so every unit count converts to eighths of a cent
/// with no rounding. Where a target-unit count would not be whole
/// (one sixteenth is half an eighth; one eighth is twelve and a
/// half cents), the value is carried in eighths of a cent until
/// settlement, never rounded at conversion. Cash settles in
/// cents: the exact eighths-of-a-cent total converts once per
/// transaction or payment, round-half-up — Post-Walk Ruling 2's
/// rule, stated for every unit. Cost basis is recorded in cents,
/// in the currency, never in units, so a holding crosses a unit
/// switch untouched.
///
/// Port of `PriceUnit.swift`; the Swift source is the
/// specification.
library;

import 'game_date.dart';
import 'json_codec.dart';
import 'price_eighths.dart';

enum PriceUnit {
  eighths('eighths'),
  sixteenths('sixteenths'),
  cents('cents');

  final String rawValue;
  const PriceUnit(this.rawValue);

  static PriceUnit fromJson(Object? json) {
    final raw = asString(json, 'PriceUnit');
    for (final value in PriceUnit.values) {
      if (value.rawValue == raw) return value;
    }
    throw FormatException('Unknown PriceUnit: $raw');
  }

  String toJson() => rawValue;

  /// Whole counts of this unit in one dollar: 8, 16, or 100.
  int get unitsPerDollar => switch (this) {
        PriceUnit.eighths => 8,
        PriceUnit.sixteenths => 16,
        PriceUnit.cents => 100,
      };

  /// Eighths of a cent in one count of this unit: 100 for an
  /// eighth (12.5 cents), 50 for a sixteenth (6.25 cents), 8 for
  /// a cent. One dollar is exactly 800 eighths of a cent in every
  /// unit, which is what makes conversion through this scale
  /// exact.
  int get eighthsOfCentPerUnit => 800 ~/ unitsPerDollar;

  /// The first date priced in sixteenths: the NYSE moved from
  /// eighths to sixteenths on June 24, 1997.
  static const GameDate sixteenthsStart =
      GameDate(year: 1997, month: 6, day: 24);

  /// The first date priced in decimal cents: NYSE decimalization
  /// completed on January 29, 2001.
  static const GameDate centsStart = GameDate(year: 2001, month: 1, day: 29);

  /// The unit in force for a price dated on the given date, under
  /// the pack rule of Specification v9 (the phase-in window of
  /// August 2000 to January 2001 is bounded by the completion
  /// date; a price actually quoted in cents inside the window
  /// belongs to a cents pack dated from its own trade date).
  static PriceUnit unitInForceOn(GameDate date) {
    if (date < sixteenthsStart) return PriceUnit.eighths;
    if (date < centsStart) return PriceUnit.sixteenths;
    return PriceUnit.cents;
  }

  /// True when this unit was the unit in force on the given date.
  bool isInForceOn(GameDate date) => PriceUnit.unitInForceOn(date) == this;

  // MARK: - Exact conversion through eighths of a cent

  /// The exact value of the given count of this unit, in eighths
  /// of a cent. Always exact: every unit is a whole multiple of
  /// the eighth of a cent.
  int eighthsOfCentForCount(int count) => count * eighthsOfCentPerUnit;

  /// The count of this unit worth the given eighths-of-a-cent
  /// value, when that count is whole, and null when it is not.
  /// A null result is not an error: the value is carried in
  /// eighths of a cent until settlement, in the discipline of
  /// Post-Walk Ruling 7. (Dart's `%` is Euclidean; for the
  /// non-negative values the game holds it matches Swift's
  /// truncated remainder.)
  int? countForEighthsOfCent(int value) {
    final perUnit = eighthsOfCentPerUnit;
    return value % perUnit == 0 ? value ~/ perUnit : null;
  }

  /// Converts a count from one unit to another, exactly, through
  /// eighths of a cent. Null when the result is not a whole count
  /// of the target unit — one sixteenth has no whole count in
  /// eighths, and one eighth has none in cents.
  static int? convert(int count,
          {required PriceUnit from, required PriceUnit to}) =>
      to.countForEighthsOfCent(from.eighthsOfCentForCount(count));

  // MARK: - Settlement at the cash boundary

  /// The cash settlement, in cents, for a trade of the given
  /// number of shares at the given count of this unit.
  ///
  /// The exact value is count times eighths-of-a-cent per unit
  /// times shares, in eighths of a cent; it converts to cents
  /// ONCE for the whole transaction, round-half-up, never per
  /// share (Post-Walk Ruling 2, stated for every unit by
  /// Specification v9). For eighths this is exactly
  /// PriceEighths.settlementCents: one share at 1 eighth settles
  /// at 13 cents, and ten shares at 10 3/8 at exactly 10375
  /// cents. One share at 1 sixteenth settles at 6 cents; three
  /// shares at 1 sixteenth settle at 19 cents in total.
  int settlementCentsFor({required int count, required int shares}) {
    final exactEighthsOfCent = eighthsOfCentForCount(count) * shares;
    return PriceEighths.roundHalfUpDivide(exactEighthsOfCent, 8);
  }
}
