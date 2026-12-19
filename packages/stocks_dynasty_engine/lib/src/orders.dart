/// Orders, fills, outcomes, and the era commission schedule.
///
/// Port of `Orders.swift`; the Swift source is the specification.
library;

import 'game_date.dart';
import 'json_codec.dart';
import 'price_eighths.dart';
import 'sorting.dart';

/// One price band of a commission schedule: the minimum
/// commission per 100 shares for a stock priced at or below the
/// band's ceiling.
///
/// Port of `CommissionBand` in Orders.swift, where the schedule
/// and its sources are documented in full: the researched NYSE
/// fixed minimums (Design Brief Decision 92), Charles M. Jones
/// (2002), Appendix A, as transcribed by the balance research
/// of Dec 8, 2026.
class CommissionBand {
  /// The highest price the band covers, in eighths of a dollar
  /// per share. Null: the band runs to any price.
  final int? maxPriceEighths;

  /// The band's fixed charge per 100 shares, in cents.
  final int fixedCents;

  /// The band's percent of the amount traded, in basis points
  /// (one percent is 100).
  final int percentBasisPoints;

  /// The grid the band's per-100 total is rounded DOWN to, in
  /// cents, where the schedule prescribes one. Zero: none.
  final int roundingDownCents;

  /// The least the band charges per 100 shares, in cents, where
  /// the schedule states one (the 1959 first band's $6.00
  /// minimum).
  final int? minimumCents;

  /// The most the band charges per 100 shares, in cents, where
  /// the schedule states one.
  final int? maximumCents;

  const CommissionBand({
    required this.maxPriceEighths,
    required this.fixedCents,
    required this.percentBasisPoints,
    this.roundingDownCents = 0,
    this.minimumCents,
    this.maximumCents,
  });

  factory CommissionBand.fromJson(Object? json) {
    final map = asObject(json, 'CommissionBand');
    return CommissionBand(
      maxPriceEighths: map['maxPriceEighths'] == null
          ? null
          : asInt(map['maxPriceEighths'], 'maxPriceEighths'),
      fixedCents: asInt(map['fixedCents'], 'fixedCents'),
      percentBasisPoints:
          asInt(map['percentBasisPoints'], 'percentBasisPoints'),
      // Parity note (Bug Sweep N-6, Dec 19, 2026): a missing
      // roundingDownCents defaults to zero here, where Swift's
      // synthesized Codable requires the key. Harmless in
      // direction, as on GameConfig.startDate: Dart accepts an
      // object Swift would reject, and Dart's encoder always
      // writes the key.
      roundingDownCents: map['roundingDownCents'] == null
          ? 0
          : asInt(map['roundingDownCents'], 'roundingDownCents'),
      minimumCents: map['minimumCents'] == null
          ? null
          : asInt(map['minimumCents'], 'minimumCents'),
      maximumCents: map['maximumCents'] == null
          ? null
          : asInt(map['maximumCents'], 'maximumCents'),
    );
  }

  Map<String, Object?> toJson() => {
        'fixedCents': fixedCents,
        if (maxPriceEighths != null) 'maxPriceEighths': maxPriceEighths,
        if (maximumCents != null) 'maximumCents': maximumCents,
        if (minimumCents != null) 'minimumCents': minimumCents,
        'percentBasisPoints': percentBasisPoints,
        'roundingDownCents': roundingDownCents,
      };

  /// The band's per-100-share commission for a stock priced at
  /// [priceEighths], as an exact rational over 8: the percent
  /// part for 100 shares is priceEighths × basisPoints / 8
  /// cents exactly (the amount for 100 shares is priceEighths
  /// × 1,250 cents, and a basis point is a ten-thousandth of
  /// it), so the numerator carries the whole figure with no
  /// rounding anywhere inside the band.
  int per100Numerator({required int priceEighths}) {
    var numerator = fixedCents * 8 + priceEighths * percentBasisPoints;
    final minimum = minimumCents;
    if (minimum != null && numerator < minimum * 8) {
      numerator = minimum * 8;
    }
    final maximum = maximumCents;
    if (maximum != null && numerator > maximum * 8) {
      numerator = maximum * 8;
    }
    if (roundingDownCents > 0) {
      final unit = 8 * roundingDownCents;
      numerator = (numerator ~/ unit) * unit;
    }
    return numerator;
  }

  @override
  bool operator ==(Object other) =>
      other is CommissionBand &&
      other.maxPriceEighths == maxPriceEighths &&
      other.fixedCents == fixedCents &&
      other.percentBasisPoints == percentBasisPoints &&
      other.roundingDownCents == roundingDownCents &&
      other.minimumCents == minimumCents &&
      other.maximumCents == maximumCents;

  @override
  int get hashCode => Object.hash(maxPriceEighths, fixedCents,
      percentBasisPoints, roundingDownCents, minimumCents, maximumCents);
}

/// One money-involved band of the 1972 schedule: the charge for
/// a multiple round-lot order whose amount falls at or below the
/// band's ceiling.
class CommissionMoneyBand {
  /// The highest amount the band covers, in cents. Null: the
  /// band runs to any amount.
  final int? maxAmountCents;

  /// The band's fixed charge for the order, in cents.
  final int fixedCents;

  /// The band's percent of the amount traded, in basis points.
  final int percentBasisPoints;

  const CommissionMoneyBand({
    required this.maxAmountCents,
    required this.fixedCents,
    required this.percentBasisPoints,
  });

  factory CommissionMoneyBand.fromJson(Object? json) {
    final map = asObject(json, 'CommissionMoneyBand');
    return CommissionMoneyBand(
      maxAmountCents: map['maxAmountCents'] == null
          ? null
          : asInt(map['maxAmountCents'], 'maxAmountCents'),
      fixedCents: asInt(map['fixedCents'], 'fixedCents'),
      percentBasisPoints:
          asInt(map['percentBasisPoints'], 'percentBasisPoints'),
    );
  }

  Map<String, Object?> toJson() => {
        'fixedCents': fixedCents,
        if (maxAmountCents != null) 'maxAmountCents': maxAmountCents,
        'percentBasisPoints': percentBasisPoints,
      };

  @override
  bool operator ==(Object other) =>
      other is CommissionMoneyBand &&
      other.maxAmountCents == maxAmountCents &&
      other.fixedCents == fixedCents &&
      other.percentBasisPoints == percentBasisPoints;

  @override
  int get hashCode =>
      Object.hash(maxAmountCents, fixedCents, percentBasisPoints);
}

/// One dated revision of the fixed schedule: the bands in force
/// from its morning until the next revision's.
class CommissionRevision {
  /// The morning the revision took effect.
  final GameDate effectiveFrom;

  /// The price bands, in ascending order of ceiling, the last
  /// open. Before December 5, 1968 they price the whole order;
  /// from that date they price its first 1,000 shares.
  final List<CommissionBand> bands;

  /// The per-100 bands for shares beyond the first 1,000, from
  /// December 5, 1968. Null: the schedule is linear, with no
  /// volume discount, and [bands] prices every share.
  final List<CommissionBand>? excessBands;

  /// The most one order may be charged, in cents, where the
  /// revision states one (December 5, 1968: $100,000).
  final int? orderCapCents;

  /// The money-involved bands for multiple round-lot orders,
  /// from March 24, 1972. Null before that date.
  final List<CommissionMoneyBand>? moneyBands;

  /// The fee per round lot for the first through tenth lots on
  /// the money basis, in cents, each lot capped at the
  /// 100-share minimum. Zero where no money basis stands.
  final int lotFeeFirstCents;

  /// The fee per round lot from the eleventh lot on.
  final int lotFeeLaterCents;

  /// The percentage the revision raises minimums on orders of
  /// $5,000 or less (September 25, 1973: 10). Zero: no uplift.
  final int upliftPercentTo5000;

  /// The percentage the revision raises minimums on orders
  /// over $5,000 (September 25, 1973: 15).
  final int upliftPercentOver5000;

  /// A further percentage on orders over $5,000, on top of the
  /// uplift (November 19, 1974: 8).
  final int extraPercentOver5000;

  /// The revision in words, with its source.
  final String note;

  const CommissionRevision({
    required this.effectiveFrom,
    required this.bands,
    this.excessBands,
    this.orderCapCents,
    this.moneyBands,
    this.lotFeeFirstCents = 0,
    this.lotFeeLaterCents = 0,
    this.upliftPercentTo5000 = 0,
    this.upliftPercentOver5000 = 0,
    this.extraPercentOver5000 = 0,
    required this.note,
  });

  factory CommissionRevision.fromJson(Object? json) {
    final map = asObject(json, 'CommissionRevision');
    return CommissionRevision(
      effectiveFrom: GameDate.fromJson(map['effectiveFrom']),
      bands: [
        for (final band in asArray(map['bands'], 'bands'))
          CommissionBand.fromJson(band)
      ],
      excessBands: map['excessBands'] == null
          ? null
          : [
              for (final band in asArray(map['excessBands'], 'excessBands'))
                CommissionBand.fromJson(band)
            ],
      orderCapCents: map['orderCapCents'] == null
          ? null
          : asInt(map['orderCapCents'], 'orderCapCents'),
      moneyBands: map['moneyBands'] == null
          ? null
          : [
              for (final band in asArray(map['moneyBands'], 'moneyBands'))
                CommissionMoneyBand.fromJson(band)
            ],
      // Parity note (Bug Sweep N-6, Dec 19, 2026): the five
      // figures below default to zero when their keys are absent,
      // where Swift's synthesized Codable requires the keys.
      // Harmless in direction, as on GameConfig.startDate: Dart
      // accepts an object Swift would reject, and Dart's encoder
      // always writes the keys.
      lotFeeFirstCents: map['lotFeeFirstCents'] == null
          ? 0
          : asInt(map['lotFeeFirstCents'], 'lotFeeFirstCents'),
      lotFeeLaterCents: map['lotFeeLaterCents'] == null
          ? 0
          : asInt(map['lotFeeLaterCents'], 'lotFeeLaterCents'),
      upliftPercentTo5000: map['upliftPercentTo5000'] == null
          ? 0
          : asInt(map['upliftPercentTo5000'], 'upliftPercentTo5000'),
      upliftPercentOver5000: map['upliftPercentOver5000'] == null
          ? 0
          : asInt(map['upliftPercentOver5000'], 'upliftPercentOver5000'),
      extraPercentOver5000: map['extraPercentOver5000'] == null
          ? 0
          : asInt(map['extraPercentOver5000'], 'extraPercentOver5000'),
      note: asString(map['note'], 'note'),
    );
  }

  Map<String, Object?> toJson() => {
        'bands': [for (final band in bands) band.toJson()],
        'effectiveFrom': effectiveFrom.toJson(),
        if (excessBands != null)
          'excessBands': [for (final band in excessBands!) band.toJson()],
        'extraPercentOver5000': extraPercentOver5000,
        'lotFeeFirstCents': lotFeeFirstCents,
        'lotFeeLaterCents': lotFeeLaterCents,
        if (moneyBands != null)
          'moneyBands': [for (final band in moneyBands!) band.toJson()],
        'note': note,
        if (orderCapCents != null) 'orderCapCents': orderCapCents,
        'upliftPercentOver5000': upliftPercentOver5000,
        'upliftPercentTo5000': upliftPercentTo5000,
      };

  /// The band a price falls in: the first whose ceiling the
  /// price does not pass.
  CommissionBand bandForPrice(int priceEighths, List<CommissionBand> bands) {
    for (final band in bands) {
      final ceiling = band.maxPriceEighths;
      if (ceiling == null || priceEighths <= ceiling) {
        return band;
      }
    }
    return bands[bands.length - 1];
  }

  /// The commission for one order, in cents, under this
  /// revision: the exact rational total, the revision's cap
  /// and uplifts applied, rounded half-up to the cent once.
  int commissionCents({required int priceEighths, required int shares}) {
    if (shares <= 0) {
      return 0;
    }
    // The order's amount in eighths-of-a-dollar terms: the
    // amount in dollars is this over 8, so $5,000 stands at
    // 40,000 — the uplift boundary the 1973 revision draws.
    final amountEighths = priceEighths * shares;
    int numerator;
    int denominator;
    final money = moneyBands;
    if (money != null && shares > 100 && shares % 100 == 0) {
      // The money basis (March 24, 1972): a multiple round-lot
      // order is charged on its amount, plus a fee per round
      // lot capped at the 100-share minimum. The amount in
      // cents is amountEighths × 25 / 2, so the percent part is
      // amountEighths × basisPoints / 800 cents exactly; the
      // total runs over 800.
      final moneyBand = moneyBandForAmount(amountEighths, money);
      numerator = moneyBand.fixedCents * 800 +
          amountEighths * moneyBand.percentBasisPoints;
      denominator = 800;
      final per100 =
          bandForPrice(priceEighths, bands).per100Numerator(priceEighths: priceEighths);
      final lots = shares ~/ 100;
      final firstLots = lots < 10 ? lots : 10;
      final laterLots = lots - firstLots;
      numerator += firstLots *
          (lotFeeFirstCents * 800 < per100 * 100
              ? lotFeeFirstCents * 800
              : per100 * 100);
      numerator += laterLots *
          (lotFeeLaterCents * 800 < per100 * 100
              ? lotFeeLaterCents * 800
              : per100 * 100);
    } else {
      // The price basis: the per-100 figure (over 8) scaled by
      // the shares it covers over 100 — the whole order before
      // the volume discount, the first 1,000 shares under it,
      // with the shares beyond at the excess bands. The total
      // runs over 800.
      denominator = 800;
      final excess = excessBands;
      final firstShares =
          excess == null ? shares : (shares < 1000 ? shares : 1000);
      numerator = bandForPrice(priceEighths, bands)
              .per100Numerator(priceEighths: priceEighths) *
          firstShares;
      if (excess != null && shares > firstShares) {
        numerator += bandForPrice(priceEighths, excess)
                .per100Numerator(priceEighths: priceEighths) *
            (shares - firstShares);
      }
    }
    final cap = orderCapCents;
    if (cap != null && numerator > cap * denominator) {
      numerator = cap * denominator;
    }
    if (amountEighths <= 40000) {
      if (upliftPercentTo5000 > 0) {
        numerator *= 100 + upliftPercentTo5000;
        denominator *= 100;
      }
    } else {
      if (upliftPercentOver5000 > 0) {
        numerator *= 100 + upliftPercentOver5000;
        denominator *= 100;
      }
      if (extraPercentOver5000 > 0) {
        numerator *= 100 + extraPercentOver5000;
        denominator *= 100;
      }
    }
    // Rounded half-up to the cent, once per order.
    return (numerator + denominator ~/ 2) ~/ denominator;
  }

  /// The money band an amount falls in: the first whose
  /// ceiling the amount does not pass. The amount in cents is
  /// amountEighths × 25 / 2 exactly, so the comparison runs
  /// doubled to stay in integers.
  CommissionMoneyBand moneyBandForAmount(
      int amountEighths, List<CommissionMoneyBand> bands) {
    for (final band in bands) {
      final ceiling = band.maxAmountCents;
      if (ceiling == null || amountEighths * 25 <= ceiling * 2) {
        return band;
      }
    }
    return bands[bands.length - 1];
  }

  @override
  bool operator ==(Object other) =>
      other is CommissionRevision &&
      other.effectiveFrom == effectiveFrom &&
      listEquals(other.bands, bands) &&
      listEquals(other.excessBands ?? const [], excessBands ?? const []) &&
      other.orderCapCents == orderCapCents &&
      listEquals(other.moneyBands ?? const [], moneyBands ?? const []) &&
      other.lotFeeFirstCents == lotFeeFirstCents &&
      other.lotFeeLaterCents == lotFeeLaterCents &&
      other.upliftPercentTo5000 == upliftPercentTo5000 &&
      other.upliftPercentOver5000 == upliftPercentOver5000 &&
      other.extraPercentOver5000 == extraPercentOver5000 &&
      other.note == note;

  @override
  int get hashCode => Object.hash(
        effectiveFrom,
        Object.hashAll(bands),
        Object.hashAll(excessBands ?? const []),
        orderCapCents,
        Object.hashAll(moneyBands ?? const []),
        lotFeeFirstCents,
        lotFeeLaterCents,
        upliftPercentTo5000,
        upliftPercentOver5000,
        extraPercentOver5000,
        note,
      );
}

/// The commission schedule across the century: the dated
/// revisions of the NYSE fixed minimums, and the firm's rate
/// card standing on the last of them from May Day 1975.
class CommissionSchedule {
  final List<CommissionRevision> revisions;

  CommissionSchedule({required List<CommissionRevision> revisions})
      : revisions = List.unmodifiable(stableSorted(revisions,
            (a, b) => a.effectiveFrom.compareTo(b.effectiveFrom)));

  factory CommissionSchedule.fromJson(Object? json) {
    final map = asObject(json, 'CommissionSchedule');
    return CommissionSchedule(
      revisions: [
        for (final revision in asArray(map['revisions'], 'revisions'))
          CommissionRevision.fromJson(revision)
      ],
    );
  }

  Map<String, Object?> toJson() => {
        'revisions': [for (final revision in revisions) revision.toJson()],
      };

  /// The revision in force on a date: the latest whose morning
  /// is not after the date. Dates before the first revision use
  /// the first.
  CommissionRevision? revisionOn(GameDate date) {
    CommissionRevision? result;
    for (final revision in revisions) {
      if (revision.effectiveFrom <= date) {
        result = revision;
      }
    }
    return result ?? (revisions.isEmpty ? null : revisions.first);
  }

  /// The commission on one order, in cents, under the revision
  /// in force on the date.
  int commissionCentsOn(GameDate date,
      {required PriceEighths priceEighths, required int shares}) {
    final revision = revisionOn(date);
    if (revision == null) {
      return 0;
    }
    return revision.commissionCents(
        priceEighths: priceEighths.eighths, shares: shares);
  }

  /// The researched schedule: Jones (2002), Appendix A, as
  /// transcribed by the balance research of Dec 8, 2026. Band
  /// ceilings are in eighths of a dollar per share; fixed
  /// charges and caps are in cents. The Swift source carries
  /// the full documentation.
  static CommissionSchedule get nyseFixed {
    // The 1959 bands, which the December 5, 1968 revision
    // carries forward for an order's first 1,000 shares.
    const bands1959 = <CommissionBand>[
      CommissionBand(
          maxPriceEighths: 32,
          fixedCents: 300,
          percentBasisPoints: 200,
          minimumCents: 600),
      CommissionBand(
          maxPriceEighths: 192, fixedCents: 700, percentBasisPoints: 100),
      CommissionBand(
          maxPriceEighths: 400, fixedCents: 1900, percentBasisPoints: 50),
      CommissionBand(
          maxPriceEighths: null,
          fixedCents: 3900,
          percentBasisPoints: 10,
          maximumCents: 7500),
    ];
    // The December 5, 1968 excess bands, which the April 6,
    // 1970 revision carries forward unchanged.
    const excessBands1968 = <CommissionBand>[
      CommissionBand(
          maxPriceEighths: 224, fixedCents: 400, percentBasisPoints: 50),
      CommissionBand(
          maxPriceEighths: 240, fixedCents: 1800, percentBasisPoints: 0),
      CommissionBand(
          maxPriceEighths: 720, fixedCents: 300, percentBasisPoints: 50),
      CommissionBand(
          maxPriceEighths: null, fixedCents: 3900, percentBasisPoints: 10),
    ];
    // The March 24, 1972 price bands and money bands, which
    // the two uplift revisions and the firm's rate card all
    // stand on.
    const bands1972 = <CommissionBand>[
      CommissionBand(
          maxPriceEighths: 64, fixedCents: 640, percentBasisPoints: 200),
      CommissionBand(
          maxPriceEighths: 200, fixedCents: 1200, percentBasisPoints: 130),
      CommissionBand(
          maxPriceEighths: null,
          fixedCents: 2200,
          percentBasisPoints: 90,
          maximumCents: 6500),
    ];
    const moneyBands1972 = <CommissionMoneyBand>[
      CommissionMoneyBand(
          maxAmountCents: 250000, fixedCents: 1200, percentBasisPoints: 130),
      CommissionMoneyBand(
          maxAmountCents: 2000000, fixedCents: 2200, percentBasisPoints: 90),
      CommissionMoneyBand(
          maxAmountCents: 3000000, fixedCents: 8200, percentBasisPoints: 60),
      CommissionMoneyBand(
          maxAmountCents: 30000000,
          fixedCents: 14200,
          percentBasisPoints: 40),
      // The portion of an order over $300,000 stood negotiable
      // from April 24, 1972; the card extends the last stated
      // band over it.
      CommissionMoneyBand(
          maxAmountCents: null, fixedCents: 14200, percentBasisPoints: 40),
    ];
    return CommissionSchedule(revisions: <CommissionRevision>[
      CommissionRevision(
        effectiveFrom: const GameDate(year: 1902, month: 1, day: 1),
        bands: const <CommissionBand>[
          CommissionBand(
              maxPriceEighths: 79, fixedCents: 625, percentBasisPoints: 0),
          CommissionBand(
              maxPriceEighths: null, fixedCents: 1250, percentBasisPoints: 0),
        ],
        note:
            'The pre-war form, held through the war years: \$6.25 per 100 shares under \$10, \$12.50 at \$10 and over. Jones (2002), Appendix A.',
      ),
      CommissionRevision(
        effectiveFrom: const GameDate(year: 1919, month: 5, day: 8),
        bands: const <CommissionBand>[
          CommissionBand(
              maxPriceEighths: 79, fixedCents: 750, percentBasisPoints: 0),
          CommissionBand(
              maxPriceEighths: 999, fixedCents: 1500, percentBasisPoints: 0),
          CommissionBand(
              maxPriceEighths: null, fixedCents: 2000, percentBasisPoints: 0),
        ],
        note:
            'May 8, 1919: \$7.50 under \$10, \$15.00 to \$124.875, \$20.00 at \$125 and over. Jones (2002), Appendix A.',
      ),
      CommissionRevision(
        effectiveFrom: const GameDate(year: 1924, month: 10, day: 30),
        bands: const <CommissionBand>[
          CommissionBand(
              maxPriceEighths: 79, fixedCents: 750, percentBasisPoints: 0),
          CommissionBand(
              maxPriceEighths: 799,
              fixedCents: 1250,
              percentBasisPoints: 10,
              roundingDownCents: 250),
          CommissionBand(
              maxPriceEighths: 1599, fixedCents: 2500, percentBasisPoints: 0),
          CommissionBand(
              maxPriceEighths: null,
              fixedCents: 1000,
              percentBasisPoints: 10,
              roundingDownCents: 500),
        ],
        note:
            'October 30, 1924, the schedule in force in 1926: \$7.50 flat under \$10; \$12.50 plus 0.1 percent, rounded down to the nearest \$2.50, from \$10 to \$99.875; \$25.00 flat to \$199.875; \$10.00 plus 0.1 percent, rounded down to the nearest \$5.00, at \$200 and over. Jones (2002), Appendix A.',
      ),
      CommissionRevision(
        effectiveFrom: const GameDate(year: 1938, month: 1, day: 3),
        bands: const <CommissionBand>[
          CommissionBand(
              maxPriceEighths: 80, fixedCents: 400, percentBasisPoints: 100),
          CommissionBand(
              maxPriceEighths: null,
              fixedCents: 1300,
              percentBasisPoints: 10,
              roundingDownCents: 100),
        ],
        note:
            'January 3, 1938: \$4.00 plus 1 percent to \$10; \$13.00 plus 0.1 percent, rounded down to the nearest \$1.00, over \$10. Jones (2002), Appendix A.',
      ),
      CommissionRevision(
        effectiveFrom: const GameDate(year: 1942, month: 3, day: 16),
        bands: const <CommissionBand>[
          CommissionBand(
              maxPriceEighths: 80, fixedCents: 500, percentBasisPoints: 100),
          CommissionBand(
              maxPriceEighths: 720,
              fixedCents: 1275,
              percentBasisPoints: 25,
              roundingDownCents: 25),
          CommissionBand(
              maxPriceEighths: null, fixedCents: 3500, percentBasisPoints: 0),
        ],
        note:
            'March 16, 1942, the wartime revision: \$5.00 plus 1 percent to \$10; \$12.75 plus 0.25 percent, rounded down to the nearest \$0.25, to \$90; \$35.00 flat over \$90. Jones (2002), Appendix A.',
      ),
      CommissionRevision(
        effectiveFrom: const GameDate(year: 1947, month: 11, day: 3),
        bands: const <CommissionBand>[
          CommissionBand(
              maxPriceEighths: 80, fixedCents: 500, percentBasisPoints: 100),
          CommissionBand(
              maxPriceEighths: 320, fixedCents: 1000, percentBasisPoints: 50),
          CommissionBand(
              maxPriceEighths: null,
              fixedCents: 2600,
              percentBasisPoints: 10,
              maximumCents: 5000),
        ],
        note:
            'November 3, 1947: \$5.00 plus 1 percent to \$10; \$10.00 plus 0.5 percent to \$40; \$26.00 plus 0.1 percent over \$40, maximum \$50.00. Jones (2002), Appendix A.',
      ),
      CommissionRevision(
        effectiveFrom: const GameDate(year: 1953, month: 11, day: 9),
        bands: const <CommissionBand>[
          CommissionBand(
              maxPriceEighths: 160, fixedCents: 500, percentBasisPoints: 100),
          CommissionBand(
              maxPriceEighths: 400, fixedCents: 1500, percentBasisPoints: 50),
          CommissionBand(
              maxPriceEighths: null,
              fixedCents: 3500,
              percentBasisPoints: 10,
              maximumCents: 5000),
        ],
        note:
            'November 9, 1953: \$5.00 plus 1 percent to \$20; \$15.00 plus 0.5 percent to \$50; \$35.00 plus 0.1 percent over \$50, maximum \$50.00. Jones (2002), Appendix A.',
      ),
      CommissionRevision(
        effectiveFrom: const GameDate(year: 1958, month: 5, day: 1),
        bands: const <CommissionBand>[
          CommissionBand(
              maxPriceEighths: 32, fixedCents: 400, percentBasisPoints: 200),
          CommissionBand(
              maxPriceEighths: 176, fixedCents: 800, percentBasisPoints: 100),
          CommissionBand(
              maxPriceEighths: 400, fixedCents: 1900, percentBasisPoints: 50),
          CommissionBand(
              maxPriceEighths: null,
              fixedCents: 3900,
              percentBasisPoints: 10,
              maximumCents: 7500),
        ],
        note:
            'May 1, 1958: \$4.00 plus 2 percent to \$4; \$8.00 plus 1 percent to \$22; \$19.00 plus 0.5 percent to \$50; \$39.00 plus 0.1 percent over \$50, maximum \$75.00. Jones (2002), Appendix A.',
      ),
      CommissionRevision(
        effectiveFrom: const GameDate(year: 1959, month: 3, day: 30),
        bands: bands1959,
        note:
            'March 30, 1959: \$3.00 plus 2 percent, \$6.00 minimum, to \$4; \$7.00 plus 1 percent to \$24; \$19.00 plus 0.5 percent to \$50; \$39.00 plus 0.1 percent over \$50, maximum \$75.00. Jones (2002), Appendix A and main text.',
      ),
      CommissionRevision(
        effectiveFrom: const GameDate(year: 1968, month: 12, day: 5),
        bands: bands1959,
        excessBands: excessBands1968,
        orderCapCents: 10000000,
        note:
            'December 5, 1968, the volume discount: the first 1,000 shares pay the 1959 schedule; shares beyond pay the excess bands; one order never pays over \$100,000. Jones (2002), Appendix A.',
      ),
      CommissionRevision(
        effectiveFrom: const GameDate(year: 1970, month: 4, day: 6),
        bands: const <CommissionBand>[
          CommissionBand(
              maxPriceEighths: 32, fixedCents: 450, percentBasisPoints: 300),
          CommissionBand(
              maxPriceEighths: 184, fixedCents: 1050, percentBasisPoints: 150),
          CommissionBand(
              maxPriceEighths: 192, fixedCents: 2200, percentBasisPoints: 100),
          CommissionBand(
              maxPriceEighths: 400, fixedCents: 3400, percentBasisPoints: 50),
          CommissionBand(
              maxPriceEighths: null,
              fixedCents: 5400,
              percentBasisPoints: 10,
              maximumCents: 7500),
        ],
        excessBands: excessBands1968,
        note:
            'April 6, 1970, the surcharge era: the first 1,000 shares pay the surcharged bands; shares beyond pay the December 1968 excess schedule. Jones (2002), Appendix A.',
      ),
      CommissionRevision(
        effectiveFrom: const GameDate(year: 1972, month: 3, day: 24),
        bands: bands1972,
        moneyBands: moneyBands1972,
        lotFeeFirstCents: 600,
        lotFeeLaterCents: 400,
        note:
            'March 24, 1972: a 100-share order pays the price bands (\$6.40 plus 2 percent to \$8; \$12.00 plus 1.3 percent to \$25; \$22.00 plus 0.9 percent over \$25, maximum \$65.00); a multiple round-lot order pays by money involved, plus \$6.00 per round lot for the first through tenth lots and \$4.00 beyond, each lot capped at the 100-share minimum. Jones (2002), Appendix A.',
      ),
      CommissionRevision(
        effectiveFrom: const GameDate(year: 1973, month: 9, day: 25),
        bands: bands1972,
        moneyBands: moneyBands1972,
        lotFeeFirstCents: 600,
        lotFeeLaterCents: 400,
        upliftPercentTo5000: 10,
        upliftPercentOver5000: 15,
        note:
            'September 25, 1973: the March 1972 minimums rose 10 percent on orders up to \$5,000 and 15 percent on orders of \$5,000.01 to \$300,000. Jones (2002), Appendix A.',
      ),
      CommissionRevision(
        effectiveFrom: const GameDate(year: 1974, month: 11, day: 19),
        bands: bands1972,
        moneyBands: moneyBands1972,
        lotFeeFirstCents: 600,
        lotFeeLaterCents: 400,
        upliftPercentTo5000: 10,
        upliftPercentOver5000: 15,
        extraPercentOver5000: 8,
        note:
            'November 19, 1974: the September 1973 minimums rose an additional 8 percent on orders over \$5,000. The last fixed minimums. Jones (2002), Appendix A.',
      ),
      CommissionRevision(
        effectiveFrom: const GameDate(year: 1975, month: 5, day: 1),
        bands: bands1972,
        moneyBands: moneyBands1972,
        lotFeeFirstCents: 600,
        lotFeeLaterCents: 400,
        upliftPercentTo5000: 10,
        upliftPercentOver5000: 15,
        extraPercentOver5000: 8,
        note:
            'May 1, 1975: fixed minimums end for public orders under SEC Rule 19b-3, and rates are negotiated (Decision 92). The November 19, 1974 form stands as the firm\'s rate card — the reference card the era\'s own participants priced from, per the balance research, Section 1.9 — and the negotiated rate itself stands in the app layer (Decision 133): the house sets its rate against this schedule as its measure, inside the documented range, and every commission the house charges reads that standing there.',
      ),
    ]);
  }

  @override
  bool operator ==(Object other) =>
      other is CommissionSchedule && listEquals(other.revisions, revisions);

  @override
  int get hashCode => Object.hashAll(revisions);
}

enum OrderSide {
  buy('buy'),
  sell('sell');

  final String rawValue;
  const OrderSide(this.rawValue);

  static OrderSide fromJson(Object? json) {
    final raw = asString(json, 'OrderSide');
    for (final value in OrderSide.values) {
      if (value.rawValue == raw) return value;
    }
    throw FormatException('Unknown OrderSide: \$raw');
  }

  String toJson() => rawValue;
}

/// A market order. Limit orders, margin, and short selling arrive in
/// later lines under the historical unlock rules of the design brief.
class Order {
  final OrderSide side;
  final String companyID;
  final int shares;

  const Order({required this.side, required this.companyID, required this.shares});

  factory Order.fromJson(Object? json) {
    final map = asObject(json, 'Order');
    return Order(
      side: OrderSide.fromJson(map['side']),
      companyID: asString(map['companyID'], 'companyID'),
      shares: asInt(map['shares'], 'shares'),
    );
  }

  Map<String, Object?> toJson() => {
        'companyID': companyID,
        'shares': shares,
        'side': side.toJson(),
      };

  @override
  bool operator ==(Object other) =>
      other is Order &&
      other.side == side &&
      other.companyID == companyID &&
      other.shares == shares;

  @override
  int get hashCode => Object.hash(side, companyID, shares);
}

/// Why an order did not execute.
enum OrderRejection {
  unknownCompany('unknownCompany'),
  notTradableOnDate('notTradableOnDate'),
  noVisiblePrice('noVisiblePrice'),
  nonPositiveShares('nonPositiveShares'),
  insufficientCash('insufficientCash'),
  insufficientShares('insufficientShares');

  final String rawValue;
  const OrderRejection(this.rawValue);

  static OrderRejection fromJson(Object? json) {
    final raw = asString(json, 'OrderRejection');
    for (final value in OrderRejection.values) {
      if (value.rawValue == raw) return value;
    }
    throw FormatException('Unknown OrderRejection: \$raw');
  }

  String toJson() => rawValue;
}

/// The outcome of one executed order.
class OrderFill {
  final Order order;

  /// The quoted price the order filled at, in eighths of a dollar
  /// per share — the price a broker of the era would have quoted.
  final PriceEighths pricePerShare;

  /// Cash value of the shares traded, in cents, settled under the
  /// round-half-up rule on PriceEighths.settlementCents.
  final int tradeValueCents;
  final int commissionCents;

  /// Cash change for the account, in cents. Negative for a buy.
  final int cashDeltaCents;

  /// Realized gain for a sale, in cents. Zero for a buy.
  final int realizedGainCents;

  const OrderFill({
    required this.order,
    required this.pricePerShare,
    required this.tradeValueCents,
    required this.commissionCents,
    required this.cashDeltaCents,
    required this.realizedGainCents,
  });

  factory OrderFill.fromJson(Object? json) {
    final map = asObject(json, 'OrderFill');
    return OrderFill(
      order: Order.fromJson(map['order']),
      pricePerShare: PriceEighths.fromJson(map['pricePerShare']),
      tradeValueCents: asInt(map['tradeValueCents'], 'tradeValueCents'),
      commissionCents: asInt(map['commissionCents'], 'commissionCents'),
      cashDeltaCents: asInt(map['cashDeltaCents'], 'cashDeltaCents'),
      realizedGainCents: asInt(map['realizedGainCents'], 'realizedGainCents'),
    );
  }

  Map<String, Object?> toJson() => {
        'cashDeltaCents': cashDeltaCents,
        'commissionCents': commissionCents,
        'order': order.toJson(),
        'pricePerShare': pricePerShare.toJson(),
        'realizedGainCents': realizedGainCents,
        'tradeValueCents': tradeValueCents,
      };

  @override
  bool operator ==(Object other) =>
      other is OrderFill &&
      other.order == order &&
      other.pricePerShare == pricePerShare &&
      other.tradeValueCents == tradeValueCents &&
      other.commissionCents == commissionCents &&
      other.cashDeltaCents == cashDeltaCents &&
      other.realizedGainCents == realizedGainCents;

  @override
  int get hashCode => Object.hash(order, pricePerShare, tradeValueCents,
      commissionCents, cashDeltaCents, realizedGainCents);
}

/// The outcome of executing one order: filled, or rejected with a
/// reason. (Swift's `OrderOutcome` is an enum with associated values;
/// it is a sealed class here so pattern matching reads the same way.)
sealed class OrderOutcome {
  const OrderOutcome();

  /// The JSON form used by the golden files. Swift's OrderOutcome is
  /// not Codable, so this shape is the port's own, defined here for
  /// the golden replay: `{"filled": {...}}` or
  /// `{"rejected": "insufficientCash"}`.
  Map<String, Object?> toJson();

  static OrderOutcome fromJson(Object? json) {
    final map = asObject(json, 'OrderOutcome');
    if (map.containsKey('filled')) {
      return OrderFilled(OrderFill.fromJson(map['filled']));
    }
    if (map.containsKey('rejected')) {
      return OrderRejected(OrderRejection.fromJson(map['rejected']));
    }
    throw const FormatException('OrderOutcome carries neither fill nor rejection');
  }
}

final class OrderFilled extends OrderOutcome {
  final OrderFill fill;
  const OrderFilled(this.fill);

  @override
  Map<String, Object?> toJson() => {'filled': fill.toJson()};

  @override
  bool operator ==(Object other) => other is OrderFilled && other.fill == fill;

  @override
  int get hashCode => fill.hashCode;
}

final class OrderRejected extends OrderOutcome {
  final OrderRejection rejection;
  const OrderRejected(this.rejection);

  @override
  Map<String, Object?> toJson() => {'rejected': rejection.toJson()};

  @override
  bool operator ==(Object other) =>
      other is OrderRejected && other.rejection == rejection;

  @override
  int get hashCode => rejection.hashCode;
}
