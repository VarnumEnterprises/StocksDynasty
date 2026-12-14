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
    this.election,
  });

  final VentureStageKind kind;

  /// The stage's real date: the stage lands on the first
  /// morning the clock stands on or past it.
  final GameDate date;

  /// The holding's standing value after this stage, in cents.
  /// On an election stage this is the HOLDOUT value: the
  /// mark the claim stands at where the player holds out.
  final int valueAfterCents;

  /// The fee this stage pays into firm cash, in cents: the
  /// fees stage's own figure, zero on marks and outcomes —
  /// an outcome pays through its value, which the landing
  /// credits whole.
  final int feeCents;

  /// The stage's statement, carried by its memorandum. On
  /// an election stage this is the holdout statement: the
  /// words of the landing where the player holds out.
  final String note;

  /// The election this stage presents, where it presents
  /// one (Decision 113): the stage does not land on its date
  /// of itself — it stands at the desk as an election until
  /// the player takes it or holds out, and the landing then
  /// runs on the branch chosen. Null on every stage that
  /// lands of itself, which is every stage but Peru's.
  final VentureElection? election;
}

/// An election a stage presents at the desk (Decision 113):
/// an adjustment offered to the holders of a defaulted
/// claim, to take on its stated terms or to hold out
/// against. The taken branch's value and statement stand
/// here; the holdout branch's stand on the stage itself —
/// its value the claim's standing mark, its statement the
/// stage's note.
class VentureElection {
  const VentureElection({
    required this.offerCopy,
    required this.takenValueCents,
    required this.takenNote,
  });

  /// The election's terms, as the desk presents them: what
  /// is offered, in the record's own terms.
  final String offerCopy;

  /// The holding's standing value where the player takes
  /// the offer, in cents.
  final int takenValueCents;

  /// The taken landing's statement, carried by its
  /// memorandum.
  final String takenNote;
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
  for (final VentureRecord record in kVentureCatalog) {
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
        note:
            'The parts trade runs strong, and the holding '
            'is marked up with it.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 1932, month: 7, day: 15),
        valueAfterCents: 30000,
        note:
            'The radio trade\'s wreckage reaches the parts '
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
        note:
            'The consolidation settles, and the '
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
        note:
            'The books closed on the sugar bonds, and the '
            'fees landed.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1930, month: 6, day: 16),
        valueAfterCents: 280000,
        note:
            'Sugar stands at depression prices, and the '
            'bonds are marked down with the island trade.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 1934, month: 6, day: 15),
        valueAfterCents: 140000,
        note:
            'The sugar bonds settle at a fraction of '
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
        note:
            'The trust is marked down with the whole '
            'market at the trough.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 1936, month: 6, day: 15),
        valueAfterCents: 260000,
        note:
            'The trust settles its Era 1 account at a '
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
    offerCopy:
        'Subscriptions are invited to the First '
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
        note:
            'The books closed on the lake bonds, and the '
            'fees landed.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1929, month: 10, day: 15),
        valueAfterCents: 540000,
        note:
            'Lake tonnage stands at the era\'s peak, and '
            'the bonds are marked up with the trade.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 1933, month: 6, day: 15),
        valueAfterCents: 225000,
        note:
            'Interest was suspended in the lake trade\'s '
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
    instrumentLine:
        'Equipment Trust Certificates — Serial '
        'Maturities',
    offerDate: GameDate(year: 1926, month: 3, day: 9),
    closingDate: GameDate(year: 1926, month: 4, day: 6),
    allottedCents: 500000,
    offerCopy:
        'The trustee takes title to the rolling stock '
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
        note:
            'The equipment trust closed, and the fees '
            'landed.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1930, month: 12, day: 15),
        valueAfterCents: 500000,
        note:
            'Every serial and warrant paid at its date; '
            'the certificates stand at par.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 1936, month: 12, day: 15),
        valueAfterCents: 500000,
        note:
            'Retired in full at par — the era\'s dullest '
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
    offerCopy:
        'The Province stands behind these bonds with '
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
        note:
            'The Ontario books closed, and the fees '
            'landed.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1931, month: 6, day: 15),
        valueAfterCents: 500000,
        note:
            'Coupons paid at every date; the Province\'s '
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
    offerCopy:
        'The Republic offers its external bonds '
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
        note:
            'The Peruvian books closed, and the fees '
            'landed.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1930, month: 12, day: 15),
        valueAfterCents: 450000,
        note:
            'The region\'s credit is cracking: Bolivia '
            'failed its sinking fund this month, and the '
            'Peruvian bonds are marked down with it.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1931, month: 6, day: 15),
        valueAfterCents: 75000,
        note:
            'Peru has suspended service on its external '
            'debt.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1933, month: 12, day: 15),
        valueAfterCents: 34000,
        note:
            'The bonds sell at less than five percent of '
            'face.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1936, month: 12, day: 15),
        valueAfterCents: 34000,
        note:
            'The holding stands in default at the era\'s '
            'end; its settlement belongs to a later era, '
            'and the book carries it forward at this mark.',
      ),
      // The Era 2 continuation (ERA2-VENTURE-CATALOG Part
      // II): inside Era 2 the record carries exactly one
      // stage of substance, and it resolves nothing. The
      // resolution stages of 1951 to 1953 are Era 3 stages,
      // entered in Era 3's book under Decision 112.
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1947, month: 6, day: 15),
        valueAfterCents: 34000,
        note:
            'Peru has put a unilateral settlement plan '
            'into operation \u2014 par for par, the coupons '
            'cut to a fraction, the arrears ignored \u2014 '
            'and the bondholders\u2019 representatives in '
            'the United States and Britain have rejected it '
            'on exactly those grounds. Service does not '
            'resume, and the claim stands at its mark.',
      ),
      // The Era 3 continuation (ERA3-VENTURE-CATALOG Part
      // II; Decision 113): the negotiated road the 1947
      // rejection opened — the talks of 1951, the agreement
      // of that November, and the Peruvian Congress's
      // approval at the end of 1952 — landing at the
      // election of January 19, 1953. The marks the claim
      // stands at through these stages are the desk's
      // balance figures (the catalog's Tuning Register
      // T-7): the claim's standings and the settlement's
      // terms are documented; its marks are the build's.
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1951, month: 11, day: 14),
        valueAfterCents: 34000,
        note:
            'Negotiations opened in New York in the '
            'summer have come to an agreement, signed and '
            'announced this day: an adjustment of the '
            'external debt on stated terms, where the '
            'unilateral plan of 1947 was rejected. The '
            'claim stands at its mark while the Peruvian '
            'Congress takes the agreement up.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1952, month: 12, day: 15),
        valueAfterCents: 34000,
        note:
            'The Peruvian Congress has approved the '
            'adjustment. The offer to the holders is to '
            'become effective in January, and the desk will '
            'present it as what it is: an election.',
      ),
      // The election itself (Decision 113): the stage does
      // not land of itself. Its note is the holdout
      // statement; the taken branch stands in the election.
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1953, month: 1, day: 19),
        valueAfterCents: 34000,
        note:
            'The firm holds out. The old bonds are kept, '
            'unexchanged; no service resumes on them under '
            'the plan, and the claim stands in the Ledger '
            'at its mark, in default, the election\u2019s '
            'window passed.',
        election: VentureElection(
          offerCopy:
              'The adjustment offer is effective '
              'this day. For the old dollar bonds, Peru '
              'offers new bonds bearing three percent from '
              'January 1, 1953, in exchange on a par-for-par '
              'basis; of the arrears of two decades, some '
              'ten percent is to be paid in '
              'non-interest-bearing scrip certificates, '
              'redeemed in annual installments over fifteen '
              'years from 1953, and the balance of the '
              'arrears is cancelled. The firm may surrender '
              'its bonds and take the new ones, or hold out '
              'and keep the old claim as it stands.',
          takenValueCents: 450000,
          takenNote:
              'The firm takes the adjustment. The '
              'old dollar bonds are surrendered, and new '
              'three percent bonds stand in their place, '
              'par for par: the principal whole in name, '
              'the coupon cut from its old rate to three '
              'percent, and two decades of arrears settled '
              'at a tenth in scrip. The holding stands in '
              'the book from this day as a performing '
              'foreign credit on the new bonds\u2019 terms, '
              'at the desk\u2019s mark for the exchange.',
        ),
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
    offerCopy:
        'A German city offers its dollar bonds in '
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
        note:
            'The German books closed, and the fees '
            'landed.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1933, month: 6, day: 15),
        valueAfterCents: 375000,
        note:
            'The Transfer Moratorium Decree: half the '
            'service in foreign exchange, half in '
            'Conversion Office scrip.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1934, month: 6, day: 15),
        valueAfterCents: 200000,
        note:
            'The Reichsbank has suspended cash transfer '
            'altogether; interest is paid into the '
            'Conversion Office in marks.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1936, month: 12, day: 15),
        valueAfterCents: 200000,
        note:
            'The claim stands alive in transfer default '
            'at the era\'s end, and the book carries it '
            'forward at this mark.',
      ),
      // The Era 3 continuation (ERA3-VENTURE-CATALOG Part
      // II; Decision 113): the London Agreement landing —
      // no election, the treaty lands as it lands. The
      // marks are the desk's balance figures (Tuning
      // Register T-7): the Agreement, its dates, and its
      // terms are documented; the claim's marks are the
      // build's.
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1953, month: 2, day: 27),
        valueAfterCents: 200000,
        note:
            'The Agreement on German External Debts is '
            'signed at London this day. The municipal '
            'claims stand inside it: service to resume on '
            'the Agreement\u2019s terms, the maturities '
            'extended, the arrears dealt with under its '
            'schedules.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1953, month: 3, day: 31),
        valueAfterCents: 375000,
        note:
            'Service on the municipal dollar bonds '
            'resumes this day at seventy-five percent of '
            'the original contractual rate of interest, '
            'the maturities extended and the bonds subject '
            'to the validation procedures of the companion '
            'treaty. The claim stands from this day as a '
            'performing adjusted holding, marked at the '
            'desk\u2019s figure for the resumption.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1953, month: 9, day: 16),
        valueAfterCents: 375000,
        note:
            'The Agreement has entered into force, on '
            'ratification by the Federal Republic, the '
            'United States, the United Kingdom, and '
            'France. The default that stood since 1934 '
            'stands closed in this book; the holding runs '
            'on under the Agreement\u2019s terms into the '
            'eras ahead.',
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
    offerCopy:
        'The company makes receivers and parts for '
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
        note:
            'The radio underwriting closed, and the fees '
            'landed — the desk\'s first taste of the '
            'fee-first shape.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1929, month: 9, day: 16),
        valueAfterCents: 1250000,
        note:
            'The retained allotment stands at a multiple '
            'of its cost in the mania\'s last month.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 1932, month: 7, day: 15),
        valueAfterCents: 25000,
        note:
            'The retained allotment is carried to a '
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
    instrumentLine:
        'One Class of Stock — No Bonds, No '
        'Preferred',
    offerDate: GameDate(year: 1927, month: 1, day: 25),
    closingDate: GameDate(year: 1927, month: 2, day: 10),
    allottedCents: 500000,
    offerCopy:
        'A new investment trust is formed by Lehman '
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
        note:
            'The formation closed, and the concession '
            'landed.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1932, month: 7, day: 15),
        valueAfterCents: 220000,
        note:
            'Drawn down with the whole market — and no '
            'leverage to compound it.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 1936, month: 12, day: 15),
        valueAfterCents: 550000,
        note:
            'Standing whole, with dividends paid through '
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
    instrumentLine:
        'The Formation Financing — '
        'Keith-Albee-Orpheum and the Film Booking Offices',
    offerDate: GameDate(year: 1928, month: 10, day: 24),
    closingDate: GameDate(year: 1928, month: 11, day: 15),
    allottedCents: 750000,
    offerCopy:
        'The Keith-Albee-Orpheum circuit and the '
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
        note:
            'The formation financing closed, and the '
            'fees landed.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1929, month: 12, day: 16),
        valueAfterCents: 825000,
        note:
            'The new circuit\'s first year: sound-era '
            'conversion spending runs heavy.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 1933, month: 1, day: 16),
        valueAfterCents: 75000,
        note:
            'RKO is in receivership; the business plays '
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
    instrumentLine:
        'Shares of a Sponsored Trading '
        'Corporation',
    offerDate: GameDate(year: 1928, month: 12, day: 4),
    closingDate: GameDate(year: 1928, month: 12, day: 20),
    allottedCents: 500000,
    offerCopy:
        'A great house offers the shares of its '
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
        note:
            'The selling concession landed at the '
            'closing.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1929, month: 2, day: 15),
        valueAfterCents: 1069711,
        note:
            'The shares stand at 222.50 — the sponsor\'s '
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
        note:
            'The shares stand at 1.75, and the sponsor '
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
    instrumentLine:
        'Debentures of a Middle Western Utility '
        'Holding Company',
    offerDate: GameDate(year: 1928, month: 5, day: 7),
    closingDate: GameDate(year: 1928, month: 6, day: 11),
    allottedCents: 500000,
    offerCopy:
        'Debentures of a Middle Western utility '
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
        note:
            'The debenture books closed, and the fees '
            'landed.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1931, month: 12, day: 15),
        valueAfterCents: 425000,
        note:
            'Coupons paid; the holding layer above the '
            'operating companies begins to wobble.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 1932, month: 4, day: 15),
        valueAfterCents: 150000,
        note:
            'Receivership at the holding layer. The '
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
    offerCopy:
        'A syndicate participation in an aviation '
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
        note:
            'The aviation syndicate closed, and the fees '
            'landed.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1929, month: 9, day: 16),
        valueAfterCents: 650000,
        note:
            'The participation is marked up with the '
            'season.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 1932, month: 7, day: 15),
        valueAfterCents: 25000,
        note:
            'The participation stands at a small '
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
    instrumentLine:
        '5 Percent Secured Sinking Fund Gold '
        'Debentures — \$50,000,000 at 98',
    offerDate: GameDate(year: 1929, month: 3, day: 1),
    closingDate: GameDate(year: 1929, month: 3, day: 20),
    allottedCents: 500000,
    offerCopy:
        'Fifty million dollars of 5 percent Secured '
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
        note:
            'The debenture books closed, and the '
            'concession landed.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1932, month: 3, day: 15),
        valueAfterCents: 200000,
        note:
            'Kreuger is dead in Paris. The collateral '
            'list cabled to the Exchange shows substituted '
            'bonds where French government bonds had stood.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 1932, month: 5, day: 16),
        valueAfterCents: 100000,
        note:
            'Bankruptcy. The substituted collateral is '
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
    instrumentLine:
        'Preferred and Common Shares of an '
        'Investment Trust',
    offerDate: GameDate(year: 1929, month: 7, day: 26),
    closingDate: GameDate(year: 1929, month: 8, day: 15),
    allottedCents: 500000,
    offerCopy:
        'An investment trust launched by a great '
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
        note:
            'The trust\'s books closed, and the fees '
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
        note:
            'The common stands at fifty cents, with '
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
    instrumentLine:
        '1,000,000 Shares at \$104 — One Class '
        'of Stock',
    offerDate: GameDate(year: 1929, month: 9, day: 25),
    closingDate: GameDate(year: 1929, month: 10, day: 10),
    allottedCents: 500000,
    offerCopy:
        'One million shares at 104 dollars: one '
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
        note:
            'The selling concession landed at the '
            'closing.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1931, month: 12, day: 15),
        valueAfterCents: 385000,
        note:
            'The corporation held its cash through the '
            'crash and has bought into the decline.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1935, month: 12, day: 31),
        valueAfterCents: 449519,
        note:
            'Net asset value stands at 93 to 94 dollars '
            'for every original share.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 1936, month: 11, day: 7),
        valueAfterCents: 738894,
        note:
            'Net assets of 134.34 dollars for every '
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
    instrumentLine:
        'Shares of a Utility Holding and '
        'Investment House',
    offerDate: GameDate(year: 1929, month: 9, day: 10),
    closingDate: GameDate(year: 1929, month: 9, day: 27),
    allottedCents: 500000,
    offerCopy:
        'The W. B. Foshay Company of Minneapolis '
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
        note:
            'The company is in receivership, five weeks '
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
    instrumentLine:
        'Preferred Shares of an Industrial '
        'Company',
    offerDate: GameDate(year: 1929, month: 10, day: 16),
    closingDate: GameDate(year: 1929, month: 12, day: 16),
    allottedCents: 500000,
    offerCopy:
        'An industrial preferred issue, priced in an '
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
        note:
            'The issue stands unsold at the offering '
            'price; the syndicate holds its inventory '
            'through the break.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 1929, month: 12, day: 16),
        valueAfterCents: 200000,
        note:
            'The syndicate dissolves at a loss, and the '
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
    instrumentLine:
        'International 5½ Percent Loan 1930 — '
        'the American Tranche at 90',
    offerDate: GameDate(year: 1930, month: 6, day: 12),
    closingDate: GameDate(year: 1930, month: 6, day: 27),
    allottedCents: 500000,
    offerCopy:
        'The American tranche of the German '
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
        note:
            'The loan\'s books closed, and the selling '
            'group\'s concession landed.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1934, month: 6, day: 14),
        valueAfterCents: 275000,
        note:
            'The Reichsbank suspends cash transfer on '
            'the Dawes and Young service alike.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1936, month: 12, day: 15),
        valueAfterCents: 275000,
        note:
            'The claim stands carried in transfer '
            'default at the era\'s end, and the book '
            'carries it forward at this mark.',
      ),
      // The Era 3 continuation (ERA3-VENTURE-CATALOG Part
      // II; Decision 113): the London Agreement conversion —
      // no election, and the record expressly NOT closed:
      // the conversion closes the default, and the claim
      // stands as a performing five percent holding to its
      // extended maturity, its deferred-interest tail
      // standing at the record's end in Era 9's book. The
      // marks are the desk's balance figures (Tuning
      // Register T-7).
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1953, month: 1, day: 1),
        valueAfterCents: 400000,
        note:
            'The conversion stands from this day: '
            'interest on the dollar tranche at five '
            'percent from January 1, 1953, ahead of the '
            'signature that confirms it. The claim is '
            'marked up on the conversion, at the desk\u2019s '
            'figure for a performing loan.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1953, month: 2, day: 27),
        valueAfterCents: 425000,
        note:
            'The Agreement on German External Debts is '
            'signed at London: the maturity extended from '
            '1965 to 1980, the arrears of interest '
            'recalculated at four and a half percent '
            'simple, funding bonds issued for the arrears '
            'of 1945 to 1952, and the Bank for '
            'International Settlements continuing as '
            'trustee for the conversion bonds.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1953, month: 9, day: 16),
        valueAfterCents: 425000,
        note:
            'The Agreement has entered into force. The '
            'transfer default that stood since 1934 stands '
            'closed; the loan stands as a performing five '
            'percent holding to 1980 — and the record '
            'itself does not close here: a portion of the '
            'interest of 1945 to 1952 stands deferred '
            'until a reunification the Agreement does not '
            'date, and the tail of it belongs to a later '
            'book.',
      ),
      // The tail (Decision 113): Era 9's stage, entered in
      // the record now so the record closes where the
      // record itself ends — the last payment of the
      // deferred interest, October 3, 2010.
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 2010, month: 10, day: 3),
        valueAfterCents: 500000,
        note:
            'The deferred interest of 1945 to 1952, '
            'funded into twenty-year bonds on the '
            'reunification of Germany in 1990, is paid '
            'out at last: the final payment lands this '
            'day, and the Young Loan\u2019s long record '
            'closes with it, ninety years after the loan '
            'was made and eighty after this house took '
            'its part.',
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
    instrumentLine:
        'Equipment Trust Certificates of a '
        'Strong Road',
    offerDate: GameDate(year: 1931, month: 3, day: 9),
    closingDate: GameDate(year: 1931, month: 4, day: 6),
    allottedCents: 500000,
    offerCopy:
        'Equipment trust certificates of a strong '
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
        note:
            'The equipment trust closed, and the fees '
            'landed.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1936, month: 12, day: 15),
        valueAfterCents: 500000,
        note:
            'Every serial and warrant paid at its date; '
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
    instrumentLine:
        'Refunding Bonds of an Operating '
        'Electric Utility',
    offerDate: GameDate(year: 1931, month: 8, day: 10),
    closingDate: GameDate(year: 1931, month: 9, day: 14),
    allottedCents: 500000,
    offerCopy:
        'A refunding issue of an operating electric '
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
        note:
            'Coupons paid at every date; the bonds stand '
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
    instrumentLine:
        'First Mortgage Bonds of a Public '
        'Utility',
    offerDate: GameDate(year: 1932, month: 5, day: 9),
    closingDate: GameDate(year: 1932, month: 6, day: 13),
    allottedCents: 500000,
    offerCopy:
        'A public utility operating bond, offered in '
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
        note:
            'The books closed, and the fees landed at '
            'the trough\'s wide spread.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1936, month: 12, day: 15),
        valueAfterCents: 500000,
        note:
            'Coupons paid at every date; the bonds stand '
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
    instrumentLine:
        'A Small Industrial Issue, Registered '
        'under the Securities Act',
    offerDate: GameDate(year: 1933, month: 12, day: 5),
    closingDate: GameDate(year: 1933, month: 12, day: 22),
    allottedCents: 500000,
    offerCopy:
        'A small industrial issue, sold under the '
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
        note:
            'The registered issue closed, and the fees '
            'landed at the regulated era\'s thin '
            'compensation.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1936, month: 12, day: 15),
        valueAfterCents: 510000,
        note:
            'The holding performs under its statutory '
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
    instrumentLine:
        'Refunding at 3½ Percent — a '
        'Participation',
    offerDate: GameDate(year: 1935, month: 6, day: 10),
    closingDate: GameDate(year: 1935, month: 7, day: 8),
    allottedCents: 500000,
    offerCopy:
        'A participation in the refunding of a 1920s '
        'high-coupon utility issue at 3½ percent. '
        'Refunding is the market\'s convalescence — '
        'unglamorous, enormous in aggregate, and the first '
        'business in five years that a small house can '
        'plan a year around.',
    citation:
        'Federal Reserve Bank of New York, Annual '
        'Report 1935',
    offerStanding: 'Construction',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 1935, month: 7, day: 8),
        valueAfterCents: 500000,
        feeCents: 4500,
        note:
            'The refunding closed, and the fees landed '
            'at the documented regulated level for bonds.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1936, month: 12, day: 15),
        valueAfterCents: 500000,
        note:
            'The new bonds perform; the old 6 percents '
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
    instrumentLine:
        'New-Capital Shares of an Industrial '
        'Company',
    offerDate: GameDate(year: 1936, month: 5, day: 11),
    closingDate: GameDate(year: 1936, month: 6, day: 8),
    allottedCents: 500000,
    offerCopy:
        'An industrial new-capital issue in a '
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
        note:
            'The holding stands at a fair mark, its '
            'resolution in the next era\'s record.',
      ),
    ],
  ),
];

// ------------------------------------------------------------
// The Era 2 venture catalog (ERA2-VENTURE-CATALOG-2026-12-13
// -v1): the regulated era's own records, 1937 to 1949, on the
// Era 1 form entire. The ticket stands at Ruling R-1's $5,000
// on every record (Tuning Register T-1); the fees stand at
// the era's calibration on the Commission's flotation anchor
// of about 2.1 percent on bonds (T-2), thinner where the
// record says the spread was squeezed; the marks are the
// balance figures of T-3 and T-4, tuned on each record's
// documented path. The research dates most offers by month
// and year only and expressly does not carry exact days
// (U-1/U-2): the build dates a month-precision offer on the
// month's first morning and its closing at the month's middle
// in the Era 1 manner, a year-precision offer on the year's
// first morning and its closing at the year's middle — the
// convention stands named in the build report, and no day
// the record does not carry is presented as the record's.
// Era-end final outcomes stand at December 15, 1949, Era 1's
// own era-end mark convention. No offering stands dated 1942:
// the absence is the record.
// ------------------------------------------------------------
const List<VentureRecord> kEra2VentureCatalog = <VentureRecord>[
  // ------------------------------------------------------------
  // E2-01 — Philadelphia Electric Company refunding
  // (DOCUMENTED in offer; DOCUMENTED by class in outcome).
  // ------------------------------------------------------------
  VentureRecord(
    id: 'philadelphia-electric-refunding',
    catalogRef: 'E2-01',
    name: 'Philadelphia Electric Company Refunding',
    instrumentLine:
        'First and Refunding Mortgage Bonds of '
        'an Electric Utility',
    offerDate: GameDate(year: 1937, month: 3, day: 1),
    closingDate: GameDate(year: 1937, month: 3, day: 15),
    allottedCents: 500000,
    offerCopy:
        'In the second week of March 1937 this read '
        'as the recovery\u2019s certificate \u2014 the biggest '
        'housekeeping issue of the season, offered into a '
        'market at its recovery high, by the steadiest class '
        'of borrower the regulated market knew.',
    citation:
        'Board of Governors, Memorandum to Chairman '
        'Eccles, Apr 1937 \u00b7 Federal Reserve Bank of New '
        'York, Annual Report 1937',
    offerStanding: 'Documented',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 1937, month: 3, day: 15),
        valueAfterCents: 500000,
        feeCents: 10000,
        note:
            'The refunding books closed, and the fees '
            'landed at the regulated era\u2019s bond '
            'compensation.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1937, month: 10, day: 15),
        valueAfterCents: 490000,
        note:
            'High-grade bonds held their ground better '
            'than equities in the autumn break, and the '
            'window this issue got through was already '
            'closing behind it.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 1949, month: 12, day: 15),
        valueAfterCents: 500000,
        note:
            'Performing at par at the era\u2019s end, the '
            'refunded coupons saving the company money in '
            'every year of the era.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E2-02 — an industrial new-capital issue at the peak
  // (CONSTRUCTION; the market's path DOCUMENTED).
  // ------------------------------------------------------------
  VentureRecord(
    id: 'industrial-issue-at-the-peak',
    catalogRef: 'E2-02',
    name: 'An Industrial New-Capital Issue at the Peak',
    instrumentLine:
        'New Capital Shares of an Industrial '
        'Company',
    offerDate: GameDate(year: 1937, month: 2, day: 1),
    closingDate: GameDate(year: 1937, month: 2, day: 15),
    allottedCents: 500000,
    offerCopy:
        'In February 1937 a new industrial issue read '
        'as the recovery made tangible \u2014 dividends across '
        'American industry had risen from \$2.8 billion in '
        '1935 to \$4.5 billion in 1936, and the circular '
        'asked nobody to believe in anything the morning\u2019s '
        'paper did not also believe.',
    citation:
        'The Recession of 1937: A Reassessment, 2026 '
        '\u00b7 Federal Reserve Bank of New York, Annual '
        'Report 1937',
    offerStanding: 'Construction',
    outcomeStanding: 'Construction',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 1937, month: 2, day: 15),
        valueAfterCents: 500000,
        feeCents: 10000,
        note:
            'The books closed at the recovery\u2019s high, '
            'and the fees landed.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1938, month: 3, day: 15),
        valueAfterCents: 250000,
        note:
            'The retained allotment stands at a fraction '
            'of cost at the recession\u2019s trough; the '
            'syndicate\u2019s own unsold balance was long '
            'since distributed at concessions.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1941, month: 6, day: 15),
        valueAfterCents: 425000,
        note:
            'Defense orders are rebuilding the issuer\u2019s '
            'book, and the allotment is recovering toward '
            'cost.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 1949, month: 12, day: 15),
        valueAfterCents: 550000,
        note:
            'The holding stands above cost on the postwar '
            'market: the era\u2019s one equity lesson in what '
            'a peak price costs in time rather than in '
            'principal.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E2-03 — a recession-window syndicate (CONSTRUCTION in the
  // ticket; the mechanism DOCUMENTED).
  // ------------------------------------------------------------
  VentureRecord(
    id: 'recession-window-syndicate',
    catalogRef: 'E2-03',
    name: 'A Recession-Window Syndicate',
    instrumentLine:
        'Preferred Shares of an Industrial '
        'Company',
    offerDate: GameDate(year: 1937, month: 10, day: 1),
    closingDate: GameDate(year: 1937, month: 11, day: 15),
    allottedCents: 500000,
    offerCopy:
        'On the pricing date the issue read as a '
        'bargain deliberately struck \u2014 a sound industrial '
        'name at recession terms. Nothing in the circular '
        'priced the recession\u2019s second year, because in '
        'October 1937 the trade still read the decline as a '
        'correction inside a recovery.',
    citation:
        'Federal Reserve Bank of New York, Annual '
        'Report 1937 \u00b7 Commercial and Financial '
        'Chronicle, Oct 1937',
    offerStanding: 'Construction',
    outcomeStanding: 'Construction',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1937, month: 11, day: 15),
        valueAfterCents: 300000,
        note:
            'The syndicate\u2019s accounting: the fees were '
            'not earned in full. The issue stands unsold at '
            'the offering price, the syndicate holding '
            'inventory into the decline.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 1937, month: 11, day: 30),
        valueAfterCents: 175000,
        note:
            'The syndicate dissolves at a loss, the '
            'desk\u2019s participation returning a fraction of '
            'its commitment. The regulated market\u2019s '
            'windows could still break; they broke in weeks '
            'instead of days.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E2-04 — United States Steel Corporation debentures
  // (DOCUMENTED in offer; DOCUMENTED by class in outcome;
  // the offering's month is not carried — U-2).
  // ------------------------------------------------------------
  VentureRecord(
    id: 'us-steel-debentures',
    catalogRef: 'E2-04',
    name: 'United States Steel Corporation Debentures',
    instrumentLine:
        'Debentures of the United States Steel '
        'Corporation',
    offerDate: GameDate(year: 1938, month: 1, day: 1),
    closingDate: GameDate(year: 1938, month: 6, day: 15),
    allottedCents: 500000,
    offerCopy:
        'The year\u2019s signature deal read as the '
        'new investment banking announcing itself \u2014 a '
        'house founded in 1935 out of the Morgan split '
        'leading the country\u2019s largest industrial '
        'borrower, in the trough year, on size and grade '
        'rather than on story. A small house\u2019s ticket in '
        'a 102-name syndicate was the era\u2019s ordinary way '
        'of standing in great deals.',
    citation:
        'Morgan Stanley (house history), 1938 \u00b7 '
        'Federal Reserve Bank of New York, Annual Report 1938',
    offerStanding: 'Documented',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 1938, month: 6, day: 15),
        valueAfterCents: 500000,
        feeCents: 7500,
        note: 'The selling concession landed at the closing.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1944, month: 6, day: 15),
        valueAfterCents: 500000,
        note:
            'The steel industry\u2019s war: the credit '
            'beyond argument, the bonds\u2019 price governed '
            'by the peg.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 1949, month: 12, day: 15),
        valueAfterCents: 500000,
        note: 'Performing at par at the era\u2019s end.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E2-05 — an equipment trust participation (CONSTRUCTION in
  // the trust; the class DOCUMENTED).
  // ------------------------------------------------------------
  VentureRecord(
    id: 'equipment-trust-1938',
    catalogRef: 'E2-05',
    name: 'An Equipment Trust Participation',
    instrumentLine:
        'Equipment Trust Certificates, '
        'Philadelphia Plan',
    offerDate: GameDate(year: 1938, month: 1, day: 1),
    closingDate: GameDate(year: 1938, month: 6, day: 15),
    allottedCents: 500000,
    offerCopy:
        'In 1938 the equipment certificate was again '
        'nearly the only railroad paper a careful house '
        'would touch \u2014 the same sentence Era 1\u2019s 1931 '
        'record carried, and the era re-teaching it is the '
        'point.',
    citation:
        'Guaranty Trust Company of New York, 1914 '
        '\u00b7 Moody\u2019s Manual, 1939',
    offerStanding: 'Construction',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 1938, month: 6, day: 15),
        valueAfterCents: 500000,
        feeCents: 7500,
        note: 'The trust closed, and the fees landed.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1944, month: 6, day: 15),
        valueAfterCents: 500000,
        note:
            'Serial principal and dividend warrants paid '
            'at each maturity, through slump and war alike.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 1949, month: 12, day: 15),
        valueAfterCents: 500000,
        note:
            'The serials retired or retiring on schedule '
            'at par, the trust\u2019s equipment by then a '
            'decade into war and postwar traffic.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E2-06 — a utility operating company bond (CONSTRUCTION;
  // the class DOCUMENTED).
  // ------------------------------------------------------------
  VentureRecord(
    id: 'utility-operating-bond',
    catalogRef: 'E2-06',
    name: 'A Utility Operating Company Bond',
    instrumentLine:
        'First Mortgage Bonds of an Operating '
        'Electric Utility',
    offerDate: GameDate(year: 1939, month: 1, day: 1),
    closingDate: GameDate(year: 1939, month: 6, day: 15),
    allottedCents: 500000,
    offerCopy:
        'An operating utility\u2019s mortgage bond in '
        '1939 read as the market\u2019s furniture \u2014 '
        'unglamorous, rate-based, and spoken of in the trade '
        'chiefly when it was absent.',
    citation:
        'Federal Reserve Bank of New York, Annual '
        'Report 1938 \u00b7 Moody\u2019s Manual, 1940',
    offerStanding: 'Construction',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 1939, month: 6, day: 15),
        valueAfterCents: 500000,
        feeCents: 10000,
        note:
            'The books closed, and the fees landed; the '
            'coupons stand paid at every date since.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 1949, month: 12, day: 15),
        valueAfterCents: 500000,
        note:
            'Whole at par at the era\u2019s end. For every '
            'utility bond the desk was offered in these '
            'years, another went direct and was never '
            'offered at all.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E2-07 — a railroad refunding participation (CONSTRUCTION
  // in the ticket; the class DOCUMENTED, drawn on the strong
  // side of the era's division, as the record states).
  // ------------------------------------------------------------
  VentureRecord(
    id: 'railroad-refunding-1939',
    catalogRef: 'E2-07',
    name: 'A Railroad Refunding Participation',
    instrumentLine: 'Refunding Mortgage Bonds of a Railroad',
    offerDate: GameDate(year: 1939, month: 1, day: 1),
    closingDate: GameDate(year: 1939, month: 6, day: 15),
    allottedCents: 500000,
    offerCopy:
        'A rail refunding in 1939 read two ways and '
        'the trade knew both \u2014 war in Europe meant '
        'traffic, and traffic had saved rail credit before; '
        'against that stood a decade of receiverships, in '
        'the same manuals, in the same ink.',
    citation:
        'Morgan Stanley (house history), 1939 \u00b7 '
        'Moody\u2019s Manual, 1940',
    offerStanding: 'Construction',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 1939, month: 6, day: 15),
        valueAfterCents: 500000,
        feeCents: 10000,
        note:
            'The refunding books closed, and the fees '
            'landed.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1944, month: 6, day: 15),
        valueAfterCents: 510000,
        note:
            'War traffic: the road\u2019s earnings at '
            'levels the 1930s never saw.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 1949, month: 12, day: 15),
        valueAfterCents: 500000,
        note:
            'Performing at the era\u2019s end; the postwar '
            'traffic decline is a mark question for the '
            'next era\u2019s book, not this one\u2019s.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E2-08 — a defense-adjacent industrial bond (CONSTRUCTION;
  // the class DOCUMENTED).
  // ------------------------------------------------------------
  VentureRecord(
    id: 'defense-industrial-bond',
    catalogRef: 'E2-08',
    name: 'A Defense-Adjacent Industrial Bond',
    instrumentLine:
        'Bonds of a Machinery and Electrical '
        'Equipment Maker',
    offerDate: GameDate(year: 1940, month: 1, day: 1),
    closingDate: GameDate(year: 1940, month: 6, day: 15),
    allottedCents: 500000,
    offerCopy:
        'In 1940 the circular\u2019s selling point was '
        'a word the 1930s had not used \u2014 preparedness '
        '\u2014 and a careful house read the bond as a claim '
        'on appropriations not yet voted, which in the event '
        'were voted beyond the circular\u2019s imagining.',
    citation:
        'Securities and Exchange Commission, '
        'Statistical Bulletin, 1945 \u00b7 Commercial and '
        'Financial Chronicle, 1940',
    offerStanding: 'Construction',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 1940, month: 6, day: 15),
        valueAfterCents: 500000,
        feeCents: 10000,
        note: 'The books closed, and the fees landed.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1941, month: 12, day: 15),
        valueAfterCents: 500000,
        note:
            'Pearl Harbor: the issuer\u2019s order book '
            'transformed in a week, the bond\u2019s mark '
            'governed by the peg rather than by the book.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 1949, month: 12, day: 15),
        valueAfterCents: 500000,
        note:
            'Performing at par, the issuer reconverted and '
            'selling into the postwar capital-goods market.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E2-09 — a utility issue sold at competitive bidding under
  // Rule U-50 (CONSTRUCTION in the issue; the regime and the
  // class DOCUMENTED).
  // ------------------------------------------------------------
  VentureRecord(
    id: 'utility-competitive-bidding',
    catalogRef: 'E2-09',
    name: 'A Utility Issue at Competitive Bidding',
    instrumentLine:
        'Bonds Sold at Competitive Bidding under '
        'Rule U-50',
    offerDate: GameDate(year: 1941, month: 5, day: 1),
    closingDate: GameDate(year: 1941, month: 6, day: 15),
    allottedCents: 500000,
    offerCopy:
        'The trade\u2019s own argument is the '
        'contemporary view, and the record carries both '
        'sides as the era printed them: the Commission held '
        'that negotiated sale to an affiliated originating '
        'house had never tested the price; the Investment '
        'Bankers Association answered that compulsory '
        'bidding would over-price issues at investors\u2019 '
        'expense and concentrate distribution in few hands. '
        'A small house read its own interest in the second '
        'argument and its own experience in the first.',
    citation:
        'Securities and Exchange Commission, Aug 1941 '
        '(Healy) \u00b7 Investment Bankers Association of '
        'America, Jan 1941',
    offerStanding: 'Construction',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 1941, month: 6, day: 15),
        valueAfterCents: 500000,
        feeCents: 6000,
        note:
            'The selling concession landed \u2014 thinner '
            'than the negotiated era\u2019s: the bid squeezed '
            'the spread before the selling group saw it.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 1949, month: 12, day: 15),
        valueAfterCents: 500000,
        note:
            'Whole at par at the era\u2019s end, the '
            'coupons paid at every date.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E2-10 — a last peacetime refunding (CONSTRUCTION; the
  // class DOCUMENTED).
  // ------------------------------------------------------------
  VentureRecord(
    id: 'last-peacetime-refunding',
    catalogRef: 'E2-10',
    name: 'A Last Peacetime Refunding',
    instrumentLine:
        'Refunding Bonds of an Industrial '
        'Company',
    offerDate: GameDate(year: 1941, month: 10, day: 1),
    closingDate: GameDate(year: 1941, month: 11, day: 15),
    allottedCents: 500000,
    offerCopy:
        'A late-1941 refunding circular read as pure '
        'housekeeping \u2014 the last of a seven-year wave, '
        'priced off a yield curve nobody expected to survive '
        'whatever was coming, and taken anyway because the '
        'saving was arithmetic, not opinion.',
    citation:
        'Securities and Exchange Commission, Oct 1941 '
        '(Burke) \u00b7 Commercial and Financial Chronicle, '
        '1941',
    offerStanding: 'Construction',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 1941, month: 11, day: 15),
        valueAfterCents: 500000,
        feeCents: 10000,
        note:
            'The refunding books closed, and the fees '
            'landed.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1941, month: 12, day: 7),
        valueAfterCents: 495000,
        note:
            'December 7, 1941: the closing stands a month '
            'before the calendar changes kind.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 1949, month: 12, day: 15),
        valueAfterCents: 500000,
        note:
            'The new bonds performing; the old high '
            'coupons called away eight years before.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E2-11 — an equipment trust for war traffic (CONSTRUCTION;
  // the class DOCUMENTED).
  // ------------------------------------------------------------
  VentureRecord(
    id: 'equipment-trust-war-traffic',
    catalogRef: 'E2-11',
    name: 'An Equipment Trust for War Traffic',
    instrumentLine:
        'Equipment Trust Certificates for War '
        'Traffic',
    offerDate: GameDate(year: 1943, month: 1, day: 1),
    closingDate: GameDate(year: 1943, month: 6, day: 15),
    allottedCents: 500000,
    offerCopy:
        'An equipment trust in 1943 was the one '
        'corporate circular whose story needed no selling '
        '\u2014 the traffic was in the morning\u2019s paper, '
        'in ton-miles, every day of the year.',
    citation:
        'National Bureau of Economic Research, 1947 '
        '\u00b7 Moody\u2019s Manual, 1944',
    offerStanding: 'Construction',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 1943, month: 6, day: 15),
        valueAfterCents: 500000,
        feeCents: 7500,
        note: 'The trust closed, and the fees landed.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1946, month: 6, day: 15),
        valueAfterCents: 500000,
        note:
            'Serials and warrants paid at each date '
            'through the war\u2019s traffic.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 1949, month: 12, day: 15),
        valueAfterCents: 500000,
        note:
            'Retiring on schedule at par, the equipment '
            'worn by the traffic it was bought for.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E2-12 — a between-drives refunding (CONSTRUCTION; the
  // class DOCUMENTED).
  // ------------------------------------------------------------
  VentureRecord(
    id: 'between-drives-refunding',
    catalogRef: 'E2-12',
    name: 'A Between-Drives Refunding',
    instrumentLine: 'Refunding Bonds of a High-Grade Utility',
    offerDate: GameDate(year: 1944, month: 8, day: 1),
    closingDate: GameDate(year: 1944, month: 9, day: 15),
    allottedCents: 500000,
    offerCopy:
        'A 1944 refunding circular read as a familiar '
        'instrument in an unfamiliar frame \u2014 the '
        'prospectus ordinary, the calendar around it '
        'entirely the government\u2019s.',
    citation:
        'Federal Reserve Bank of New York, Apr 1946 '
        '\u00b7 Securities and Exchange Commission, '
        'Statistical Bulletin, 1945',
    offerStanding: 'Construction',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 1944, month: 9, day: 15),
        valueAfterCents: 500000,
        feeCents: 10000,
        note:
            'The books closed between the drives, and the '
            'fees landed.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 1949, month: 12, day: 15),
        valueAfterCents: 500000,
        note:
            'Performing at par. In the war years, when a '
            'syndicate could open was set in Washington, not '
            'on Wall Street.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E2-13 — the private placement the desk did not see
  // (DOCUMENTED as an absence): the catalog's one zero line.
  // No ticket was offered at any size; the record carries no
  // stages and no fees, and it never stands as an offer —
  // the desk keeps it so the era's book does not overstate
  // the market the desk could reach.
  // ------------------------------------------------------------
  VentureRecord(
    id: 'private-placement-unseen',
    catalogRef: 'E2-13',
    name: 'The Private Placement the Desk Did Not See',
    instrumentLine: 'No Instrument \u2014 No Offer Was Made',
    offerDate: GameDate(year: 1944, month: 6, day: 30),
    closingDate: GameDate(year: 1944, month: 6, day: 30),
    allottedCents: 0,
    offerCopy:
        'The trade press argued the point all era '
        '\u2014 whether direct placement was issuers fleeing '
        'registration or institutions outbidding the public '
        'market \u2014 and the Commission\u2019s own answer, '
        'economic forces rather than evasion, is the view '
        'the record carries.',
    citation:
        'Securities and Exchange Commission, Annual '
        'Report 1944',
    offerStanding: 'Documented',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[],
  ),
  // ------------------------------------------------------------
  // E2-14 — a Victory-year refunding (CONSTRUCTION; the class
  // DOCUMENTED).
  // ------------------------------------------------------------
  VentureRecord(
    id: 'victory-year-refunding',
    catalogRef: 'E2-14',
    name: 'A Victory-Year Refunding',
    instrumentLine: 'Refunding Bonds of a Utility',
    offerDate: GameDate(year: 1945, month: 1, day: 1),
    closingDate: GameDate(year: 1945, month: 6, day: 15),
    allottedCents: 500000,
    offerCopy:
        'A 1945 refunding read as the war market\u2019s '
        'last routine \u2014 the rates still pegged, the '
        'saving still arithmetic, and the trade already '
        'reading the calendar past the drives to the '
        'reconversion it could smell.',
    citation:
        'Council of Economic Advisers, Economic '
        'Indicators, Nov 1948 \u00b7 Federal Reserve Bank of '
        'New York, Apr 1946',
    offerStanding: 'Construction',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 1945, month: 6, day: 15),
        valueAfterCents: 500000,
        feeCents: 10000,
        note:
            'The refunding books closed, and the fees '
            'landed.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 1949, month: 12, day: 15),
        valueAfterCents: 500000,
        note:
            'Performing at par, the refunded credit by '
            'then financing expansion with new money in the '
            'same name.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E2-15 — Kaiser-Frazer Corporation common stock, the two
  // public sales (DOCUMENTED in offer and outcome; the
  // ticket's arithmetic at T-3). Two closings, two
  // concessions: the era's clearest mixed record.
  // ------------------------------------------------------------
  VentureRecord(
    id: 'kaiser-frazer-common',
    catalogRef: 'E2-15',
    name: 'Kaiser-Frazer Corporation Common Stock',
    instrumentLine:
        'Common Shares of the Kaiser-Frazer '
        'Corporation',
    offerDate: GameDate(year: 1945, month: 9, day: 1),
    closingDate: GameDate(year: 1945, month: 9, day: 26),
    allottedCents: 500000,
    offerCopy:
        'In September 1945 Kaiser-Frazer read as the '
        'reconversion itself \u2014 Henry Kaiser\u2019s name, '
        'a great plant, a public that had not been able to '
        'buy a new car since 1942, and a queue for '
        'everything. The skepticism was in the record too: '
        'the first house approached declined the '
        'underwriting, and the trade knew it.',
    citation:
        'Stella v. Graham-Paige Motors Corp., 104 '
        'F. Supp. 957 (S.D.N.Y. 1952) \u00b7 Securities and '
        'Exchange Commission (Smeltzer, staff history), 2004',
    offerStanding: 'Documented',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 1945, month: 9, day: 26),
        valueAfterCents: 500000,
        feeCents: 10000,
        note:
            'The first sale closed \u2014 1,700,000 new '
            'shares to the public \u2014 and the selling '
            'concession landed.',
      ),
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 1946, month: 1, day: 23),
        valueAfterCents: 500000,
        feeCents: 10000,
        note:
            'The second sale closed \u2014 1,800,000 '
            'further shares, a great success, the two sales '
            'raising \$54.2 million in all \u2014 and the '
            'second concession landed.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1947, month: 6, day: 15),
        valueAfterCents: 350000,
        note:
            'Production is real, and the shares stand off '
            'their offering levels as the costs of the '
            'independents meet the prices of the majors.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 1949, month: 12, day: 15),
        valueAfterCents: 200000,
        note:
            'The retained allotment stands at a fraction '
            'of cost, the two concessions banked: fees won '
            'twice on a story that was true and insufficient '
            '\u2014 the cars were built, the demand was real, '
            'and the industry belonged to the majors.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E2-16 — an industrial expansion issue (CONSTRUCTION in
  // its figures, DOCUMENTED in its shape).
  // ------------------------------------------------------------
  VentureRecord(
    id: 'industrial-expansion-1946',
    catalogRef: 'E2-16',
    name: 'An Industrial Expansion Issue',
    instrumentLine: 'New-Money Issue of an Industrial Company',
    offerDate: GameDate(year: 1946, month: 4, day: 1),
    closingDate: GameDate(year: 1946, month: 5, day: 15),
    allottedCents: 500000,
    offerCopy:
        'A spring-1946 expansion circular read as the '
        'peace economy\u2019s prospectus \u2014 plant, '
        'equipment, and working capital for goods the public '
        'had done without for four years, offered to '
        'investors holding wartime savings and looking for '
        'exactly this paper.',
    citation:
        'Federal Reserve Bank of New York, Monthly '
        'Review, Jun 1946',
    offerStanding: 'Construction',
    outcomeStanding: 'Construction',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 1946, month: 5, day: 15),
        valueAfterCents: 500000,
        feeCents: 10000,
        note:
            'The books closed in the era\u2019s most '
            'confident season, and the fees landed.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1946, month: 10, day: 15),
        valueAfterCents: 400000,
        note:
            'The autumn break: the retained allotment '
            'under water within months.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 1949, month: 12, day: 15),
        valueAfterCents: 500000,
        note:
            'The allotment recovered to about cost on the '
            '1949 market, the issuer expanded and servicing: '
            'the new money of 1946 was real, and its first '
            'marks were still the marks of a peak.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E2-17 — a utility new-money bond (CONSTRUCTION; the class
  // DOCUMENTED).
  // ------------------------------------------------------------
  VentureRecord(
    id: 'utility-new-money-1946',
    catalogRef: 'E2-17',
    name: 'A Utility New-Money Bond',
    instrumentLine: 'New-Money Bonds of an Operating Utility',
    offerDate: GameDate(year: 1946, month: 1, day: 1),
    closingDate: GameDate(year: 1946, month: 6, day: 15),
    allottedCents: 500000,
    offerCopy:
        'Utility new money in 1946 read as the growth '
        'story a conservative house could finally buy '
        '\u2014 load growth, construction backlogs, and a '
        'rate base expanding under it.',
    citation:
        'Federal Reserve Bank of New York, Monthly '
        'Review, Jun 1946 \u00b7 Moody\u2019s Manual, 1947',
    offerStanding: 'Construction',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 1946, month: 6, day: 15),
        valueAfterCents: 500000,
        feeCents: 10000,
        note:
            'The books closed, and the fees landed; the '
            'coupons stand paid at every date since.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 1949, month: 12, day: 15),
        valueAfterCents: 500000,
        note:
            'Whole at par: refunding at the peak, '
            'refunding between the drives, new money in the '
            'peace \u2014 the same credit class in three '
            'different markets, whole in all three.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E2-18 — a natural-gas pipeline bond (CONSTRUCTION in the
  // line; the class DOCUMENTED).
  // ------------------------------------------------------------
  VentureRecord(
    id: 'natural-gas-pipeline-bond',
    catalogRef: 'E2-18',
    name: 'A Natural-Gas Pipeline Bond',
    instrumentLine:
        'Bonds for Natural-Gas Transmission '
        'Construction',
    offerDate: GameDate(year: 1947, month: 1, day: 1),
    closingDate: GameDate(year: 1947, month: 6, day: 15),
    allottedCents: 500000,
    offerCopy:
        'A pipeline bond in 1947 read as '
        'infrastructure for a fuel changing over \u2014 coal '
        'towns converting, new subdivisions built for gas '
        'heat \u2014 and read, for once, as conservatively '
        'as it was drawn.',
    citation:
        'Securities and Exchange Commission, Oct 1948 '
        '(Hanrahan)',
    offerStanding: 'Construction',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 1947, month: 6, day: 15),
        valueAfterCents: 500000,
        feeCents: 10000,
        note: 'The books closed, and the fees landed.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 1949, month: 12, day: 15),
        valueAfterCents: 500000,
        note:
            'Performing, construction completing into the '
            'fastest-growing fuel market of the era.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E2-19 — the International Bank's first bonds (DOCUMENTED
  // in offer and outcome; the ten-year coupon stands
  // unverified between two figures at U-4 and no figure in
  // this record turns on it).
  // ------------------------------------------------------------
  VentureRecord(
    id: 'international-bank-first-bonds',
    catalogRef: 'E2-19',
    name: 'The International Bank\u2019s First Bonds',
    instrumentLine:
        'Bonds of the International Bank for '
        'Reconstruction and Development',
    offerDate: GameDate(year: 1947, month: 7, day: 15),
    closingDate: GameDate(year: 1947, month: 7, day: 15),
    allottedCents: 500000,
    offerCopy:
        'The Bank had to be explained before it could '
        'be sold \u2014 an institution owned by governments, '
        'lending to governments, with no earnings record '
        '\u2014 and the marketing was the era\u2019s great '
        'exercise in making a new kind of credit legible to '
        'the brokers of the public.',
    citation:
        'International Bank for Reconstruction and '
        'Development, Jul 1947 \u00b7 United Nations '
        'Yearbook, 1948\u201349 \u00b7 Morgan Stanley (house '
        'history), 1947',
    offerStanding: 'Documented',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 1947, month: 7, day: 15),
        valueAfterCents: 500000,
        feeCents: 5000,
        note:
            'The selling concession landed: one dealer '
            'among more than 1,700, in the largest and '
            'safest syndicate the era knew.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 1949, month: 12, day: 15),
        valueAfterCents: 515000,
        note:
            'Performing at a premium, the Bank by then a '
            'seasoned borrower in the same market it had '
            'entered through this selling group.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E2-20 — Kaiser-Frazer's third offering, the offering that
  // did not close (DOCUMENTED entire, on the federal court
  // record): the catalog's one record with no closing. The
  // commitment is released whole; no concession is earned.
  // ------------------------------------------------------------
  VentureRecord(
    id: 'kaiser-frazer-third-offering',
    catalogRef: 'E2-20',
    name: 'Kaiser-Frazer\u2019s Third Offering',
    instrumentLine:
        'Common Shares of the Kaiser-Frazer '
        'Corporation',
    offerDate: GameDate(year: 1948, month: 2, day: 3),
    closingDate: GameDate(year: 1948, month: 2, day: 9),
    allottedCents: 500000,
    offerCopy:
        'On February 4 the offering read as routine '
        '\u2014 the same underwriters, the same issuer, two '
        'successful sales behind them. The lesson the record '
        'carries is that the third circular of a good story '
        'is the one to read hardest; the earnings figure was '
        'in it, and it was wrong.',
    citation:
        'Kaiser-Frazer Corp. v. Otis and Co., 195 '
        'F.2d 838 (2d Cir. 1952) \u00b7 Securities and '
        'Exchange Commission (Smeltzer, staff history), 2004',
    offerStanding: 'Documented',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1948, month: 2, day: 9),
        valueAfterCents: 500000,
        note:
            'On the closing date a stockholder\u2019s suit '
            'was filed in Michigan, naming the company, its '
            'directors, and the three underwriting firms, to '
            'enjoin the sale. The underwriters refused to '
            'close.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 1948, month: 2, day: 9),
        valueAfterCents: 500000,
        note:
            'The offering aborted: no concession earned, '
            'the desk\u2019s commitment released whole. The '
            'disclosure failed, so the deal died, and the '
            'selling group\u2019s loss was its time.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E2-21 — a utility common stock offering (CONSTRUCTION in
  // its figures, DOCUMENTED in its shape).
  // ------------------------------------------------------------
  VentureRecord(
    id: 'utility-common-1948',
    catalogRef: 'E2-21',
    name: 'A Utility Common Stock Offering',
    instrumentLine: 'Common Shares of an Operating Utility',
    offerDate: GameDate(year: 1948, month: 1, day: 1),
    closingDate: GameDate(year: 1948, month: 6, day: 15),
    allottedCents: 500000,
    offerCopy:
        'Utility common in 1948 asked the buyer to '
        'take equity risk for a bond-like return, and the '
        'trade said so \u2014 the buyers were the income '
        'accounts, and the circular was written for them in '
        'those words.',
    citation:
        'Securities and Exchange Commission, Oct 1948 '
        '(Hanrahan) \u00b7 Moody\u2019s Manual, 1949',
    offerStanding: 'Construction',
    outcomeStanding: 'Construction',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 1948, month: 6, day: 15),
        valueAfterCents: 500000,
        feeCents: 7500,
        note: 'The books closed, and the fees landed.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1949, month: 6, day: 15),
        valueAfterCents: 490000,
        note:
            'The marks of the recession; the dividend paid '
            'through.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 1949, month: 12, day: 15),
        valueAfterCents: 490000,
        note:
            'Standing near cost with dividends received: '
            'the utility line ends, as it began, in the '
            'steadiest name on the desk\u2019s book.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E2-22 — an industrial new-money issue (CONSTRUCTION): no
  // final outcome stands in this era; the holding stands open
  // at the era's end at a fair mark, its resolution in
  // Era 3's book, as Era 1's closing record stood.
  // ------------------------------------------------------------
  VentureRecord(
    id: 'industrial-new-money-1949',
    catalogRef: 'E2-22',
    name: 'An Industrial New-Money Issue',
    instrumentLine: 'New-Money Issue of an Industrial Company',
    offerDate: GameDate(year: 1949, month: 1, day: 1),
    closingDate: GameDate(year: 1949, month: 6, day: 15),
    allottedCents: 500000,
    offerCopy:
        'By 1949 a new-money industrial circular was '
        'read the way the era had taught \u2014 prospectus '
        'first, story second \u2014 by a public whose savings '
        'had been through a war and come out holding '
        'governments.',
    citation:
        'Council of Economic Advisers, Economic '
        'Indicators, Nov 1948 \u00b7 Commercial and '
        'Financial Chronicle, 1949',
    offerStanding: 'Construction',
    outcomeStanding: 'Construction',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 1949, month: 6, day: 15),
        valueAfterCents: 500000,
        feeCents: 10000,
        note: 'The books closed, and the fees landed.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1949, month: 12, day: 15),
        valueAfterCents: 500000,
        note:
            'The holding stands at a fair mark, '
            'performing; its resolution stands in the next '
            'era\u2019s record.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E2-23 — an equipment trust at the era's turn
  // (CONSTRUCTION; the class DOCUMENTED): no final outcome
  // stands in this era; the trust runs into Era 3 on its
  // serial schedule, standing at par.
  // ------------------------------------------------------------
  VentureRecord(
    id: 'diesel-equipment-trust',
    catalogRef: 'E2-23',
    name: 'A Diesel Equipment Trust',
    instrumentLine:
        'Equipment Trust Certificates against '
        'Diesel Locomotives',
    offerDate: GameDate(year: 1949, month: 1, day: 1),
    closingDate: GameDate(year: 1949, month: 6, day: 15),
    allottedCents: 500000,
    offerCopy:
        'A diesel equipment trust in 1949 read as the '
        'railroad future arriving on the installment plan '
        '\u2014 the one rail story of the year that nobody '
        'argued with.',
    citation:
        'Guaranty Trust Company of New York, 1914 '
        '\u00b7 Moody\u2019s Manual, 1950',
    offerStanding: 'Construction',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 1949, month: 6, day: 15),
        valueAfterCents: 500000,
        feeCents: 7500,
        note:
            'The trust closed, and the fees landed; the '
            'serials stand paid from the closing.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1949, month: 12, day: 15),
        valueAfterCents: 500000,
        note:
            'Performing at par at the era\u2019s end, the '
            'trust running into the next era on its serial '
            'schedule: the form that paid in 1926, in 1931, '
            'and in 1943 pays in 1949.',
      ),
    ],
  ),
];

/// The Era 3 venture catalog (ERA3-VENTURE-CATALOG-2026-
/// 12-14-v1): the era's twenty-three offerings of 1950 to
/// 1962, in the order the circulars reach the desk, standing
/// in four bands on the catalog's own section groupings —
/// 1950–1952, the war break, the unpegging, and a thin
/// calendar; 1953–1956, the growth calendar and the great
/// sales; 1957–1959, Sputnik, the space ventures, and the
/// glamour line; 1960–1962, the heat, the conglomerates'
/// gathering, and the break. The mix stands as the research
/// counts it (section 6): sixteen whole, three mixed, four
/// fallen, none that never closes — and the era's last
/// record (E3-23) stands open at the era's end on its serial
/// schedule, carried into Era 4's book.
///
/// Figures: every Part I ticket stands at Ruling R-1's
/// $5,000 standard (the catalog's T-1 — no source shows the
/// ticket moving in 1950 to 1962). Fee and concession
/// amounts are the desk build's tuning on the documented
/// anchors (T-2), in the earlier eras' manner: two percent
/// on bonds at the regulated era's compensation, more on
/// stock underwritings, the standby's thinner figure on the
/// rights forms, and nothing where the record's form pays
/// no concession (E3-05's merger listing, E3-12's direct
/// sale). Stage values on documented paths are computed
/// from the record's own figures; the retained-allotment
/// arithmetic on the paths the register flags is tuning
/// (T-6), and the carried records' marks are tuning (T-7),
/// as their own entries state.
const List<VentureRecord> kEra3VentureCatalog = <VentureRecord>[
  // ------------------------------------------------------------
  // E3-01 — a utility new-money bond of the Korean summer
  // (CONSTRUCTION in offer; DOCUMENTED by class in outcome).
  // ------------------------------------------------------------
  VentureRecord(
    id: 'utility-new-money-bond-1950',
    catalogRef: 'E3-01',
    name: 'A Utility New-Money Bond',
    instrumentLine:
        'New-Money First Mortgage Bonds of an '
        'Operating Electric Utility',
    offerDate: GameDate(year: 1950, month: 1, day: 1),
    closingDate: GameDate(year: 1950, month: 6, day: 15),
    allottedCents: 500000,
    offerCopy:
        'A new-money first mortgage issue of an '
        'operating electric utility, financing the postwar '
        'construction that every new street of houses '
        'requires. Registrations run into the billions this '
        'year, and the utility names stand at the head of '
        'the calendar: the steadiest class of borrower the '
        'market knows, borrowing to build.',
    citation:
        'Securities and Exchange Commission, Annual '
        'Report 1961 \u00b7 Moody\u2019s Manual, 1951',
    offerStanding: 'Construction',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 1950, month: 6, day: 15),
        valueAfterCents: 500000,
        feeCents: 10000,
        note:
            'The utility books closed, and the fees '
            'landed at the regulated era\u2019s bond '
            'compensation.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1950, month: 7, day: 15),
        valueAfterCents: 495000,
        note:
            'The Korean break: the Industrial Average '
            'fell four and two-thirds percent in the first '
            'session after the invasion and some twelve '
            'percent at the July bottom. The bond\u2019s mark '
            'is governed by the peg in its last year, not '
            'by the war, and it gives up almost nothing.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 1962, month: 12, day: 15),
        valueAfterCents: 500000,
        note:
            'Performing at par at the era\u2019s end, the '
            'construction it financed a decade into '
            'service.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E3-02 — an equipment trust participation (the specific
  // trust CONSTRUCTION; the outcome DOCUMENTED by class).
  // ------------------------------------------------------------
  VentureRecord(
    id: 'equipment-trust-1950',
    catalogRef: 'E3-02',
    name: 'An Equipment Trust Participation',
    instrumentLine:
        'Equipment Trust Certificates of a '
        'First-Class Railroad, Against Diesel Locomotives',
    offerDate: GameDate(year: 1950, month: 1, day: 1),
    closingDate: GameDate(year: 1950, month: 6, day: 15),
    allottedCents: 500000,
    offerCopy:
        'Equipment trust certificates of a '
        'first-class railroad under the Philadelphia plan, '
        'against diesel locomotives: the trustee holds the '
        'engines, the road pays for its engines or stops '
        'running, and the diesel program is the roads\u2019 '
        'own future arriving on schedule.',
    citation:
        'Guaranty Trust Company of New York, 1914 '
        '\u00b7 Moody\u2019s Manual, 1951',
    offerStanding: 'Construction',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 1950, month: 6, day: 15),
        valueAfterCents: 500000,
        feeCents: 10000,
        note:
            'The equipment trust closed, and the fees '
            'landed.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1956, month: 12, day: 15),
        valueAfterCents: 500000,
        note:
            'Serial principal and dividend warrants paid '
            'at each maturity of the program, as the form '
            'promises: the certificates stand at par while '
            'the serials retire around them.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 1962, month: 12, day: 15),
        valueAfterCents: 500000,
        note:
            'The serials retired or retiring on schedule '
            'at par at the era\u2019s end.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E3-03 — an industrial bond at the unpegging
  // (CONSTRUCTION in offer; DOCUMENTED by class in credit
  // and DOCUMENTED in regime).
  // ------------------------------------------------------------
  VentureRecord(
    id: 'industrial-bond-unpegging',
    catalogRef: 'E3-03',
    name: 'An Industrial Bond at the Unpegging',
    instrumentLine:
        'Debentures of an Industrial Company '
        'in the Machinery Line',
    offerDate: GameDate(year: 1951, month: 1, day: 1),
    closingDate: GameDate(year: 1951, month: 6, day: 15),
    allottedCents: 500000,
    offerCopy:
        'A debenture issue of an industrial company '
        'in the machinery line, priced in the spring of '
        'the Treasury\u2013Federal Reserve Accord: the '
        'wartime peg on government yields is ended, the '
        'long rate is free to find its own level for the '
        'first time since 1941, and every bond on the '
        'calendar is priced in a market learning its own '
        'prices again.',
    citation:
        'Treasury\u2013Federal Reserve Accord, Mar '
        '1951 \u00b7 Commercial and Financial Chronicle, '
        '1951',
    offerStanding: 'Construction',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 1951, month: 6, day: 15),
        valueAfterCents: 500000,
        feeCents: 10000,
        note:
            'The debenture books closed, and the fees '
            'landed.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1953, month: 12, day: 15),
        valueAfterCents: 450000,
        note:
            'The unpegged market has found its level the '
            'hard way: long bonds marked down across the '
            'book as yields rose, the Accord\u2019s cost '
            'standing in marks and not in coupons — the '
            'coupon paid at every date through the '
            'repricing.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 1962, month: 12, day: 15),
        valueAfterCents: 500000,
        note: 'Performing at par at the era\u2019s end.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E3-04 — a utility issue sold at competitive bidding
  // (CONSTRUCTION in the specific issue; DOCUMENTED in
  // regime and by class in credit).
  // ------------------------------------------------------------
  VentureRecord(
    id: 'utility-competitive-bidding-1952',
    catalogRef: 'E3-04',
    name: 'A Utility Issue Sold at Competitive Bidding',
    instrumentLine:
        'Bonds of a Registered Holding '
        'Company\u2019s Operating Subsidiary, Sold Under '
        'Rule U-50',
    offerDate: GameDate(year: 1952, month: 1, day: 1),
    closingDate: GameDate(year: 1952, month: 6, day: 15),
    allottedCents: 500000,
    roleConferred:
        'Participant (Selling Group, After the '
        'Bid)',
    offerCopy:
        'A bond issue of a registered holding '
        'company\u2019s operating subsidiary, sold by public '
        'invitation of sealed proposals under Rule U-50: '
        'the bidding houses name their price in the open, '
        'and the selling group that forms behind the '
        'winning bid distributes at the bid\u2019s thin '
        'concession. The form is Era 2\u2019s, in its second '
        'decade.',
    citation:
        'Securities and Exchange Commission, Aug '
        '1941 (Healy) \u00b7 Moody\u2019s Manual, 1953',
    offerStanding: 'Construction',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 1952, month: 6, day: 15),
        valueAfterCents: 500000,
        feeCents: 7500,
        note:
            'The selling concession landed at the '
            'competitive bid\u2019s compression: the form '
            'pays less for the same work, and the desk '
            'takes the bid\u2019s terms as the bid made '
            'them.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1957, month: 12, day: 15),
        valueAfterCents: 500000,
        note:
            'Coupons paid at every date; the bonds stand '
            'whole at par.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 1962, month: 12, day: 15),
        valueAfterCents: 500000,
        note: 'Whole at par at the era\u2019s end.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E3-05 — Texas Instruments comes public (DOCUMENTED as
  // an event; the desk's ticket in a merger-form listing is
  // construction, T-3).
  // ------------------------------------------------------------
  VentureRecord(
    id: 'texas-instruments-public',
    catalogRef: 'E3-05',
    name: 'Texas Instruments Comes Public',
    instrumentLine:
        'Common Shares by Merger with the '
        'Intercontinental Rubber Company',
    offerDate: GameDate(year: 1953, month: 10, day: 1),
    closingDate: GameDate(year: 1953, month: 11, day: 15),
    allottedCents: 500000,
    offerCopy:
        'Texas Instruments comes public by an '
        'unusual road: merger with the almost-dormant '
        'Intercontinental Rubber Company, bringing new '
        'working capital and a New York Stock Exchange '
        'listing in one motion. The company, renamed in '
        '1951, works in the new electronics of the '
        'transistor age; the desk\u2019s place in a '
        'merger-form listing is a purchase, not a selling '
        'group\u2019s concession, and the circular says so.',
    citation:
        'Texas Instruments Inc. (company history), '
        '1953 \u00b7 Encyclopedia of Company Histories, '
        '1953',
    offerStanding: 'Documented',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 1953, month: 11, day: 15),
        valueAfterCents: 500000,
        feeCents: 0,
        note:
            'A merger listing pays no selling '
            'concession: the stage stands as the desk\u2019s '
            'purchase accounting, the allotment on the '
            'book at its cost.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1961, month: 12, day: 15),
        valueAfterCents: 1500000,
        note:
            'The transistor house has become a space-age '
            'name: seven companies acquired in 1953 alone, '
            'and the shares stand among the era\u2019s '
            'glamour electronics multiples, the holding at '
            'a multiple of its cost.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1962, month: 6, day: 15),
        valueAfterCents: 1000000,
        note:
            'The break: the glamour multiples compress '
            'with the whole line, and the holding gives '
            'back a third of its mark in a season.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 1962, month: 12, day: 15),
        valueAfterCents: 1250000,
        note:
            'The holding stands well above cost at the '
            'era\u2019s end.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E3-06 — Studebaker-Packard (CONSTRUCTION in the desk's
  // ticket; the outcome DOCUMENTED).
  // ------------------------------------------------------------
  VentureRecord(
    id: 'studebaker-packard',
    catalogRef: 'E3-06',
    name: 'Studebaker-Packard',
    instrumentLine:
        'Equity of Studebaker-Packard '
        'Corporation, Formed by Merger October 1, 1954',
    offerDate: GameDate(year: 1954, month: 10, day: 1),
    closingDate: GameDate(year: 1954, month: 10, day: 15),
    allottedCents: 500000,
    offerCopy:
        'The independents\u2019 answer to the great '
        'makers: Studebaker and Packard joined in one '
        'corporation, formed October 1, 1954, with '
        'substantial investment from the great life '
        'companies standing behind the merger. Two of the '
        'oldest names in the industry, their dealer bodies '
        'joined, their lines combined — the last stand of '
        'the independents, financed as a first-class '
        'proposition.',
    citation:
        'Studebaker-Packard Corporation (company '
        'history), 1954\u20131956 \u00b7 Hemmings, 1956',
    offerStanding: 'Construction',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 1954, month: 10, day: 15),
        valueAfterCents: 500000,
        feeCents: 15000,
        note:
            'The merger books closed, and the fees '
            'landed.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1955, month: 12, day: 15),
        valueAfterCents: 300000,
        note:
            'The merged company\u2019s losses are '
            'printed: some twenty-six million dollars for '
            '1954 and near thirty million for 1955, and '
            'the break-even the merger promised at 165,000 '
            'cars stands corrected by its own finance '
            'officer to 282,000.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1956, month: 6, day: 15),
        valueAfterCents: 150000,
        note:
            'The creditors refused a fifty million '
            'dollar loan in January; a management rescue '
            'was taken from Curtiss-Wright in May; the '
            'last true Packards were built on June 25. '
            'The allotment stands at a fraction.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 1962, month: 12, day: 15),
        valueAfterCents: 100000,
        note:
            'The retained allotment stands at a '
            'fraction of cost at the era\u2019s end, the '
            'name carried on in South Bend on Studebaker '
            'cars alone.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E3-07 — the General Motors rights offering
  // (DOCUMENTED in offer and outcome; the desk's place the
  // standby form).
  // ------------------------------------------------------------
  VentureRecord(
    id: 'general-motors-rights-1955',
    catalogRef: 'E3-07',
    name: 'General Motors Corporation Rights Offering',
    instrumentLine:
        'New Common Stock Offered to Existing '
        'Shareholders, Morgan Stanley Managing',
    offerDate: GameDate(year: 1955, month: 2, day: 1),
    closingDate: GameDate(year: 1955, month: 6, day: 15),
    allottedCents: 500000,
    roleConferred:
        'Participant \u2014 Standby for the '
        'Unsubscribed Balance',
    offerCopy:
        'The largest house in its industry offers '
        'new common stock to its own shareholders: more '
        'than three hundred and twenty-five million '
        'dollars of new money, Morgan Stanley managing, '
        'and the du Pont interest holding the right to '
        'purchase a million shares at seventy-five '
        'dollars. The desk\u2019s place in a rights offering '
        'is stated plainly: standby for the unsubscribed '
        'balance, not a selling group of a public '
        'syndicate.',
    citation:
        'Morgan Stanley (house history), 1955 '
        '\u00b7 Brooks, Business Adventures, 1964',
    offerStanding: 'Documented',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 1955, month: 6, day: 15),
        valueAfterCents: 500000,
        feeCents: 7500,
        note:
            'The standby fee landed: ninety-eight and a '
            'half percent of the rights were taken up by '
            'the shareholders themselves, and the standby '
            'stood behind a balance of one and a half '
            'percent.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1955, month: 9, day: 26),
        valueAfterCents: 475000,
        note:
            'The President\u2019s heart attack knocked '
            'the Industrial Average down six and a half '
            'percent in a day. The holding is marked with '
            'the market, and recovers with it.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 1962, month: 12, day: 15),
        valueAfterCents: 550000,
        note:
            'Performing at the era\u2019s end, the '
            'shares standing above the subscription price; '
            'the offering netted its company three hundred '
            'and twenty-five million dollars and its first '
            'billion-dollar earnings year.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E3-08 — Ling Electric common stock (DOCUMENTED in
  // offer and in outcome within the era; the retained
  // arithmetic TUNING, T-6).
  // ------------------------------------------------------------
  VentureRecord(
    id: 'ling-electric-stock',
    catalogRef: 'E3-08',
    name: 'Ling Electric Company Common Stock',
    instrumentLine:
        'Common Stock at \$2.25 a Share, Sold '
        'Without a Great-House Syndicate',
    offerDate: GameDate(year: 1955, month: 1, day: 1),
    closingDate: GameDate(year: 1955, month: 6, day: 15),
    allottedCents: 500000,
    roleConferred: 'Direct Allotment',
    offerCopy:
        'James J. Ling sells his company\u2019s '
        'stock in his own manner: four hundred and fifty '
        'thousand shares at two dollars and a quarter, '
        'about a million dollars of new capital, sold door '
        'to door and from a booth at the State Fair of '
        'Texas. No great-house syndicate stands in this '
        'sale; the desk\u2019s ticket is a direct allotment, '
        'and the circular states the form rather than '
        'dressing it as a selling-group place.',
    citation:
        'Ling-Temco-Vought (company history), '
        '1955\u20131961 \u00b7 The LTV Corporation '
        '(company history), 1961',
    offerStanding: 'Documented',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 1955, month: 6, day: 15),
        valueAfterCents: 500000,
        feeCents: 15000,
        note:
            'The sale closed, and the concession '
            'landed.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1959, month: 12, day: 15),
        valueAfterCents: 750000,
        note:
            'The proceeds and the bank loans bought '
            'eight manufacturing companies in four years '
            '\u2014 electronics, loudspeakers, instruments '
            '\u2014 and the allotment stands above cost on '
            'the buying.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1960, month: 12, day: 15),
        valueAfterCents: 1000000,
        note:
            'The Temco Aircraft merger: the small '
            'electric company of 1955 is an aircraft house '
            'now, and the holding stands at twice its '
            'cost.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1961, month: 8, day: 16),
        valueAfterCents: 1500000,
        note:
            'Chance Vought is taken, this day: '
            'Ling-Temco-Vought stands formed, and the '
            'holding stands at a multiple of its cost.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 1962, month: 12, day: 15),
        valueAfterCents: 1250000,
        note:
            'The holding stands at a multiple of its '
            'two-and-a-quarter cost at the era\u2019s end; '
            'the leverage that built it stands in the '
            'company\u2019s own books, unpriced by this '
            'era.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E3-09 — Ford Motor common stock (DOCUMENTED in every
  // term; DOCUMENTED in outcome).
  // ------------------------------------------------------------
  VentureRecord(
    id: 'ford-motor-stock-1956',
    catalogRef: 'E3-09',
    name: 'Ford Motor Company Common Stock',
    instrumentLine:
        'Common Stock of the Ford Foundation\u2019s '
        'Sale, at \$64.50 a Share',
    offerDate: GameDate(year: 1956, month: 1, day: 17),
    closingDate: GameDate(year: 1956, month: 1, day: 25),
    allottedCents: 500000,
    offerCopy:
        'The sale of the decade: the Ford '
        'Foundation offers ten million two hundred '
        'thousand shares at sixty-four dollars and a '
        'half, six hundred and forty-two million dollars '
        'of stock, the underwriters taking the shares at '
        'sixty-three. Blyth and Company leads a syndicate '
        'of seven hundred and twenty-two investment '
        'houses, this house one among them, and the retail '
        'demand is rationed in chunks of no more than a '
        'hundred shares: some three hundred thousand new '
        'shareholders stand waiting for the first trading.',
    citation:
        'Financial History (Museum of American '
        'Finance), Fall 2017 \u00b7 Cohan, Money and '
        'Power, 2011 \u00b7 Ford Motor Company (offering '
        'record), Jan 1956',
    offerStanding: 'Documented',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 1956, month: 1, day: 25),
        valueAfterCents: 500000,
        feeCents: 15000,
        note:
            'The great sale closed, and the concession '
            'landed. Public trading opens tomorrow.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1958, month: 12, day: 15),
        valueAfterCents: 450000,
        note:
            'The recession marks: the shares that closed '
            'their first day at seventy dollars and a half '
            'stand under water with the whole motor line.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1962, month: 6, day: 15),
        valueAfterCents: 525000,
        note:
            'The break marks the glamour line hardest; '
            'the motor shares stand above their offering '
            'price through it.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 1962, month: 12, day: 15),
        valueAfterCents: 575000,
        note:
            'Performing at the era\u2019s end, the '
            'holding above its cost.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E3-10 — an industrial new-money issue (CONSTRUCTION;
  // the outcome CONSTRUCTION in figures, DOCUMENTED in
  // shape; the retained arithmetic TUNING, T-6).
  // ------------------------------------------------------------
  VentureRecord(
    id: 'industrial-new-money-1956',
    catalogRef: 'E3-10',
    name: 'An Industrial New-Money Issue',
    instrumentLine:
        'Common and Preferred Financing of a '
        'Mid-Sized Industrial Company',
    offerDate: GameDate(year: 1956, month: 1, day: 1),
    closingDate: GameDate(year: 1956, month: 6, day: 15),
    allottedCents: 500000,
    offerCopy:
        'A new-money financing, common and '
        'preferred, of a mid-sized industrial company: the '
        'growth calendar\u2019s ordinary citizen, an issuer '
        'with a plant to enlarge and an order book to '
        'finance, offered into the strongest market since '
        'the war.',
    citation:
        'Securities and Exchange Commission, Feb '
        '1970 (Smith) \u00b7 Commercial and Financial '
        'Chronicle, 1956',
    offerStanding: 'Construction',
    outcomeStanding: 'Construction',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 1956, month: 6, day: 15),
        valueAfterCents: 500000,
        feeCents: 15000,
        note:
            'The financing closed, and the fees '
            'landed.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1958, month: 12, day: 15),
        valueAfterCents: 400000,
        note:
            'The recession of 1957 and 1958: the '
            'retained allotment stands under water with '
            'the industrial line.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1961, month: 12, day: 15),
        valueAfterCents: 550000,
        note:
            'Recovered, and standing above cost on the '
            'new decade\u2019s market.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 1962, month: 12, day: 15),
        valueAfterCents: 500000,
        note:
            'The allotment stands near cost after the '
            'break, the issuer expanded and servicing at '
            'the era\u2019s end.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E3-11 — the Hewlett-Packard initial public offering
  // (DOCUMENTED in offer and outcome).
  // ------------------------------------------------------------
  VentureRecord(
    id: 'hewlett-packard-offering',
    catalogRef: 'E3-11',
    name: 'Hewlett-Packard Company Initial Public Offering',
    instrumentLine: 'First Public Offering at \$16 a Share',
    offerDate: GameDate(year: 1957, month: 11, day: 6),
    closingDate: GameDate(year: 1957, month: 11, day: 6),
    allottedCents: 500000,
    offerCopy:
        'A first public offering at sixteen dollars '
        'a share: an instrument maker of Palo Alto, founded '
        'in a garage in 1939 by two engineers whose names '
        'the company carries, selling precision electronic '
        'instruments to the laboratories of the defense '
        'and industrial world. A month ago the Russians '
        'put a satellite over every roof in America, and '
        'the country is counting its engineers.',
    citation:
        'Hewlett-Packard Company (house history), '
        'Nov 1957 \u00b7 HP Inc. (stock record), 1957',
    offerStanding: 'Documented',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 1957, month: 11, day: 6),
        valueAfterCents: 500000,
        feeCents: 15000,
        note:
            'The offering closed on its own day, and '
            'the concession landed.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1957, month: 10, day: 4),
        valueAfterCents: 500000,
        note:
            'Sputnik: on October 4 the Soviet Union put '
            'the first satellite into the sky, a month '
            'before this offering closed, and the space '
            'race the era runs on stands opened.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1960, month: 12, day: 15),
        valueAfterCents: 1000000,
        note:
            'A three-for-one split on September 1, '
            '1960, and the holding stands at a multiple of '
            'its cost among the era\u2019s sound '
            'electronics names.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 1962, month: 12, day: 15),
        valueAfterCents: 900000,
        note:
            'Standing well above cost after the break '
            'at the era\u2019s end.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E3-12 — Control Data Corporation stock (DOCUMENTED in
  // offer and outcome; the desk's ticket a direct purchase,
  // T-4).
  // ------------------------------------------------------------
  VentureRecord(
    id: 'control-data-stock',
    catalogRef: 'E3-12',
    name: 'Control Data Corporation Stock',
    instrumentLine:
        'Common Stock at \$1 a Share, Sold '
        'Directly to the Public Without an Underwriter',
    offerDate: GameDate(year: 1957, month: 7, day: 8),
    closingDate: GameDate(year: 1957, month: 12, day: 15),
    allottedCents: 500000,
    roleConferred:
        'Direct Purchase for the Firm\u2019s '
        'Own Account',
    offerCopy:
        'A sale with no underwriter in it: Control '
        'Data Corporation, incorporated this day, sells '
        'six hundred thousand shares at one dollar a share '
        '\u2014 six hundred thousand dollars of capital '
        '\u2014 directly to the public. William Norris, '
        'announced its president in August, leads a '
        'company of computer engineers out of the Univac '
        'world; the desk\u2019s ticket is a direct purchase '
        'for the firm\u2019s own account at the offering '
        'price, and no concession stands in the form.',
    citation:
        'Control Data Corporation (company '
        'history), 1957 \u00b7 University of Minnesota '
        '(Charles Babbage Institute gallery), 1957 '
        '\u00b7 Computer History Museum, 1957',
    offerStanding: 'Documented',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 1957, month: 12, day: 15),
        valueAfterCents: 500000,
        feeCents: 0,
        note:
            'No concession stands in a direct sale: the '
            'stage stands as the desk\u2019s purchase '
            'accounting, the allotment on the book at its '
            'cost.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1958, month: 12, day: 15),
        valueAfterCents: 350000,
        note:
            'The first year was touch and go, and the '
            'payrolls were cut: the allotment stands under '
            'water while the engineers build.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1961, month: 12, day: 15),
        valueAfterCents: 2500000,
        note:
            'The 1604 was delivered to the Navy in 1960 '
            'as the fastest computer of its day, Seymour '
            'Cray among its engineers, and the shares '
            'stand at about a hundred and one dollars '
            'against their dollar of cost.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1962, month: 6, day: 15),
        valueAfterCents: 1500000,
        note:
            'The break: the glamour multiples compress, '
            'and the holding gives back two fifths of its '
            'mark.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 1962, month: 12, day: 15),
        valueAfterCents: 2000000,
        note:
            'The holding stands at a large multiple of '
            'its dollar cost at the era\u2019s end.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E3-13 — the Thiokol rights offering (DOCUMENTED in
  // offer; DOCUMENTED by class and course in outcome).
  // ------------------------------------------------------------
  VentureRecord(
    id: 'thiokol-rights-1958',
    catalogRef: 'E3-13',
    name: 'Thiokol Chemical Corporation Rights Offering',
    instrumentLine:
        '113,500 Shares of \$1 Par Capital '
        'Stock, at One New Share for Each Twelve Held',
    offerDate: GameDate(year: 1958, month: 8, day: 22),
    closingDate: GameDate(year: 1958, month: 12, day: 15),
    allottedCents: 500000,
    roleConferred:
        'Participant \u2014 Standby for the '
        'Unsubscribed Balance',
    offerCopy:
        'The space race\u2019s own filing: Thiokol '
        'Chemical registers a hundred and thirteen '
        'thousand five hundred shares of its one-dollar '
        'par capital stock, offered to its stockholders at '
        'one new share for each twelve held, the proceeds '
        'to general funds including the expansion of its '
        'Utah Division, at expenditures approximating '
        'four and a half million dollars during 1958 and '
        '1959. The unsubscribed shares go to the public '
        'through underwriters; the desk\u2019s place is the '
        'standby, as the rights form carries it.',
    citation:
        'Securities and Exchange Commission, News '
        'Digest, Aug 1958 \u00b7 Securities and Exchange '
        'Commission, News Digest, Sep 1958',
    offerStanding: 'Documented',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 1958, month: 12, day: 15),
        valueAfterCents: 500000,
        feeCents: 7500,
        note:
            'The standby closed on the amendment\u2019s '
            'terms, and the fee landed.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1961, month: 12, day: 15),
        valueAfterCents: 900000,
        note:
            'The missile build-out: Utah expanded, the '
            'solid-fuel house running with the program, '
            'and the holding standing above cost.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1962, month: 6, day: 15),
        valueAfterCents: 700000,
        note:
            'The break marks the glamour line; the '
            'rocket house gives back a part of its mark.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 1962, month: 12, day: 15),
        valueAfterCents: 800000,
        note:
            'The holding stands above cost at the '
            'era\u2019s end.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E3-14 — the AT&T convertible debentures (DOCUMENTED in
  // offer; DOCUMENTED by class in outcome).
  // ------------------------------------------------------------
  VentureRecord(
    id: 'att-convertible-debentures-1958',
    catalogRef: 'E3-14',
    name:
        'American Telephone and Telegraph Company '
        'Convertible Debentures',
    instrumentLine:
        '\$718 Million of Convertible '
        'Debentures, Offered to Its Own Stockholders',
    offerDate: GameDate(year: 1958, month: 3, day: 1),
    closingDate: GameDate(year: 1958, month: 3, day: 15),
    allottedCents: 500000,
    roleConferred:
        'Participant \u2014 Distribution of '
        'the Unsubscribed Balance',
    offerCopy:
        'Seven hundred and eighteen million '
        'dollars of convertible debentures, offered by '
        'the telephone company to its own stockholders: '
        'the largest rights financing of the era, in the '
        'era\u2019s bluest name. The desk\u2019s place is '
        'the rights form\u2019s: distribution of the '
        'unsubscribed and converted balance through the '
        'dealer network.',
    citation:
        'Board of Governors (Federal Reserve), '
        'Memorandum, Apr 1958 \u00b7 American Telephone '
        'and Telegraph Company, Annual Report 1959',
    offerStanding: 'Documented',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 1958, month: 3, day: 15),
        valueAfterCents: 500000,
        feeCents: 10000,
        note:
            'The debenture books closed, and the fees '
            'landed.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1958, month: 12, day: 15),
        valueAfterCents: 500000,
        note:
            'The recession bond market: the '
            'convertibles\u2019 floor is the credit itself, '
            'and the holding stands at its cost.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1959, month: 12, day: 15),
        valueAfterCents: 525000,
        note:
            'The conversions are proceeding: '
            'thirty-eight million dollars of these '
            'debentures converted into stock in 1959 '
            'alone, and the holding stands above cost on '
            'the conversion value.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 1962, month: 12, day: 15),
        valueAfterCents: 550000,
        note:
            'Performing at the era\u2019s end, the '
            'conversion value standing with the era\u2019s '
            'bluest chip.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E3-15 — a "tronics" new issue (CONSTRUCTION in the
  // specific issuer; DOCUMENTED in class and proportions
  // in outcome; the retained arithmetic TUNING, T-6).
  // ------------------------------------------------------------
  VentureRecord(
    id: 'tronics-new-issue-1959',
    catalogRef: 'E3-15',
    name: 'A \u201cTronics\u201d New Issue',
    instrumentLine:
        'First Public Offering of a Small '
        'Electronics Company',
    offerDate: GameDate(year: 1959, month: 1, day: 1),
    closingDate: GameDate(year: 1959, month: 6, day: 15),
    allottedCents: 500000,
    offerCopy:
        'A first public offering of a small '
        'electronics company of the class the Street has '
        'learned to call the tronics: a name with a '
        'suffix, a laboratory\u2019s promise, and a public '
        'that has begun to buy the suffix as much as the '
        'company. The class is the offering; no single '
        'issuer\u2019s name stands on this circular, and '
        'none is fitted to it.',
    citation:
        'Securities and Exchange Commission, '
        'Special Study of Securities Markets, 1963 '
        '\u00b7 Securities and Exchange Commission, Oct '
        '1967 (Owens)',
    offerStanding: 'Construction',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 1959, month: 6, day: 15),
        valueAfterCents: 500000,
        feeCents: 15000,
        note:
            'The offering closed, and the concession '
            'landed: the hottest members of the class '
            'opened at premiums of as much as three '
            'hundred percent in their first hours.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1961, month: 12, day: 15),
        valueAfterCents: 1500000,
        note:
            'The retained allotment stands at the '
            'glamour multiple: the class\u2019s ceiling '
            'marks run to sixty-six and seventy-six times '
            'earnings, and the great names of the line to '
            'a hundred.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 1962, month: 6, day: 15),
        valueAfterCents: 200000,
        note:
            'The break takes the class through its '
            'offering price and down: the retained '
            'allotment stands at a fraction of its peak '
            'mark and below its cost at the era\u2019s '
            'end, on the documented median path of its '
            'class.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E3-16 — an investment company offering (CONSTRUCTION
  // in the specific fund; DOCUMENTED in class in outcome;
  // the closing construction TUNING, T-5).
  // ------------------------------------------------------------
  VentureRecord(
    id: 'investment-company-offering-1959',
    catalogRef: 'E3-16',
    name: 'An Investment Company Offering',
    instrumentLine:
        'Shares of a Registered Open-End '
        'Investment Company, Sold Continuously Through '
        'Dealers',
    offerDate: GameDate(year: 1959, month: 1, day: 1),
    closingDate: GameDate(year: 1959, month: 6, day: 15),
    allottedCents: 500000,
    roleConferred: 'Dealer in a Continuing Distribution',
    offerCopy:
        'The fund decade\u2019s desk line: shares '
        'of a registered open-end investment company, sold '
        'continuously through dealers rather than in a '
        'closing syndicate. The class has grown from three '
        'hundred and sixty-six companies and four and '
        'seven-tenths billion dollars of assets in 1950 '
        'toward the era\u2019s end figures; the desk\u2019s '
        'place is a dealer\u2019s place in the continuing '
        'distribution, and the closing named here is the '
        'desk\u2019s initial allotment.',
    citation:
        'Securities and Exchange Commission, Annual '
        'Report 1961 \u00b7 Securities and Exchange '
        'Commission, Feb 1970 (Smith)',
    offerStanding: 'Construction',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 1959, month: 6, day: 15),
        valueAfterCents: 500000,
        feeCents: 10000,
        note:
            'The dealer concession landed from the '
            'initial allotment.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1961, month: 12, day: 15),
        valueAfterCents: 525000,
        note:
            'The fund decade\u2019s high water: seventy '
            'new investment companies registered in '
            'fiscal 1959 alone, and the holding stands '
            'above cost at asset value.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1962, month: 6, day: 15),
        valueAfterCents: 475000,
        note:
            'The break marks the fund shares with the '
            'market, at asset value as the form promises.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 1962, month: 12, day: 15),
        valueAfterCents: 500000,
        note:
            'The holding stands near cost at the '
            'era\u2019s end, the distributions received '
            'along the way.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E3-17 — a space-defense electronics bond
  // (CONSTRUCTION in offer; DOCUMENTED by class in
  // outcome).
  // ------------------------------------------------------------
  VentureRecord(
    id: 'space-defense-bond-1960',
    catalogRef: 'E3-17',
    name: 'A Space-Defense Electronics Bond',
    instrumentLine:
        'Debentures of an Established '
        'Defense-Electronics Contractor',
    offerDate: GameDate(year: 1960, month: 1, day: 1),
    closingDate: GameDate(year: 1960, month: 6, day: 15),
    allottedCents: 500000,
    offerCopy:
        'A debenture issue of an established '
        'defense-electronics contractor: the missile '
        'program\u2019s supplier, borrowing in the open '
        'market on a record of delivered hardware. The '
        'space race has a bond calendar, and this is its '
        'staid end.',
    citation:
        'Commercial and Financial Chronicle, 1960 '
        '\u00b7 Moody\u2019s Manual, 1961',
    offerStanding: 'Construction',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 1960, month: 6, day: 15),
        valueAfterCents: 500000,
        feeCents: 10000,
        note:
            'The debenture books closed, and the fees '
            'landed.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1961, month: 12, day: 15),
        valueAfterCents: 500000,
        note:
            'The defense build-up: the contractor\u2019s '
            'book grows with the program, and the bonds '
            'stand at par.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1962, month: 6, day: 15),
        valueAfterCents: 500000,
        note:
            'The break marked the equities, not this '
            'class\u2019s coupons: the bonds stand at par '
            'through it.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 1962, month: 12, day: 15),
        valueAfterCents: 500000,
        note: 'Performing at par at the era\u2019s end.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E3-18 — a utility new-money bond of 1960
  // (CONSTRUCTION in offer; DOCUMENTED by class in
  // outcome).
  // ------------------------------------------------------------
  VentureRecord(
    id: 'utility-new-money-bond-1960',
    catalogRef: 'E3-18',
    name: 'A Utility New-Money Bond',
    instrumentLine:
        'New-Money Bonds of an Operating '
        'Utility',
    offerDate: GameDate(year: 1960, month: 1, day: 1),
    closingDate: GameDate(year: 1960, month: 6, day: 15),
    allottedCents: 500000,
    offerCopy:
        'A new-money bond issue of an operating '
        'utility, in a year whose registrations run past '
        'fourteen billion dollars: the construction '
        'program of the suburbs, financed at the '
        'calendar\u2019s steadiest counter.',
    citation:
        'Securities and Exchange Commission, Annual '
        'Report 1961 \u00b7 Moody\u2019s Manual, 1961',
    offerStanding: 'Construction',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 1960, month: 6, day: 15),
        valueAfterCents: 500000,
        feeCents: 10000,
        note:
            'The utility books closed, and the fees '
            'landed.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 1962, month: 12, day: 15),
        valueAfterCents: 500000,
        note:
            'Whole at par at the era\u2019s end, the '
            'coupons paid at every date.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E3-19 — Haloid Xerox (CONSTRUCTION in the desk's
  // ticket; the outcome DOCUMENTED; the retained
  // arithmetic TUNING, T-6).
  // ------------------------------------------------------------
  VentureRecord(
    id: 'haloid-xerox-participation',
    catalogRef: 'E3-19',
    name: 'Haloid Xerox',
    instrumentLine:
        'Participation in the Equity '
        'Financing of the Haloid Xerox Company of '
        'Rochester',
    offerDate: GameDate(year: 1960, month: 1, day: 1),
    closingDate: GameDate(year: 1960, month: 6, day: 15),
    allottedCents: 500000,
    offerCopy:
        'A participation in the equity financing '
        'of the Haloid Xerox Company of Rochester: a '
        'photographic-paper house that has staked itself '
        'on a copying process out of a lone inventor\u2019s '
        'laboratory, and is bringing its first office '
        'machine to market this year \u2014 leased, not '
        'sold, at ninety-five dollars a month with two '
        'thousand copies in the rent. The desk\u2019s '
        'ticket stands in the company\u2019s financings, '
        'and the circular states the form as it stands.',
    citation:
        'Brooks, Business Adventures, 1967 (Xerox '
        'chapter) \u00b7 Xerox Corporation (house '
        'history), 1960\u20131962',
    offerStanding: 'Construction',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 1960, month: 6, day: 15),
        valueAfterCents: 500000,
        feeCents: 15000,
        note:
            'The financing closed, and the fees '
            'landed.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1960, month: 3, day: 1),
        valueAfterCents: 500000,
        note:
            'The first Xerox 914 shipped this day, '
            'March 1, 1960: a plain-paper copier, leased '
            'at ninety-five dollars a month with two '
            'thousand copies in the rent.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1961, month: 7, day: 15),
        valueAfterCents: 1500000,
        note:
            'The company renamed itself Xerox '
            'Corporation on April 18, and listed on the '
            'Exchange on July 11, closing its first listed '
            'day at a hundred and four dollars: revenues '
            'of thirty-one million in 1959 are running '
            'toward fifty-nine in 1961, and the holding '
            'stands at a multiple of cost.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1962, month: 6, day: 15),
        valueAfterCents: 1100000,
        note:
            'The break compresses the glamour marks; '
            'the copier\u2019s revenues are still '
            'doubling, and the holding stands well above '
            'cost through it.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 1962, month: 12, day: 15),
        valueAfterCents: 1400000,
        note:
            'The holding stands at a large multiple of '
            'cost at the era\u2019s end, ten thousand '
            'machines shipped by its close.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E3-20 — a hot issue of 1961 (CONSTRUCTION in the
  // specific issuer; DOCUMENTED in class and proportions
  // in outcome; the retained arithmetic TUNING, T-6).
  // ------------------------------------------------------------
  VentureRecord(
    id: 'hot-issue-1961',
    catalogRef: 'E3-20',
    name: 'A Hot Issue of 1961',
    instrumentLine:
        'First Public Offering of a Small '
        'Unseasoned Company',
    offerDate: GameDate(year: 1961, month: 1, day: 1),
    closingDate: GameDate(year: 1961, month: 6, day: 15),
    allottedCents: 500000,
    offerCopy:
        'A first public offering of a small '
        'unseasoned company, of the peak year\u2019s crop: '
        'first filings stand at half the year\u2019s '
        'registration statements, and the unseasoned share '
        'of them at nearly three quarters. The heat of the '
        'new-issue market is the offering\u2019s weather, '
        'and the circular is written in it, as they all '
        'were.',
    citation:
        'Securities and Exchange Commission, '
        'Special Study of Securities Markets, 1963 '
        '\u00b7 Securities and Exchange Commission, '
        'Annual Report 1961 \u00b7 Securities and '
        'Exchange Commission, Oct 1967 (Owens)',
    offerStanding: 'Construction',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 1961, month: 6, day: 15),
        valueAfterCents: 500000,
        feeCents: 15000,
        note:
            'The offering closed, and the concession '
            'landed.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1961, month: 12, day: 15),
        valueAfterCents: 650000,
        note:
            'The crop\u2019s peak marks: the Industrial '
            'Average stands near its high of seven '
            'hundred and forty-one, and the new issues '
            'stand above their offering prices as a '
            'class.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 1962, month: 9, day: 15),
        valueAfterCents: 250000,
        note:
            'The retained allotment stands below its '
            'offering price, with the documented '
            'seventy-seven and two-tenths percent of its '
            'crop, the over-the-counter market in the '
            'doldrums at the era\u2019s end.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E3-21 — a Litton Industries participation
  // (CONSTRUCTION in the desk's ticket; the outcome
  // DOCUMENTED within the era; the retained arithmetic
  // TUNING, T-6).
  // ------------------------------------------------------------
  VentureRecord(
    id: 'litton-industries-participation',
    catalogRef: 'E3-21',
    name: 'A Litton Industries Participation',
    instrumentLine:
        'Participation in the Equity of '
        'Litton Industries',
    offerDate: GameDate(year: 1961, month: 1, day: 1),
    closingDate: GameDate(year: 1961, month: 6, day: 15),
    allottedCents: 500000,
    offerCopy:
        'A participation in the equity of Litton '
        'Industries, the conglomerate\u2019s respectable '
        'face: founded in 1953 on a million and a half '
        'dollars of purchase money, grown by '
        'twenty-three acquisitions in eight years to '
        'sales of a hundred and twenty million by 1959, '
        'its shares standing at thirty-three times '
        'earnings. The desk\u2019s ticket stands in the '
        'company\u2019s financings, as the form stands.',
    citation:
        'Litton Industries, Inc. (company history), '
        '1953\u20131961 \u00b7 Britannica Money, 1953',
    offerStanding: 'Construction',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 1961, month: 6, day: 15),
        valueAfterCents: 500000,
        feeCents: 15000,
        note:
            'The financing closed, and the fees '
            'landed.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1962, month: 6, day: 15),
        valueAfterCents: 600000,
        note:
            'The break: the glamour multiples compress '
            'hardest of all, and the holding stands above '
            'cost and below where the heat had it.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 1962, month: 12, day: 15),
        valueAfterCents: 700000,
        note:
            'The holding stands above cost and below '
            'its peak mark at the era\u2019s end, the '
            'company still growing.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E3-22 — the Brunswick convertible debentures
  // (DOCUMENTED in offer; DOCUMENTED within the era and
  // past it in outcome; the retained arithmetic TUNING,
  // T-6).
  // ------------------------------------------------------------
  VentureRecord(
    id: 'brunswick-convertible-debentures',
    catalogRef: 'E3-22',
    name: 'Brunswick Corporation Convertible Debentures',
    instrumentLine:
        '\$25,634,400 of Convertible '
        'Subordinated Debentures, and the Common Stock '
        'Issuable on Conversion',
    offerDate: GameDate(year: 1961, month: 1, day: 11),
    closingDate: GameDate(year: 1961, month: 1, day: 15),
    allottedCents: 500000,
    offerCopy:
        'Twenty-five million six hundred and '
        'thirty-four thousand four hundred dollars of '
        'convertible subordinated debentures of the '
        'Brunswick Corporation, the registration effective '
        'this day: the bowling boom\u2019s financing, from '
        'a house whose sales have run from thirty-three '
        'million dollars in 1954 toward the present year\u2019s '
        'hundreds of millions on the automatic pinsetter '
        'and the nation\u2019s new lanes.',
    citation:
        'Colonial Realty Corp. v. Brunswick Corp., '
        '337 F. Supp. 546 (S.D.N.Y. 1971) \u00b7 Prince '
        'v. Brunswick Corp. (Del. Ch. 1968) \u00b7 '
        'Brunswick Corporation (company history), '
        '1954\u20131962',
    offerStanding: 'Documented',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 1961, month: 1, day: 15),
        valueAfterCents: 500000,
        feeCents: 15000,
        note:
            'The debenture books closed, and the '
            'concession landed.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1961, month: 12, day: 15),
        valueAfterCents: 800000,
        note:
            'The boom\u2019s crest: sales of four '
            'hundred and sixty-two million dollars in '
            '1961, and the conversion value stands at the '
            'market\u2019s high.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 1962, month: 12, day: 15),
        valueAfterCents: 300000,
        note:
            'The retained allotment stands at a '
            'fraction of its peak mark and below cost: '
            'sales fell to three hundred and fifty-nine '
            'million in 1962, the bowling market oversold '
            'in a year.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E3-23 — an equipment trust at the era's end (the
  // specific trust CONSTRUCTION; the outcome DOCUMENTED by
  // class). The record stands open at the era's end on its
  // serial schedule: no final outcome closes it in Era 3,
  // and it is carried into Era 4's book as it stands.
  // ------------------------------------------------------------
  VentureRecord(
    id: 'equipment-trust-1962',
    catalogRef: 'E3-23',
    name: 'An Equipment Trust at the Era\u2019s End',
    instrumentLine:
        'Equipment Trust Certificates of a '
        'First-Class Railroad, Against Diesel Locomotives '
        'and Freight Cars',
    offerDate: GameDate(year: 1962, month: 1, day: 1),
    closingDate: GameDate(year: 1962, month: 6, day: 15),
    allottedCents: 500000,
    offerCopy:
        'Equipment trust certificates of a '
        'first-class railroad, against diesel locomotives '
        'and freight cars: the era closes as it opened, '
        'with the trustee holding the engines and the '
        'serials running on their schedule into the era '
        'ahead.',
    citation:
        'Guaranty Trust Company of New York, 1914 '
        '\u00b7 Moody\u2019s Manual, 1963',
    offerStanding: 'Construction',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 1962, month: 6, day: 15),
        valueAfterCents: 500000,
        feeCents: 10000,
        note:
            'The equipment trust closed, and the fees '
            'landed.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1962, month: 12, day: 15),
        valueAfterCents: 500000,
        note:
            'Serials and warrants paid from the '
            'closing; the trust stands performing at par '
            'at the era\u2019s end, running into the next '
            'era on its serial schedule.',
      ),
    ],
  ),
];

/// The whole venture catalog, every era in its order: the
/// list every lookup, offer, and band reads, so an Era 3
/// holding resolves against its record exactly as an Era 1
/// or Era 2 holding does.
const List<VentureRecord> kVentureCatalog = <VentureRecord>[
  ...kEra1VentureCatalog,
  ...kEra2VentureCatalog,
  ...kEra3VentureCatalog,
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
  if (year <= 1936) {
    return '1933-1936';
  }
  // Era 2's bands stand on the Era 2 catalog's own section
  // groupings (ERA2-VENTURE-CATALOG section 4): the reopening
  // year, the trough year, the war-scare pair, the bidding
  // year, the war years, the reconversion pair, and the
  // postwar market. No record stands in 1942.
  if (year == 1937) {
    return '1937';
  }
  if (year == 1938) {
    return '1938';
  }
  if (year <= 1940) {
    return '1939-1940';
  }
  if (year == 1941) {
    return '1941';
  }
  if (year <= 1944) {
    return '1943-1945';
  }
  if (year <= 1946) {
    return '1945-1946';
  }
  if (year <= 1949) {
    return '1947-1949';
  }
  // Era 3's bands stand on the Era 3 catalog's own section
  // groupings (ERA3-VENTURE-CATALOG section 4): the war
  // break and the unpegging, the growth calendar and the
  // great sales, Sputnik and the glamour line, and the heat
  // and the break.
  if (year <= 1952) {
    return '1950-1952';
  }
  if (year <= 1956) {
    return '1953-1956';
  }
  if (year <= 1959) {
    return '1957-1959';
  }
  return '1960-1962';
}

/// One era band's offer records, in the catalog's order: the
/// pool the band's outcomes are dealt among. The seeded
/// standing book never stands in a pool — it is set aside
/// from the counted mix, and draws from the 1926 pool.
List<VentureRecord> ventureEraBand(String bandKey) {
  return <VentureRecord>[
    for (final VentureRecord record in kVentureCatalog)
      if (!record.seeded &&
          record.allottedCents > 0 &&
          ventureEraBandKey(record) == bandKey)
        record,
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
      final int hashA = variationHash(
        '$firmSeed|venture-hardcore|$bandKey|${a.id}',
      );
      final int hashB = variationHash(
        '$firmSeed|venture-hardcore|$bandKey|${b.id}',
      );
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
    final int dealtValue =
        (donorStage.valueAfterCents *
                record.allottedCents /
                donor.allottedCents)
            .round();
    dealt.add(
      VentureStage(
        kind: stage.kind,
        date: stage.date,
        valueAfterCents: dealtValue,
        feeCents: stage.feeCents,
        // An election stage keeps its own statements on a
        // dealt path: its note is the holdout branch's
        // statement, part of the election's form, and does
        // not deal away with the figures.
        note: stage.election != null ? stage.note : donorStage.note,
        // An election stage keeps its own form on a dealt
        // path (Decision 113: the deal follows the same
        // forms): the election's terms and its branches'
        // statements are the record's own, and only the
        // taken value deals, from the donor's corresponding
        // standing as every dealt value does.
        election: stage.election == null
            ? null
            : VentureElection(
                offerCopy: stage.election!.offerCopy,
                takenValueCents: dealtValue,
                takenNote: stage.election!.takenNote,
              ),
      ),
    );
    pathIndex += 1;
  }
  return dealt;
}
