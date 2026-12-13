// Stocks Dynasty — the Era 1 venture catalog: the Venture
// Desk's data (0.5.x, the Firm Ventures line).
//
// The catalog research stands in ERA1-VENTURE-CATALOG-2026-
// 12-12-v2.md: 24 records carrying 28 offerings, dated
// October 1926 through 1936, each carrying the standing of
// its offer and of its outcome — DOCUMENTED or CONSTRUCTION
// — and this file carries those standings in the data
// itself, record by record, exactly as the research carries
// them. Gregory's three rulings of Dec 12, 2026 stand in
// the data as ruled: R-1, participations in the great
// syndicates at the $5,000 standard ticket through the
// selling group (E1-18 conformed); R-2, the famous names'
// split as drawn (the trading corporation and the leveraged
// trust stripped, Kreuger and the Lehman Corporation named);
// R-3, the holdings open at December 1936 — Peru, the
// German city loan, the Young Loan — closing the era at
// their December 1936 marks, their resolution carried into
// Era 2's book.
//
// The desk's mechanics stand on the brief: offers arrive on
// their real dates as dated circulars (Decision 73); the
// ticket is fixed — the allotted participation and the role
// conferred come from the record, and the player's decision
// is take it or pass (Decision 75); outcomes resolve staged
// on the record's real dates — fees at closing, interim
// marks and events as they happened, the final outcome at
// its date (Decision 76); offers are written in the era's
// own feelings, with no hindsight in either direction
// (Decisions 50 and 52), and each circular carries its
// citation in the one format (Decisions 56 and 63).
//
// Figures: issue sizes, prices, and dates in a DOCUMENTED
// record are the record's own. Allotments are the research's
// Tuning Register figures (T-3's standard $5,000 ticket,
// T-4's $7,500 on Peru and RKO), scaled to a small house as
// the register states. Fee amounts are the desk build's
// tuning on the register's documented anchors (T-5): the
// Kreuger American lead's gross of about 1.4 percent, the
// Young Loan's 4.75 percent discount before the selling
// group's share, the Commission's flotation study — a
// participant's concession a fraction of the gross, by
// instrument: about 1 percent on bonds, more on stock
// underwritings, the trough's width on E1-21 (T-7), the
// regulated thinness on E1-22 and E1-23 (T-8). Stage values
// on documented paths are computed from the record's own
// figures (the trading corporation's $104 to $222.50 to
// $40.94 to $1.75; the leveraged trust's $17.50 to $36 to
// fifty cents; the Lehman Corporation's $104 to $134.34 with
// $19.35 of dividends); on construction paths they follow
// the documented class the research names. The four standing
// holdings of E1-02 carry the approved drawing's fixtures
// (T-2) and construction paths in their classes' shapes.

import 'package:stocks_dynasty_engine/stocks_dynasty_engine.dart';

import 'variation.dart';

/// The kind of one venture stage (Decision 76): the fees at
/// the closing, a mark or event between, the final outcome.
enum VentureStageKind {
  /// The underwriting fees, paid when the deal closes. Once
  /// landed, the holding's standing reads Fees Settled.
  feesAtClosing('Fees at Closing'),

  /// A revaluation or an event on its real date, between the
  /// closing and the end.
  interimMark('Interim Mark'),

  /// The venture closes and settles its last value.
  finalOutcome('Final Outcome');

  const VentureStageKind(this.label);

  /// The stage's name, as the desk's ledger states it.
  final String label;
}

/// One stage of one venture record: its kind, its real date,
/// the holding's standing value after it lands, the fee it
/// pays where it is a fees stage, and its statement — the
/// dated news of the landing, in the era's voice, with no
/// hindsight the date had not earned.
class VentureStage {
  const VentureStage({
    required this.kind,
    required this.date,
    required this.valueAfterCents,
    this.feeCents = 0,
    this.note = '',
  });

  final VentureStageKind kind;

  /// The stage's real date: the stage lands on the first
  /// morning the clock stands on or past it.
  final GameDate date;

  /// The holding's standing value after this stage, in cents.
  final int valueAfterCents;

  /// The fee this stage pays into firm cash, in cents: the
  /// fees stage's own figure, zero on marks and outcomes —
  /// an outcome pays through its value, which the landing
  /// credits whole.
  final int feeCents;

  /// The stage's statement, carried by its memorandum.
  final String note;
}

/// One offering of the catalog: the circular the desk shows,
/// the ticket it offers, and the stages its outcome resolves
/// on. A record whose [seeded] stands is one of the desk's
/// four standing holdings (catalog E1-02): it opens on the
/// firm's book at the founding, at the drawing's standing,
/// and never stands as an offer.
class VentureRecord {
  const VentureRecord({
    required this.id,
    required this.catalogRef,
    required this.name,
    required this.instrumentLine,
    required this.offerDate,
    required this.closingDate,
    required this.allottedCents,
    required this.offerCopy,
    required this.citation,
    required this.offerStanding,
    required this.outcomeStanding,
    required this.stages,
    this.roleConferred = 'Participant',
    this.seeded = false,
    this.seededStagesLanded = 0,
    this.seededValueCents = 0,
    this.seededPaidCents = 0,
  });

  /// The record's stable id in the desk's data.
  final String id;

  /// The record's number in the research catalog (E1-01 and
  /// its kin), carried so the data and the research read
  /// against each other.
  final String catalogRef;

  /// The venture's name, as the circular heads it and the
  /// ledger carries it. Under Ruling R-2 the famous names
  /// stand where the name is not the trap (Kreuger, the
  /// Lehman Corporation) and stand stripped where it is (the
  /// trading corporation, the leveraged trust).
  final String name;

  /// The instrument line under the circular's heading: the
  /// issue in its era terms.
  final String instrumentLine;

  /// The morning the circular reaches the desk.
  final GameDate offerDate;

  /// The morning the subscription books close: the last
  /// morning the offer stands, and the morning the
  /// commitment is called.
  final GameDate closingDate;

  /// The allotted participation, in cents: the fixed ticket
  /// of Decision 75.
  final int allottedCents;

  /// The role the offer confers: Participant on every Era 1
  /// record — documented practice for a house of this size,
  /// as the research carries it.
  final String roleConferred;

  /// The circular's body, written in the era's own feelings
  /// (Decision 52).
  final String offerCopy;

  /// The circular's citation, in the one format (Decision
  /// 63).
  final String citation;

  /// The standing of the offer, as the research carries it:
  /// 'Documented' or 'Construction'.
  final String offerStanding;

  /// The standing of the outcome, as the research carries
  /// it: 'Documented' or 'Construction'.
  final String outcomeStanding;

  /// The outcome's stages, in the record's order (Decision
  /// 76).
  final List<VentureStage> stages;

  /// Whether this record is one of the desk's standing
  /// holdings, opening on the book at the founding.
  final bool seeded;

  /// The stages already landed when a seeded holding opens:
  /// their landings stand behind the founding, in the
  /// drawing's standing, and never land again.
  final int seededStagesLanded;

  /// A seeded holding's standing value at the founding: the
  /// approved drawing's fixture.
  final int seededValueCents;

  /// A seeded holding's commitment already paid at the
  /// founding: the whole commitment where its closing stands
  /// behind the founding, and nothing where its closing
  /// stands ahead of it (the Caribbean Sugar Bonds, whose
  /// books close in January 1927).
  final int seededPaidCents;
}

/// The record standing against one id, or null.
VentureRecord? ventureRecordFor(String id) {
  for (final VentureRecord record in kEra1VentureCatalog) {
    if (record.id == id) {
      return record;
    }
  }
  return null;
}

/// The Era 1 venture catalog, in the order the circulars
/// reach the desk. The four standing holdings stand first,
/// as they stand on the book before any circular arrives.
const List<VentureRecord> kEra1VentureCatalog = <VentureRecord>[
  // ------------------------------------------------------------
  // E1-02 — the desk's standing book (the approved drawing's
  // four holdings; offer and outcome CONSTRUCTION, every
  // figure the drawing's fixture, Tuning Register T-2).
  // ------------------------------------------------------------
  VentureRecord(
    id: 'standing-radio-parts',
    catalogRef: 'E1-02',
    name: 'Radio Parts Underwriting',
    instrumentLine: 'An Underwriting in the Radio Parts Trade',
    offerDate: GameDate(year: 1926, month: 10, day: 1),
    closingDate: GameDate(year: 1926, month: 10, day: 15),
    allottedCents: 400000,
    offerCopy: '',
    citation: 'Commercial and Financial Chronicle, Oct 1926',
    offerStanding: 'Construction',
    outcomeStanding: 'Construction',
    seeded: true,
    seededStagesLanded: 1,
    seededValueCents: 415000,
    seededPaidCents: 400000,
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 1926, month: 10, day: 15),
        valueAfterCents: 400000,
        feeCents: 4000,
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1927, month: 3, day: 15),
        valueAfterCents: 440000,
        note: 'The parts trade runs strong, and the holding '
            'is marked up with it.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 1932, month: 7, day: 15),
        valueAfterCents: 30000,
        note: 'The radio trade\'s wreckage reaches the parts '
            'makers at the last; the retained stake is '
            'carried to a small fraction of its cost.',
      ),
    ],
  ),
  VentureRecord(
    id: 'standing-midland-aviation',
    catalogRef: 'E1-02',
    name: 'Midland Aviation Syndicate',
    instrumentLine: 'A Syndicate in the Aviation Trade',
    offerDate: GameDate(year: 1926, month: 6, day: 1),
    closingDate: GameDate(year: 1926, month: 6, day: 15),
    allottedCents: 600000,
    offerCopy: '',
    citation: 'Commercial and Financial Chronicle, Oct 1926',
    offerStanding: 'Construction',
    outcomeStanding: 'Construction',
    seeded: true,
    seededStagesLanded: 2,
    seededValueCents: 642000,
    seededPaidCents: 600000,
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 1926, month: 6, day: 15),
        valueAfterCents: 600000,
        feeCents: 9000,
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1926, month: 11, day: 15),
        valueAfterCents: 642000,
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 1928, month: 6, day: 15),
        valueAfterCents: 540000,
        note: 'The consolidation settles, and the '
            'participation closes at a modest loss against '
            'the fees it banked at its closing.',
      ),
    ],
  ),
  VentureRecord(
    id: 'standing-caribbean-sugar',
    catalogRef: 'E1-02',
    name: 'Caribbean Sugar Bonds',
    instrumentLine: 'Bonds of a Caribbean Sugar Company',
    offerDate: GameDate(year: 1926, month: 12, day: 1),
    closingDate: GameDate(year: 1927, month: 1, day: 20),
    allottedCents: 350000,
    offerCopy: '',
    citation: 'Commercial and Financial Chronicle, Oct 1926',
    offerStanding: 'Construction',
    outcomeStanding: 'Construction',
    seeded: true,
    seededStagesLanded: 0,
    seededValueCents: 350000,
    seededPaidCents: 0,
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 1927, month: 1, day: 20),
        valueAfterCents: 350000,
        feeCents: 3500,
        note: 'The books closed on the sugar bonds, and the '
            'fees landed.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1930, month: 6, day: 16),
        valueAfterCents: 280000,
        note: 'Sugar stands at depression prices, and the '
            'bonds are marked down with the island trade.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 1934, month: 6, day: 15),
        valueAfterCents: 140000,
        note: 'The sugar bonds settle at a fraction of '
            'their face.',
      ),
    ],
  ),
  VentureRecord(
    id: 'standing-continental-trust',
    catalogRef: 'E1-02',
    name: 'Continental Investment Trust',
    instrumentLine: 'Shares of an Investment Trust',
    offerDate: GameDate(year: 1926, month: 9, day: 1),
    closingDate: GameDate(year: 1926, month: 9, day: 15),
    allottedCents: 500000,
    offerCopy: '',
    citation: 'Commercial and Financial Chronicle, Oct 1926',
    offerStanding: 'Construction',
    outcomeStanding: 'Construction',
    seeded: true,
    seededStagesLanded: 1,
    seededValueCents: 507500,
    seededPaidCents: 500000,
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 1926, month: 9, day: 15),
        valueAfterCents: 500000,
        feeCents: 5000,
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1927, month: 9, day: 15),
        valueAfterCents: 530000,
        note: 'The trust is marked up with the season.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1932, month: 7, day: 15),
        valueAfterCents: 190000,
        note: 'The trust is marked down with the whole '
            'market at the trough.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 1936, month: 6, day: 15),
        valueAfterCents: 260000,
        note: 'The trust settles its Era 1 account at a '
            'partial recovery.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E1-01 — the pattern circular (the approved drawing's own
  // offer; CONSTRUCTION in offer and outcome).
  // ------------------------------------------------------------
  VentureRecord(
    id: 'great-lakes-shipping',
    catalogRef: 'E1-01',
    name: 'Great Lakes Shipping Company',
    instrumentLine: 'First Mortgage Bonds — \$2,000,000',
    offerDate: GameDate(year: 1926, month: 10, day: 12),
    closingDate: GameDate(year: 1926, month: 10, day: 20),
    allottedCents: 500000,
    offerCopy: 'Subscriptions are invited to the First '
        'Mortgage Bonds of the Great Lakes Shipping Company, '
        'secured upon the fleet and the terminals of the '
        'company. The lakes trade moves in record volume '
        'this season, and the company carries ore, grain, '
        'and coal under contract with the great steel and '
        'milling houses of the lakes. Banking houses in '
        'Chicago, Cleveland, and Duluth have taken '
        'allotments in gratifying volume, and the '
        'subscription books close upon the date named below.',
    citation: 'Commercial and Financial Chronicle, Oct 1926',
    offerStanding: 'Construction',
    outcomeStanding: 'Construction',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 1926, month: 10, day: 20),
        valueAfterCents: 500000,
        feeCents: 5000,
        note: 'The books closed on the lake bonds, and the '
            'fees landed.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1929, month: 10, day: 15),
        valueAfterCents: 540000,
        note: 'Lake tonnage stands at the era\'s peak, and '
            'the bonds are marked up with the trade.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 1933, month: 6, day: 15),
        valueAfterCents: 225000,
        note: 'Interest was suspended in the lake trade\'s '
            'collapse; the recovery settles the holding at '
            'a fraction of its face.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E1-03 — an equipment trust participation (the specific
  // trust CONSTRUCTION; the class outcome DOCUMENTED).
  // ------------------------------------------------------------
  VentureRecord(
    id: 'equipment-trust-1926',
    catalogRef: 'E1-03',
    name: 'Railroad Equipment Trust',
    instrumentLine: 'Equipment Trust Certificates — Serial '
        'Maturities',
    offerDate: GameDate(year: 1926, month: 3, day: 9),
    closingDate: GameDate(year: 1926, month: 4, day: 6),
    allottedCents: 500000,
    offerCopy: 'The trustee takes title to the rolling stock '
        'itself and leases it to the road, and the '
        'certificates retire in series against the rentals. '
        'The form is a dozen years proven, and the roads '
        'behind this trust have paid for their equipment '
        'through every season the manuals record. A house '
        'that holds its money in paper a trustee can point '
        'to — locomotives, cars, and the rails they run on — '
        'holds it where it can be seen.',
    citation: "Moody's Manual, 1927",
    offerStanding: 'Construction',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 1926, month: 4, day: 6),
        valueAfterCents: 500000,
        feeCents: 2500,
        note: 'The equipment trust closed, and the fees '
            'landed.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1930, month: 12, day: 15),
        valueAfterCents: 500000,
        note: 'Every serial and warrant paid at its date; '
            'the certificates stand at par.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 1936, month: 12, day: 15),
        valueAfterCents: 500000,
        note: 'Retired in full at par — the era\'s dullest '
            'record, and its soundest.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E1-04 — Province of Ontario bonds (the specific issue
  // CONSTRUCTION; the class outcome DOCUMENTED).
  // ------------------------------------------------------------
  VentureRecord(
    id: 'province-of-ontario',
    catalogRef: 'E1-04',
    name: 'Province of Ontario',
    instrumentLine: 'External Bonds of the Province',
    offerDate: GameDate(year: 1926, month: 5, day: 11),
    closingDate: GameDate(year: 1926, month: 6, day: 8),
    allottedCents: 500000,
    offerCopy: 'The Province stands behind these bonds with '
        'the revenues of the richest province of the '
        'Dominion. Canada and its senior provinces have '
        'serviced their dollar debt without interruption, '
        'and the name reads near to gilt in every house that '
        'keeps a foreign shelf. The subscription books '
        'close upon the date named below.',
    citation: "Moody's Manual, 1927",
    offerStanding: 'Construction',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 1926, month: 6, day: 8),
        valueAfterCents: 500000,
        feeCents: 2500,
        note: 'The Ontario books closed, and the fees '
            'landed.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1931, month: 6, day: 15),
        valueAfterCents: 500000,
        note: 'Coupons paid at every date; the Province\'s '
            'credit stands unbroken.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 1936, month: 6, day: 15),
        valueAfterCents: 500000,
        note: 'Redeemed at par at the ten-year maturity.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E1-05 — Republic of Peru external bonds (DOCUMENTED in
  // offer and outcome; open at era end under Ruling R-3).
  // ------------------------------------------------------------
  VentureRecord(
    id: 'republic-of-peru',
    catalogRef: 'E1-05',
    name: 'Republic of Peru',
    instrumentLine: 'Government External Bonds',
    offerDate: GameDate(year: 1927, month: 9, day: 12),
    closingDate: GameDate(year: 1927, month: 10, day: 10),
    allottedCents: 750000,
    offerCopy: 'The Republic offers its external bonds '
        'through the National City Company, whose name '
        'stands behind the distribution in every city of '
        'the Union. Peru has borrowed in this market before '
        'and has paid, and the program is spoken of in the '
        'trade as the soundest of the South American '
        'offerings. The bonds are offered in the confidence '
        'that a great bank does not put its name to paper '
        'it has not examined.',
    citation: "Moody's Manual, 1927",
    offerStanding: 'Documented',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 1927, month: 10, day: 10),
        valueAfterCents: 750000,
        feeCents: 15000,
        note: 'The Peruvian books closed, and the fees '
            'landed.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1930, month: 12, day: 15),
        valueAfterCents: 450000,
        note: 'The region\'s credit is cracking: Bolivia '
            'failed its sinking fund this month, and the '
            'Peruvian bonds are marked down with it.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1931, month: 6, day: 15),
        valueAfterCents: 75000,
        note: 'Peru has suspended service on its external '
            'debt.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1933, month: 12, day: 15),
        valueAfterCents: 34000,
        note: 'The bonds sell at less than five percent of '
            'face.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1936, month: 12, day: 15),
        valueAfterCents: 34000,
        note: 'The holding stands in default at the era\'s '
            'end; its settlement belongs to a later era, '
            'and the book carries it forward at this mark.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E1-06 — a German municipal dollar loan (the specific city
  // CONSTRUCTION; the class outcome DOCUMENTED; open at era
  // end under Ruling R-3).
  // ------------------------------------------------------------
  VentureRecord(
    id: 'german-municipal-loan',
    catalogRef: 'E1-06',
    name: 'A German Municipal Dollar Loan',
    instrumentLine: 'Dollar Bonds of a German City',
    offerDate: GameDate(year: 1927, month: 8, day: 8),
    closingDate: GameDate(year: 1927, month: 9, day: 12),
    allottedCents: 500000,
    offerCopy: 'A German city offers its dollar bonds in '
        'this market, one of the loans of the '
        'reconstruction. The currency stands stabilized, '
        'the Dawes machinery stands behind the Reich, and '
        'German municipal credit has paid its coupons in '
        'full since the stabilization. The coupons are high '
        'for paper of this standing, and the books close '
        'upon the date named below.',
    citation: 'Commercial and Financial Chronicle, Aug 1927',
    offerStanding: 'Construction',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 1927, month: 9, day: 12),
        valueAfterCents: 500000,
        feeCents: 7500,
        note: 'The German books closed, and the fees '
            'landed.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1933, month: 6, day: 15),
        valueAfterCents: 375000,
        note: 'The Transfer Moratorium Decree: half the '
            'service in foreign exchange, half in '
            'Conversion Office scrip.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1934, month: 6, day: 15),
        valueAfterCents: 200000,
        note: 'The Reichsbank has suspended cash transfer '
            'altogether; interest is paid into the '
            'Conversion Office in marks.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1936, month: 12, day: 15),
        valueAfterCents: 200000,
        note: 'The claim stands alive in transfer default '
            'at the era\'s end, and the book carries it '
            'forward at this mark.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E1-07 — a radio manufacturer underwriting (CONSTRUCTION
  // in its figures, DOCUMENTED in its shape).
  // ------------------------------------------------------------
  VentureRecord(
    id: 'radio-manufacturer',
    catalogRef: 'E1-07',
    name: 'A Radio Receiver and Parts Manufacturer',
    instrumentLine: 'Underwriting of Common Shares',
    offerDate: GameDate(year: 1927, month: 5, day: 9),
    closingDate: GameDate(year: 1927, month: 6, day: 13),
    allottedCents: 500000,
    offerCopy: 'The company makes receivers and parts for '
        'the radio trade, and its order book grows with '
        'every parlour that takes a set. Radio is the '
        'growth story of the decade entire, and a maker '
        'whose parts go into the sets of half a dozen great '
        'names holds a claim on the whole trade at once. '
        'The underwriting is offered to the houses that '
        'have followed the company since its first small '
        'issue.',
    citation: 'Commercial and Financial Chronicle, May 1927',
    offerStanding: 'Construction',
    outcomeStanding: 'Construction',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 1927, month: 6, day: 13),
        valueAfterCents: 500000,
        feeCents: 15000,
        note: 'The radio underwriting closed, and the fees '
            'landed — the desk\'s first taste of the '
            'fee-first shape.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1929, month: 9, day: 16),
        valueAfterCents: 1250000,
        note: 'The retained allotment stands at a multiple '
            'of its cost in the mania\'s last month.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 1932, month: 7, day: 15),
        valueAfterCents: 25000,
        note: 'The retained allotment is carried to a '
            'small fraction; the fees, banked in 1927, were '
            'the profit.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E1-08 — General American Investors (DOCUMENTED in offer
  // and outcome).
  // ------------------------------------------------------------
  VentureRecord(
    id: 'general-american-investors',
    catalogRef: 'E1-08',
    name: 'General American Investors',
    instrumentLine: 'One Class of Stock — No Bonds, No '
        'Preferred',
    offerDate: GameDate(year: 1927, month: 1, day: 25),
    closingDate: GameDate(year: 1927, month: 2, day: 10),
    allottedCents: 500000,
    offerCopy: 'A new investment trust is formed by Lehman '
        'Brothers and Lazard Frères, drawn on the plainest '
        'lines the form allows: one class of stock, no '
        'bonds, and no preferred ahead of the common. The '
        'sponsors put their names and their management to '
        'a portfolio bought in the open market, and the '
        'shares are offered at the formation to the houses '
        'of their acquaintance.',
    citation: "Moody's Manual, 1928",
    offerStanding: 'Documented',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 1927, month: 2, day: 10),
        valueAfterCents: 500000,
        feeCents: 5000,
        note: 'The formation closed, and the concession '
            'landed.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1932, month: 7, day: 15),
        valueAfterCents: 220000,
        note: 'Drawn down with the whole market — and no '
            'leverage to compound it.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 1936, month: 12, day: 15),
        valueAfterCents: 550000,
        note: 'Standing whole, with dividends paid through '
            'the era entire.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E1-09 — the RKO formation financing (DOCUMENTED in offer
  // and outcome).
  // ------------------------------------------------------------
  VentureRecord(
    id: 'rko-formation',
    catalogRef: 'E1-09',
    name: 'Radio-Keith-Orpheum Formation',
    instrumentLine: 'The Formation Financing — '
        'Keith-Albee-Orpheum and the Film Booking Offices',
    offerDate: GameDate(year: 1928, month: 10, day: 24),
    closingDate: GameDate(year: 1928, month: 11, day: 15),
    allottedCents: 750000,
    offerCopy: 'The Keith-Albee-Orpheum circuit and the '
        'Film Booking Offices are joined under the Radio '
        'Corporation in the Radio-Keith-Orpheum '
        'Corporation, some seven hundred theatres strong. '
        'Sound pictures are remaking the industry in a '
        'single season, and the combination holds its own '
        'sound system, its own circuit, and its own film '
        'supply. Lehman Brothers arranged the sale that '
        'made the combination possible, and the financing '
        'is offered as the trade\'s own paper.',
    citation: 'Commercial and Financial Chronicle, Oct 1928',
    offerStanding: 'Documented',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 1928, month: 11, day: 15),
        valueAfterCents: 750000,
        feeCents: 15000,
        note: 'The formation financing closed, and the '
            'fees landed.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1929, month: 12, day: 16),
        valueAfterCents: 825000,
        note: 'The new circuit\'s first year: sound-era '
            'conversion spending runs heavy.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 1933, month: 1, day: 16),
        valueAfterCents: 75000,
        note: 'RKO is in receivership; the business plays '
            'on under the receiver, and the participation '
            'is carried to a fraction.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E1-10 — a sponsored trading corporation (DOCUMENTED in
  // offer and outcome; the sponsor STRIPPED at offer under
  // Decision 50 and Ruling R-2).
  // ------------------------------------------------------------
  VentureRecord(
    id: 'sponsored-trading-corporation',
    catalogRef: 'E1-10',
    name: 'A Sponsored Trading Corporation',
    instrumentLine: 'Shares of a Sponsored Trading '
        'Corporation',
    offerDate: GameDate(year: 1928, month: 12, day: 4),
    closingDate: GameDate(year: 1928, month: 12, day: 20),
    allottedCents: 500000,
    offerCopy: 'A great house offers the shares of its '
        'sponsored trading corporation to the public. The '
        'sponsor takes its own large block at the inside '
        'price and stands its capital beside the public\'s '
        'money in the same shares — the strongest selling '
        'argument the trade knows how to make. The '
        'corporation trades in securities with the '
        'sponsor\'s own partners directing its book.',
    citation: 'Commercial and Financial Chronicle, Dec 1928',
    offerStanding: 'Documented',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 1928, month: 12, day: 20),
        valueAfterCents: 500000,
        feeCents: 10000,
        note: 'The selling concession landed at the '
            'closing.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1929, month: 2, day: 15),
        valueAfterCents: 1069711,
        note: 'The shares stand at 222.50 — the sponsor\'s '
            'name has doubled the public\'s money in ten '
            'weeks.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1930, month: 1, day: 15),
        valueAfterCents: 196827,
        note: 'The shares stand at 40.94.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 1932, month: 7, day: 15),
        valueAfterCents: 8413,
        note: 'The shares stand at 1.75, and the sponsor '
            'is buying the wreck back into merger.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E1-11 — a utility holding company debenture issue (the
  // issuer CONSTRUCTION; the outcome DOCUMENTED by the class
  // event; the system STRIPPED at offer).
  // ------------------------------------------------------------
  VentureRecord(
    id: 'utility-holding-debentures',
    catalogRef: 'E1-11',
    name: 'Utility Holding Company Debentures',
    instrumentLine: 'Debentures of a Middle Western Utility '
        'Holding Company',
    offerDate: GameDate(year: 1928, month: 5, day: 7),
    closingDate: GameDate(year: 1928, month: 6, day: 11),
    allottedCents: 500000,
    offerCopy: 'Debentures of a Middle Western utility '
        'holding company, the layer above operating '
        'companies whose lights burn in a dozen cities. The '
        'holding form is the industry\'s modern shape: '
        'operating economies, expert management, and one '
        'great system\'s direction over properties no '
        'single company could gather. The bonds are '
        'offered on the system\'s name and record.',
    citation: 'Commercial and Financial Chronicle, May 1928',
    offerStanding: 'Construction',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 1928, month: 6, day: 11),
        valueAfterCents: 500000,
        feeCents: 5000,
        note: 'The debenture books closed, and the fees '
            'landed.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1931, month: 12, day: 15),
        valueAfterCents: 425000,
        note: 'Coupons paid; the holding layer above the '
            'operating companies begins to wobble.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 1932, month: 4, day: 15),
        valueAfterCents: 150000,
        note: 'Receivership at the holding layer. The '
            'operating companies underneath keep the '
            'lights on, and their own bonds whole.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E1-12 — an aviation holding company participation (the
  // ticket CONSTRUCTION; the outcome DOCUMENTED by class).
  // ------------------------------------------------------------
  VentureRecord(
    id: 'aviation-holding',
    catalogRef: 'E1-12',
    name: 'An Aviation Holding Company',
    instrumentLine: 'Shares of an Aviation Holding Company',
    offerDate: GameDate(year: 1929, month: 3, day: 4),
    closingDate: GameDate(year: 1929, month: 4, day: 8),
    allottedCents: 500000,
    offerCopy: 'A syndicate participation in an aviation '
        'holding company of the consolidation now '
        'gathering the air lines and the makers into great '
        'systems. Lindbergh has crossed, the mail contracts '
        'flow, and the trade reads aviation as the '
        'railroads of the new century — the analogy every '
        'circular reaches for, and the money has followed '
        'it. Near a billion dollars stands ready for an '
        'industry building its first decade.',
    citation: 'Commercial and Financial Chronicle, Mar 1929',
    offerStanding: 'Construction',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 1929, month: 4, day: 8),
        valueAfterCents: 500000,
        feeCents: 12500,
        note: 'The aviation syndicate closed, and the fees '
            'landed.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1929, month: 9, day: 16),
        valueAfterCents: 650000,
        note: 'The participation is marked up with the '
            'season.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 1932, month: 7, day: 15),
        valueAfterCents: 25000,
        note: 'The participation stands at a small '
            'fraction of its cost; the industry\'s future '
            'belongs to other people\'s recapitalizations.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E1-13 — Kreuger and Toll secured debentures (DOCUMENTED
  // in offer and outcome; the name stands under Ruling R-2).
  // ------------------------------------------------------------
  VentureRecord(
    id: 'kreuger-and-toll',
    catalogRef: 'E1-13',
    name: 'Kreuger and Toll',
    instrumentLine: '5 Percent Secured Sinking Fund Gold '
        'Debentures — \$50,000,000 at 98',
    offerDate: GameDate(year: 1929, month: 3, day: 1),
    closingDate: GameDate(year: 1929, month: 3, day: 20),
    allottedCents: 500000,
    offerCopy: 'Fifty million dollars of 5 percent Secured '
        'Sinking Fund Gold Debentures, offered at 98. The '
        'collateral is foreign government bonds of a '
        'little over sixty million dollars par, one '
        'hundred twenty percent of the issue, held under '
        'the indenture, with substitution at par on the '
        'company\'s certificate that the new bonds are '
        'eligible. The Match King lends to nations; his '
        'credit stands above governments in the market\'s '
        'esteem, and the debentures read as a claim on the '
        'treasuries of Europe with a Swedish guarantee of '
        'character.',
    citation: 'Commercial and Financial Chronicle, Mar 1929',
    offerStanding: 'Documented',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 1929, month: 3, day: 20),
        valueAfterCents: 500000,
        feeCents: 3500,
        note: 'The debenture books closed, and the '
            'concession landed.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1932, month: 3, day: 15),
        valueAfterCents: 200000,
        note: 'Kreuger is dead in Paris. The collateral '
            'list cabled to the Exchange shows substituted '
            'bonds where French government bonds had stood.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 1932, month: 5, day: 16),
        valueAfterCents: 100000,
        note: 'Bankruptcy. The substituted collateral is '
            'worth some twenty cents on the dollar.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E1-14 — a leveraged investment trust (DOCUMENTED in
  // offer and outcome; the sponsors STRIPPED at offer under
  // Decision 50 and Ruling R-2).
  // ------------------------------------------------------------
  VentureRecord(
    id: 'leveraged-investment-trust',
    catalogRef: 'E1-14',
    name: 'A Leveraged Investment Trust',
    instrumentLine: 'Preferred and Common Shares of an '
        'Investment Trust',
    offerDate: GameDate(year: 1929, month: 7, day: 26),
    closingDate: GameDate(year: 1929, month: 8, day: 15),
    allottedCents: 500000,
    offerCopy: 'An investment trust launched by a great '
        'house jointly with a celebrated investment '
        'counsellor: preferred and common, the senior money '
        'cheap and the common a geared claim on the '
        'sponsors\' direction. Leverage is sold as '
        'science, and the issue is reported oversubscribed '
        'many times over before the books have fairly '
        'opened.',
    citation: 'Commercial and Financial Chronicle, Jul 1929',
    offerStanding: 'Documented',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 1929, month: 8, day: 15),
        valueAfterCents: 500000,
        feeCents: 10000,
        note: 'The trust\'s books closed, and the fees '
            'landed.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1929, month: 10, day: 15),
        valueAfterCents: 1028571,
        note: 'The common stands at 36 dollars.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 1932, month: 7, day: 15),
        valueAfterCents: 14286,
        note: 'The common stands at fifty cents, with '
            '42,500,000 dollars of preference stock ahead '
            'of it on a shrunken portfolio.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E1-15 — the Lehman Corporation (DOCUMENTED in offer and
  // outcome; the name stands under Ruling R-2).
  // ------------------------------------------------------------
  VentureRecord(
    id: 'lehman-corporation',
    catalogRef: 'E1-15',
    name: 'The Lehman Corporation',
    instrumentLine: '1,000,000 Shares at \$104 — One Class '
        'of Stock',
    offerDate: GameDate(year: 1929, month: 9, day: 25),
    closingDate: GameDate(year: 1929, month: 10, day: 10),
    allottedCents: 500000,
    offerCopy: 'One million shares at 104 dollars: one '
        'hundred million of cash to the corporation after '
        'expenses, one class of stock, no bonds, no '
        'preferred, no warrants — and the sponsoring '
        'firm\'s partners taking one hundred thousand '
        'shares for ten million dollars of their own '
        'money. One more sponsored trust in a full season, '
        'drawn on the plainest balance sheet of any of '
        'them.',
    citation: 'Financial World, Sep 1929',
    offerStanding: 'Documented',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 1929, month: 10, day: 10),
        valueAfterCents: 500000,
        feeCents: 7500,
        note: 'The selling concession landed at the '
            'closing.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1931, month: 12, day: 15),
        valueAfterCents: 385000,
        note: 'The corporation held its cash through the '
            'crash and has bought into the decline.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1935, month: 12, day: 31),
        valueAfterCents: 449519,
        note: 'Net asset value stands at 93 to 94 dollars '
            'for every original share.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 1936, month: 11, day: 7),
        valueAfterCents: 738894,
        note: 'Net assets of 134.34 dollars for every '
            '104-dollar share, with 19.35 dollars a share '
            'of dividends paid across the seven years.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E1-16 — the Foshay offering (DOCUMENTED in offer and
  // outcome; the name stands — its obscurity is the point).
  // ------------------------------------------------------------
  VentureRecord(
    id: 'foshay-company',
    catalogRef: 'E1-16',
    name: 'W. B. Foshay Company',
    instrumentLine: 'Shares of a Utility Holding and '
        'Investment House',
    offerDate: GameDate(year: 1929, month: 9, day: 10),
    closingDate: GameDate(year: 1929, month: 9, day: 27),
    allottedCents: 500000,
    offerCopy: 'The W. B. Foshay Company of Minneapolis '
        'offers its shares to the public it has served '
        'since 1921. The company has dedicated its tower '
        'this September — the tallest building in the '
        'Northwest — and a hometown empire with a '
        'skyscraper for its sign needs no other prospectus '
        'in the cities where its name is known.',
    citation: 'Commercial and Financial Chronicle, Sep 1929',
    offerStanding: 'Documented',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 1929, month: 9, day: 27),
        valueAfterCents: 500000,
        feeCents: 10000,
        note: 'The offering closed, and the fees landed.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 1929, month: 11, day: 1),
        valueAfterCents: 25000,
        note: 'The company is in receivership, five weeks '
            'after the offering — unable to raise 300,000 '
            'dollars. The crash did not kill this one; it '
            'audited it.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E1-17 — a crash-window syndicate (CONSTRUCTION in the
  // ticket, DOCUMENTED in the mechanism; the one record
  // whose fees stage is not earned).
  // ------------------------------------------------------------
  VentureRecord(
    id: 'crash-window-syndicate',
    catalogRef: 'E1-17',
    name: 'An Industrial Preferred Issue',
    instrumentLine: 'Preferred Shares of an Industrial '
        'Company',
    offerDate: GameDate(year: 1929, month: 10, day: 16),
    closingDate: GameDate(year: 1929, month: 12, day: 16),
    allottedCents: 500000,
    offerCopy: 'An industrial preferred issue, priced in an '
        'ordinary week: a sound industrial name, a fair '
        'preferred, a market that corrected in September '
        'and steadied. The syndicate\'s window runs thirty '
        'days from the pricing, and the allotment is '
        'offered to the houses of the group\'s acquaintance '
        'on the usual terms.',
    citation: 'Commercial and Financial Chronicle, Oct 1929',
    offerStanding: 'Construction',
    outcomeStanding: 'Construction',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1929, month: 10, day: 29),
        valueAfterCents: 350000,
        note: 'The issue stands unsold at the offering '
            'price; the syndicate holds its inventory '
            'through the break.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 1929, month: 12, day: 16),
        valueAfterCents: 200000,
        note: 'The syndicate dissolves at a loss, and the '
            'participation returns a fraction of its '
            'commitment. No fees were earned; the stage '
            'stands as the syndicate\'s accounting.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E1-18 — the German Government International Loan, the
  // Young Loan (DOCUMENTED in offer and outcome; the ticket
  // at the $5,000 standard under Ruling R-1; open at era end
  // under Ruling R-3).
  // ------------------------------------------------------------
  VentureRecord(
    id: 'young-loan',
    catalogRef: 'E1-18',
    name: 'German Government International Loan',
    instrumentLine: 'International 5½ Percent Loan 1930 — '
        'the American Tranche at 90',
    offerDate: GameDate(year: 1930, month: 6, day: 12),
    closingDate: GameDate(year: 1930, month: 6, day: 27),
    allottedCents: 500000,
    offerCopy: 'The American tranche of the German '
        'Government International 5½ percent Loan 1930: '
        'ninety-eight and a quarter million dollars of a '
        'three hundred million world issue in nine '
        'countries, thirty-five-year bonds offered at 90 '
        'to yield 6.2 percent, the new Bank for '
        'International Settlements as trustee. This is the '
        'reparations settlement itself, offered to the '
        'public as diplomacy in bond form, and '
        'oversubscribed everywhere it has been sold.',
    citation: 'Foreign Relations of the United States, 1930',
    offerStanding: 'Documented',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 1930, month: 6, day: 27),
        valueAfterCents: 500000,
        feeCents: 6000,
        note: 'The loan\'s books closed, and the selling '
            'group\'s concession landed.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1934, month: 6, day: 14),
        valueAfterCents: 275000,
        note: 'The Reichsbank suspends cash transfer on '
            'the Dawes and Young service alike.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1936, month: 12, day: 15),
        valueAfterCents: 275000,
        note: 'The claim stands carried in transfer '
            'default at the era\'s end, and the book '
            'carries it forward at this mark.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E1-19 — an equipment trust at the trough (the specific
  // trust CONSTRUCTION; the class outcome DOCUMENTED).
  // ------------------------------------------------------------
  VentureRecord(
    id: 'equipment-trust-1931',
    catalogRef: 'E1-19',
    name: 'Railroad Equipment Trust, 1931',
    instrumentLine: 'Equipment Trust Certificates of a '
        'Strong Road',
    offerDate: GameDate(year: 1931, month: 3, day: 9),
    closingDate: GameDate(year: 1931, month: 4, day: 6),
    allottedCents: 500000,
    offerCopy: 'Equipment trust certificates of a strong '
        'road, issued in a year when railroad new capital '
        'has fallen to a fraction of its season. The '
        'trustee holds the locomotives, and the road pays '
        'for its locomotives or stops running — by 1931, '
        'nearly the only railroad paper a careful house '
        'will touch.',
    citation: "Moody's Manual, 1932",
    offerStanding: 'Construction',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 1931, month: 4, day: 6),
        valueAfterCents: 500000,
        feeCents: 2500,
        note: 'The equipment trust closed, and the fees '
            'landed.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1936, month: 12, day: 15),
        valueAfterCents: 500000,
        note: 'Every serial and warrant paid at its date; '
            'the certificates stand at par while the '
            'road\'s own mortgage bonds trade at depression '
            'prices around them.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E1-20 — a utility operating company refunding (the
  // specific issue CONSTRUCTION; the outcome DOCUMENTED by
  // class).
  // ------------------------------------------------------------
  VentureRecord(
    id: 'utility-operating-refunding',
    catalogRef: 'E1-20',
    name: 'Operating Utility Refunding Bonds',
    instrumentLine: 'Refunding Bonds of an Operating '
        'Electric Utility',
    offerDate: GameDate(year: 1931, month: 8, day: 10),
    closingDate: GameDate(year: 1931, month: 9, day: 14),
    allottedCents: 500000,
    offerCopy: 'A refunding issue of an operating electric '
        'utility: the steadiest line of a thin year. The '
        'bonds refund the company\'s higher-coupon debt at '
        'the operating level, where the meters turn and '
        'the receipts come in — housekeeping, not '
        'speculation, and the one circular of the season '
        'that asks nobody to believe in anything new.',
    citation: "Moody's Manual, 1933",
    offerStanding: 'Construction',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 1931, month: 9, day: 14),
        valueAfterCents: 500000,
        feeCents: 4000,
        note: 'The refunding closed, and the fees landed.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1936, month: 12, day: 15),
        valueAfterCents: 500000,
        note: 'Coupons paid at every date; the bonds stand '
            'whole at par.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E1-21 — a public utility bond at the bottom (the
  // specific issue CONSTRUCTION; the outcome DOCUMENTED by
  // class; the trough's wide fee at Tuning Register T-7).
  // ------------------------------------------------------------
  VentureRecord(
    id: 'utility-bond-1932',
    catalogRef: 'E1-21',
    name: 'Public Utility Operating Bonds, 1932',
    instrumentLine: 'First Mortgage Bonds of a Public '
        'Utility',
    offerDate: GameDate(year: 1932, month: 5, day: 9),
    closingDate: GameDate(year: 1932, month: 6, day: 13),
    allottedCents: 500000,
    offerCopy: 'A public utility operating bond, offered in '
        'the smallest capital market in memory. In a year '
        'when an underwriting circular of any kind is an '
        'event, a utility\'s name and a trustee\'s '
        'mortgage are argument enough, and the terms carry '
        'the season\'s width.',
    citation: "Moody's Manual, 1933",
    offerStanding: 'Construction',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 1932, month: 6, day: 13),
        valueAfterCents: 500000,
        feeCents: 9000,
        note: 'The books closed, and the fees landed at '
            'the trough\'s wide spread.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1936, month: 12, day: 15),
        valueAfterCents: 500000,
        note: 'Coupons paid at every date; the bonds stand '
            'whole — the desk\'s cheapest lesson in what '
            'the bottom of a market pays the house that '
            'still has capital.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E1-22 — a first registered issue (CONSTRUCTION in offer
  // and outcome; the regime DOCUMENTED).
  // ------------------------------------------------------------
  VentureRecord(
    id: 'registered-issue-1933',
    catalogRef: 'E1-22',
    name: 'A Registered Industrial Issue',
    instrumentLine: 'A Small Industrial Issue, Registered '
        'under the Securities Act',
    offerDate: GameDate(year: 1933, month: 12, day: 5),
    closingDate: GameDate(year: 1933, month: 12, day: 22),
    allottedCents: 500000,
    offerCopy: 'A small industrial issue, sold under the '
        'Securities Act of 1933 on a statutory prospectus '
        '— the first form of circular the law itself '
        'prescribes. Registration reads two ways in the '
        'trade; this house offers the issue on the '
        'second: the first terms on which public '
        'confidence might be rebuilt.',
    citation: 'Securities Act of 1933, May 1933',
    offerStanding: 'Construction',
    outcomeStanding: 'Construction',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 1933, month: 12, day: 22),
        valueAfterCents: 500000,
        feeCents: 5000,
        note: 'The registered issue closed, and the fees '
            'landed at the regulated era\'s thin '
            'compensation.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1936, month: 12, day: 15),
        valueAfterCents: 510000,
        note: 'The holding performs under its statutory '
            'prospectus.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E1-23 — a refunding participation, 1935 (the specific
  // participation CONSTRUCTION; the outcome DOCUMENTED by
  // class; the participant's share at Tuning Register T-8).
  // ------------------------------------------------------------
  VentureRecord(
    id: 'refunding-1935',
    catalogRef: 'E1-23',
    name: 'Utility Refunding Participation, 1935',
    instrumentLine: 'Refunding at 3½ Percent — a '
        'Participation',
    offerDate: GameDate(year: 1935, month: 6, day: 10),
    closingDate: GameDate(year: 1935, month: 7, day: 8),
    allottedCents: 500000,
    offerCopy: 'A participation in the refunding of a 1920s '
        'high-coupon utility issue at 3½ percent. '
        'Refunding is the market\'s convalescence — '
        'unglamorous, enormous in aggregate, and the first '
        'business in five years that a small house can '
        'plan a year around.',
    citation: 'Federal Reserve Bank of New York, Annual '
        'Report 1935',
    offerStanding: 'Construction',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 1935, month: 7, day: 8),
        valueAfterCents: 500000,
        feeCents: 4500,
        note: 'The refunding closed, and the fees landed '
            'at the documented regulated level for bonds.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1936, month: 12, day: 15),
        valueAfterCents: 500000,
        note: 'The new bonds perform; the old 6 percents '
            'were called away above the desk\'s head.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E1-24 — a new-capital industrial issue, 1936
  // (CONSTRUCTION in offer and outcome; the recovery's
  // volumes DOCUMENTED).
  // ------------------------------------------------------------
  VentureRecord(
    id: 'industrial-issue-1936',
    catalogRef: 'E1-24',
    name: 'An Industrial New-Capital Issue, 1936',
    instrumentLine: 'New-Capital Shares of an Industrial '
        'Company',
    offerDate: GameDate(year: 1936, month: 5, day: 11),
    closingDate: GameDate(year: 1936, month: 6, day: 8),
    allottedCents: 500000,
    offerCopy: 'An industrial new-capital issue in a '
        'recovering market. New capital runs at a third '
        'of the pace of 1929, and a circular can again be '
        'read without irony — cautiously, in smaller type, '
        'to a public that now asks for the prospectus '
        'first.',
    citation: 'Commercial and Financial Chronicle, 1936',
    offerStanding: 'Construction',
    outcomeStanding: 'Construction',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 1936, month: 6, day: 8),
        valueAfterCents: 500000,
        feeCents: 7500,
        note: 'The books closed, and the fees landed.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1936, month: 12, day: 15),
        valueAfterCents: 525000,
        note: 'The holding stands at a fair mark, its '
            'resolution in the next era\'s record.',
      ),
    ],
  ),
];

// ------------------------------------------------------------
// Decision 51 — Hardcore deals the era's outcomes again.
//
// In Hardcore mode the success or failure of any given firm
// venture is random rather than drawn from the historical
// record, and the run's world is modified in-run to stay
// internally consistent with the outcomes it deals. The
// dealing stands on three legs, all of them the brief's own:
//
// (1) THE ERA KEEPS ITS MIX. Within each era band — the
// research catalog's own year groupings (section 4) — the
// band's outcome paths are dealt again among the band's
// records, whole paths for whole paths. A permutation can
// neither invent an outcome nor lose one, so the run's
// success–failure distribution is Decision 50's healthy mix
// exactly, era by era, as section 5 counts it — the skew
// stays the calendar's own (the boom bands deal mostly
// failures because the boom's records mostly failed; the
// regulated years deal mostly whole paths because theirs
// mostly stood). No figure is tuned and no balance is
// arranged.
//
// (2) THE DEAL IS THE RUN'S SEED. The band's order is shuffled
// by the Decision 89 hash of the firm's seed, the band, and
// each record's id: one seed and one catalog always deal the
// same run, on every device, forever — and a different seed
// deals the era again. A shuffle has natural fixed points, so
// some ventures in a run live their own history; knowing the
// record tells a player nothing about which ones.
//
// (3) THE RECORD KEEPS ITS OWN LIFE. A venture under the deal
// keeps its own stage calendar — its kinds, its real dates,
// and its fees at its closing, which are the syndicate's
// economics and land in every class of outcome the record
// knows. What the donor path lends is the path of values past
// the closing: each mark and the final outcome take the
// donor's standing at the corresponding place of its path,
// scaled to this venture's ticket, and the donor's statement
// travels with the figure, so the memoranda the landing lays
// and every history the run presents speak of the outcome the
// run actually dealt. Settlement itself stays the receiver's
// own: a venture whose record ends in a final outcome settles
// at its dealt value, and a venture whose record stands open
// at the era's end (Ruling R-3's three among them) stands open
// at its dealt mark — no ending is invented for it.
//
// The desk's four standing holdings stand outside the counted
// mix, as the research sets them aside (section 5): on
// Hardcore each draws its remaining path from the 1926 band's
// pool by its own seeded draw. Their standings at the founding
// are the approved drawing's fixtures and stand as drawn in
// every mode — the deal governs what lands after.
//
// On Classroom and Standard nothing here is read at all:
// outcomes land exactly as the catalog records them.
// ------------------------------------------------------------

/// The era band a record is dealt within on Hardcore: the
/// research catalog's own year groupings (section 4), read
/// from the morning its circular reaches the desk.
String ventureEraBandKey(VentureRecord record) {
  final int year = record.offerDate.year;
  if (year <= 1926) {
    return '1926';
  }
  if (year == 1927) {
    return '1927';
  }
  if (year == 1928) {
    return '1928';
  }
  if (year == 1929) {
    return '1929';
  }
  if (year <= 1932) {
    return '1930-1932';
  }
  return '1933-1936';
}

/// One era band's offer records, in the catalog's order: the
/// pool the band's outcomes are dealt among. The seeded
/// standing book never stands in a pool — it is set aside
/// from the counted mix, and draws from the 1926 pool.
List<VentureRecord> ventureEraBand(String bandKey) {
  return <VentureRecord>[
    for (final VentureRecord record in kEra1VentureCatalog)
      if (!record.seeded && ventureEraBandKey(record) == bandKey) record,
  ];
}

/// The record whose outcome path [record] lives on Hardcore
/// under [firmSeed]: the band's records are set in the order
/// the Decision 89 hash of the seed, the band, and each id
/// deals them, and the record standing at [record]'s own place
/// in the catalog's order lends its path. The deal is a pure
/// function of the seed and the catalog — the same seed deals
/// the same run everywhere, and no state is kept for it.
VentureRecord hardcoreVentureDonor(
  VentureRecord record, {
  required int firmSeed,
}) {
  final String bandKey = ventureEraBandKey(record);
  final List<VentureRecord> band = ventureEraBand(bandKey);
  if (record.seeded) {
    return variationPick(
      band,
      seed: firmSeed,
      key: 'venture-hardcore-seeded|${record.id}',
    );
  }
  final List<VentureRecord> dealt = List<VentureRecord>.of(band)
    ..sort((VentureRecord a, VentureRecord b) {
      final int hashA =
          variationHash('$firmSeed|venture-hardcore|$bandKey|${a.id}');
      final int hashB =
          variationHash('$firmSeed|venture-hardcore|$bandKey|${b.id}');
      if (hashA != hashB) {
        return hashA.compareTo(hashB);
      }
      return a.id.compareTo(b.id);
    });
  return dealt[band.indexOf(record)];
}

/// The stages one venture's holding lives by in a run: the
/// record's own stages, exactly as the catalog carries them,
/// on Classroom and Standard — and on Hardcore the record's
/// own stage calendar (kinds, dates, and the fees at its
/// closing) carrying the donor path's values and statements
/// past the closing, each scaled to this record's ticket.
/// The list's length and order never change under the deal,
/// so a holding's count of landed stages reads the same in
/// every mode.
List<VentureStage> effectiveVentureStages(
  VentureRecord record, {
  required Difficulty difficulty,
  required int firmSeed,
}) {
  if (difficulty != Difficulty.hardcore) {
    return record.stages;
  }
  final VentureRecord donor = hardcoreVentureDonor(record, firmSeed: firmSeed);
  final List<VentureStage> donorPath = <VentureStage>[
    for (final VentureStage stage in donor.stages)
      if (stage.kind != VentureStageKind.feesAtClosing) stage,
  ];
  final List<VentureStage> ownPath = <VentureStage>[
    for (final VentureStage stage in record.stages)
      if (stage.kind != VentureStageKind.feesAtClosing) stage,
  ];
  final List<VentureStage> dealt = <VentureStage>[];
  int pathIndex = 0;
  for (final VentureStage stage in record.stages) {
    if (stage.kind == VentureStageKind.feesAtClosing) {
      dealt.add(stage);
      continue;
    }
    final int donorIndex = ownPath.length == 1
        ? donorPath.length - 1
        : (pathIndex * (donorPath.length - 1)) ~/ (ownPath.length - 1);
    final VentureStage donorStage = donorPath[donorIndex];
    dealt.add(
      VentureStage(
        kind: stage.kind,
        date: stage.date,
        valueAfterCents: (donorStage.valueAfterCents *
                record.allottedCents /
                donor.allottedCents)
            .round(),
        feeCents: stage.feeCents,
        note: donorStage.note,
      ),
    );
    pathIndex += 1;
  }
  return dealt;
}
