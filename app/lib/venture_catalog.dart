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
// (T-2) and construction paths in their classes' shapes;
// they stood as the desk's seeded book until the venture
// opening fix (Gregory's ruling, Dec 24, 2026), and stand
// in the catalog now as offerings of the founding year.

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
    this.stageWord,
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

  /// The stage's own word for the Ledger's Stage Reached
  /// column, where the record carries one of its own: the
  /// Young Loan's reunification stage of October 3, 1990
  /// reads 'Interest Funded' in the book (the Era 6 venture
  /// catalog, record E6-C2), not the kind's standing
  /// 'Interim Mark'. Null on every stage that reads by its
  /// kind, which is every stage but that one.
  final String? stageWord;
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
/// on. The four records of catalog E1-02 stand among the
/// offerings as the founding year's own: until the venture
/// opening fix they stood as the desk's seeded book, and
/// they stand as offers now, on their own dates, under
/// Gregory's ruling of Dec 24, 2026.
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
}

/// The record standing against one id, or null: the
/// catalog's own records, and the house's own offering
/// where its record stands seated (below).
VentureRecord? ventureRecordFor(String id) {
  if (id == kOwnOfferingRecordID) {
    return _ownOfferingRecord;
  }
  for (final VentureRecord record in kVentureCatalog) {
    if (record.id == id) {
      return record;
    }
  }
  return null;
}

// ---------------------------------------------------------------------------
// THE HOUSE'S OWN OFFERING (Decision 126, Dec 14, 2026;
// the staged build, Dec 16, 2026): the one record of the
// book whose issuer is the player's own house. It cannot
// stand in the const catalog: its name is the firm's own,
// its dates hang on the morning the house takes the public
// form, and its figures are computed on that morning from
// the house's standing value, under the TUNING figures of
// lib/bankruptcy_state.dart (a quarter of the house sold,
// half of it primary, priced at nine tenths). The record
// is therefore synthesized at the taking and seated here,
// and reseated at a firm's restoring from the bankruptcy
// record's own carried figures — the taking morning and
// the offering's two figures are all the synthesis reads,
// so a reseated record is the taken record entire. The
// offering's form is the era's documented shape (the Era 4
// bankruptcy-terms research): the offering stands on its
// morning, its closing follows and the primary proceeds
// land there through the venture roads, and the house's
// shares stand traded on the Exchange some weeks after —
// Merrill Lynch offered on June 23, 1971 and its shares
// first traded in July of that year. The record carries no
// final outcome: a public house's shares do not stop
// trading at an era's end, and the holding stands open on
// the book, carried in the Venture Ledger and its feed at
// its last mark, exactly as Ruling R-3's holdings stand.
// The mark after the listing stands at the offering value:
// the record carries another house's first-day movement
// only in a secondary account, and no figure for this
// house's mark stands in any source — the stillness is
// itself the tuning, stated here rather than invented as
// movement. On Hardcore the record's stages stand in every
// mode (effectiveVentureStages): its figures are already
// the run's own, read off the house that run built, and
// its one post-closing stage carries no value movement for
// a deal to deal — the form follows the election stages'
// standing pattern under Decision 113, whose forms do not
// deal away.
// ---------------------------------------------------------------------------

/// The stable id of the house's own offering record.
const String kOwnOfferingRecordID = 'own-offering';

/// TUNING — the grain of the offering's shape: the closing
/// stands a week after the offering morning, on the game's
/// weekly step, and the listing five weeks after it, on
/// Merrill's documented interval (offered June 23, 1971,
/// first traded in July). The shape is documented; the
/// day-counts are the desk's tuning on its own step grain.
const int kOwnOfferingClosingDays = 7;
const int kOwnOfferingListingDays = 35;

/// The morning the house's own offering closes: a week
/// after its taking, when its books shut and the primary
/// proceeds land in the firm.
GameDate ownOfferingClosingDate(GameDate takenOn) =>
    takenOn.addingDays(kOwnOfferingClosingDays);

/// The morning the house's own shares stand traded on the
/// Exchange: five weeks after the taking.
GameDate ownOfferingListingDate(GameDate takenOn) =>
    takenOn.addingDays(kOwnOfferingListingDays);

/// The house's own offering record, synthesized from the
/// taking: the firm's own name at its head, the offering's
/// TUNING figures in its stages — the whole proceeds as
/// the holding's committed sum, the primary part as the
/// closing stage's credit, the sold stake standing at its
/// offering value at the listing.
VentureRecord ownOfferingRecord({
  required String firmName,
  required GameDate takenOn,
  required int proceedsCents,
  required int primaryCents,
}) {
  return VentureRecord(
    id: kOwnOfferingRecordID,
    catalogRef: 'Decision 126',
    name: firmName,
    instrumentLine: 'The House\u2019s Own Shares, Offered to the Public',
    offerDate: takenOn,
    closingDate: ownOfferingClosingDate(takenOn),
    allottedCents: proceedsCents,
    roleConferred: 'Issuer',
    offerCopy: '',
    citation:
        'St. Louis Union Trust Co. v. Merrill Lynch, Pierce, '
        'Fenner & Smith Inc., 562 F.2d 1040 (8th Cir. 1977)',
    offerStanding: 'Construction',
    outcomeStanding: 'Construction',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: ownOfferingClosingDate(takenOn),
        valueAfterCents: proceedsCents,
        feeCents: primaryCents,
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: ownOfferingListingDate(takenOn),
        valueAfterCents: proceedsCents,
        note:
            'The house\u2019s own shares stand traded on the '
            'Exchange, and the public mark stands at the '
            'offering price.',
      ),
    ],
  );
}

/// The house's own offering record as seated for the
/// standing session: set at the offering's taking and
/// reseated at a firm's restoring, and read by
/// [ventureRecordFor]. Null in every session whose house
/// stands private or in partnership.
VentureRecord? _ownOfferingRecord;

/// Seats the house's own offering record for the standing
/// session (or clears the seat, where null is passed).
void seatOwnOfferingRecord(VentureRecord? record) {
  _ownOfferingRecord = record;
}

/// The Era 1 venture catalog, in the order the circulars
/// reach the desk. The four ventures of E1-02 stand first,
/// as they stood in the drawing.
const List<VentureRecord> kEra1VentureCatalog = <VentureRecord>[
  // ------------------------------------------------------------
  // E1-02 — the founding year's first offerings (the
  // approved drawing's four ventures; offer and outcome
  // CONSTRUCTION, every figure the drawing's fixture,
  // Tuning Register T-2). The four stood as the desk's
  // seeded book until the venture opening fix (Gregory's
  // ruling, Dec 24, 2026): the firm opens holding nothing,
  // and the four reach the desk as circulars on their own
  // dates, to be taken or passed like any other offering.
  // Their circulars' copy is written new under the same
  // ruling, in the era's own feelings, the records having
  // carried none while they stood as holdings.
  // ------------------------------------------------------------
  VentureRecord(
    id: 'standing-radio-parts',
    catalogRef: 'E1-02',
    name: 'Radio Parts Underwriting',
    instrumentLine: 'An Underwriting in the Radio Parts Trade',
    offerDate: GameDate(year: 1926, month: 10, day: 1),
    closingDate: GameDate(year: 1926, month: 10, day: 15),
    allottedCents: 400000,
    offerCopy:
        'Subscriptions are invited to an underwriting '
        'in the radio parts trade. The company makes the '
        'parts that go into the sets of a dozen great '
        'names, and its order book grows with every '
        'parlour that takes a receiver. Radio is the '
        'growth story of the decade entire, and a house '
        'that stands behind the parts makers holds a '
        'claim on the whole trade at once. The '
        'subscription books close upon the date named '
        'below.',
    citation: 'Commercial and Financial Chronicle, Oct 1926',
    offerStanding: 'Construction',
    outcomeStanding: 'Construction',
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
    offerCopy:
        'A syndicate is formed to hold a participation '
        'in the aviation trade. The aeroplane has come '
        'out of the war a working machine: the mails fly '
        'under contract, passengers ride on schedule in '
        'growing number, and new companies form in every '
        'season to build and to carry. The syndicate '
        'places the house beside the trade at its '
        'beginning, in the company of the houses that '
        'have followed aviation since its first '
        'commercial season. The subscription books close '
        'upon the date named below.',
    citation: 'Commercial and Financial Chronicle, Oct 1926',
    offerStanding: 'Construction',
    outcomeStanding: 'Construction',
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
    offerCopy:
        'Subscriptions are invited to the bonds of a '
        'Caribbean sugar company, secured upon the '
        'plantations, the mills, and the railways of the '
        'island estates. Sugar stands in every kitchen of '
        'the Union, and the island trade ships in every '
        'season of the year. The bonds are offered to '
        'the houses that keep a foreign shelf, in the '
        'confidence the name has earned in this market. '
        'The subscription books close upon the date '
        'named below.',
    citation: 'Commercial and Financial Chronicle, Oct 1926',
    offerStanding: 'Construction',
    outcomeStanding: 'Construction',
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
    offerCopy:
        'Shares of an investment trust are offered at '
        'its formation. The trust holds a portfolio of '
        'marketable securities, chosen by its managers '
        'and spread across the great industries, so that '
        'a single holding carries the fortune of no one '
        'company. The form has come over from Britain '
        'with a generation of sound practice behind it, '
        'and the shares are offered to the houses of '
        'the trust\u2019s acquaintance. The subscription '
        'books close upon the date named below.',
    citation: 'Commercial and Financial Chronicle, Oct 1926',
    offerStanding: 'Construction',
    outcomeStanding: 'Construction',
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
      // The Era 4 continuation (ERA4-VENTURE-CATALOG Part
      // II; Ruling R-3): the treaty's own step-up — the one
      // stage of this holding that lands inside 1963 to
      // 1974. The mark stands unchanged at the Era 3 book's
      // closing figure (the carried records' marks are the
      // Era 4 catalog's Tuning Register T-4): the stage
      // raises the sinking fund, not the desk's balance
      // figure, and the holding carries on, performing,
      // NOT closed — no redemption, maturity, or final
      // settlement stage is documented as landing inside
      // the era, the Agreement's twenty-year extension of
      // the maturities (Annex I, Article 7(1)(d)) running
      // from an original maturity Era 1's record never
      // documented.
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1963, month: 3, day: 31),
        valueAfterCents: 375000,
        note:
            'Under Annex I, Article 7(1)(c) of the '
            'Agreement on German External Debts, the '
            'sinking fund on the loans of the L\u00e4nder '
            'and the municipalities rises this day from '
            'one percent to two percent per annum, for '
            'loans maturing in 1968 or after, added to the '
            'interest payments as a cumulative annuity. '
            'The holding carries on, performing, at its '
            'mark — carried into the eras ahead, not '
            'closed.',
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
      // Stage 1 — May 16, 1980: the Young Loan Arbitration.
      // The Arbitral Tribunal of the Agreement on German
      // External Debts construes this record's own
      // exchange-guarantee clause (Annex I, Article 2(e)) in
      // the maturity's own spring. DOCUMENTED (the decision,
      // its date, its parties, and the clause). A dated event
      // of the record: it moves no mark and pays no fee — the
      // holding stands at its carried mark of $4,250.
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1980, month: 5, day: 16),
        valueAfterCents: 425000,
        feeCents: 0,
        note:
            'The Arbitral Tribunal of the Agreement on '
            'German External Debts delivers its decision this '
            'day in the case of the exchange-guarantee clause '
            '— Belgium, France, Switzerland, the United '
            'Kingdom, and the United States against the Federal '
            'Republic — resolving the three treaty texts\u2019 '
            'divergence on the least depreciated currency by '
            'the interpretation that most closely approaches '
            'the Agreement\u2019s object and purpose. The '
            'guarantee under which the maturity payment, weeks '
            'later, will be calculated stands construed by the '
            'treaty\u2019s own tribunal.',
      ),
      // Stage 2 — June 1980: the maturity, and the repayment
      // of principal. The conversion bonds' expiry date for
      // redemption stood in June 1980 (the research gives the
      // month; the day stands at the mid-month convention).
      // The principal was repaid, calculated by relation to
      // the Belgian franc as the least depreciated currency of
      // issue, on a basis the Bank for International
      // Settlements, as trustee, stated itself unable to agree
      // with, the amounts reserved. valueAfterCents 425000 is
      // the catalog's own construction (T-5; see the U-10
      // reading above); feeCents 0 books NO cash — the U-10
      // amount is unverified and is not invented here.
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1980, month: 6, day: 15),
        valueAfterCents: 425000,
        feeCents: 0,
        note:
            'The Young Loan conversion bonds reach their '
            'maturity this month, the maturity the London '
            'Agreement set at 1980 in place of the original '
            '1965, and the principal is repaid, calculated by '
            'relation to the Belgian franc as the least '
            'depreciated currency of issue. The Bank for '
            'International Settlements, trustee for the '
            'conversion bonds, states itself unable to agree '
            'with the basis and method of the recalculation, '
            'the amounts that might become payable on a '
            'corrected basis reserved. The holding stands at '
            'its mark, principal paid — and the record does '
            'not close: the deferred interest of 1945 to 1952 '
            'runs on, unpaid in its reunification-deferred '
            'part, toward its last payment on October 3, 2010, '
            'in a later book. Carried, not closed.',
      ),

      // Era 6 stage — October 3, 1990 (Part II of the Era 6
      // catalog, E6-C2): the reunification funding of the
      // deferred interest. Its cash amount on the firm's
      // line stands UNVERIFIED in the catalog's register
      // (U-3) and is therefore NOT booked — feeCents 0, on
      // the U-10 precedent: no figure is borrowed from the
      // aggregate's arithmetic.
      // Stage 1 — October 3, 1990: reunification, and the
      // funding of the deferred interest. On this day the
      // German Democratic Republic acceded to the Federal
      // Republic, and the condition on which the Agreement
      // had deferred the interest of 1945–1952 was met: the
      // claims became payable, funded by twenty-year funding
      // bonds of the reunified Federal Republic, the deferred
      // interest paid in annual instalments across the twenty
      // years to the final payment of October 3, 2010.
      // DOCUMENTED (the reunification date; the deferred sum
      // of 239.4 million marks; the twenty-year funding bonds;
      // and the last payment's date). An interim event of the
      // tail: it moves no mark and pays no fee — the holding
      // stands at its carried mark of $4,250.
      VentureStage(
        kind: VentureStageKind.interimMark,
        stageWord: 'Interest Funded',
        date: GameDate(year: 1990, month: 10, day: 3),
        valueAfterCents: 425000,
        feeCents: 0,
        note:
            'German reunification is accomplished this day, '
            'and the condition on which the Agreement deferred '
            'the interest of 1945 to 1952 stands met: the '
            'deferred interest — some two hundred and '
            'thirty-nine million four hundred thousand marks '
            'across the Dawes and Young loans together — becomes '
            'payable, and the reunified Federal Republic funds '
            'it by issuing twenty-year funding bonds, on which '
            'the deferred interest is paid in annual instalments '
            'across the twenty years. This stage is an interim '
            'event of the tail, and expressly not a settlement: '
            'the deferral that defined the holding\u2019s '
            'posture since 1953 has ended, the tail runs on its '
            'final course on the funding bonds, and the last '
            'payment stands on October 3, 2010, in a later book. '
            'Carried, not closed.',
      ),


      // Era 7 stages — October 3 of each year 2000 to 2008
      // (Part II of the Era 7 catalog, E7-C2): the funding
      // bonds' annual instalments. Each is an interim event
      // of the tail: it moves no mark and pays no fee on the
      // firm's line — the per-instalment cash amounts stand
      // UNVERIFIED in the catalog's register (U-4) and are
      // therefore NOT booked, feeCents 0, on the U-10
      // precedent. An instalment is expressly not a
      // settlement: the record stands carried, not closed,
      // its last payment standing on October 3, 2010, in
      // Era 9's book.
      VentureStage(
        kind: VentureStageKind.interimMark,
        stageWord: 'Interest Funded',
        date: GameDate(year: 2000, month: 10, day: 3),
        valueAfterCents: 425000,
        feeCents: 0,
        note:
            'The twenty-year funding bonds pay their '
            'tenth annual instalment this day: the '
            'deferred interest of 1945 to 1952 runs on its '
            'final course toward its last payment on '
            'October 3, 2010, in a later book. An '
            'instalment is not a settlement, and the '
            'record stands carried, not closed.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        stageWord: 'Interest Funded',
        date: GameDate(year: 2001, month: 10, day: 3),
        valueAfterCents: 425000,
        feeCents: 0,
        note:
            'The twenty-year funding bonds pay their '
            'eleventh annual instalment this day: the '
            'deferred interest of 1945 to 1952 runs on its '
            'final course toward its last payment on '
            'October 3, 2010, in a later book. An '
            'instalment is not a settlement, and the '
            'record stands carried, not closed.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        stageWord: 'Interest Funded',
        date: GameDate(year: 2002, month: 10, day: 3),
        valueAfterCents: 425000,
        feeCents: 0,
        note:
            'The twenty-year funding bonds pay their '
            'twelfth annual instalment this day: the '
            'deferred interest of 1945 to 1952 runs on its '
            'final course toward its last payment on '
            'October 3, 2010, in a later book. An '
            'instalment is not a settlement, and the '
            'record stands carried, not closed.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        stageWord: 'Interest Funded',
        date: GameDate(year: 2003, month: 10, day: 3),
        valueAfterCents: 425000,
        feeCents: 0,
        note:
            'The twenty-year funding bonds pay their '
            'thirteenth annual instalment this day: the '
            'deferred interest of 1945 to 1952 runs on its '
            'final course toward its last payment on '
            'October 3, 2010, in a later book. An '
            'instalment is not a settlement, and the '
            'record stands carried, not closed.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        stageWord: 'Interest Funded',
        date: GameDate(year: 2004, month: 10, day: 3),
        valueAfterCents: 425000,
        feeCents: 0,
        note:
            'The twenty-year funding bonds pay their '
            'fourteenth annual instalment this day: the '
            'deferred interest of 1945 to 1952 runs on its '
            'final course toward its last payment on '
            'October 3, 2010, in a later book. An '
            'instalment is not a settlement, and the '
            'record stands carried, not closed.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        stageWord: 'Interest Funded',
        date: GameDate(year: 2005, month: 10, day: 3),
        valueAfterCents: 425000,
        feeCents: 0,
        note:
            'The twenty-year funding bonds pay their '
            'fifteenth annual instalment this day: the '
            'deferred interest of 1945 to 1952 runs on its '
            'final course toward its last payment on '
            'October 3, 2010, in a later book. An '
            'instalment is not a settlement, and the '
            'record stands carried, not closed.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        stageWord: 'Interest Funded',
        date: GameDate(year: 2006, month: 10, day: 3),
        valueAfterCents: 425000,
        feeCents: 0,
        note:
            'The twenty-year funding bonds pay their '
            'sixteenth annual instalment this day: the '
            'deferred interest of 1945 to 1952 runs on its '
            'final course toward its last payment on '
            'October 3, 2010, in a later book. An '
            'instalment is not a settlement, and the '
            'record stands carried, not closed.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        stageWord: 'Interest Funded',
        date: GameDate(year: 2007, month: 10, day: 3),
        valueAfterCents: 425000,
        feeCents: 0,
        note:
            'The twenty-year funding bonds pay their '
            'seventeenth annual instalment this day: the '
            'deferred interest of 1945 to 1952 runs on its '
            'final course toward its last payment on '
            'October 3, 2010, in a later book. An '
            'instalment is not a settlement, and the '
            'record stands carried, not closed.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        stageWord: 'Interest Funded',
        date: GameDate(year: 2008, month: 10, day: 3),
        valueAfterCents: 425000,
        feeCents: 0,
        note:
            'The twenty-year funding bonds pay their '
            'eighteenth annual instalment this day: the '
            'deferred interest of 1945 to 1952 runs on its '
            'final course toward its last payment on '
            'October 3, 2010, in a later book. An '
            'instalment is not a settlement, and the '
            'record stands carried, not closed.',
      ),
      // The tail's last two instalments (Decision 166,
      // Dec 18, 2026; ERA8-VENTURE-CATALOG-2026-12-17-
      // v1, Part II, E8-C2): the nineteenth instalment,
      // and the twentieth, which is the last payment.
      // Each instalment's cash amount on the firm's line
      // stands UNVERIFIED (the catalog's U-4) and is not
      // booked, on the U-10 precedent: feeCents 0 at
      // each stage, the interim mark standing at the
      // carried 425000.
      VentureStage(
        kind: VentureStageKind.interimMark,
        stageWord: 'Interest Funded',
        date: GameDate(year: 2009, month: 10, day: 3),
        valueAfterCents: 425000,
        feeCents: 0,
        note:
            'The twenty-year funding bonds pay their '
            'nineteenth annual instalment this day: the '
            'deferred interest of 1945 to 1952 runs on its '
            'final course toward its last payment on '
            'October 3, 2010, in a later book. An '
            'instalment is not a settlement, and the '
            'record stands carried, not closed.',
      ),

      // The last payment (Decision 166): the twentieth
      // instalment closes the deferred account in fact —
      // about 69.9 million euro on the Federal
      // Republic's published record, the schedule's
      // closing figure and not any instalment's amount
      // on the firm's line — and the record is NOT
      // CLOSED, not even at its last payment: Decisions
      // 112 and 113 reserved the closing to Era 9's
      // book, in that book's own era. This stage stands
      // amended by Decision 166 from the final-outcome
      // form an early build entered ahead of its book
      // under Decision 113's first form; the closing
      // itself is Era 9's line to enter, on that line's
      // ruling.
      VentureStage(
        kind: VentureStageKind.interimMark,
        stageWord: 'Interest Funded',
        date: GameDate(year: 2010, month: 10, day: 3),
        valueAfterCents: 425000,
        feeCents: 0,
        note:
            'The twenty-year funding bonds pay their '
            'twentieth and last instalment this day: the '
            'deferred interest of 1945 to 1952, funded on '
            'the reunification of Germany in 1990, stands '
            'paid in full, the last payment of about 69.9 '
            'million euro closing the whole deferred '
            'account on the Federal Republic\u2019s '
            'published record. The payments stand '
            'complete in fact, and the record is not '
            'closed \u2014 not even at its last payment: '
            'its closing stands reserved to a later '
            'book, in that book\u2019s own era, and the '
            'record stands carried, not closed.',
      ),
      // The closing (Decision 181, Dec 18, 2026;
      // ERA9-VENTURE-CATALOG-2026-12-18-v1, Part II,
      // E9-C2): the record closes in Era 9's book, at
      // its opening standing, in the form the
      // reservation's own letter fixed — Decisions 112
      // and 113 reserved the closing to this book,
      // entered as the book's act. No dated closing act
      // stands inside 2020–2026 in any source read, and
      // the dated form stands excluded by the record
      // entire. The stage lands valueAfterCents 425000
      // and feeCents 0: no cash is booked on the firm's
      // line at the closing, the per-instalment and
      // maturity cash standing UNVERIFIED (the
      // catalog's U-4, on the U-10 precedent entire).
      // The stage's kind stands as a mark, not a final
      // outcome, on that same precedent: a final outcome
      // would credit its value to the firm's cash whole,
      // and the closing credits nothing — the word
      // 'Closed' is the closing, carried in the stage's
      // own word as the reunification stage carried its
      // own, and the holding stands in the book's totals
      // at its mark to the century's end.
      VentureStage(
        kind: VentureStageKind.interimMark,
        stageWord: 'Closed',
        date: GameDate(year: 2020, month: 1, day: 1),
        valueAfterCents: 425000,
        feeCents: 0,
        note:
            'The record closes in this book, at its '
            'opening standing, as the rulings of two '
            'eras reserved it: the payments stand '
            'complete in fact since October 3, 2010, the '
            'deferred interest of 1945 to 1952 paid in '
            'full on the twenty-year funding bonds, the '
            'tail\u2019s course run, and no act of the '
            'record remains outstanding in any source '
            'read. Entered in Era 1\u2019s catalog in '
            '1930\u2019s standing and carried through '
            'nine books, the century\u2019s '
            'longest-carried record closes in the '
            'century\u2019s last book, at the standing it '
            'has carried since its maturity: \$4,250 on '
            'its \$5,000 line, its instalments\u2019 cash '
            'on the firm\u2019s line unverified and '
            'unbooked to the end. The record stands '
            'closed.',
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

/// The Era 4 venture catalog (ERA4-VENTURE-CATALOG-2026-
/// 12-14-v1): the era's twenty-five offerings of 1963 to
/// 1974, in the order the circulars reach the desk, standing
/// in four bands on the catalog's own section groupings —
/// 1963–1965, the full career opens; 1966–1968, the
/// gunslingers, the peak, and the turn; 1969–1970, the
/// collapse of the calendar; 1971–1974, the revival that was
/// not, and the second fall. The mix stands as the research
/// counts it (section 6): ten whole, four mixed, ten fallen,
/// and one that never closes. The two carried records stand
/// in Part II of the research: the German municipal loan
/// (E1-06) takes its one in-era stage in its own record
/// above, and the Young Loan (E1-18) takes none — it stands
/// carried, not closed, exactly as its record already reads.
///
/// Figures: every Part I ticket stands at Ruling R-1's
/// $5,000 standard (the catalog's T-1 — this pass found no
/// source showing the ticket moving in 1963 to 1974). Fee
/// and concession amounts are the desk build's tuning on the
/// documented anchors (T-2 and the earlier eras' manner):
/// two percent on bonds at the regulated era's compensation,
/// more on stock underwritings, the dealer concession on the
/// fund-form distributions (E4-07, E4-22; the records'
/// closing dates are the desk's initial-allotment
/// bookkeeping, T-2), and the bank-credit participation fee
/// on E4-20, whose form is a construction on a documented
/// event entire (T-3). Stage values on documented paths are
/// computed from the record's own figures where the record
/// gives them (Comsat's $20 to $27; Litton's $90 to $53 and
/// its 1973 mark near $8.50; Ling-Temco-Vought's $167 to
/// $11); the retained-allotment arithmetic on the paths the
/// register flags is tuning in the Era 3 T-6 manner, and the
/// carried records' marks stand unchanged at the Era 3
/// book's closing figures (T-4). The one never-closed record
/// (E4-17) stands on Era 2's E2-20 mechanism entire: no fees
/// stage, and an interim mark and a final outcome on the
/// closing morning at the commitment's whole figure — the
/// commitment released whole, nothing lost and nothing made.
/// Era-end final outcomes stand at December 15, 1974, the
/// standing era-end mark convention, except E4-25, whose
/// record dates its own outcome December 31, 1974.
const List<VentureRecord> kEra4VentureCatalog = <VentureRecord>[
  // ------------------------------------------------------------
  // E4-01 — a utility new-money bond (1963) (the specific
  // issue CONSTRUCTION; the outcome DOCUMENTED by class).
  // ------------------------------------------------------------
  VentureRecord(
    id: 'utility-new-money-bond-1963',
    catalogRef: 'E4-01',
    name: 'A Utility New-Money Bond',
    instrumentLine:
        'New-Money First Mortgage Bonds of an '
        'Operating Electric Utility',
    offerDate: GameDate(year: 1963, month: 1, day: 1),
    closingDate: GameDate(year: 1963, month: 6, day: 15),
    allottedCents: 500000,
    offerCopy:
        'A new-money first mortgage issue of an '
        'operating electric utility, in the last full year '
        'before the calendar\u2019s temper changed around '
        'it: load growth, subdivision construction, a rate '
        'base expanding under both — the peace economy\u2019s '
        'standing order, as it read in 1950 and in 1960.',
    citation:
        'Securities and Exchange Commission, Mar '
        '1969 (Smith) \u00b7 Moody\u2019s Manual, 1964',
    offerStanding: 'Construction',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 1963, month: 6, day: 15),
        valueAfterCents: 500000,
        feeCents: 10000,
        note:
            'The utility books closed, and the fees '
            'landed at the regulated era\u2019s bond '
            'compensation.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1974, month: 4, day: 23),
        valueAfterCents: 450000,
        note:
            'Consolidated Edison has omitted its '
            'quarterly dividend, the first omission since '
            '1885, and every utility name\u2019s marks have '
            'fallen with it in the weeks following — this '
            'issuer\u2019s service uninterrupted beneath its '
            'marks, the wound at the level of price rather '
            'than payment.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 1974, month: 12, day: 15),
        valueAfterCents: 500000,
        note:
            'Performing at par at the era\u2019s end, the '
            'construction it financed two decades into '
            'service.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E4-02 — Communications Satellite Corporation common
  // stock, the Comsat sale (DOCUMENTED in offer and in
  // outcome within the era).
  // ------------------------------------------------------------
  VentureRecord(
    id: 'comsat-stock-1964',
    catalogRef: 'E4-02',
    name: 'Communications Satellite Corporation',
    instrumentLine:
        '10,000,000 Shares of Common Stock at '
        '\$20 a Share — the Comsat Sale',
    offerDate: GameDate(year: 1964, month: 6, day: 2),
    closingDate: GameDate(year: 1964, month: 6, day: 2),
    allottedCents: 500000,
    offerCopy:
        'The space age offered to the public by '
        'statute: the Communications Satellite Corporation, '
        'created by the Communications Satellite Act of '
        '1962, offers ten million shares at twenty dollars '
        '— one half to the public toward the widest '
        'possible distribution, through a nationwide group '
        'of three hundred and eighty-five underwriting '
        'firms, this house one among them, and one half '
        'reserved for the authorized communications '
        'carriers. The corporation has no revenues and no '
        'satellite in commercial service; a careful house '
        'can verify the Act, the carriers\u2019 half, and the '
        'three hundred and eighty-five firms. It cannot '
        'verify a satellite telephone market, because none '
        'exists.',
    citation:
        'Communications Satellite Corporation '
        '(COMSAT at 15), 1964 \u00b7 Securities and Exchange '
        'Commission, News Digest, May 1964',
    offerStanding: 'Documented',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 1964, month: 6, day: 2),
        valueAfterCents: 500000,
        feeCents: 15000,
        note:
            'The great sale closed, oversubscribed on '
            'its first day, and the selling concession '
            'landed. More than a hundred and thirty '
            'thousand individual shareholders stand of '
            'record, and the shares rose quickly to '
            'twenty-seven dollars over the counter.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1965, month: 4, day: 6),
        valueAfterCents: 675000,
        note:
            'Early Bird, the first commercial '
            'communications satellite, was launched this '
            'day: the venture the circular sold is, within '
            'ten months, a working satellite.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1969, month: 12, day: 15),
        valueAfterCents: 400000,
        note:
            'The break: the technology multiples '
            'compress, and the holding is marked down with '
            'the glamour names.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1973, month: 12, day: 15),
        valueAfterCents: 450000,
        note:
            'The second fall marks the technology names '
            'again; the corporation stands through it as a '
            'going, regulated carrier of a new kind.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 1974, month: 12, day: 15),
        valueAfterCents: 525000,
        note:
            'The holding stands whole at the era\u2019s '
            'end — the era\u2019s space venture in its '
            'institutional form: a creature of Congress, '
            'sold by three hundred and eighty-five houses, '
            'that did the thing its prospectus said.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E4-03 — Equity Funding Corporation of America common
  // stock, the December 1964 sale (DOCUMENTED in offer on
  // the account the research read; DOCUMENTED entire in
  // outcome).
  // ------------------------------------------------------------
  VentureRecord(
    id: 'equity-funding-stock-1964',
    catalogRef: 'E4-03',
    name: 'Equity Funding Corporation of America',
    instrumentLine: 'Common Stock at \$6 a Share',
    offerDate: GameDate(year: 1964, month: 12, day: 1),
    closingDate: GameDate(year: 1964, month: 12, day: 15),
    allottedCents: 500000,
    offerCopy:
        'A Los Angeles company that sells mutual '
        'funds and life insurance in a single package, its '
        'customers paying in installments against funded '
        'loans, comes public at six dollars a share: an '
        'ingenious financial packager, offered to a market '
        'learning to love financial conglomerates. The '
        'package is perpetually short of cash by its '
        'design — the customers pay in installments while '
        'the company\u2019s promises run ahead — and a house '
        'that models the cash rather than the earnings can '
        'see the gap in the form itself.',
    citation:
        'Dirks v. Securities and Exchange '
        'Commission, 463 U.S. 646, 1983 \u00b7 American '
        'Institute of Certified Public Accountants, '
        'Special Committee Report, 1975 \u00b7 Equity Funding '
        'Corporation of America (company history), '
        '1964\u20131973',
    offerStanding: 'Documented',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 1964, month: 12, day: 15),
        valueAfterCents: 500000,
        feeCents: 15000,
        note:
            'The offering closed, and the selling '
            'concession landed.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1972, month: 12, day: 15),
        valueAfterCents: 750000,
        note:
            'The reported course entire: steady reported '
            'earnings growth, the stock risen far from its '
            'six dollars toward the heights the '
            'retrospective accounts record, acquisitions '
            'made with the appreciated shares.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1973, month: 3, day: 15),
        valueAfterCents: 250000,
        note:
            'A former officer has told an analyst the '
            'assets are vastly overstated; the analyst '
            'investigated, told the Commission and his '
            'institutional clients, and the clients sold — '
            'the price fallen from above twenty-eight '
            'dollars on March 9 to below fifteen within two '
            'weeks.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1973, month: 3, day: 27),
        valueAfterCents: 150000,
        note:
            'The Exchange has halted trading in the '
            'shares this day.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 1973, month: 4, day: 5),
        valueAfterCents: 50000,
        note:
            'The company has filed in bankruptcy this '
            'day, the second-largest failure in the '
            'country\u2019s history at this date: of the '
            'three and two-tenths billion dollars of '
            'insurance shown in force at the end of 1972, '
            'some two and one-tenth billion was fictitious. '
            'The retained allotment is carried to a '
            'fraction of its cost, its recovery a '
            'creditor\u2019s claim in a fraud estate.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E4-04 — McDonald's Corporation initial public offering
  // (DOCUMENTED in offer and in outcome within the era).
  // ------------------------------------------------------------
  VentureRecord(
    id: 'mcdonalds-offering-1965',
    catalogRef: 'E4-04',
    name: 'McDonald\u2019s Corporation',
    instrumentLine:
        'Initial Public Offering at \$22.50 a '
        'Share',
    offerDate: GameDate(year: 1965, month: 4, day: 21),
    closingDate: GameDate(year: 1965, month: 4, day: 21),
    allottedCents: 500000,
    offerCopy:
        'A hamburger chain of some seven hundred '
        'franchised stands offers its shares to the public '
        'for the first time at twenty-two dollars and a '
        'half: fifteen-cent hamburgers, no seating in the '
        'early form, a business the trade press treats as '
        'a novelty of the highways, offered to a market '
        'whose glamour line runs to electronics and '
        'acquisition machines. Nothing in the circular '
        'promises a system; the verifiable asset is a '
        'franchising discipline and a French fry, which is '
        'what a careful house can check.',
    citation:
        'McDonald\u2019s Corporation (company '
        'history), 1965 \u00b7 McDonald\u2019s Corporation '
        '(stock split record), 1966\u20131968',
    offerStanding: 'Documented',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 1965, month: 4, day: 21),
        valueAfterCents: 500000,
        feeCents: 15000,
        note:
            'The offering closed, and the selling '
            'concession landed; the shares closed their '
            'first day of trading at thirty dollars.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1968, month: 12, day: 15),
        valueAfterCents: 1000000,
        note:
            'The splits — three for two in April 1966, '
            'two for one in May 1968 — and the holding '
            'stands at a multiple of cost on the growth '
            'market, the company\u2019s sales and earnings '
            'increased in every quarter since the offering.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1970, month: 12, day: 15),
        valueAfterCents: 750000,
        note:
            'The break: the growth multiples compress, '
            'and the holding gives back a part of its mark.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1974, month: 6, day: 15),
        valueAfterCents: 900000,
        note:
            'The second fall marks the growth names '
            'again; the company\u2019s earnings rise through '
            'it.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 1974, month: 12, day: 15),
        valueAfterCents: 1100000,
        note:
            'The holding stands well above cost at the '
            'era\u2019s end — the era\u2019s consumer lesson '
            'in its sound form: a franchise system whose '
            'unit economics a careful house could verify '
            'from the roadside, priced at twenty-two '
            'dollars and a half without conglomerate '
            'machinery.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E4-05 — an equipment trust participation (1965) (the
  // specific trust CONSTRUCTION; the outcome DOCUMENTED by
  // class).
  // ------------------------------------------------------------
  VentureRecord(
    id: 'equipment-trust-1965',
    catalogRef: 'E4-05',
    name: 'An Equipment Trust Participation',
    instrumentLine:
        'Equipment Trust Certificates of a '
        'First-Class Railroad, Against Diesel Locomotives '
        'and Freight Cars',
    offerDate: GameDate(year: 1965, month: 1, day: 1),
    closingDate: GameDate(year: 1965, month: 6, day: 15),
    allottedCents: 500000,
    offerCopy:
        'Equipment trust certificates of a '
        'first-class railroad under the Philadelphia plan, '
        'against diesel locomotives and freight cars — the '
        'form in its fifth decade on this desk\u2019s books: '
        'the trustee holds the equipment, and the road pays '
        'for its equipment or stops running. In 1965 the '
        'equipment certificate is the railroad paper a '
        'careful house buys without argument.',
    citation:
        'Guaranty Trust Company of New York, 1914 '
        '\u00b7 Moody\u2019s Manual, 1966',
    offerStanding: 'Construction',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 1965, month: 6, day: 15),
        valueAfterCents: 500000,
        feeCents: 10000,
        note:
            'The equipment trust closed, and the fees '
            'landed.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1970, month: 6, day: 21),
        valueAfterCents: 500000,
        note:
            'The Penn Central failure this day: the '
            'largest railroad in the country in '
            'reorganization, and its equipment obligations '
            '— secured by the rolling stock itself, held by '
            'trustees under the Philadelphia plan — standing '
            'as the class\u2019s sternest test. This trust, '
            'drawn on another road, pays its serials through '
            'it at par.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 1974, month: 12, day: 15),
        valueAfterCents: 500000,
        note:
            'The serials retired or retiring on schedule '
            'at par at the era\u2019s end. The desk\u2019s '
            'oldest lesson opens its fourth era as it closed '
            'its third.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E4-06 — a conglomerate participation, the acquisition
  // form (1965) (the desk's ticket CONSTRUCTION; the
  // outcome DOCUMENTED in its class and its proportions).
  // ------------------------------------------------------------
  VentureRecord(
    id: 'conglomerate-participation-1965',
    catalogRef: 'E4-06',
    name: 'A Conglomerate Participation',
    instrumentLine:
        'Participation in the Equity of an '
        'Acquiring Holding Company',
    offerDate: GameDate(year: 1965, month: 1, day: 1),
    closingDate: GameDate(year: 1965, month: 6, day: 15),
    allottedCents: 500000,
    offerCopy:
        'A participation in the equity of an '
        'acquiring holding company: a high-multiple '
        'acquirer buying lower-multiple operating companies '
        'for stock and convertible paper, its reported '
        'earnings per share rising with each purchase by '
        'the arithmetic of the multiples themselves. In '
        '1965 the form reads as management science applied '
        'to capital — and the skepticism is in the same '
        'record: the growth is in the multiple, not in the '
        'acquired companies, whose own growth rates do not '
        'change on being acquired.',
    citation:
        'Conglomerate merger record, 1968 \u00b7 '
        'Commercial and Financial Chronicle, 1965',
    offerStanding: 'Construction',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 1965, month: 6, day: 15),
        valueAfterCents: 500000,
        feeCents: 15000,
        note:
            'The participation closed, and the fees '
            'landed.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1967, month: 12, day: 15),
        valueAfterCents: 750000,
        note:
            'The retained allotment stands at a rising '
            'multiple; the acquisitions proceed, toward the '
            'merger wave\u2019s peak of some four thousand '
            'five hundred mergers in 1968.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1968, month: 6, day: 15),
        valueAfterCents: 550000,
        note:
            'The Litton break has repriced the whole '
            'class: the multiples compress from January, '
            'and the holding gives back a part of its mark.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1970, month: 12, day: 15),
        valueAfterCents: 300000,
        note:
            'The fall: the retained allotment stands '
            'under water at the trough, the issuer surviving '
            'on its operating companies\u2019 earnings, shorn '
            'of its multiple.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 1974, month: 12, day: 15),
        valueAfterCents: 400000,
        note:
            'The allotment stands below cost and above '
            'its 1970 low at the era\u2019s end — the '
            'conglomerate form\u2019s Era 4 verdict in its '
            'general form: the arithmetic was real '
            'arithmetic, and it ran in both directions.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E4-07 — the Manhattan Fund, the gunslinger's own
  // offering (DOCUMENTED in offer and outcome; the closing
  // construction TUNING, T-2, as the fund form carries it).
  // ------------------------------------------------------------
  VentureRecord(
    id: 'manhattan-fund-1966',
    catalogRef: 'E4-07',
    name: 'The Manhattan Fund',
    instrumentLine:
        'Shares of an Open-End Investment '
        'Company, Sold Continuously Through Dealers',
    offerDate: GameDate(year: 1966, month: 2, day: 1),
    closingDate: GameDate(year: 1966, month: 2, day: 15),
    allottedCents: 500000,
    roleConferred: 'Dealer in a Continuing Distribution',
    offerCopy:
        'Gerald Tsai\u2019s own investment company, '
        'offered as he leaves Fidelity after building the '
        'Capital Fund from twelve and three-tenths million '
        'dollars in 1959 to three hundred and forty million '
        'in 1965: the manager sought twenty-five million '
        'and the public subscribed ten times that sum, a '
        'planned offering of two and a half million shares '
        'ballooning to twenty-seven million — the largest '
        'offering for an investment company yet made. A '
        'fund\u2019s shares are sold through dealers in a '
        'distribution, not in a closing syndicate; the '
        'desk\u2019s line here is a dealer\u2019s place, and '
        'the closing named here is the desk\u2019s initial '
        'allotment.',
    citation:
        'Brooks, The Go-Go Years, 1973 \u00b7 '
        'Morningstar (Tsai retrospective), 1966\u20131969 '
        '\u00b7 Bianco Research (go-go funds study), 1966',
    offerStanding: 'Documented',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 1966, month: 2, day: 15),
        valueAfterCents: 500000,
        feeCents: 10000,
        note:
            'The dealer concession landed from the '
            'initial allotment — the month the fund began '
            'trading being the same month the Industrial '
            'Average made its high for the decade, touching '
            'one thousand and one intraday on February 9.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1967, month: 12, day: 15),
        valueAfterCents: 475000,
        note:
            'Two middling years: the retained allotment '
            'is carried at asset value through the '
            'gunslinger market\u2019s full career.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1968, month: 7, day: 15),
        valueAfterCents: 400000,
        note:
            'The fund stands as the sixth-worst-'
            'performing fund in the country this month.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 1970, month: 12, day: 15),
        valueAfterCents: 50000,
        note:
            'The break: the fund\u2019s value has fallen '
            'some ninety percent from its standing, the '
            'management company sold, and the retained '
            'allotment is carried to a fraction.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E4-08 — a Litton Industries participation, the
  // respectable face at the turn (the desk's ticket
  // CONSTRUCTION; the outcome DOCUMENTED).
  // ------------------------------------------------------------
  VentureRecord(
    id: 'litton-industries-participation-1967',
    catalogRef: 'E4-08',
    name: 'A Litton Industries Participation',
    instrumentLine:
        'Participation in the Equity of Litton '
        'Industries',
    offerDate: GameDate(year: 1967, month: 1, day: 1),
    closingDate: GameDate(year: 1967, month: 6, day: 15),
    allottedCents: 500000,
    offerCopy:
        'A participation in the equity of Litton '
        'Industries, the conglomerate form\u2019s elder '
        'statesman: higher earnings reported for '
        'fifty-seven consecutive quarters, its shares '
        'selling near forty times earnings. In 1967 Litton '
        'reads as the future administered by engineers — a '
        'technological company, in its own preferred words, '
        'never a conglomerate — and the skepticism is in '
        'the same record: at forty times earnings the '
        'acquisition pace and the streak are the whole '
        'argument, stated in the circular\u2019s own terms '
        'for a house that reads them as conditions rather '
        'than as ornaments.',
    citation:
        'Litton Industries, Inc. (company history), '
        '1953\u20131968 \u00b7 Brooks, The Go-Go Years, 1973',
    offerStanding: 'Construction',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 1967, month: 6, day: 15),
        valueAfterCents: 500000,
        feeCents: 15000,
        note:
            'The participation closed, and the fees '
            'landed.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1968, month: 1, day: 15),
        valueAfterCents: 300000,
        note:
            'The streak is broken at fifty-seven '
            'quarters: a quarterly profit of twenty-one cents '
            'a share against sixty-three for the prior '
            'year\u2019s quarter, and the stock has fallen '
            'from about ninety dollars to about fifty-three '
            'in the selling wave that followed, conglomerate '
            'shares as a class down roughly forty percent. '
            'Nothing in the announcement was fraud, or even '
            'a loss — the price had never been a price on '
            'the earnings. It had been a price on the streak.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1970, month: 12, day: 15),
        valueAfterCents: 150000,
        note:
            'The fall\u2019s second leg: the retained '
            'allotment stands at a fraction of cost.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1973, month: 12, day: 15),
        valueAfterCents: 50000,
        note:
            'The shares stand near eight dollars and a '
            'half on the retrospective account — a fall of '
            'roughly ninety-three percent from the 1967 '
            'high.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 1974, month: 12, day: 15),
        valueAfterCents: 60000,
        note:
            'The allotment stands at a small fraction of '
            'cost at the era\u2019s end, the company a going '
            'concern of real businesses at a broken multiple.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E4-09 — a Ling-Temco-Vought participation, the machine
  // at full career (the desk's ticket CONSTRUCTION; the
  // outcome DOCUMENTED entire).
  // ------------------------------------------------------------
  VentureRecord(
    id: 'ling-temco-vought-participation-1967',
    catalogRef: 'E4-09',
    name: 'A Ling-Temco-Vought Participation',
    instrumentLine:
        'Participation in the Equity of '
        'Ling-Temco-Vought',
    offerDate: GameDate(year: 1967, month: 1, day: 1),
    closingDate: GameDate(year: 1967, month: 6, day: 15),
    allottedCents: 500000,
    offerCopy:
        'A participation in the equity of '
        'Ling-Temco-Vought, listed fourteenth in the '
        'Fortune 500 with sales above a billion dollars, '
        'Wilson and Company — twice its own size — taken '
        'over this year, its shares trading at a hundred '
        'and sixty-seven dollars at the era\u2019s high: the '
        'decade\u2019s boldest proof of the acquisition '
        'method. The skepticism is in the same record: the '
        'growth was bought with debt at rising prices for '
        'companies whose earnings were falling, and the '
        'arithmetic required the stock to keep rising so '
        'the next purchase could be made.',
    citation:
        'The LTV Corporation (company history), '
        '1967\u20131970 \u00b7 United States v. '
        'Ling-Temco-Vought, Inc., 315 F. Supp. 1301 (W.D. '
        'Pa. 1970)',
    offerStanding: 'Construction',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 1967, month: 6, day: 15),
        valueAfterCents: 500000,
        feeCents: 15000,
        note:
            'The participation closed, and the fees '
            'landed.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1968, month: 12, day: 15),
        valueAfterCents: 400000,
        note:
            'Greatamerica taken for ninety-five million '
            'in debentures, Braniff Airways and National Car '
            'Rental with it; and the Jones and Laughlin Steel '
            'tender — four hundred and twenty-five million in '
            'cash at eighty-five dollars a share, the largest '
            'conglomerate acquisition yet made, on borrowed '
            'money, for a steel company whose earnings were '
            'already sliding.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1969, month: 3, day: 22),
        valueAfterCents: 300000,
        note:
            'The Department of Justice has filed its '
            'antitrust suit this day — the government\u2019s '
            'test case against the conglomerate form itself.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1970, month: 5, day: 15),
        valueAfterCents: 35000,
        note:
            'The shares stand at eleven dollars, from a '
            'hundred and sixty-seven; divisions are sold for '
            'cash against the debt.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 1970, month: 6, day: 15),
        valueAfterCents: 40000,
        note:
            'Ling has been removed from the chairmanship '
            'by his own board and bankers: the retained '
            'allotment stands at a small fraction of cost, '
            'the company surviving into the next era under '
            'another name and another chairman.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E4-10 — Four Seasons Nursing Centers of America, the
  // 1968 flotation (DOCUMENTED in its event and form; the
  // outcome DOCUMENTED entire).
  // ------------------------------------------------------------
  VentureRecord(
    id: 'four-seasons-nursing-1968',
    catalogRef: 'E4-10',
    name: 'Four Seasons Nursing Centers of America',
    instrumentLine:
        'Common Stock, Listed on the American '
        'Stock Exchange',
    offerDate: GameDate(year: 1968, month: 1, day: 1),
    closingDate: GameDate(year: 1968, month: 6, day: 15),
    allottedCents: 500000,
    offerCopy:
        'A builder and operator of nursing homes, of '
        'Oklahoma City, floated into the nursing-home boom '
        'the Medicare and Medicaid programs have created: '
        'a claim on the era\u2019s most certain demographic '
        'promise — the federal government has just '
        'undertaken to pay for the care of the old, the '
        'buildings are rising in every state, and the trade '
        'promises returns of twenty to twenty-five percent '
        'in print.',
    citation:
        'In re Four Seasons Nursing Centers of '
        'America, Inc., 472 F.2d 747 (10th Cir. 1973) '
        '\u00b7 United States v. Clark, 481 F.2d 276 (2d '
        'Cir. 1973)',
    offerStanding: 'Documented',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 1968, month: 6, day: 15),
        valueAfterCents: 500000,
        feeCents: 15000,
        note:
            'The flotation closed, and the selling '
            'concession landed.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1969, month: 12, day: 15),
        valueAfterCents: 750000,
        note:
            'The shares stand at their height, the '
            'company\u2019s market value about two hundred '
            'million dollars, the nursing-home names among '
            'the era\u2019s fevered favourites — some ninety '
            'such companies standing public by 1970.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1970, month: 5, day: 13),
        valueAfterCents: 100000,
        note:
            'Trading suspended, first by the American '
            'Stock Exchange on April 30 and now by the '
            'Commission, the Commission cautioning '
            'prospective purchasers in terms.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 1970, month: 7, day: 22),
        valueAfterCents: 10000,
        note:
            'The Chapter X petitions are filed this day: '
            'the retained allotment is carried into a '
            'reorganization in which the assets stand '
            'exhausted by the creditor and defrauded-'
            'purchaser claims ahead of the general '
            'shareholders — a fraction approaching nothing '
            'for the desk\u2019s line.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E4-11 — National Student Marketing Corporation, the
  // April 1968 offering (DOCUMENTED in offer and in outcome
  // entire).
  // ------------------------------------------------------------
  VentureRecord(
    id: 'national-student-marketing-1968',
    catalogRef: 'E4-11',
    name: 'National Student Marketing Corporation',
    instrumentLine:
        'Initial Public Offering at \$6 a Share',
    offerDate: GameDate(year: 1968, month: 4, day: 1),
    closingDate: GameDate(year: 1968, month: 4, day: 15),
    allottedCents: 500000,
    offerCopy:
        'A corporation formed in 1966 to sell '
        'products and services to the student market offers '
        'its common stock to the public for the first time '
        'at six dollars a share: the decade\u2019s '
        'demographics made into a company — the baby boom '
        'at college age, a market no established house '
        'understands and a young founder plainly does.',
    citation:
        'Securities and Exchange Commission v. '
        'National Student Marketing Corp., 457 F. Supp. 682 '
        '(D.D.C. 1978) \u00b7 Wachovia Bank and Trust Co. v. '
        'National Student Marketing Corp., 461 F. Supp. 999 '
        '(D.D.C. 1978)',
    offerStanding: 'Documented',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 1968, month: 4, day: 15),
        valueAfterCents: 500000,
        feeCents: 15000,
        note:
            'The offering closed, and the selling '
            'concession landed.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1969, month: 10, day: 31),
        valueAfterCents: 900000,
        note:
            'The Interstate National merger closes this '
            'day. The company\u2019s auditors\u2019 comfort '
            'letter, containing adjustments that convert the '
            'reported nine-month profit of some seven '
            'hundred thousand dollars into a net loss, '
            'arrives at the other side\u2019s offices on '
            'November 3, the merger already closed — the '
            'adjustments undisclosed to the shareholders who '
            'approved it.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1969, month: 12, day: 15),
        valueAfterCents: 1000000,
        note:
            'The acquisition campaign: more than '
            'twenty-five acquisitions made with the '
            'appreciated stock, and the shares risen from '
            'six dollars toward a hundred and forty-four by '
            'mid-December — the era\u2019s purest multiple on '
            'the era\u2019s purest story.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1970, month: 2, day: 17),
        valueAfterCents: 200000,
        note:
            'An expected quarterly loss announced, the '
            'founder resigned, and the shares plunged — from '
            'sixty-nine dollars and a half on December 17 to '
            'twenty-six dollars this day, and onward down as '
            'the investigation shows the earnings '
            'consistently overstated.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 1974, month: 12, day: 15),
        valueAfterCents: 25000,
        note:
            'The retained allotment stands at a small '
            'fraction of cost at the era\u2019s end, the '
            'Commission\u2019s action in the courts and the '
            'founder\u2019s guilty plea of 1974 standing in '
            'the record.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E4-12 — a hot issue of 1968, the peak crop (the specific
  // issuer CONSTRUCTION; the outcome DOCUMENTED in its class
  // and its proportions).
  // ------------------------------------------------------------
  VentureRecord(
    id: 'hot-issue-1968',
    catalogRef: 'E4-12',
    name: 'A Hot Issue of 1968',
    instrumentLine:
        'First Public Offering of a Small '
        'Unseasoned Company',
    offerDate: GameDate(year: 1968, month: 1, day: 1),
    closingDate: GameDate(year: 1968, month: 6, day: 15),
    allottedCents: 500000,
    offerCopy:
        'A first public offering of a small, '
        'unseasoned company of the fiscal 1968\u20131969 '
        'crop — the two fiscal years in which two thousand '
        'one hundred and seventy-one unseasoned issues are '
        'offered to the public, at underpricing the '
        'scholars will measure at eighty to a hundred '
        'percent. For the public subscribing, a hot '
        'issue\u2019s first-day doubling is not a warning '
        'but the product itself; the Commission, in March '
        '1969, will name the spate of excessive speculation '
        'and hot issues among the new order of problems.',
    citation:
        'Securities and Exchange Commission, Mar '
        '1969 (Smith) \u00b7 Ibbotson and Jaffe, Journal of '
        'Finance, 1975 \u00b7 Journal of Financial and '
        'Quantitative Analysis (unseasoned issues study), '
        '1968\u20131969',
    offerStanding: 'Construction',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 1968, month: 6, day: 15),
        valueAfterCents: 500000,
        feeCents: 15000,
        note:
            'The offering closed, and the selling '
            'concession landed.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1969, month: 12, day: 15),
        valueAfterCents: 750000,
        note:
            'The crop\u2019s peak marks: the retained '
            'allotment stands at a multiple of cost on a '
            'market that is, by now, the only buyer of its '
            'own story.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 1970, month: 12, day: 15),
        valueAfterCents: 150000,
        note:
            'The break took the class first and hardest: '
            'the retained allotment has fallen through its '
            'offering price to a fraction, standing below '
            'cost at the era\u2019s end and dormant '
            'thereafter.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E4-13 — a utility new-money bond, the paperwork summer
  // (1968) (the specific issue CONSTRUCTION; the outcome
  // DOCUMENTED by class).
  // ------------------------------------------------------------
  VentureRecord(
    id: 'utility-new-money-bond-1968',
    catalogRef: 'E4-13',
    name: 'A Utility New-Money Bond',
    instrumentLine:
        'New-Money Bonds of an Operating Utility',
    offerDate: GameDate(year: 1968, month: 1, day: 1),
    closingDate: GameDate(year: 1968, month: 6, day: 15),
    allottedCents: 500000,
    offerCopy:
        'A new-money bond issue of an operating '
        'utility, of the calendar in which two thousand '
        'four hundred and seventy-three registration '
        'statements are filed in the fiscal year and the '
        'market\u2019s machinery is closing on Wednesdays to '
        'clear its own paper. Utility new money in 1968 '
        'reads as it did in 1963 — the growth story a '
        'conservative house can buy without apology; the '
        'era has changed around it at full speed, and the '
        'circular has not.',
    citation:
        'Securities and Exchange Commission, Dec '
        '1968 (Cohen) \u00b7 Moody\u2019s Manual, 1969',
    offerStanding: 'Construction',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 1968, month: 6, day: 15),
        valueAfterCents: 500000,
        feeCents: 10000,
        note:
            'The utility books closed, and the fees '
            'landed.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1968, month: 12, day: 15),
        valueAfterCents: 500000,
        note:
            'The Wednesday closings: the desk\u2019s '
            'certificates for every line of its book move by '
            'hand through a market shut one day a week '
            'against its own backlog — the era\u2019s texture '
            'falling on the sound paper exactly as it fell '
            'on the promotions. Coupons paid at every date; '
            'the bonds stand at par.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 1974, month: 12, day: 15),
        valueAfterCents: 500000,
        note: 'Whole at par at the era\u2019s end.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E4-14 — a conglomerate convertible debenture (1969)
  // (the specific issue CONSTRUCTION; the outcome DOCUMENTED
  // in its class).
  // ------------------------------------------------------------
  VentureRecord(
    id: 'conglomerate-convertible-1969',
    catalogRef: 'E4-14',
    name: 'A Conglomerate Convertible Debenture',
    instrumentLine:
        'Subordinated Convertible Debentures of '
        'a Mid-Rank Acquiring Company',
    offerDate: GameDate(year: 1969, month: 1, day: 1),
    closingDate: GameDate(year: 1969, month: 6, day: 15),
    allottedCents: 500000,
    offerCopy:
        'A subordinated convertible debenture of a '
        'mid-rank acquiring company — the class\u2019s own '
        'paper, sold into the class\u2019s own fall: a coupon '
        'below the issuer\u2019s straight-debt cost, a '
        'conversion premium stated against a share price '
        'already halved from its 1967\u20131968 high, and an '
        'indenture behind a bank line and senior notes. A '
        'house that reads the debenture as a bond on the '
        'subsidiaries, rather than as a cheap share, reads '
        'it as the record will resolve it.',
    citation:
        'Moody\u2019s Manual, 1970 \u00b7 Commercial '
        'and Financial Chronicle, 1969',
    offerStanding: 'Construction',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 1969, month: 6, day: 15),
        valueAfterCents: 500000,
        feeCents: 10000,
        note:
            'The debenture books closed, and the fees '
            'landed.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1970, month: 12, day: 15),
        valueAfterCents: 400000,
        note:
            'The conversion value gone with the shares: '
            'the paper is marked to its bond floor, the '
            'desk\u2019s retained debenture carried below par '
            'through the trough.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1974, month: 6, day: 15),
        valueAfterCents: 475000,
        note:
            'The issuer pays its coupons from operating '
            'earnings, and the paper recovers toward par as '
            'the era\u2019s surviving acquirers become '
            'operating companies again.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 1974, month: 12, day: 15),
        valueAfterCents: 490000,
        note:
            'The holder whole in income and near whole '
            'in principal at the era\u2019s end, the '
            'conversion right worthless — the seniority '
            'lesson in the class\u2019s own paper: in a '
            'promotion, the desk\u2019s place in the capital '
            'structure was worth more than the desk\u2019s '
            'opinion of the promotion.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E4-15 — a Penn Central financing participation (1969)
  // (the desk's ticket CONSTRUCTION; the outcome DOCUMENTED
  // entire).
  // ------------------------------------------------------------
  VentureRecord(
    id: 'penn-central-financing-1969',
    catalogRef: 'E4-15',
    name: 'A Penn Central Financing Participation',
    instrumentLine:
        'Participation in a Financing of the '
        'Penn Central Transportation Company',
    offerDate: GameDate(year: 1969, month: 1, day: 1),
    closingDate: GameDate(year: 1969, month: 6, day: 15),
    allottedCents: 500000,
    offerCopy:
        'A participation in a financing of the Penn '
        'Central Transportation Company — formed February '
        '1, 1968 by the merger of the Pennsylvania and the '
        'New York Central, the nation\u2019s largest '
        'railroad and its sixth-largest corporation: in '
        '1969 the bluest of blue chips, a name under which '
        'this desk\u2019s predecessors sold bonds for a '
        'century. The skepticism is in the same record: the '
        'merger joined two declining roads, the holding '
        'company is spending the credit on diversification, '
        'and the short-term market is carrying a railroad. '
        'A house that reads the maturity schedule rather '
        'than the name has the record\u2019s question entire.',
    citation:
        'Goldman, Sachs and Company (house history: '
        'Penn Central), 1970 \u00b7 Sobel, The Fallen '
        'Colossus, 1977',
    offerStanding: 'Construction',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 1969, month: 6, day: 15),
        valueAfterCents: 500000,
        feeCents: 10000,
        note:
            'The financing closed, and the fees landed.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1969, month: 12, day: 15),
        valueAfterCents: 450000,
        note:
            'The merged road\u2019s reported course: the '
            'merger\u2019s promised savings unarriving, the '
            'passenger losses continuing, the holding '
            'company\u2019s diversification proceeding on the '
            'railroad\u2019s credit — a company borrowing '
            'short against assets it cannot sell.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1970, month: 6, day: 21),
        valueAfterCents: 150000,
        note:
            'The filing this day, under Section 77: the '
            'largest corporate failure in American history '
            'to this date, more than eighty million dollars '
            'of commercial paper in default, and the '
            'market\u2019s discovery, in a weekend, that the '
            'sixth-largest corporation in the country had '
            'been a liquidity structure. The Federal Reserve '
            'answers through the discount window.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 1974, month: 12, day: 15),
        valueAfterCents: 125000,
        note:
            'The retained participation stands in the '
            'reorganization as a creditor\u2019s claim at a '
            'fraction of its face, the road running under '
            'trustees into the government\u2019s eventual '
            'settlement of the Northeast railroads, which '
            'stands in Era 5\u2019s book.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E4-16 — a hot issue of 1969, the crop's second year (the
  // specific issuer CONSTRUCTION; the outcome DOCUMENTED in
  // its class and its proportions).
  // ------------------------------------------------------------
  VentureRecord(
    id: 'hot-issue-1969',
    catalogRef: 'E4-16',
    name: 'A Hot Issue of 1969',
    instrumentLine:
        'First Public Offering of a Small '
        'Unseasoned Company',
    offerDate: GameDate(year: 1969, month: 1, day: 1),
    closingDate: GameDate(year: 1969, month: 6, day: 15),
    allottedCents: 500000,
    offerCopy:
        'A first public offering of a small, '
        'unseasoned company of the fiscal 1968\u20131969 '
        'crop\u2019s second year — the same documented '
        'population as the peak crop, two thousand one '
        'hundred and seventy-one issues across the two '
        'fiscal years — sold now into a market already '
        'falling, its first-day premium the last of the '
        'crop\u2019s certainties. By 1969 the contemporary '
        'view has itself split: the Commission publicly '
        'concerned, the speculative public still '
        'subscribing, and the careful houses withdrawing '
        'from the calendar.',
    citation:
        'Journal of Financial and Quantitative '
        'Analysis (unseasoned issues study), 1968\u20131969 '
        '\u00b7 Securities and Exchange Commission (hot '
        'issues investigation), 1972',
    offerStanding: 'Construction',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 1969, month: 6, day: 15),
        valueAfterCents: 500000,
        feeCents: 15000,
        note:
            'The offering closed, and the selling '
            'concession landed.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1969, month: 12, day: 15),
        valueAfterCents: 400000,
        note:
            'The premium narrowing as the calendar '
            'thins: the retained allotment is marked down '
            'through the autumn.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 1970, month: 12, day: 15),
        valueAfterCents: 100000,
        note:
            'The break: the allotment is carried to a '
            'fraction, the issuer\u2019s name dormant or '
            'delisted by the era\u2019s middle years.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E4-17 — an offering that never closed (1970) (the
  // specific issuer CONSTRUCTION; the outcome DOCUMENTED in
  // its class): the catalog's never-closed record of this
  // era, standing on E2-20's mechanism entire — no fees, the
  // commitment released whole.
  // ------------------------------------------------------------
  VentureRecord(
    id: 'offering-never-closed-1970',
    catalogRef: 'E4-17',
    name: 'An Offering That Never Closed',
    instrumentLine:
        'Shares of a Mid-Sized Industrial '
        'Company, Registered and Withdrawn',
    offerDate: GameDate(year: 1970, month: 3, day: 1),
    closingDate: GameDate(year: 1970, month: 6, day: 15),
    allottedCents: 500000,
    offerCopy:
        'A registration filed and priced in the '
        'spring of 1970 for a mid-sized industrial issuer '
        'of the kind the 1968 calendar would have absorbed '
        'in a week. In the spring the postponements read, '
        'week by week, as weather; by the autumn they will '
        'read as climate.',
    citation:
        'Ibbotson, Sindelar, and Ritter, Journal of '
        'Applied Corporate Finance, 1988 \u00b7 Securities '
        'and Exchange Commission, 1970',
    offerStanding: 'Construction',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1970, month: 6, day: 15),
        valueAfterCents: 500000,
        note:
            'Postponed, and postponed again, as the '
            'market fell through May: the sale has not '
            'occurred, and no fees stand earned.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 1970, month: 6, day: 15),
        valueAfterCents: 500000,
        note:
            'The registration is withdrawn, the Penn '
            'Central filing having closed the calendar to '
            'all but the strongest names: the desk\u2019s '
            'commitment is released whole — nothing lost '
            'and nothing made, the record standing as the '
            'era\u2019s negative space, the year the desk\u2019s '
            'living was not made.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E4-18 — Wal-Mart Stores, Inc. initial public offering
  // (DOCUMENTED in offer and in outcome within the era).
  // ------------------------------------------------------------
  VentureRecord(
    id: 'wal-mart-offering-1970',
    catalogRef: 'E4-18',
    name: 'Wal-Mart Stores, Inc.',
    instrumentLine:
        '300,000 Shares of Common Stock at '
        '\$16.50 a Share',
    offerDate: GameDate(year: 1970, month: 10, day: 1),
    closingDate: GameDate(year: 1970, month: 10, day: 1),
    allottedCents: 500000,
    offerCopy:
        'Sam Walton\u2019s discount chain, of '
        'Bentonville, Arkansas — grown from a single '
        'five-and-ten of 1945 and a first Wal-Mart store of '
        '1962 — offers three hundred thousand shares at '
        'sixteen dollars and a half, net proceeds about '
        'three million dollars, through Stephens Inc. of '
        'Little Rock and White, Weld and Company of New '
        'York, leading a group of forty-four investment '
        'firms, this house one among them. The offering was '
        'planned for May and was delayed by the spring\u2019s '
        'break: in October 1970 Wal-Mart reads as a regional '
        'discount chain of some dozens of stores in five '
        'states, offered to a market that has just buried '
        'the glamour names. The verifiable assets are the '
        'stores\u2019 turnover and a founder who counts his '
        'costs in public.',
    citation:
        'Wal-Mart Stores, Inc. (stock split and '
        'offering history), 1970 \u00b7 The Wall Street '
        'Journal, 1970',
    offerStanding: 'Documented',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 1970, month: 10, day: 1),
        valueAfterCents: 500000,
        feeCents: 15000,
        note:
            'The offering closed, and the selling '
            'concession landed.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1971, month: 12, day: 15),
        valueAfterCents: 525000,
        note:
            'The shares are carried through the '
            'market\u2019s flat aftermath at modest marks: '
            'nothing in the record of these years '
            'distinguishes the holding from any small '
            'regional growth name.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1972, month: 8, day: 25),
        valueAfterCents: 550000,
        note:
            'The shares are listed on the New York '
            'Stock Exchange this day.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1974, month: 3, day: 15),
        valueAfterCents: 575000,
        note: 'The first dividend is declared this month.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 1974, month: 12, day: 15),
        valueAfterCents: 600000,
        note:
            'The holding stands whole and above cost at '
            'the era\u2019s end — a sound small company '
            'compounding through the era\u2019s worst market.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E4-19 — a utility new-money bond (1970) (the specific
  // issue CONSTRUCTION; the outcome DOCUMENTED by class).
  // ------------------------------------------------------------
  VentureRecord(
    id: 'utility-new-money-bond-1970',
    catalogRef: 'E4-19',
    name: 'A Utility New-Money Bond',
    instrumentLine:
        'New-Money Bonds of an Operating Utility',
    offerDate: GameDate(year: 1970, month: 1, day: 1),
    closingDate: GameDate(year: 1970, month: 6, day: 15),
    allottedCents: 500000,
    offerCopy:
        'A new-money bond issue of an operating '
        'utility, of the shrunken calendar of the collapse '
        'year — the paper that still sold when almost '
        'nothing else did, sold to the era\u2019s frightened '
        'bid at the era\u2019s new yields. Utility new money '
        'in 1970 reads as refuge, and is bought as refuge '
        'by a market that has learned the price of '
        'excitement.',
    citation:
        'Moody\u2019s Manual, 1971 \u00b7 Commercial '
        'and Financial Chronicle, 1970',
    offerStanding: 'Construction',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 1970, month: 6, day: 15),
        valueAfterCents: 500000,
        feeCents: 10000,
        note:
            'The utility books closed, and the fees '
            'landed.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1974, month: 5, day: 15),
        valueAfterCents: 450000,
        note:
            'The Consolidated Edison omission\u2019s '
            'weeks: the class\u2019s marks have fallen, this '
            'issuer\u2019s service beneath them uninterrupted, '
            'its coupons paid at every date through the '
            'era\u2019s second fall.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 1974, month: 12, day: 15),
        valueAfterCents: 500000,
        note: 'Whole at par at the era\u2019s end.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E4-20 — the Lockheed guaranteed credit, the rescue of
  // 1971 (the desk's participation a CONSTRUCTION of form,
  // T-3; the event and the outcome DOCUMENTED entire).
  // ------------------------------------------------------------
  VentureRecord(
    id: 'lockheed-guaranteed-credit-1971',
    catalogRef: 'E4-20',
    name: 'The Lockheed Guaranteed Credit',
    instrumentLine:
        'Participation in the Bank Credit Under '
        'the Emergency Loan Guarantee Act',
    offerDate: GameDate(year: 1971, month: 8, day: 9),
    closingDate: GameDate(year: 1971, month: 9, day: 15),
    allottedCents: 500000,
    roleConferred:
        'Participant — Participation in the '
        'Guaranteed Bank Credit',
    offerCopy:
        'Lockheed\u2019s financing is a bank credit '
        'under federal guarantee, not a syndicate circular, '
        'and the desk\u2019s line is a participation in that '
        'credit of the kind a house of this size takes '
        'through its bank: the Emergency Loan Guarantee Act, '
        'signed this day, stands a federal guarantee of up '
        'to two hundred and fifty million dollars of private '
        'bank loans behind the country\u2019s largest defence '
        'contractor, after the era\u2019s closest '
        'congressional debate on a corporate rescue. A '
        'careful house can verify the statute and the '
        'guarantee; what it cannot verify is the '
        'policy\u2019s future, which is the credit\u2019s real '
        'foundation.',
    citation:
        'Emergency Loan Guarantee Act, Public Law '
        '92-70, Aug 1971 \u00b7 General Accounting Office, '
        'Report B-169300, 1972',
    offerStanding: 'Construction',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 1971, month: 9, day: 15),
        valueAfterCents: 500000,
        feeCents: 10000,
        note:
            'The participation was taken, and the '
            'participation fee landed: the credit agreement '
            'stands dated August 30, and the Guarantee Board '
            'agreed to the guarantee on September 14.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1972, month: 9, day: 30),
        valueAfterCents: 500000,
        note:
            'A hundred and thirty million dollars '
            'stands borrowed under the guarantee this day, '
            'on the General Accounting Office\u2019s report — '
            'the rescue drawn, not merely authorized.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1974, month: 6, day: 15),
        valueAfterCents: 500000,
        note:
            'The credit performs; the authorized ceiling '
            'steps down on the statute\u2019s own schedule '
            'toward seventy million at the end of 1974.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 1974, month: 12, day: 15),
        valueAfterCents: 500000,
        note:
            'The participation stands whole, serviced '
            'under the guarantee, the borrower a going '
            'concern at the era\u2019s end.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E4-21 — Intel Corporation initial public offering
  // (DOCUMENTED in offer and in its events; its era-end mark
  // unverified in the research, U-7, and the retained
  // arithmetic TUNING in the Era 3 T-6 manner).
  // ------------------------------------------------------------
  VentureRecord(
    id: 'intel-offering-1971',
    catalogRef: 'E4-21',
    name: 'Intel Corporation',
    instrumentLine:
        'Initial Public Offering at \$23.50 a '
        'Share',
    offerDate: GameDate(year: 1971, month: 10, day: 13),
    closingDate: GameDate(year: 1971, month: 10, day: 13),
    allottedCents: 500000,
    offerCopy:
        'A three-year-old semiconductor house of the '
        'second rank — founded in 1968 by Robert Noyce and '
        'Gordon Moore from Fairchild Semiconductor — offers '
        'its shares to the public for the first time at '
        'twenty-three dollars and a half, raising about six '
        'and eight-tenths million dollars, among the first '
        'companies listed on the new NASDAQ system of this '
        'year. The verifiable assets are the founders\u2019 '
        'records and the 1103 memory chip\u2019s adoption.',
    citation:
        'Intel Corporation (investor record: the '
        '1971 offering), 1971 \u00b7 Intel Corporation '
        '(company history), 1968\u20131974',
    offerStanding: 'Documented',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 1971, month: 10, day: 13),
        valueAfterCents: 500000,
        feeCents: 15000,
        note:
            'The offering closed, and the selling '
            'concession landed; the company\u2019s first '
            'profit, about a million dollars, stands in its '
            '1971 record, its revenues of nine and '
            'four-tenths million doubling the year before.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1971, month: 11, day: 15),
        valueAfterCents: 500000,
        note:
            'The 4004 microprocessor is introduced this '
            'month — a calculator contract\u2019s by-product, '
            'and read as one; the stage states the event '
            'without importing its future into 1971\u2019s '
            'price.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1974, month: 6, day: 15),
        valueAfterCents: 400000,
        note:
            'The bear market in the technology names: '
            'the retained allotment is carried through it on '
            'a company whose business the record shows '
            'growing through it — the 8008 followed the 4004 '
            'in April 1972.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 1974, month: 12, day: 15),
        valueAfterCents: 425000,
        note:
            'The retained stake stands below cost at the '
            'era\u2019s end, the concession banked at closing '
            '— the era\u2019s forward lesson in its smallest '
            'form: the most consequential offering in this '
            'book raised six and eight-tenths million '
            'dollars, and no circular in the era said so.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E4-22 — a mortgage real estate investment trust
  // participation (1972) (the specific trust CONSTRUCTION;
  // the outcome DOCUMENTED in its class and its proportions
  // entire; the closing construction TUNING, T-2).
  // ------------------------------------------------------------
  VentureRecord(
    id: 'mortgage-reit-1972',
    catalogRef: 'E4-22',
    name: 'A Mortgage Real Estate Investment Trust',
    instrumentLine:
        'Shares of a Bank-Sponsored Mortgage '
        'Real Estate Investment Trust, Sold Through Dealers',
    offerDate: GameDate(year: 1972, month: 1, day: 1),
    closingDate: GameDate(year: 1972, month: 6, day: 15),
    allottedCents: 500000,
    roleConferred: 'Dealer in a Continuing Distribution',
    offerCopy:
        'A participation in the shares of a mortgage '
        'real estate investment trust of the bank-sponsored '
        'form — the era\u2019s fastest-growing security '
        'class, its assets risen from about a billion '
        'dollars in 1969 toward twenty billion — lending '
        'short-term construction and development money at '
        'the era\u2019s highest yields, its borrowings short '
        'and its loans shorter in name than in fact. The '
        'trust shares are sold through dealers in a '
        'distribution of the fund form, and the closing '
        'named here is the desk\u2019s initial allotment. The '
        'skepticism is in the same record: the structure\u2019s '
        'soundness requires building never to stop.',
    citation:
        'American Institute for Economic Research, '
        'Research Reports, Sep 1974 \u00b7 Commercial and '
        'Financial Chronicle, 1972',
    offerStanding: 'Construction',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 1972, month: 6, day: 15),
        valueAfterCents: 500000,
        feeCents: 10000,
        note:
            'The dealer concession landed from the '
            'initial allotment.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1973, month: 6, day: 15),
        valueAfterCents: 550000,
        note:
            'The distributions paid at their advertised '
            'rates: the retained allotment stands at a '
            'premium on the class\u2019s growth figures.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1973, month: 12, day: 15),
        valueAfterCents: 250000,
        note:
            'The Kassuba Realty failure this month — '
            'owing about a hundred and ten million dollars '
            'to twelve real estate investment trusts — and '
            'the class\u2019s marks are breaking.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 1974, month: 12, day: 15),
        valueAfterCents: 125000,
        note:
            'The retained allotment stands at a fraction '
            'of cost at the era\u2019s end, the trust\u2019s '
            'development loans in workout, its short '
            'borrowings renewed at the banks\u2019 pleasure — '
            'the era\u2019s income lesson entire: the yield '
            'was the risk, stated as a rate.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E4-23 — a hot issue of the revival (1972) (the specific
  // issuer CONSTRUCTION; the outcome DOCUMENTED in its
  // class).
  // ------------------------------------------------------------
  VentureRecord(
    id: 'hot-issue-revival-1972',
    catalogRef: 'E4-23',
    name: 'A Hot Issue of the Revival',
    instrumentLine:
        'First Public Offering of a Small '
        'Unseasoned Company',
    offerDate: GameDate(year: 1972, month: 1, day: 1),
    closingDate: GameDate(year: 1972, month: 6, day: 15),
    allottedCents: 500000,
    offerCopy:
        'A first public offering of a small, '
        'unseasoned company of the revival crop — five '
        'hundred and sixty-two offerings in 1972 against '
        'three hundred and ninety-one in 1971 — sold into a '
        'market that has relearned appetite and not yet '
        'relearned fear. In 1972 the new-issue trade reads '
        'as convalescence: smaller deals, real companies, '
        'prices a house can argue for.',
    citation:
        'Ibbotson, Sindelar, and Ritter, Journal of '
        'Applied Corporate Finance, 1988 \u00b7 The Wall '
        'Street Journal, 1972',
    offerStanding: 'Construction',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 1972, month: 6, day: 15),
        valueAfterCents: 500000,
        feeCents: 15000,
        note:
            'The offering closed, and the selling '
            'concession landed.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1972, month: 11, day: 15),
        valueAfterCents: 600000,
        note:
            'The premium taken: the retained allotment '
            'stands above cost at the Industrial Average\u2019s '
            'November crossing above one thousand, the '
            'first in the era.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 1974, month: 12, day: 15),
        valueAfterCents: 400000,
        note:
            'The second fall: the retained allotment is '
            'carried below cost at the era\u2019s end, the '
            'issuer a going concern of the diminished kind '
            'the revival produced — the concession banked, '
            'the stake under water, the company alive.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E4-24 — a Consolidated Edison bond participation, the
  // 1973 financing and the omitted dividend (the desk's
  // ticket CONSTRUCTION; the outcome DOCUMENTED entire).
  // ------------------------------------------------------------
  VentureRecord(
    id: 'consolidated-edison-bond-1973',
    catalogRef: 'E4-24',
    name: 'A Consolidated Edison Bond Participation',
    instrumentLine:
        'Participation in a Bond Financing of '
        'the Consolidated Edison Company of New York',
    offerDate: GameDate(year: 1973, month: 1, day: 1),
    closingDate: GameDate(year: 1973, month: 6, day: 15),
    allottedCents: 500000,
    offerCopy:
        'A participation in a bond financing of the '
        'Consolidated Edison Company of New York — the '
        'largest utility in the country financing the '
        'largest construction programme in its history, '
        'against rising fuel costs. The skepticism is in '
        'the same record: the company\u2019s rates lag its '
        'costs by regulatory design, its fuel is oil — some '
        'eighty-five percent of its generating capacity — '
        'and its construction is nuclear in the year the '
        'country\u2019s temper on both is turning.',
    citation:
        'Federal Reserve Bank of San Francisco, '
        'Economic Letter, May 1974 \u00b7 Brimmer (Federal '
        'Reserve remarks), May 1974 \u00b7 Consolidated '
        'Edison Company (case record), 1974',
    offerStanding: 'Construction',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 1973, month: 6, day: 15),
        valueAfterCents: 500000,
        feeCents: 10000,
        note:
            'The financing closed, and the fees landed.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1973, month: 10, day: 15),
        valueAfterCents: 475000,
        note:
            'The embargo: the company\u2019s fuel bill '
            'doubles against a rate structure the regulators '
            'will not move at the same speed.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1974, month: 4, day: 23),
        valueAfterCents: 400000,
        note:
            'The quarterly dividend is omitted this day '
            '— the first omission since 1885 — and the '
            'company\u2019s bonds are cut from BBB to BB the '
            'same day, below investment grade; utility share '
            'prices fall fifteen percent and more in the '
            'weeks following. The desk\u2019s bonds are marked '
            'with the class\u2019s fallen paper.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1974, month: 6, day: 15),
        valueAfterCents: 425000,
        note:
            'The state\u2019s purchase of two unfinished '
            'generating plants for six hundred and twelve '
            'million dollars stands in the record as the '
            'resolution\u2019s form; the company\u2019s service '
            'to its bondholders continues beneath the marks.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 1974, month: 12, day: 15),
        valueAfterCents: 500000,
        note:
            'The holder whole in principal standing and '
            'in the company\u2019s continued service at the '
            'era\u2019s end: the wound was to the equity and '
            'to the marks, and the bondholder\u2019s injury '
            'was price, not payment.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E4-25 — an equipment trust participation, the era's last
  // sound paper (1974) (the specific trust CONSTRUCTION; the
  // outcome DOCUMENTED by class).
  // ------------------------------------------------------------
  VentureRecord(
    id: 'equipment-trust-1974',
    catalogRef: 'E4-25',
    name: 'An Equipment Trust Participation',
    instrumentLine:
        'Equipment Trust Certificates of a '
        'First-Class Railroad, Against New Freight Equipment',
    offerDate: GameDate(year: 1974, month: 1, day: 1),
    closingDate: GameDate(year: 1974, month: 6, day: 15),
    allottedCents: 500000,
    offerCopy:
        'Equipment trust certificates of a '
        'first-class railroad under the Philadelphia plan, '
        'against new freight equipment — the desk\u2019s '
        'oldest line, sold in the era\u2019s worst year at '
        'the era\u2019s highest yields on the class, into a '
        'calendar of a hundred and five offerings\u2019 '
        'scarcity in which sound secured paper is nearly '
        'the only paper a small house is offered. In 1974 '
        'the equipment certificate reads as it did in 1932 '
        'and in 1950: the paper a house buys when it has '
        'stopped believing circulars.',
    citation:
        'Moody\u2019s Manual, 1975 \u00b7 Commercial '
        'and Financial Chronicle, 1974',
    offerStanding: 'Construction',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 1974, month: 6, day: 15),
        valueAfterCents: 500000,
        feeCents: 10000,
        note:
            'The equipment trust closed, and the fees '
            'landed; the serials stand paid from the closing.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 1974, month: 12, day: 31),
        valueAfterCents: 500000,
        note:
            'The serials retiring on schedule at par, '
            'the era closing as Era 3 closed and Era 1 '
            'opened — on the desk\u2019s oldest lesson, in '
            'the year the lesson was worth most: the '
            'collateral was the security, the serials were '
            'the schedule, and neither had ever required the '
            'market to agree.',
      ),
    ],
  ),
];

/// The Era 5 venture catalog (ERA5-VENTURE-CATALOG-2026-
/// 12-14-v1): the era's twenty-seven offerings of 1975 to
/// 1987, in the order the circulars reach the desk, standing
/// in four bands on the catalog's own section groupings —
/// 1975–1979, the famine and the rescues; 1980–1982, the
/// reopening, and the new wrecks; 1983–1984, the bull
/// market, the shelf, and the breakup; 1985–1987, the
/// takeover decade's paper, and the last year. The mix
/// stands as the research counts it (section 6): twelve
/// whole, six mixed, eight fallen, and one that never
/// closes. The two carried records stand in Part II of the
/// research: the German municipal loan (E1-06) takes NO
/// stage in this era (see the note after this list), and
/// the Young Loan (E1-18) takes its two 1980 stages in its
/// own record — the appended stages stand after this list,
/// in the Part II section, on the Era 4 municipal pattern.
///
/// Sizing (the research's section 3; Decision 75 dated by
/// this book): Ruling R-1's $5,000 standard ticket stands —
/// the catalog's T-1 — on every Fixed Ticket record: all
/// records before 1977, and every initial offering, hot
/// issue, and small syndicate participation through 1987
/// entire (E5-24's prospectus is the book's proof of the
/// negative). Two negotiated doors open beside it, each
/// dated, each documented: Negotiated — High-Yield from
/// 1977 for original-issue high-yield and the takeover
/// paper it financed (E5-05, E5-22, E5-23, E5-25; ranges
/// $5,000–$25,000, the catalog's T-2), and Negotiated —
/// Shelf from March 3, 1982 for shelf-eligible debt and
/// seasoned equity of large issuers (E5-17, E5-19; ranges
/// $5,000–$50,000, the catalog's T-3). The guaranteed
/// credits and the repo lines were never syndicate tickets
/// in any era and carry their true forms (E5-02, E5-03,
/// E5-07, E5-15, E5-20; the catalog's T-4). DATA FORM:
/// allottedCents stands at $5,000 on every record — on the
/// negotiated records that figure is the range's floor, the
/// desk's taken amount being player-sized within the range
/// under Decision 75's offer-range model; the range itself
/// stands in the record's header comment and, on the repo
/// and credit forms, the form stands in the role line, on
/// the E4-20 pattern.
///
/// TUNING REGISTER (the catalog's section 7, carried into
/// the data): fee and concession amounts are the desk
/// build's tuning on the documented anchors, as in the
/// earlier books — two percent on bonds (feeCents 10000 on
/// the $5,000 ticket), three percent on stock underwritings
/// (15000), the bank-credit participation fee at the bond
/// rate on E5-03 and E5-07 (the E4-20 pattern). Figures
/// placed on the anchor pattern where the research leaves
/// the figure open, flagged here as the research flags
/// them: (1) the repo lines' income at opening, E5-15 and
/// E5-20, at 2500 — a half percent on the line, the nearest
/// anchor for short money, the research carrying no repo
/// rate; (2) the when-issued purchase's commission on
/// E5-18 at 5000 — one percent, a purchase being no
/// underwriting, the research carrying no commission
/// figure; (3) the shelf take-down fee on E5-17 and the
/// acquisition-debt fee on E5-19 at the bond anchor, 10000;
/// (4) the high-yield placement fees on E5-05, E5-22,
/// E5-23, and E5-25 at the bond anchor, 10000, computed on
/// the range's $5,000 floor as the data form above states.
/// Stage values on documented paths are computed from the
/// record's own figures where the record gives them
/// (Federal Express's $24 to about $42 in two months;
/// Genentech's $35 to its $71.25 first-day close; Conrail's
/// $28 to $30.75; the Grant receivables' sixteen cents on
/// the dollar standing behind E5-03's final mark); on the
/// remaining paths they are tuning in the Era 3 T-6 manner.
/// Offer and closing dates the research gives only by year
/// stand at the standing construction — the circular on
/// January 1, the books closing June 15 — as in Era 4's
/// book. Era-end final outcomes stand at December 15, 1987,
/// the standing era-end mark convention, except the records
/// whose own dates rule: E5-03 (April 13, 1976), E5-07
/// (August 1983), E5-12 (July 1983), E5-13 (May 13, 1982),
/// E5-14 (August 26, 1982), E5-15 (May 17, 1982), E5-20
/// (March 4, 1985), E5-21 (July 17, 1986), and E5-27
/// (December 31, 1987, on the research's own dating). The
/// one never-closed record (E5-27) stands on Era 2's E2-20
/// mechanism entire, as E4-17 did: no fees stage, the
/// commitment released whole — nothing lost and nothing
/// made.
const List<VentureRecord> kEra5VentureCatalog = <VentureRecord>[
  // ------------------------------------------------------------
  // E5-01 — a utility new-money bond (1975) (the specific
  // issue CONSTRUCTION; the outcome DOCUMENTED by class).
  // Fixed Ticket (T-1).
  // ------------------------------------------------------------
  VentureRecord(
    id: 'utility-new-money-bond-1975',
    catalogRef: 'E5-01',
    name: 'A Utility New-Money Bond',
    instrumentLine:
        'New-Money First Mortgage Bonds of an '
        'Operating Electric Utility',
    offerDate: GameDate(year: 1975, month: 1, day: 1),
    closingDate: GameDate(year: 1975, month: 6, day: 15),
    allottedCents: 500000,
    offerCopy:
        'A new-money first mortgage issue of an '
        'operating electric utility, of a calendar in '
        'which twelve operating-company offerings of '
        'every kind will be made this year if the present '
        'pace holds — the paper that still sells when '
        'almost nothing else does, at the era\u2019s new '
        'yields. Load growth, subdivision construction, a '
        'rate base expanding under both: utility new money '
        'in 1975 reads as refuge at a price, and the price '
        'is the point.',
    citation:
        'Ritter (IPO statistics), 2017 \u00b7 '
        'Moody\u2019s Manual, 1976',
    offerStanding: 'Construction',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 1975, month: 6, day: 15),
        valueAfterCents: 500000,
        feeCents: 10000,
        note:
            'The utility books closed, and the fees '
            'landed.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1982, month: 12, day: 15),
        valueAfterCents: 400000,
        note:
            'The rate shock\u2019s years: the marks have '
            'fallen with every long bond in the country, '
            'the coupons paid beneath them at every date.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 1987, month: 12, day: 15),
        valueAfterCents: 500000,
        note:
            'Performing at par at the era\u2019s end: the '
            'desk\u2019s steadiest line opens its fifth era '
            'as it opened its fourth.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E5-02 — Municipal Assistance Corporation bonds, the New
  // York City rescue (July 1975) (DOCUMENTED in offer and
  // in outcome within the era; the desk's line a small
  // participation in the public portion, its allotment date
  // the desk build's bookkeeping, T-4). Fixed Ticket (T-1).
  // ------------------------------------------------------------
  VentureRecord(
    id: 'municipal-assistance-corporation-1975',
    catalogRef: 'E5-02',
    name: 'Municipal Assistance Corporation',
    instrumentLine:
        'Bonds of the Municipal Assistance '
        'Corporation for the City of New York',
    offerDate: GameDate(year: 1975, month: 7, day: 1),
    closingDate: GameDate(year: 1975, month: 7, day: 15),
    allottedCents: 500000,
    roleConferred:
        'Participant — Participation in the '
        'Public Portion',
    offerCopy:
        'The Municipal Assistance Corporation for the '
        'City of New York, created by the State on the '
        'tenth of June and authorized to issue up to three '
        'billion dollars of its bonds, makes its first '
        'financings, the largest a billion dollars — the '
        'largest tax-exempt issue yet made — at tax-exempt '
        'rates above nine percent, its debt service '
        'secured by the city\u2019s sales and stock-transfer '
        'taxes segregated by statute. Two-thirds of the '
        'issue is placed privately with banks and '
        'insurance companies, because the public market '
        'would not take the whole; the desk\u2019s line is a '
        'small participation in the public portion. A '
        'careful house can verify the statute and the '
        'segregated taxes. The city\u2019s habits it can '
        'only read.',
    citation:
        'Joint Economic Committee (New York '
        'City\u2019s Financial Crisis), Nov 1975 \u00b7 '
        'Gerald R. Ford Presidential Library (Seidman '
        'Files), Aug 1975',
    offerStanding: 'Documented',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 1975, month: 7, day: 15),
        valueAfterCents: 500000,
        feeCents: 10000,
        note:
            'The desk\u2019s allotment in the public '
            'portion was taken, and the fees landed.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1975, month: 10, day: 17),
        valueAfterCents: 450000,
        note:
            'The city\u2019s default day that was not: a '
            'bankruptcy statement drafted and signed by the '
            'Mayor and never issued, the teachers\u2019 '
            'union pension fund purchasing a hundred and '
            'fifty million of MAC bonds this evening. The '
            'paper is marked as the paper of a city that '
            'nearly defaulted; the coupons are paid beneath '
            'the marks.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 1987, month: 12, day: 15),
        valueAfterCents: 500000,
        note:
            'The holding stands whole, serviced at every '
            'date: in 1975 a state built a corporation to '
            'borrow in a city\u2019s name, and the desk\u2019s '
            'whole outcome was bought with a statute and a '
            'sales tax.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E5-03 — a W. T. Grant Company financing participation,
  // the 1975 extension (DOCUMENTED in its instruments and
  // dates, and in outcome entire; the desk's line by the
  // bank-credit form, T-4). Fixed Ticket (T-1).
  // ------------------------------------------------------------
  VentureRecord(
    id: 'wt-grant-financing-1975',
    catalogRef: 'E5-03',
    name: 'W. T. Grant Company',
    instrumentLine:
        'Participation in the Bank Financing — '
        'the Loan Extension of 1975',
    offerDate: GameDate(year: 1975, month: 6, day: 2),
    closingDate: GameDate(year: 1975, month: 9, day: 15),
    allottedCents: 500000,
    roleConferred:
        'Participant — Participation in the '
        'Bank Credit',
    offerCopy:
        'A participation in the bank financing of the '
        'W. T. Grant Company — some ten hundred and '
        'seventy stores, a dividend paid since 1906, a '
        'name on every main street — in the refinancing '
        'structured by Morgan Guaranty: a hundred-million-'
        'dollar five-year term loan of 1973, carried into '
        'a Loan Extension Agreement executed the second of '
        'June and an amended agreement of the sixth of '
        'August, effective the fifteenth of September. A '
        'troubled but venerable retailer, refinancing with '
        'the country\u2019s leading bank: in the summer of '
        '1975 the name and the bank\u2019s name argue for '
        'the extension.',
    citation:
        'In re W. T. Grant Co., 699 F.2d 599 (2d '
        'Cir. 1983) \u00b7 Largay and Stickney, Financial '
        'Analysts Journal, 1980',
    offerStanding: 'Documented',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 1975, month: 9, day: 15),
        valueAfterCents: 500000,
        feeCents: 10000,
        note:
            'The extension took effect this day, and the '
            'participation fee landed.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1975, month: 10, day: 2),
        valueAfterCents: 250000,
        note:
            'The Chapter XI petition, seventeen days '
            'after the extension took effect: the '
            'second-largest bankruptcy in the country\u2019s '
            'history to this date.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 1976, month: 4, day: 13),
        valueAfterCents: 80000,
        note:
            'The company is adjudged bankrupt and '
            'liquidated entire, the retained participation '
            'standing as a creditor\u2019s claim in the '
            'largest retail liquidation yet administered: '
            'the two hundred and seventy-six million of '
            'customer receivables the credit policy '
            'manufactured are sold for forty-four million — '
            'sixteen cents on the dollar.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E5-04 — an equipment trust participation (1977) (the
  // specific trust CONSTRUCTION; the outcome DOCUMENTED by
  // class). Fixed Ticket (T-1).
  // ------------------------------------------------------------
  VentureRecord(
    id: 'equipment-trust-1977',
    catalogRef: 'E5-04',
    name: 'An Equipment Trust Participation',
    instrumentLine:
        'Equipment Trust Certificates of a '
        'First-Class Railroad, Against Diesel Locomotives '
        'and Freight Cars',
    offerDate: GameDate(year: 1977, month: 1, day: 1),
    closingDate: GameDate(year: 1977, month: 6, day: 15),
    allottedCents: 500000,
    offerCopy:
        'Equipment trust certificates of a first-class '
        'railroad under the Philadelphia plan, against '
        'diesel locomotives and freight cars — the form in '
        'its sixth decade on this desk\u2019s books, sold '
        'in the famine at the famine\u2019s yields. The '
        'trustee holds the equipment, and the road pays '
        'for its equipment or stops running: the paper a '
        'house buys when it has stopped believing '
        'circulars.',
    citation:
        'Moody\u2019s Manual, 1978 \u00b7 Commercial '
        'and Financial Chronicle, 1977',
    offerStanding: 'Construction',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 1977, month: 6, day: 15),
        valueAfterCents: 500000,
        feeCents: 10000,
        note:
            'The equipment trust closed, and the fees '
            'landed.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1982, month: 12, day: 15),
        valueAfterCents: 500000,
        note:
            'Serial principal and dividend warrants paid '
            'at each maturity to this day, through a decade '
            'in which the class\u2019s own road is run by the '
            'government.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 1987, month: 12, day: 15),
        valueAfterCents: 500000,
        note:
            'The serials retired or retiring on schedule '
            'at par at the era\u2019s end.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E5-05 — an original-issue high-yield debenture, the new
  // market (1977) (the desk's specific line CONSTRUCTION on
  // a DOCUMENTED class and its documented first issue; the
  // outcome DOCUMENTED in its class and proportions).
  // Negotiated — High-Yield: Offer Range $5,000–$25,000
  // (T-2); allottedCents carries the range's floor.
  // ------------------------------------------------------------
  VentureRecord(
    id: 'original-issue-high-yield-1977',
    catalogRef: 'E5-05',
    name: 'An Original-Issue High-Yield Debenture',
    instrumentLine:
        'Subordinated Debentures of a Growing '
        'Company, Placed by Negotiation',
    offerDate: GameDate(year: 1977, month: 4, day: 1),
    closingDate: GameDate(year: 1977, month: 4, day: 15),
    allottedCents: 500000,
    roleConferred: 'Participant — Negotiated Placement',
    offerCopy:
        'A participation, by negotiated placement, in an '
        'original-issue high-yield debenture of the '
        'market\u2019s takeoff year. The class\u2019s first '
        'issues of the season — Texas International\u2019s '
        'thirty million of subordinated debentures at '
        'eleven and a half percent among them — are placed '
        'with an institutional network the underwriters '
        'have built, not distributed through a selling '
        'group at a standard ticket, and the desk\u2019s '
        'amount is a negotiated placement within the range '
        'the record names. A generation of growing '
        'companies the banks and the investment-grade '
        'calendar will not finance stands ready to pay '
        'eleven and a half percent for money. To the '
        'standing houses the paper reads as paper that '
        'should not exist; the borrowers stand in the '
        'record beside the skepticism.',
    citation:
        'Financial History (Museum of American '
        'Finance), Summer 2022 \u00b7 Reason, Dec 1988',
    offerStanding: 'Construction',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 1977, month: 4, day: 15),
        valueAfterCents: 500000,
        feeCents: 10000,
        note:
            'The placement was taken, and the placement '
            'fee landed.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1982, month: 12, day: 15),
        valueAfterCents: 400000,
        note:
            'The rate shock: the class\u2019s marks have '
            'fallen with every long instrument, its coupons '
            'paid beneath them.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1985, month: 12, day: 15),
        valueAfterCents: 475000,
        note:
            'The market this paper helped found has become '
            'the takeover decade\u2019s engine, at sizes no '
            'holder of 1977 imagined.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 1987, month: 12, day: 15),
        valueAfterCents: 500000,
        note:
            'The income won at the era\u2019s highest '
            'rates, the retained stake standing whole in '
            'principal on a going issuer, marked through '
            'two storms to get there: a mixed record, and '
            'the record that dates the negotiated door — '
            'from this record forward the catalog carries a '
            'second sizing regime.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E5-06 — Federal Express Corporation initial public
  // offering (April 1978) (DOCUMENTED in offer and in
  // outcome within the era). Fixed Ticket (T-1).
  // ------------------------------------------------------------
  VentureRecord(
    id: 'federal-express-offering-1978',
    catalogRef: 'E5-06',
    name: 'Federal Express Corporation',
    instrumentLine:
        'Initial Public Offering at \$24 a Share',
    offerDate: GameDate(year: 1978, month: 4, day: 12),
    closingDate: GameDate(year: 1978, month: 4, day: 12),
    allottedCents: 500000,
    offerCopy:
        'Frederick W. Smith\u2019s overnight air-express '
        'company, operating since April 1973 out of '
        'Memphis, offers roughly a million shares at '
        'twenty-four dollars, to retire debt and buy the '
        'Boeing 727 freighters the 1977 air-cargo '
        'deregulation has just let it fly. A five-year-old '
        'airline that has lost money in most of its years, '
        'flying packages at night for a premium the Post '
        'Office does not charge — and the verifiable '
        'assets stand in the record beside the skepticism: '
        'the volumes, doubling; the deregulation, enacted; '
        'the 727s, the offering\u2019s stated purpose.',
    citation:
        'Federal Express Corporation (company '
        'history), 1978 \u00b7 Memphis Magazine, Aug 1978',
    offerStanding: 'Documented',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 1978, month: 4, day: 12),
        valueAfterCents: 500000,
        feeCents: 15000,
        note:
            'The offering closed, and the selling '
            'concession landed.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1978, month: 6, day: 15),
        valueAfterCents: 875000,
        note:
            'The shares stand near forty-two dollars '
            'within two months of the offering.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1982, month: 12, day: 15),
        valueAfterCents: 600000,
        note:
            'The recession and the rate shock: the '
            'retained allotment is carried through both on a '
            'business whose volumes the record shows '
            'growing.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 1987, month: 12, day: 15),
        valueAfterCents: 1000000,
        note:
            'The holding stands well above cost at the '
            'era\u2019s end: the famine years\u2019 one '
            'documented great beginning, a company whose '
            'whole asset was a schedule kept.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E5-07 — the Chrysler guaranteed credit, the rescue of
  // 1980 (the desk's participation a CONSTRUCTION of form on
  // the Lockheed pattern, T-4; the Act, its conditions, the
  // drawn sum, and the outcome DOCUMENTED entire).
  // Negotiated — Credit (T-4).
  // ------------------------------------------------------------
  VentureRecord(
    id: 'chrysler-guaranteed-credit-1980',
    catalogRef: 'E5-07',
    name: 'The Chrysler Guaranteed Credit',
    instrumentLine:
        'Participation in the Bank Credit Under '
        'the Chrysler Corporation Loan Guarantee Act',
    offerDate: GameDate(year: 1980, month: 1, day: 7),
    closingDate: GameDate(year: 1980, month: 3, day: 15),
    allottedCents: 500000,
    roleConferred:
        'Participant — Participation in the '
        'Guaranteed Bank Credit',
    offerCopy:
        'Chrysler\u2019s financing is a guaranteed bank '
        'credit, not a syndicate circular, and the '
        'desk\u2019s line is a participation in that credit '
        'of the kind a house of this size takes through '
        'its bank: the Chrysler Corporation Loan '
        'Guarantee Act, signed this day, stands a federal '
        'guarantee of up to fifteen hundred million '
        'dollars of private loans behind the company, '
        'conditioned on some two billion of concessions '
        'from its workers, lenders, suppliers, and '
        'governments, of which twelve hundred million '
        'stands drawn. Too many jobs to fail, too weak to '
        'lend to, in a twenty-one and a half percent '
        'prime-rate world: a careful house can verify the '
        'statute and the conditions. The policy\u2019s '
        'future it cannot.',
    citation:
        'Chrysler Corporation Loan Guarantee Act '
        'of 1979, Public Law 96-185, Jan 1980 \u00b7 '
        'United States Treasury (warrant sale), 1983',
    offerStanding: 'Construction',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 1980, month: 3, day: 15),
        valueAfterCents: 500000,
        feeCents: 10000,
        note:
            'The participation was taken, and the '
            'participation fee landed.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1980, month: 12, day: 15),
        valueAfterCents: 500000,
        note:
            'The borrower has lost a billion seven '
            'hundred and ten million in the year, then the '
            'largest loss an American company had reported: '
            'the rescue drawn at the borrower\u2019s worst '
            'hour, which is what a rescue is. The credit '
            'performs under the guarantee.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1982, month: 12, day: 15),
        valueAfterCents: 500000,
        note: 'The borrower has returned to profit.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 1983, month: 8, day: 15),
        valueAfterCents: 500000,
        note:
            'The guaranteed loans are repaid in full this '
            'month, seven years ahead of schedule, the '
            'participation standing whole: Lockheed\u2019s '
            'guarantors were repaid on schedule, '
            'Chrysler\u2019s early, and the desk\u2019s whole '
            'outcome in both was bought with a statute the '
            'Congress nearly did not pass.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E5-08 — Genentech, Inc. initial public offering
  // (October 1980) (DOCUMENTED in offer and in outcome
  // within the era). Fixed Ticket (T-1).
  // ------------------------------------------------------------
  VentureRecord(
    id: 'genentech-offering-1980',
    catalogRef: 'E5-08',
    name: 'Genentech, Inc.',
    instrumentLine:
        '1,000,000 Shares at \$35 a Share — the '
        'First Biotechnology Offering',
    offerDate: GameDate(year: 1980, month: 10, day: 14),
    closingDate: GameDate(year: 1980, month: 10, day: 14),
    allottedCents: 500000,
    offerCopy:
        'The first biotechnology company, founded in '
        '1976 by Herbert Boyer and Robert Swanson, offers '
        'a million shares at thirty-five dollars through '
        'Hambrecht and Quist. A four-year-old company with '
        'no product, selling the word biotechnology itself '
        '— and the record\u2019s counterweight is checkable '
        'in the journals: the science is published, '
        'peer-reviewed, and already licensed to a great '
        'drug house. A careful house can verify the '
        'molecule. It cannot verify the market for it, '
        'because none exists.',
    citation:
        'Genentech, Inc. (Genentech Goes Public), '
        'Oct 1980 \u00b7 The Wall Street Journal, Oct 1980',
    offerStanding: 'Documented',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 1980, month: 10, day: 14),
        valueAfterCents: 500000,
        feeCents: 15000,
        note:
            'The offering closed, and the selling '
            'concession landed.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1980, month: 10, day: 14),
        valueAfterCents: 1000000,
        note:
            'The first day entire: the shares opened at '
            'seventy-one, reached eighty-eight within the '
            'hour, and closed at seventy-one and a quarter — '
            'the reopening\u2019s signature in a single '
            'session.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1982, month: 10, day: 15),
        valueAfterCents: 750000,
        note:
            'Human insulin, the first product of the '
            'recombinant industry, stands approved, and is '
            'sold by Eli Lilly under license: the venture '
            'the circular sold is, within two years, a '
            'medicine.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 1987, month: 12, day: 15),
        valueAfterCents: 900000,
        note:
            'The holding stands whole and above cost at '
            'the era\u2019s end, marked violently in both '
            'directions through the biotech cycle on a '
            'founding name that kept its science.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E5-09 — Apple Computer, Inc. initial public offering
  // (December 1980) (DOCUMENTED in offer and in outcome
  // within the era). Fixed Ticket (T-1).
  // ------------------------------------------------------------
  VentureRecord(
    id: 'apple-computer-offering-1980',
    catalogRef: 'E5-09',
    name: 'Apple Computer, Inc.',
    instrumentLine:
        '4,600,000 Shares at \$22 a Share',
    offerDate: GameDate(year: 1980, month: 12, day: 12),
    closingDate: GameDate(year: 1980, month: 12, day: 12),
    allottedCents: 500000,
    offerCopy:
        'Apple Computer offers four million six hundred '
        'thousand shares at twenty-two dollars, raising '
        'about a hundred and one million — the largest '
        'initial public offering since the Ford Motor '
        'offering of 1956. A four-year-old maker of '
        'hobbyist machines in a market the great '
        'electronics houses have not yet troubled to '
        'enter, offered at a valuation the standing houses '
        'call rich — and the verifiable assets are the '
        'revenues, doubling yearly in the circular\u2019s '
        'own statements, and a waiting list for the '
        'machines.',
    citation:
        'Computer History Museum (This Day in '
        'History), Dec 1980 \u00b7 The New York Times, Dec '
        '1980',
    offerStanding: 'Documented',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 1980, month: 12, day: 12),
        valueAfterCents: 500000,
        feeCents: 15000,
        note:
            'The offering closed, and the selling '
            'concession landed; the shares closed their '
            'first day at twenty-nine.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1981, month: 5, day: 15),
        valueAfterCents: 600000,
        note:
            'A second offering of two million six hundred '
            'thousand shares is sold out this month.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1984, month: 1, day: 24),
        valueAfterCents: 475000,
        note:
            'The Macintosh is introduced this day, into '
            'the shakeout of the personal-computer names.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1985, month: 12, day: 15),
        valueAfterCents: 400000,
        note:
            'The shakeout\u2019s depth: the retained '
            'allotment is carried through the fall of the '
            'era\u2019s personal-computer promotions, most '
            'of which did not survive it, on a company whose '
            'revenues the record shows surviving it.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 1987, month: 12, day: 15),
        valueAfterCents: 800000,
        note:
            'The holding stands above cost at the '
            'era\u2019s end: the reopening\u2019s second '
            'signature, set beside Genentech\u2019s as the '
            'pair the era is remembered by.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E5-10 — a hot issue of the energy crop (1980) (the
  // specific issuer CONSTRUCTION; the outcome DOCUMENTED in
  // its class and proportions). Fixed Ticket (T-1).
  // ------------------------------------------------------------
  VentureRecord(
    id: 'hot-issue-1980',
    catalogRef: 'E5-10',
    name: 'A Hot Issue of the 1980 Crop',
    instrumentLine:
        'Shares of a Small Oil-and-Gas Company, '
        'First Public Offering',
    offerDate: GameDate(year: 1980, month: 1, day: 1),
    closingDate: GameDate(year: 1980, month: 6, day: 15),
    allottedCents: 500000,
    offerCopy:
        'A first public offering of a small oil-and-gas '
        'company of the 1980 crop — seventy-one '
        'operating-company offerings in the year, the two '
        'enthusiasms of the reopening\u2019s first year '
        'being energy at thirty-five-dollar oil and small '
        'computers. The contemporary view is the commodity '
        'price itself, printed daily.',
    citation:
        'Ritter (IPO statistics), 2017 \u00b7 '
        'Ibbotson, Sindelar, and Ritter, Journal of '
        'Applied Corporate Finance, 1988',
    offerStanding: 'Construction',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 1980, month: 6, day: 15),
        valueAfterCents: 500000,
        feeCents: 15000,
        note:
            'The offering closed, and the selling '
            'concession landed.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1981, month: 6, day: 15),
        valueAfterCents: 650000,
        note: 'The crop\u2019s premium marks.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 1986, month: 12, day: 15),
        valueAfterCents: 100000,
        note:
            'The class\u2019s fall entire: oil\u2019s price '
            'broke from 1981, the drilling collapse '
            'followed, and the retained allotment is carried '
            'to a fraction, the issuer dormant, delisted, or '
            'absorbed.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E5-11 — The Home Depot, Inc. initial public offering
  // (September 1981) (DOCUMENTED in offer and in outcome
  // within the era). Fixed Ticket (T-1).
  // ------------------------------------------------------------
  VentureRecord(
    id: 'home-depot-offering-1981',
    catalogRef: 'E5-11',
    name: 'The Home Depot, Inc.',
    instrumentLine:
        'Initial Public Offering at \$12 a Share',
    offerDate: GameDate(year: 1981, month: 9, day: 22),
    closingDate: GameDate(year: 1981, month: 9, day: 22),
    allottedCents: 500000,
    offerCopy:
        'A warehouse home-improvement retailer of '
        'Atlanta, founded in 1978, its first two stores '
        'opened in June 1979, offers its shares on the '
        'Nasdaq at twelve dollars. The company has bled '
        'money through 1979 and 1980 and posts its first '
        'profit in the offering\u2019s year; two warehouses '
        'selling lumber at margins the trade press calls '
        'unsustainable — and the verifiable asset is the '
        'stores\u2019 turnover, countable in person, in '
        'Atlanta, which is where a careful house counts '
        'it.',
    citation:
        'The Home Depot, Inc. (investor record: '
        'FAQs), 1981 \u00b7 The Home Depot, Inc. (company '
        'timeline), 1981',
    offerStanding: 'Documented',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 1981, month: 9, day: 22),
        valueAfterCents: 500000,
        feeCents: 15000,
        note:
            'The offering closed, and the selling '
            'concession landed.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1982, month: 12, day: 15),
        valueAfterCents: 450000,
        note:
            'The offering taken into the recession\u2019s '
            'teeth: the retained allotment is carried at '
            'modest marks on a two-year-old retailer with a '
            'handful of stores.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1984, month: 4, day: 19),
        valueAfterCents: 650000,
        note:
            'The shares are listed on the New York Stock '
            'Exchange this day.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1986, month: 12, day: 15),
        valueAfterCents: 900000,
        note:
            'The company has reached a billion dollars of '
            'annual sales.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 1987, month: 12, day: 15),
        valueAfterCents: 1100000,
        note:
            'The holding stands well above cost at the '
            'era\u2019s end: a retail system whose unit '
            'economics a careful house could verify from the '
            'parking lot, sold plainly, at twelve dollars, '
            'to a market in a recession.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E5-12 — Washington Public Power Supply System Projects
  // 4 and 5 bonds, the great default (DOCUMENTED in offer
  // and in outcome entire; the desk's line dated 1981, the
  // programme's last full issuance year, U-5). Fixed Ticket
  // (T-1).
  // ------------------------------------------------------------
  VentureRecord(
    id: 'washington-public-power-supply-system-bonds',
    catalogRef: 'E5-12',
    name: 'Washington Public Power Supply System',
    instrumentLine:
        'Revenue Bonds for Nuclear Projects Nos. '
        '4 and 5',
    offerDate: GameDate(year: 1981, month: 1, day: 1),
    closingDate: GameDate(year: 1981, month: 6, day: 15),
    allottedCents: 500000,
    offerCopy:
        'A participation in the revenue bonds of the '
        'Washington Public Power Supply System for its '
        'Nuclear Projects Nos. 4 and 5 — two and a quarter '
        'billion dollars issued since 1977 to build two '
        'nuclear plants, resting on Participants\u2019 '
        'Agreements under which eighty-eight public '
        'utilities have agreed to pay their shares of the '
        'projects\u2019 costs whether or not the plants are '
        'ever completed or operated. Tax-exempt, '
        'utility-backed, take-or-pay: the standing '
        'municipal article, sold for the era\u2019s most '
        'certain necessity, power in a growing region. The '
        'projects\u2019 costs have multiplied, two of the '
        'five plants are already in trouble, and the '
        'take-or-pay promise runs to utilities whose own '
        'charters no buyer has read.',
    citation:
        'Securities and Exchange Commission (staff '
        'report and Ruder address), Sep 1988 \u00b7 '
        'Chemical Bank v. Washington Public Power Supply '
        'System, 99 Wash. 2d 772, 1983',
    offerStanding: 'Documented',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 1981, month: 6, day: 15),
        valueAfterCents: 500000,
        feeCents: 10000,
        note:
            'The participation was taken, and the fees '
            'landed.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1982, month: 1, day: 22),
        valueAfterCents: 300000,
        note:
            'Construction of Projects 4 and 5 is '
            'terminated this day: the plants the bonds '
            'financed will never generate the revenue the '
            'bonds were revenue bonds against.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1983, month: 6, day: 15),
        valueAfterCents: 150000,
        note:
            'The Washington Supreme Court holds that the '
            'participating utilities lacked legal authority '
            'to enter the agreements: the promise the whole '
            'structure rested on was a promise its makers '
            'had no authority to make.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 1983, month: 7, day: 15),
        valueAfterCents: 100000,
        note:
            'The default, on two and a quarter billion of '
            'principal — the largest municipal bond default '
            'in American history — the retained allotment '
            'carried to a fraction standing in litigation. '
            'Set against the book\u2019s other end: in 1975 a '
            'state built a corporation whose bonds were a '
            'segregated tax, and they paid; in 1981 an '
            'agency sold bonds against a contract a court '
            'later read out of existence, and they did not.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E5-13 — a Braniff International financing participation
  // (1981) (the desk's ticket CONSTRUCTION; the company's
  // scale and end DOCUMENTED entire). Fixed Ticket (T-1).
  // ------------------------------------------------------------
  VentureRecord(
    id: 'braniff-financing-1981',
    catalogRef: 'E5-13',
    name: 'Braniff International',
    instrumentLine:
        'Participation in an Airline Financing',
    offerDate: GameDate(year: 1981, month: 1, day: 1),
    closingDate: GameDate(year: 1981, month: 6, day: 15),
    allottedCents: 500000,
    offerCopy:
        'A participation in a financing of Braniff '
        'International — the Dallas airline that has '
        'answered the Airline Deregulation Act of 1978 '
        'with the era\u2019s boldest expansion, new routes, '
        'new aircraft, and fares its competitors match '
        'into loss. Deregulation\u2019s winner apparent: '
        'the boldest route map in the industry, painted '
        'aircraft, a chairman the business press '
        'celebrates. The expansion is bought with debt at '
        'the peak of the rate cycle, into routes whose '
        'fares are set by competitors with deeper pockets.',
    citation:
        'LoPucki Bankruptcy Research Database '
        '(Braniff International Corp.), 1982 \u00b7 In re '
        'Braniff Airways, Inc., 700 F.2d 935 (5th Cir. '
        '1983)',
    offerStanding: 'Construction',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 1981, month: 6, day: 15),
        valueAfterCents: 500000,
        feeCents: 10000,
        note:
            'The participation was taken, and the fees '
            'landed.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1982, month: 3, day: 15),
        valueAfterCents: 250000,
        note:
            'The fare wars and the recession: the retained '
            'participation is marked down through both.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 1982, month: 5, day: 13),
        valueAfterCents: 100000,
        note:
            'The Chapter 11 petitions, the first great '
            'airline failure of the deregulated age, '
            'operations ceasing the same week: the allotment '
            'stands as a creditor\u2019s claim in a '
            'reorganization whose plan will leave the '
            'general creditors a fraction. A new freedom is '
            'a market fact, not a business, and the fare is '
            'not the cost.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E5-14 — a Johns-Manville participation (1981) (the
  // desk's ticket CONSTRUCTION; the outcome DOCUMENTED
  // entire). Fixed Ticket (T-1).
  // ------------------------------------------------------------
  VentureRecord(
    id: 'johns-manville-participation-1981',
    catalogRef: 'E5-14',
    name: 'Johns-Manville Corporation',
    instrumentLine:
        'Participation in the Paper of an '
        'Industrial Concern',
    offerDate: GameDate(year: 1981, month: 1, day: 1),
    closingDate: GameDate(year: 1981, month: 6, day: 15),
    allottedCents: 500000,
    offerCopy:
        'A participation in the paper of the '
        'Johns-Manville Corporation — one of the '
        'nation\u2019s largest industrial concerns, the '
        'leading manufacturer of asbestos products, a name '
        'of a century\u2019s standing and a dividend record '
        'to match. The asbestos suits against the company '
        'read, in the era\u2019s financial press, as a '
        'litigation cost of doing business, disclosed in '
        'the company\u2019s own statements and growing by '
        'the thousand. In 1981 the name argues for the '
        'issue.',
    citation:
        'In re Johns-Manville Corp., 60 B.R. 842 '
        '(S.D.N.Y. 1986) \u00b7 In re Johns-Manville Corp. '
        '(district court memorandum), Mar 1985',
    offerStanding: 'Construction',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 1981, month: 6, day: 15),
        valueAfterCents: 500000,
        feeCents: 10000,
        note:
            'The participation was taken, and the fees '
            'landed.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1982, month: 6, day: 30),
        valueAfterCents: 350000,
        note:
            'The asbestos docket stands at some sixteen '
            'thousand plaintiffs at this day, growing '
            'through the company\u2019s ordinary reported '
            'prosperity: the liability arriving not as '
            'losses but as lawsuits.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 1982, month: 8, day: 26),
        valueAfterCents: 150000,
        note:
            'The Chapter 11 petitions — Manville and '
            'twenty subsidiaries, the company solvent on its '
            'operating accounts and filing against a '
            'liability whose size no balance sheet of the '
            'date could state: the retained allotment stands '
            'in the first mass-tort reorganization in the '
            'country\u2019s history, its value a claim on a '
            'trust not yet designed.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E5-15 — a Drysdale Government Securities repo line
  // (1982) (the desk's exposure a CONSTRUCTION of form; the
  // dealer, its capitalization, its positions, and its end
  // DOCUMENTED entire). Negotiated — Repo (T-4).
  // ------------------------------------------------------------
  VentureRecord(
    id: 'drysdale-repo-line-1982',
    catalogRef: 'E5-15',
    name: 'Drysdale Government Securities',
    instrumentLine:
        'Repurchase-Agreement Line with a '
        'Government Securities Dealer',
    offerDate: GameDate(year: 1982, month: 2, day: 1),
    closingDate: GameDate(year: 1982, month: 2, day: 15),
    allottedCents: 500000,
    roleConferred: 'Counterparty — Repurchase-Agreement Line',
    offerCopy:
        'A repurchase-agreement line with Drysdale '
        'Government Securities, a government-securities '
        'dealer spun out of Drysdale Securities in January '
        'of this year, capitalized at twenty million '
        'dollars, dealing in Treasury obligations on repo '
        'and reverse repo at a daily cash volume above a '
        'hundred million. A repo line is a negotiated '
        'counterparty line, not a syndicate circular: the '
        'nearest thing to cash the market offers — '
        'Treasury collateral, overnight terms. The dealers '
        'of this market are unregulated, unaudited in any '
        'public sense, and leveraged past any bank\u2019s '
        'allowance. The safety is the collateral\u2019s.',
    citation:
        'Securities and Exchange Commission v. '
        'Drysdale Securities Corp., 606 F. Supp. 295 '
        '(S.D.N.Y. 1985) \u00b7 House Committee on Energy '
        'and Commerce (SEC oversight hearings), Mar 1985',
    offerStanding: 'Construction',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 1982, month: 2, day: 15),
        valueAfterCents: 500000,
        feeCents: 2500,
        note:
            'The line was opened, and the repo income '
            'landed.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1982, month: 4, day: 15),
        valueAfterCents: 400000,
        note:
            'The reverse-repo partners are cutting back '
            'their open positions: the dealer\u2019s funding '
            'is its positions, and the positions are its '
            'funding.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 1982, month: 5, day: 17),
        valueAfterCents: 50000,
        note:
            'The default, on over a hundred and sixty '
            'million of accrued coupon-interest obligations: '
            'the desk\u2019s line stands in the wreck of a '
            'dealer whose collateral conventions had let it '
            'trade other men\u2019s coupons as its own '
            'capital. The government security was genuine; '
            'the counterparty was the security.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E5-16 — a hot issue of the 1983 crop, the feast year
  // (the specific issuer CONSTRUCTION; the outcome
  // DOCUMENTED in its class). Fixed Ticket (T-1).
  // ------------------------------------------------------------
  VentureRecord(
    id: 'hot-issue-1983',
    catalogRef: 'E5-16',
    name: 'A Hot Issue of the 1983 Crop',
    instrumentLine:
        'Shares of a Small, Unseasoned Company, '
        'First Public Offering',
    offerDate: GameDate(year: 1983, month: 1, day: 1),
    closingDate: GameDate(year: 1983, month: 6, day: 15),
    allottedCents: 500000,
    offerCopy:
        'A first public offering of a small, unseasoned '
        'company of the 1983 crop — the calendar\u2019s '
        'flood year between the famine and the takeover '
        'decade, its enthusiasms running to small '
        'computers, biotechnology\u2019s second wave, and '
        'the disk-drive names. The new-issue trade reads '
        'as the market\u2019s health restored: real '
        'companies, a rising tape, the Dow past a thousand '
        'to stay. The calendar\u2019s recovery is genuine, '
        'and so is the pricing; only the first of those '
        'sentences is in the circulars.',
    citation:
        'Ritter (IPO statistics), 2017 \u00b7 The '
        'Wall Street Journal, 1983',
    offerStanding: 'Construction',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 1983, month: 6, day: 15),
        valueAfterCents: 500000,
        feeCents: 15000,
        note:
            'The offering closed, and the selling '
            'concession landed.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1983, month: 12, day: 15),
        valueAfterCents: 700000,
        note: 'The crop\u2019s premium marks.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 1987, month: 12, day: 15),
        valueAfterCents: 350000,
        note:
            'The shakeout and the long bull market\u2019s '
            'sorting: the allotment stands below cost at '
            'the era\u2019s end, the issuer a going concern '
            'of the diminished kind the feast years produced '
            '— the concession banked, the premium taken, the '
            'retained stake carried under water. A mixed '
            'record: the famine\u2019s crop fell because its '
            'industries fell; the feast\u2019s merely halved '
            'because its prices had assumed the feast.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E5-17 — a shelf bought deal, seasoned debt off the shelf
  // (1983) (the desk's specific take-down line CONSTRUCTION
  // on a DOCUMENTED form, rule, and market entire; the
  // outcome DOCUMENTED by class). Negotiated — Shelf:
  // Offer Range $5,000–$50,000 (T-3); allottedCents carries
  // the range's floor.
  // ------------------------------------------------------------
  VentureRecord(
    id: 'shelf-bought-deal-1983',
    catalogRef: 'E5-17',
    name: 'A Shelf Bought Deal',
    instrumentLine:
        'Seasoned Debt Taken Down off the Shelf '
        'Under Rule 415',
    offerDate: GameDate(year: 1983, month: 3, day: 1),
    closingDate: GameDate(year: 1983, month: 3, day: 15),
    allottedCents: 500000,
    roleConferred: 'Participant — Negotiated Take-Down',
    offerCopy:
        'A take-down of seasoned debt by a large, '
        'shelf-eligible issuer under Rule 415 — registered '
        'in advance for sale over two years, taken down at '
        'the issuer\u2019s chosen moment and bought entire '
        'by one or two investment bankers, with neither '
        'preselling activities nor a syndicate in place: '
        'the bought deal. The desk\u2019s line is a '
        'negotiated take-down amount within the range the '
        'record names. To the standing houses the form '
        'reads as the end of underwriting itself — hasty '
        'bidding, due diligence compressed past '
        'performing; the large issuers support the rule '
        'almost unanimously. The selling group, the small '
        'house\u2019s one standing door into great sales, is '
        'the thing being priced away.',
    citation:
        'Bhagat, Journal of Finance, Dec 1985 '
        '\u00b7 Thomas (Securities and Exchange Commission '
        'address), Apr 1983',
    offerStanding: 'Construction',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 1983, month: 3, day: 15),
        valueAfterCents: 500000,
        feeCents: 10000,
        note:
            'The take-down was bought, and the fees '
            'landed.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1985, month: 12, day: 15),
        valueAfterCents: 500000,
        note:
            'Coupons paid at every date, on the '
            'issuer\u2019s standing credit.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 1987, month: 12, day: 15),
        valueAfterCents: 500000,
        note:
            'Performing at par at the era\u2019s end — '
            'deliberately the plainest record in the book: '
            'the shelf changed who bore the market risk of a '
            'sale, and for how long, and the desk\u2019s '
            'sizing changed with it; the bonds were the same '
            'bonds.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E5-18 — the Bell System distribution, a when-issued
  // participation (1983–1984) (the desk's line a
  // CONSTRUCTION of form; the distribution's terms, dates,
  // and ratios and the outcome DOCUMENTED entire). Fixed
  // Ticket (T-1).
  // ------------------------------------------------------------
  VentureRecord(
    id: 'bell-system-distribution-1984',
    catalogRef: 'E5-18',
    name: 'The Bell System Distribution',
    instrumentLine:
        'When-Issued Shares of the Seven Regional '
        'Holding Companies',
    offerDate: GameDate(year: 1983, month: 11, day: 21),
    closingDate: GameDate(year: 1984, month: 1, day: 1),
    allottedCents: 500000,
    roleConferred: 'Participant — When-Issued Purchase',
    offerCopy:
        'A participation, in the when-issued market that '
        'opened this day, in the seven regional holding '
        'companies created by the AT&T divestiture: '
        'stockholders of record the thirtieth of December '
        'receive one share in each of the seven — '
        'Ameritech, Bell Atlantic, BellSouth, NYNEX, '
        'Pacific Telesis, Southwestern Bell, and U S West '
        '— for every ten AT&T shares held, the divestiture '
        'effective the first of January. The divestiture '
        'is a distribution to existing holders, not an '
        'offering, and no syndicate circular exists; the '
        'desk\u2019s line is a when-issued purchase of the '
        'kind the era\u2019s houses make in size. Seven '
        'certificates where one stood reads as an '
        'administrative headache, and the era\u2019s sellers '
        'are selling the headache; the local exchange '
        'business underneath it is unchanged, at regulated '
        'returns, in seven regional monopolies.',
    citation:
        'AT&T Corporation (stockholder cost-basis '
        'record: the Divestiture), Jan 1984 \u00b7 '
        'National Association of Securities Dealers, '
        'Notice to Members 83-62, 1983',
    offerStanding: 'Construction',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 1984, month: 1, day: 1),
        valueAfterCents: 500000,
        feeCents: 5000,
        note:
            'The when-issued purchase was taken, and the '
            'commission landed.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1984, month: 1, day: 1),
        valueAfterCents: 500000,
        note:
            'The divestiture is effective this day: the '
            'largest distribution of securities in the '
            'century, effected without a dollar of new money '
            'raised.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1986, month: 12, day: 15),
        valueAfterCents: 650000,
        note:
            'The seven names are marked as the dullest '
            'great businesses in the country, compounding, '
            'their dividends paid.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 1987, month: 12, day: 15),
        valueAfterCents: 750000,
        note:
            'The basket stands whole and above its '
            'when-issued marks at the era\u2019s end: the '
            'paper was hard to hold, not hard to value.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E5-19 — a Texaco Inc. financing participation, the
  // Getty acquisition (1984) (the desk's ticket
  // CONSTRUCTION; the merger, its size, the rival agreement,
  // and the outcome DOCUMENTED entire). Negotiated — Shelf:
  // Offer Range $5,000–$50,000 (T-3); allottedCents carries
  // the range's floor.
  // ------------------------------------------------------------
  VentureRecord(
    id: 'texaco-financing-1984',
    catalogRef: 'E5-19',
    name: 'Texaco Inc.',
    instrumentLine:
        'Participation in the Financing of the '
        'Getty Oil Acquisition',
    offerDate: GameDate(year: 1984, month: 1, day: 1),
    closingDate: GameDate(year: 1984, month: 3, day: 15),
    allottedCents: 500000,
    roleConferred: 'Participant — Negotiated Take-Down',
    offerCopy:
        'A participation in the financing of '
        'Texaco\u2019s acquisition of the Getty Oil Company '
        '— agreed in January at about ten billion dollars, '
        'the largest merger in the country\u2019s history, '
        'Texaco prevailing over the Pennzoil '
        'Company\u2019s own agreement with the Getty '
        'interests. A great oil company buying reserves in '
        'the ground more cheaply than it can find them: '
        'the era\u2019s standard arithmetic, applauded in '
        'the trade press. The Pennzoil agreement stands in '
        'the same newspapers, in the same week, for any '
        'house that reads past the headline price. The '
        'desk\u2019s line is a negotiated take-down of a '
        'large issuer\u2019s acquisition debt, within the '
        'range the record names.',
    citation:
        'Pennzoil Co. v. Texaco Inc., 481 U.S. 1, '
        '1987 \u00b7 Federal Bar Association (Lifland '
        'judicial profile: the Texaco filing), 2010',
    offerStanding: 'Construction',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 1984, month: 3, day: 15),
        valueAfterCents: 500000,
        feeCents: 10000,
        note:
            'The participation was taken, and the fees '
            'landed.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1985, month: 11, day: 15),
        valueAfterCents: 350000,
        note:
            'The Pennzoil verdict: ten billion five '
            'hundred and thirty million, then the largest in '
            'history — the acquisition\u2019s price, in '
            'effect, set a second time by a jury. The paper '
            'of a sound, cash-generating oil company is '
            'marked as the paper of a litigation.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1987, month: 4, day: 12),
        valueAfterCents: 325000,
        note:
            'The Chapter 11 petitions, filed because the '
            'judgment cannot be bonded under Texas law: the '
            'company\u2019s operations unimpaired, its '
            'paper\u2019s recovery awaiting a settlement.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 1987, month: 12, day: 15),
        valueAfterCents: 300000,
        note:
            'The holder stands in a Chapter 11 case eight '
            'months old at the era\u2019s end, the settlement '
            'being negotiated as the era closes: a mixed '
            'record — the desk had underwritten an oil '
            'company\u2019s credit and discovered it had '
            'underwritten a contract dispute. Event risk, '
            'the era named it, in this record first.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E5-20 — an ESM Government Securities repo line (1985)
  // (the desk's line a CONSTRUCTION of form, as at E5-15;
  // the outcome DOCUMENTED entire). Negotiated — Repo
  // (T-4).
  // ------------------------------------------------------------
  VentureRecord(
    id: 'esm-repo-line-1985',
    catalogRef: 'E5-20',
    name: 'ESM Government Securities',
    instrumentLine:
        'Repurchase-Agreement Line with a '
        'Government Securities Dealer',
    offerDate: GameDate(year: 1985, month: 1, day: 1),
    closingDate: GameDate(year: 1985, month: 1, day: 15),
    allottedCents: 500000,
    roleConferred: 'Counterparty — Repurchase-Agreement Line',
    offerCopy:
        'A repurchase-agreement line with ESM Government '
        'Securities of Fort Lauderdale, a '
        'government-securities dealer specializing in term '
        'repos and reverse repos, unregulated as the '
        'dealers of this market remain. A repo line is a '
        'negotiated counterparty line, not a syndicate '
        'circular: in 1985 a repo line still reads as the '
        'nearest thing to cash — and after Drysdale, the '
        'careful houses ask for audited statements and '
        'collateral segregation, and the careless ones ask '
        'for a quarter point more.',
    citation:
        'House Committee on Energy and Commerce '
        '(SEC oversight hearings), Mar 1985 \u00b7 Home '
        'State Savings Bank (failure record), Mar 1985',
    offerStanding: 'Construction',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 1985, month: 1, day: 15),
        valueAfterCents: 500000,
        feeCents: 2500,
        note:
            'The line was opened, and the repo income '
            'landed.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 1985, month: 3, day: 4),
        valueAfterCents: 50000,
        note:
            'The Commission has shut ESM this day: the '
            'desk\u2019s line stands in a fraud estate whose '
            'collateral was pledged to more than one lender '
            '— the Drysdale fraud entire, a second time, '
            'three years later, in a market not yet given '
            'its 1986 Act. Home State Savings of Cincinnati, '
            'out about a hundred and fifty million to ESM, '
            'will close within the week, and Ohio\u2019s '
            'thrifts with it.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E5-21 — a Ling-Temco-Vought successor participation:
  // The LTV Corporation (1985) (the desk's ticket
  // CONSTRUCTION; the outcome DOCUMENTED entire). Fixed
  // Ticket (T-1).
  // ------------------------------------------------------------
  VentureRecord(
    id: 'ltv-participation-1985',
    catalogRef: 'E5-21',
    name: 'The LTV Corporation',
    instrumentLine:
        'Participation in the Paper of a Steel '
        'and Defence Conglomerate',
    offerDate: GameDate(year: 1985, month: 1, day: 1),
    closingDate: GameDate(year: 1985, month: 6, day: 15),
    allottedCents: 500000,
    offerCopy:
        'A participation in the paper of The LTV '
        'Corporation — by 1985 the country\u2019s '
        'second-largest steel producer, Jones and Laughlin, '
        'Youngstown Sheet and Tube, and Republic Steel '
        'combined in its steel group, a major defence '
        'contractor, and the forty-third-largest industrial '
        'company in the country, carrying the leverage of '
        'two decades. A restructured industrial at a '
        'depression price for its assets: steel '
        'consolidated, defence work steady. The pension '
        'and retiree obligations of three steel companies '
        'stand ahead of every security it has sold, in '
        'amounts its own filings state and its price '
        'ignores.',
    citation:
        'In re Chateaugay Corp., 64 B.R. 990 '
        '(S.D.N.Y. 1986) \u00b7 In re Chateaugay Corp., 140 '
        'B.R. 64 (S.D.N.Y. 1992)',
    offerStanding: 'Construction',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 1985, month: 6, day: 15),
        valueAfterCents: 500000,
        feeCents: 10000,
        note:
            'The participation was taken, and the fees '
            'landed.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1986, month: 6, day: 15),
        valueAfterCents: 200000,
        note:
            'The steel collapse and the pension burden: '
            'the retained allotment is marked to its claim '
            'value before the filing makes it one.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 1986, month: 7, day: 17),
        valueAfterCents: 100000,
        note:
            'The petitions — LTV and sixty-six affiliates, '
            'assets over six billion, more than four and a '
            'half billion owed to some twenty thousand '
            'creditors, the largest bankruptcy filing in the '
            'country\u2019s history to this date: the '
            'allotment stands at a fraction of cost. The '
            'century\u2019s longest venture account closes '
            'in this book: the fairground contractor of '
            '1955, bought by this desk in three eras under '
            'three names for its story, ends as the largest '
            'debtor in the country\u2019s history.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E5-22 — Beatrice Companies leveraged-buyout paper
  // (1985–1986) (DOCUMENTED in its terms and dates and in
  // outcome within the era; the closing carried in 1986
  // without an agreed month, U-8 — the closing date below
  // stands at the mid-year convention). Negotiated —
  // High-Yield: Offer Range $5,000–$25,000 (T-2);
  // allottedCents carries the range's floor.
  // ------------------------------------------------------------
  VentureRecord(
    id: 'beatrice-buyout-paper-1985',
    catalogRef: 'E5-22',
    name: 'Beatrice Companies',
    instrumentLine:
        'Leveraged-Buyout Paper — the Kohlberg '
        'Kravis Roberts Acquisition',
    offerDate: GameDate(year: 1985, month: 10, day: 16),
    closingDate: GameDate(year: 1986, month: 6, day: 15),
    allottedCents: 500000,
    roleConferred: 'Participant — Negotiated Placement',
    offerCopy:
        'A participation, by negotiated placement, in '
        'the acquisition financing of the Beatrice '
        'Companies by Kohlberg Kravis Roberts and Company '
        '— the offer of the sixteenth of October at forty '
        'dollars in cash and five in preferred a share, '
        'raised twice and standing before the board at '
        'forty-three in cash and preferred valued at '
        'seven, six billion two hundred million entire, '
        'the largest leveraged buyout yet proposed. The '
        'company\u2019s assets — Tropicana, Avis, Playtex, '
        'Samsonite, and hundreds of brands — are to be sold '
        'piecemeal against the acquisition debt, as the '
        'circular itself designs. The fees to bankers, '
        'lawyers, and others on this one transaction run '
        'to two hundred and forty-eight million, paid out '
        'of the company\u2019s own assets.',
    citation:
        'In re Beatrice Companies, Inc. Litigation, '
        '522 A.2d 865 (Del. 1987) \u00b7 Englander, Business '
        'History Review, Spring 1993',
    offerStanding: 'Documented',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 1986, month: 6, day: 15),
        valueAfterCents: 500000,
        feeCents: 10000,
        note:
            'The buyout has closed, and the placement fee '
            'landed.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1987, month: 6, day: 15),
        valueAfterCents: 450000,
        note:
            'The bust-up\u2019s first sales: divisions '
            'sold to strategic buyers and other sponsors, '
            'the acquisition debt serviced from the '
            'proceeds, the structure\u2019s marks moving on '
            'each announced price for a famous brand.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 1987, month: 12, day: 15),
        valueAfterCents: 450000,
        note:
            'A mixed record: the fee and the income won, '
            'the retained stake standing in a leveraged '
            'structure mid-dismantlement, its final account '
            'in the next era\u2019s book. Unlike every '
            'promotion in the earlier books, this '
            'paper\u2019s circular said exactly what would '
            'happen to the company; what a holder could not '
            'know was what the pieces would fetch, and the '
            'pieces were the security.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E5-23 — Revlon, Inc. takeover paper, the Pantry Pride
  // bid (1985) (DOCUMENTED in offer and in outcome within
  // the era). Negotiated — High-Yield: Offer Range
  // $5,000–$25,000 (T-2); allottedCents carries the range's
  // floor.
  // ------------------------------------------------------------
  VentureRecord(
    id: 'revlon-takeover-paper-1985',
    catalogRef: 'E5-23',
    name: 'Revlon, Inc.',
    instrumentLine:
        'Takeover Paper — the Pantry Pride '
        'Acquisition Financing',
    offerDate: GameDate(year: 1985, month: 9, day: 1),
    closingDate: GameDate(year: 1985, month: 11, day: 15),
    allottedCents: 500000,
    roleConferred: 'Participant — Negotiated Placement',
    offerCopy:
        'A participation, by negotiated placement, in '
        'the financing of Pantry Pride\u2019s hostile '
        'acquisition of Revlon — Ronald Perelman\u2019s '
        'vehicle, a supermarket company a fraction of its '
        'target\u2019s size, financed by some seven hundred '
        'and fifty million of high-yield paper raised '
        'through Drexel Burnham Lambert: the bid opened at '
        'forty-seven dollars and a half a share and stands '
        'raised through fifty-three, against the target '
        'board\u2019s poison pill and its lock-up to a '
        'favoured bidder. A grocer taking a cosmetics '
        'empire with borrowed money: the decade\u2019s '
        'impossibility, performed in public.',
    citation:
        'Revlon, Inc. v. MacAndrews and Forbes '
        'Holdings, Inc., 506 A.2d 173 (Del. 1986) \u00b7 '
        'Bruck, The Predators\u2019 Ball, 1988',
    offerStanding: 'Documented',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 1985, month: 11, day: 15),
        valueAfterCents: 500000,
        feeCents: 10000,
        note:
            'The bid has prevailed this month at '
            'fifty-eight dollars a share, about two billion '
            'seven hundred million entire, and the placement '
            'fee landed.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1987, month: 6, day: 15),
        valueAfterCents: 450000,
        note:
            'The division sales: four divisions sold for '
            'about a billion, the vision-care division for '
            'five hundred and seventy-four million, the '
            'paper serviced through the era by a company '
            'being sold from around it.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 1987, month: 12, day: 15),
        valueAfterCents: 450000,
        note:
            'A mixed record: the fee won, the stake '
            'standing in a leveraged survivor '
            'mid-dismantlement, its account running into the '
            'next era\u2019s book beside Beatrice\u2019s.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E5-24 — Microsoft Corporation initial public offering
  // (March 1986) (DOCUMENTED entire in offer and in outcome
  // within the era). Fixed Ticket (T-1) — the record states
  // why in its own text: the sizing section's evidence in a
  // single document.
  // ------------------------------------------------------------
  VentureRecord(
    id: 'microsoft-offering-1986',
    catalogRef: 'E5-24',
    name: 'Microsoft Corporation',
    instrumentLine:
        '2,795,000 Shares at \$21 a Share',
    offerDate: GameDate(year: 1986, month: 3, day: 13),
    closingDate: GameDate(year: 1986, month: 3, day: 13),
    allottedCents: 500000,
    offerCopy:
        'Microsoft Corporation offers two million seven '
        'hundred and ninety-five thousand shares at '
        'twenty-one dollars — two million by the company '
        'and seven hundred and ninety-five thousand by '
        'selling stockholders — at an underwriting discount '
        'of a dollar thirty-one a share, Goldman, Sachs '
        'and Company and Alex. Brown and Sons the named '
        'underwriters. A profitable, debt-free software '
        'house of eleven years\u2019 standing whose founders '
        'have bargained the underwriters down on price; the '
        'skepticism, documented in the same accounts, is '
        'that software might prove a business of no durable '
        'moats at all. A careful house can verify the '
        'revenues and the standard\u2019s adoption; the moat '
        'question it can only hold. And the form stands '
        'stated plainly: at the takeover decade\u2019s '
        'height, the era\u2019s most sought-after first '
        'offering still runs in the standing syndicate '
        'form — a stated price, a stated discount, a '
        'selling group, and allotments.',
    citation:
        'Microsoft Corporation (prospectus), Mar '
        '1986 \u00b7 Goldman, Sachs and Company (house '
        'history: the 1986 offering), 2019',
    offerStanding: 'Documented',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 1986, month: 3, day: 13),
        valueAfterCents: 500000,
        feeCents: 15000,
        note:
            'The offering closed, and the selling '
            'concession landed; the shares opened at '
            'twenty-five and three-quarters and closed the '
            'first day at twenty-seven and three-quarters.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1987, month: 6, day: 15),
        valueAfterCents: 1250000,
        note:
            'The holding stands at a multiple of cost on '
            'the standard\u2019s adoption.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1987, month: 10, day: 19),
        valueAfterCents: 1000000,
        note:
            'The crash: the retained allotment is carried '
            'through it.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 1987, month: 12, day: 15),
        valueAfterCents: 1100000,
        note:
            'The holding stands well above cost at the '
            'era\u2019s end: the reopening\u2019s third '
            'signature, six years on from the first two.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E5-25 — Safeway Stores leveraged-buyout paper (1986)
  // (DOCUMENTED in its event, size, and sponsor and in
  // outcome within the era; the financing's tranche terms
  // not carried by the sources, U-7). Negotiated —
  // High-Yield: Offer Range $5,000–$25,000 (T-2);
  // allottedCents carries the range's floor.
  // ------------------------------------------------------------
  VentureRecord(
    id: 'safeway-buyout-paper-1986',
    catalogRef: 'E5-25',
    name: 'Safeway Stores, Inc.',
    instrumentLine:
        'Leveraged-Buyout Paper — the Kohlberg '
        'Kravis Roberts Acquisition',
    offerDate: GameDate(year: 1986, month: 1, day: 1),
    closingDate: GameDate(year: 1986, month: 6, day: 15),
    allottedCents: 500000,
    roleConferred: 'Participant — Negotiated Placement',
    offerCopy:
        'A participation, by negotiated placement, in '
        'the acquisition financing of Safeway Stores by '
        'Kohlberg Kravis Roberts and Company — a four '
        'billion one hundred million leveraged buyout, '
        'among the largest of the era, the grocery chain '
        'taken private against the era\u2019s raider '
        'pressure, its stores and divisions to be sold in '
        'part against the acquisition debt on the Beatrice '
        'design, the company itself to be kept. A '
        'grocery-chain buyout reads as the form grown '
        'respectable: real stores, real cash flow, a '
        'sponsor with a record — and the chain\u2019s own '
        'tills now service the price of the chain.',
    citation:
        'Business History Review (KKR study), '
        'Spring 1993 \u00b7 The Wall Street Journal, 1986',
    offerStanding: 'Documented',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 1986, month: 6, day: 15),
        valueAfterCents: 500000,
        feeCents: 10000,
        note:
            'The buyout has closed, and the placement fee '
            'landed.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1987, month: 6, day: 15),
        valueAfterCents: 475000,
        note:
            'The store sales on the design; the structure '
            'serviced, the company operated leveraged '
            'entire.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 1987, month: 12, day: 15),
        valueAfterCents: 475000,
        note:
            'A mixed record, the third of the book\u2019s '
            'takeover trio: Beatrice dismantled on schedule, '
            'Revlon sold from around its debt, Safeway kept '
            'and leveraged entire — three outcomes, one form, '
            'and the desk\u2019s income the same in each.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E5-26 — Consolidated Rail Corporation initial public
  // offering (March 1987) (DOCUMENTED entire in offer and
  // in outcome within the era). Fixed Ticket (T-1).
  // ------------------------------------------------------------
  VentureRecord(
    id: 'conrail-offering-1987',
    catalogRef: 'E5-26',
    name: 'Consolidated Rail Corporation',
    instrumentLine:
        'The United States\u2019 85 Percent Interest '
        'at \$28 a Share — the Conrail Sale',
    offerDate: GameDate(year: 1987, month: 3, day: 26),
    closingDate: GameDate(year: 1987, month: 3, day: 26),
    allottedCents: 500000,
    offerCopy:
        'The United States sells its eighty-five percent '
        'interest in the Consolidated Rail Corporation — '
        'Conrail, assembled the first of April 1976 out of '
        'the Penn Central and five other bankrupt '
        'Northeastern roads, profitable from 1981 under '
        'the Staggers Act\u2019s freedoms — to the public '
        'at twenty-eight dollars a share, about fifty-nine '
        'million shares, a billion six hundred and fifty '
        'million entire, the largest initial public '
        'offering in the country\u2019s history to this '
        'morning, Goldman, Sachs and Company as '
        'book-running manager under the Conrail '
        'Privatization Act. A railroad, however profitable, '
        'in a decade that prices railroads as antiques — '
        'and the verifiable assets are the road\u2019s five '
        'profitable years, printed in its own reports since '
        '1981. The desk\u2019s line is one house\u2019s '
        'standard ticket in the widest distribution of the '
        'era, the government\u2019s own sale made to the '
        'whole street.',
    citation:
        'Dole (Secretary of Transportation '
        'statement: Conrail Public Offering), Mar 1987 '
        '\u00b7 Goldman, Sachs and Company (house history: '
        'the Conrail offering), 2019',
    offerStanding: 'Documented',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 1987, month: 3, day: 26),
        valueAfterCents: 500000,
        feeCents: 15000,
        note:
            'The great sale closed, and the selling '
            'concession landed.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1987, month: 3, day: 26),
        valueAfterCents: 550000,
        note:
            'The first day entire: the shares opened at '
            'thirty-one and a half and closed at thirty and '
            'three-quarters.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1987, month: 10, day: 19),
        valueAfterCents: 475000,
        note:
            'The crash: the retained allotment is carried '
            'through it on a railroad\u2019s earnings.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 1987, month: 12, day: 15),
        valueAfterCents: 525000,
        note:
            'The holding stands whole and above cost at '
            'the era\u2019s end: the desk that took a Penn '
            'Central participation in 1969 and carried it to '
            'a fraction was offered, eighteen years later, '
            'the same road — rebuilt by the government, '
            'profitable, and sold back at twenty-eight.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E5-27 — an offering that never closed (October 1987)
  // (the specific issuer CONSTRUCTION; the outcome
  // DOCUMENTED in its class): the catalog's never-closed
  // record of this era, standing on E2-20's mechanism
  // entire, as E4-17 did — no fees, the commitment released
  // whole. Fixed Ticket (T-1), committed and never called.
  // ------------------------------------------------------------
  VentureRecord(
    id: 'offering-never-closed-1987',
    catalogRef: 'E5-27',
    name: 'An Offering That Never Closed',
    instrumentLine:
        'Shares of a Mid-Sized Issuer, Registered '
        'and Withdrawn',
    offerDate: GameDate(year: 1987, month: 10, day: 1),
    closingDate: GameDate(year: 1987, month: 12, day: 31),
    allottedCents: 500000,
    offerCopy:
        'A registration priced in the autumn calendar of '
        '1987 for a mid-sized issuer of the kind the '
        'calendars of 1983 to 1986 absorbed in a week. The '
        'desk\u2019s commitment stands allotted and '
        'uncalled. In October the postponements read, day '
        'by day, as weather.',
    citation:
        'Ritter (IPO statistics), 2017 \u00b7 The '
        'Wall Street Journal, Oct 1987',
    offerStanding: 'Construction',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1987, month: 10, day: 19),
        valueAfterCents: 500000,
        note:
            'The market has fallen twenty-two and '
            'six-tenths percent in a day, and the sale is '
            'postponed, and postponed again: it has not '
            'occurred, and no fees stand earned.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 1987, month: 12, day: 31),
        valueAfterCents: 500000,
        note:
            'The registration is withdrawn, the new-issue '
            'calendar shut entire for the season: the '
            'desk\u2019s commitment is released whole — '
            'nothing lost and nothing made, the record '
            'standing as the era\u2019s negative space at its '
            'far end, as the famine stood at its near one.',
      ),
    ],
  ),
];

/// The Era 6 venture catalog (ERA6-VENTURE-CATALOG-2026-
/// 12-16-v1): the era's twenty-nine offerings of 1988 to
/// 1999, in the order the circulars reach the desk, standing
/// in four bands on the catalog's own section groupings —
/// 1988–1990, the peak and the fall; 1991–1994, the
/// reopening, and the leverage's new houses; 1995–1997, the
/// internet's arrival; 1998–1999, the rescue, and the boom
/// at full career. The mix stands as the research counts
/// it (section 6): fourteen whole, eight mixed, six fallen,
/// and one that never closes. The two carried records stand
/// in Part II of the research: the German municipal loan
/// (E1-06) takes NO stage in this era (see the note after
/// this list), and the Young Loan (E1-18) takes its one
/// October 3, 1990 stage in its own record — the appended
/// stage stands after this list, in the Part II section.
///
/// Sizing (the research's section 3; Decision 75 dated by
/// this book): Ruling R-1's $5,000 standard ticket stands —
/// the catalog's T-1 — on every Fixed Ticket record: every
/// initial public offering, hot issue, and small or
/// regional syndicate participation through 1999 entire,
/// the internet's included (bookbuilding changed how the
/// price was found, and not how a participant's allotment
/// was made). Three negotiated doors stand beside it, each
/// dated, each documented: Negotiated — High-Yield from
/// 1977, carried in standing (E6-03, E6-04, E6-06, E6-11,
/// E6-20; ranges $5,000–$25,000, the catalog's T-2), and
/// Negotiated — Shelf from March 3, 1982, carried in
/// standing and eased by the Commission in 1992 (E6-09;
/// range $5,000–$50,000, the catalog's T-3), and Negotiated
/// — 144A from April 30, 1990, this era's own door, for
/// private placements of restricted securities resalable
/// among qualified institutional buyers (E6-08; range
/// $5,000–$25,000, the catalog's T-4). The credit, repo,
/// pooled-fund, and private-partnership lines were never
/// syndicate tickets in any era and carry their true forms
/// (E6-14, E6-15; the catalog's T-5). DATA FORM:
/// allottedCents stands at $5,000 on every record — on the
/// negotiated records that figure is the range's floor, the
/// desk's taken amount being player-sized within the range
/// under Decision 75's offer-range model; the range itself
/// stands in the record's header comment and, on the credit
/// and pooled forms, the form stands in the role line, on
/// the E4-20 pattern. NOTE ON THE 144A REGIME: the desk
/// build keys no sizing regime in code — ventures.dart and
/// venture_state.dart carry no regime key, enum, or range
/// field for High-Yield, Shelf, or any other regime; the
/// regimes stand in the data alone, in the header comments,
/// the role lines, and the allottedCents floor, exactly as
/// Era 5's book carried its two doors. The 144A door
/// therefore needs no code change beyond this data, and
/// E6-08 stands in the closest standing form entire: the
/// negotiated-placement role line, the range in its header
/// comment, and the floor at allottedCents.
///
/// TUNING REGISTER (the catalog's section 7, carried into
/// the data): fee and concession amounts are the desk
/// build's tuning on the documented anchors, as in the
/// earlier books — two percent on bonds (feeCents 10000 on
/// the $5,000 ticket), three percent on stock underwritings
/// (15000). Figures placed on the anchor pattern where the
/// research leaves the figure open, flagged here as the
/// research flags them: (1) the high-yield, shelf, 144A,
/// and emerging-market placement fees (E6-03, E6-04, E6-06,
/// E6-08, E6-09, E6-11, E6-20) at the bond anchor, 10000,
/// computed on the range's $5,000 floor as the data form
/// above states; (2) the convergence fund's participation
/// fee on E6-14 and the county pool line's fees on E6-15
/// at the bond anchor, 10000 — no syndicate circular
/// existed for either, and the research prices no figure
/// from the fund's own fee terms (the catalog's U-7).
/// Stage values on documented paths are computed from the
/// record's own figures where the record gives them
/// (Dell's $8.50 to almost $40 by the spring of 1992;
/// Boston Chicken's $20 to $41.50 and to $8.47; Netscape's
/// $28 to its $58.25 first-day close; Yahoo's $13 to $33;
/// eBay's $18 to $47.375; theglobe.com's $9 to $63.50;
/// priceline.com's $16 to $69; Goldman Sachs's $53 to
/// $70.375; United Parcel Service's $50 to $68.25); on the
/// remaining paths they are tuning in the Era 3 T-6 manner,
/// and the era-end multiples the research states without
/// figures (E6-07, E6-18, E6-19, E6-22; the catalog's U-6)
/// stand as tuning on the documented courses. Offer and
/// closing dates the research gives only by year stand at
/// the standing construction — the circular on January 1,
/// the books closing June 15 — as in Era 4's and Era 5's
/// books. Era-end final outcomes stand at December 15,
/// 1999, the standing era-end mark convention, except the
/// records whose own dates rule: E6-03 (February 1992),
/// E6-12 (October 5, 1998), E6-14 (September 23, 1998),
/// E6-24 (December 31, 1998, on the Era 5 never-closed
/// form), and E6-29 (December 31, 1999, on the research's
/// own dating of the crop's count). The one never-closed
/// record (E6-24) stands on Era 2's E2-20 mechanism entire,
/// as E5-27 did: no fees stage, the commitment released
/// whole — nothing lost and nothing made.
const List<VentureRecord> kEra6VentureCatalog = <VentureRecord>[
  // ------------------------------------------------------------
  // E6-01 — a utility new-money bond (1988) (the specific
  // issue CONSTRUCTION; the outcome DOCUMENTED by class).
  // Fixed Ticket (T-1).
  // ------------------------------------------------------------
  VentureRecord(
    id: 'utility-new-money-bond-1988',
    catalogRef: 'E6-01',
    name: 'A Utility New-Money Bond',
    instrumentLine:
        'New-Money First Mortgage Bonds of an '
        'Operating Electric Utility',
    offerDate: GameDate(year: 1988, month: 1, day: 1),
    closingDate: GameDate(year: 1988, month: 6, day: 15),
    allottedCents: 500000,
    offerCopy:
        'A new-money first mortgage issue of an '
        'operating electric utility, of a calendar in '
        'which a hundred and five operating-company '
        'offerings of every kind will be made this year '
        'if the present pace holds — the paper that still '
        'sells when the calendar runs thin, at yields the '
        'famine years would have recognized. Utility new '
        'money in 1988 reads as refuge at a price, and the '
        'price is the point.',
    citation:
        'Ritter (IPO statistics), 2026 \u00b7 '
        'Moody\u2019s Manual, 1989',
    offerStanding: 'Construction',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 1988, month: 6, day: 15),
        valueAfterCents: 500000,
        feeCents: 10000,
        note:
            'The utility books closed, and the fees '
            'landed.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1994, month: 12, day: 15),
        valueAfterCents: 400000,
        note:
            'The bond market\u2019s break of 1994: the '
            'marks have fallen with every long instrument '
            'in the country, the coupons paid beneath them '
            'at every date.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 1999, month: 12, day: 15),
        valueAfterCents: 500000,
        note:
            'Performing at par at the era\u2019s end: the '
            'desk\u2019s steadiest line opens its sixth era '
            'as it opened its fifth.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E6-02 — Dell Computer Corporation initial public
  // offering (June 1988) (DOCUMENTED in offer and in
  // outcome within the era). Fixed Ticket (T-1).
  // ------------------------------------------------------------
  VentureRecord(
    id: 'dell-computer-offering-1988',
    catalogRef: 'E6-02',
    name: 'Dell Computer Corporation',
    instrumentLine:
        '3,500,000 Shares at \$8.50 a Share',
    offerDate: GameDate(year: 1988, month: 6, day: 22),
    closingDate: GameDate(year: 1988, month: 6, day: 22),
    allottedCents: 500000,
    offerCopy:
        'Michael Dell\u2019s direct-sale personal-computer '
        'company, founded in 1984 in Austin, offers three '
        'million five hundred thousand shares at eight '
        'dollars and a half, raising about thirty million, '
        'the company valued at about eighty-five million '
        'at the offering. A four-year-old mail-order '
        'assembler in a market the great electronics '
        'houses own — no stores, no dealers, a catalogue '
        'and a telephone line — and the verifiable assets '
        'stand in the record beside the skepticism: the '
        'growth, the returns rate its direct model makes '
        'possible, and an industry whose distribution the '
        'model was built to undercut.',
    citation:
        'Dell Computer Corporation (company record), '
        '1988 \u00b7 The Motley Fool (Dell split history, '
        'from the company\u2019s investor record), Mar 2018',
    offerStanding: 'Documented',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 1988, month: 6, day: 22),
        valueAfterCents: 500000,
        feeCents: 15000,
        note:
            'The offering closed, and the selling '
            'concession landed.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1992, month: 4, day: 15),
        valueAfterCents: 2350000,
        note:
            'The shares stand at almost forty dollars, '
            'and the first split, three for two, is made '
            'this month.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1997, month: 12, day: 15),
        valueAfterCents: 4000000,
        note:
            'The personal computer has become the desk '
            'itself, and this maker has become one of its '
            'two or three standing names: the retained '
            'allotment is carried through the whole of it.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 1999, month: 12, day: 15),
        valueAfterCents: 5000000,
        note:
            'The holding stands at a large multiple of '
            'cost at the era\u2019s end: the era\u2019s '
            'first documented great beginning, set where '
            'the record puts it, in the crash\u2019s '
            'aftermath year, at eight dollars and a half.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E6-03 — the Campeau–Federated takeover paper (April
  // 1988) (DOCUMENTED in offer and in outcome entire).
  // Negotiated — High-Yield: Offer Range $5,000–$25,000
  // (T-2); allottedCents carries the range's floor.
  // ------------------------------------------------------------
  VentureRecord(
    id: 'campeau-federated-takeover-paper-1988',
    catalogRef: 'E6-03',
    name: 'The Campeau\u2013Federated Takeover Paper',
    instrumentLine:
        'Acquisition Financing for Federated '
        'Department Stores, Placed by Negotiation',
    offerDate: GameDate(year: 1988, month: 4, day: 1),
    closingDate: GameDate(year: 1988, month: 6, day: 15),
    allottedCents: 500000,
    roleConferred: 'Participant — Negotiated Placement',
    offerCopy:
        'The acquisition financing of Campeau '
        'Corporation\u2019s purchase of Federated '
        'Department Stores — the country\u2019s largest '
        'department-store company, Bloomingdale\u2019s and '
        'Abraham and Straus among its houses — agreed '
        'this day at seventy-three dollars and a half a '
        'share, some six billion six hundred million of '
        'equity value, on a financing of about ninety-seven '
        'cents of debt in every dollar: some four billion '
        'two hundred million of high-yield bonds, with bank '
        'debt and bridge loans beside them. Takeover paper '
        'of this size is placed with the underwriters\u2019 '
        'institutional network on negotiated terms, and no '
        'selling-group circular of the standing kind '
        'carries it. A great retailer, a determined bidder, '
        'the market\u2019s leading houses on the financing '
        '— and printed in the same accounts, a bidder with '
        'no retail history, buying the country\u2019s '
        'largest store company with borrowed money, on '
        'projections the stores have never met.',
    citation:
        'In re Federated Department Stores, Inc., 171 '
        'B.R. 603 (S.D. Ohio 1994) \u00b7 Kaplan, Journal '
        'of Financial Economics, 1989 and 1994 \u00b7 '
        'Federal Reserve Bank of New York (Open Market '
        'Operations during 1990), Mar 1991',
    offerStanding: 'Documented',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 1988, month: 6, day: 15),
        valueAfterCents: 500000,
        feeCents: 10000,
        note:
            'The placement was taken, and the placement '
            'fee landed.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1989, month: 9, day: 15),
        valueAfterCents: 350000,
        note:
            'The Campeau difficulties have sparked a '
            'general selloff in the high-yield market: the '
            'retained paper is marked with the whole class.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1990, month: 1, day: 15),
        valueAfterCents: 150000,
        note:
            'Allied Stores and Federated Department '
            'Stores file Chapter 11 in Cincinnati this day '
            '— the largest retail bankruptcy in American '
            'history to this date, some fifty thousand '
            'seven hundred and fifty creditors listed in '
            'the petitions.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 1992, month: 2, day: 15),
        valueAfterCents: 125000,
        note:
            'The companies emerge under new ownership, '
            'the acquisition paper standing exchanged for '
            'cash, new debt, and new stock at a fraction of '
            'its face: the stores were real, the names were '
            'the country\u2019s best, and the capital '
            'structure was the security\u2019s whole '
            'description.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E6-04 — the RJR Nabisco buyout paper (the contest of
  // 1988) (DOCUMENTED in offer and in outcome within the
  // era). Negotiated — High-Yield: Offer Range
  // $5,000–$25,000 (T-2); allottedCents carries the floor.
  // ------------------------------------------------------------
  VentureRecord(
    id: 'rjr-nabisco-buyout-paper-1988',
    catalogRef: 'E6-04',
    name: 'The RJR Nabisco Buyout Paper',
    instrumentLine:
        'Acquisition Financing for RJR Nabisco, '
        'Placed by Negotiation',
    offerDate: GameDate(year: 1988, month: 11, day: 30),
    closingDate: GameDate(year: 1989, month: 2, day: 9),
    allottedCents: 500000,
    roleConferred: 'Participant — Negotiated Placement',
    offerCopy:
        'The acquisition financing of Kohlberg Kravis '
        'Roberts and Company\u2019s purchase of RJR '
        'Nabisco — the tobacco and food company of '
        'Winston, Camel, Oreo, and Ritz — awarded this '
        'day by the board\u2019s special committee at a '
        'hundred and nine dollars a share, about twenty-five '
        'billion of equity value and about thirty-one '
        'billion entire, the largest leveraged buyout in '
        'history to this date. The contest opened on the '
        'twentieth of October with the management '
        'group\u2019s proposal at seventy-five dollars; '
        'the management group\u2019s final bid stood at a '
        'hundred and twelve, and the committee took the '
        'lower bid for the certainty of its cash. The '
        'financing runs to some twelve billion of bank and '
        'bridge debt and some eleven billion of high-yield '
        'bonds against about fifteen hundred million of '
        'equity. Every great house is bidding or financing, '
        'and the target\u2019s cigarettes and cookies are '
        'the most dependable cash flows in American '
        'business — and at a hundred and nine dollars the '
        'buyer has paid the auction\u2019s price, not the '
        'business\u2019s, and the debt stands at nine '
        'dollars for every dollar of equity.',
    citation:
        'Burrough and Helyar, Barbarians at the Gate, '
        '1990 \u00b7 Federal Reserve Bank of New York '
        '(Open Market Operations during 1990), Mar 1991',
    offerStanding: 'Documented',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 1989, month: 2, day: 9),
        valueAfterCents: 500000,
        feeCents: 10000,
        note:
            'The tender is completed this day for about '
            'three quarters of the shares in cash, and the '
            'placement fee landed.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1990, month: 1, day: 15),
        valueAfterCents: 400000,
        note:
            'The downgrades, in the high-yield '
            'market\u2019s worst month — almost twenty '
            'billion of the company\u2019s debt marked down '
            'at a stroke: the paper is marked with the '
            'whole class.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1992, month: 6, day: 15),
        valueAfterCents: 450000,
        note:
            'The refinancings: the tobacco cash flows '
            'are carrying the structure as the circular '
            'said they would, at prices the auction made '
            'dear.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1999, month: 6, day: 15),
        valueAfterCents: 475000,
        note:
            'The separation of the food and tobacco '
            'businesses this day: the buyout\u2019s '
            'corporate form ends inside the era that began '
            'it.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 1999, month: 12, day: 15),
        valueAfterCents: 475000,
        note:
            'The income won at the era\u2019s highest '
            'rates on the era\u2019s largest name, the '
            'retained stake carried through a downgrade, a '
            'reset, and a decade of dismantlement, the '
            'issuer alive and its parts standing in the '
            'market at the era\u2019s end: a mixed record.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E6-05 — an equipment trust participation (1989) (the
  // specific trust CONSTRUCTION; the outcome DOCUMENTED by
  // class). Fixed Ticket (T-1).
  // ------------------------------------------------------------
  VentureRecord(
    id: 'equipment-trust-1989',
    catalogRef: 'E6-05',
    name: 'An Equipment Trust Participation',
    instrumentLine:
        'Equipment Trust Certificates of a '
        'First-Class Railroad, Against Diesel Locomotives '
        'and Freight Cars',
    offerDate: GameDate(year: 1989, month: 1, day: 1),
    closingDate: GameDate(year: 1989, month: 6, day: 15),
    allottedCents: 500000,
    offerCopy:
        'Equipment trust certificates of a first-class '
        'railroad under the Philadelphia plan, against '
        'diesel locomotives and freight cars — the form in '
        'its seventh decade on this desk\u2019s books, sold '
        'in the buyout decade\u2019s last full year at the '
        'era\u2019s yields. The trustee holds the '
        'equipment, and the road pays for its equipment or '
        'stops running: the paper a house buys when it has '
        'stopped believing circulars.',
    citation:
        'Moody\u2019s Manual, 1990 \u00b7 Commercial '
        'and Financial Chronicle, 1989',
    offerStanding: 'Construction',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 1989, month: 6, day: 15),
        valueAfterCents: 500000,
        feeCents: 10000,
        note:
            'The equipment trust closed, and the fees '
            'landed.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1994, month: 12, day: 15),
        valueAfterCents: 500000,
        note:
            'Serial principal and dividend warrants paid '
            'at each maturity to this day.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 1999, month: 12, day: 15),
        valueAfterCents: 500000,
        note:
            'The serials retired or retiring on schedule '
            'at par at the era\u2019s end: the collateral '
            'was the security, in the era of the '
            'convergence trade as in the era of the crash.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E6-06 — an original-issue high-yield debenture, the
  // collapse cohort (1989) (the desk's specific line
  // CONSTRUCTION on a DOCUMENTED class and its documented
  // course; the outcome DOCUMENTED in its class and
  // proportions). Negotiated — High-Yield: Offer Range
  // $5,000–$25,000 (T-2); allottedCents carries the floor.
  // ------------------------------------------------------------
  VentureRecord(
    id: 'original-issue-high-yield-collapse-cohort-1989',
    catalogRef: 'E6-06',
    name: 'An Original-Issue High-Yield Debenture',
    instrumentLine:
        'Subordinated Debentures of the Collapse '
        'Cohort, Placed by Negotiation',
    offerDate: GameDate(year: 1989, month: 1, day: 1),
    closingDate: GameDate(year: 1989, month: 6, day: 15),
    allottedCents: 500000,
    roleConferred: 'Participant — Negotiated Placement',
    offerCopy:
        'A participation, by negotiated placement, in an '
        'original-issue high-yield debenture of the '
        'market\u2019s last full year at its peak size — '
        'new issuance of twenty-seven billion in 1988, the '
        'buyers the standing institutional network, the '
        'issuers in the main the leveraged companies of '
        'the takeover decade\u2019s second half. To the '
        'standing houses the paper reads as it has since '
        '1977 — paper that should not exist, at eleven and '
        'twelve percent — and the record carries a second '
        'sentence the 1977 record did not: the issuers are '
        'no longer growing companies the banks would not '
        'finance; they are the decade\u2019s own buyouts, '
        'refinancing themselves, and the difference is in '
        'the circulars for any house that reads them.',
    citation:
        'Federal Reserve Bank of Cleveland (The '
        'High-Yield Debt Market: 1980\u20131990), Apr 1990 '
        '\u00b7 Stern Business (The Action in High-Yield '
        'Bond Markets), Spring 2001',
    offerStanding: 'Construction',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 1989, month: 6, day: 15),
        valueAfterCents: 500000,
        feeCents: 10000,
        note:
            'The placement was taken, and the placement '
            'fee landed.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1990, month: 2, day: 13),
        valueAfterCents: 200000,
        note:
            'Drexel Burnham Lambert, the high-yield '
            'market\u2019s maker, files Chapter 11 this '
            'day: prices of lower-grade bonds have declined '
            'sharply for five months, secondary buyers are '
            'difficult to find, and the market\u2019s '
            'liquidity stands revealed as one house\u2019s '
            'balance sheet.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 1999, month: 12, day: 15),
        valueAfterCents: 150000,
        note:
            'The cohort\u2019s paper was carried through '
            'the default wave of 1990 and 1991 — above '
            'eighteen billion of defaults in each year, at '
            'rates above ten percent of the market — to a '
            'fraction of cost in the main: a fallen record, '
            'set in the book to date the fall, and not to '
            'condemn the form.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E6-07 — Cisco Systems, Inc. initial public offering
  // (February 1990) (DOCUMENTED in offer and in outcome
  // within the era). Fixed Ticket (T-1).
  // ------------------------------------------------------------
  VentureRecord(
    id: 'cisco-systems-offering-1990',
    catalogRef: 'E6-07',
    name: 'Cisco Systems, Inc.',
    instrumentLine:
        'Initial Public Offering at \$18 a Share',
    offerDate: GameDate(year: 1990, month: 2, day: 16),
    closingDate: GameDate(year: 1990, month: 2, day: 16),
    allottedCents: 500000,
    offerCopy:
        'Cisco Systems — the maker of the multiprotocol '
        'router, founded in 1984 by Leonard Bosack and '
        'Sandy Lerner of Stanford — offers its shares at '
        'eighteen dollars, the company standing at a market '
        'value of two hundred and twenty-four million at '
        'the offering, listed on the NASDAQ. A six-year-old '
        'maker of black boxes with an unpronounceable '
        'product, in a week when the financial pages carry '
        'a bankruptcy — and the verifiable assets are the '
        'revenues, the installed base at the universities '
        'and the agencies, and a protocol problem every '
        'network manager in the country can describe.',
    citation:
        'Cisco Systems, Inc. (company record), 1990 '
        '\u00b7 The Motley Fool (Searching for 40,000% '
        'Returns), Feb 2005',
    offerStanding: 'Documented',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 1990, month: 2, day: 16),
        valueAfterCents: 500000,
        feeCents: 15000,
        note:
            'The offering closed, and the selling '
            'concession landed.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1991, month: 12, day: 15),
        valueAfterCents: 400000,
        note:
            'The bear market and the recession: the '
            'retained allotment is carried through both on '
            'a business whose order book the record shows '
            'growing through the downturn.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1997, month: 12, day: 15),
        valueAfterCents: 2000000,
        note:
            'The wire\u2019s arrival has made this '
            'company\u2019s equipment the era\u2019s picks '
            'and shovels, and the market prices it as such.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 1999, month: 12, day: 15),
        valueAfterCents: 4000000,
        note:
            'The holding stands at a very large multiple '
            'of cost at the era\u2019s end: three days '
            'after the high-yield market\u2019s maker '
            'filed, the calendar sold the company that '
            'would wire the next decade, at eighteen '
            'dollars, to whoever still had capital and read '
            'circulars.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E6-08 — a Rule 144A private placement (1991) (the
  // desk's specific line CONSTRUCTION on a DOCUMENTED
  // regime and its documented terms; the outcome
  // DOCUMENTED by class). Negotiated — 144A, from
  // April 30, 1990: Offer Range $5,000–$25,000 (T-4);
  // allottedCents carries the range's floor. The regime
  // stands in this data form entire — the desk build keys
  // no regime in code (see the header note) — and the
  // desk's line stands through its bank's or its
  // correspondent's institutional account, the firm
  // standing below the rule's $100 million qualified-buyer
  // line in its own right, on the Era 5 pattern for forms
  // the desk joins at one remove.
  // ------------------------------------------------------------
  VentureRecord(
    id: 'rule-144a-private-placement-1991',
    catalogRef: 'E6-08',
    name: 'A Rule 144A Private Placement',
    instrumentLine:
        'Restricted Debentures of a Growing '
        'Industrial Issuer, Placed Without Registration',
    offerDate: GameDate(year: 1991, month: 1, day: 1),
    closingDate: GameDate(year: 1991, month: 6, day: 15),
    allottedCents: 500000,
    roleConferred: 'Participant — Negotiated Placement',
    offerCopy:
        'A participation in a private placement of '
        'restricted debentures of a growing industrial '
        'issuer, sold without registration under the new '
        'institutional resale regime — Rule 144A, adopted '
        'by the Commission on the nineteenth of April 1990 '
        'and effective the thirtieth of April 1990, under '
        'which restricted securities may be resold freely '
        'among qualified institutional buyers, institutions '
        'owning and investing a hundred million of '
        'securities or more. The desk\u2019s line stands '
        'through its bank\u2019s or its correspondent\u2019s '
        'institutional account. A private deal with a new '
        'promise stapled to it — that the paper can be '
        'traded among institutions as if it were public, '
        'without ever having been registered — and the '
        'skepticism is the standing houses\u2019 own: a '
        'market that exists by a safe harbor\u2019s terms '
        'can be unmade by the same hand.',
    citation:
        'Securities and Exchange Commission (Release '
        'No. 33-6862), Apr 1990 \u00b7 Federal Register, '
        'Apr 30, 1990 \u00b7 Fordham Law Review, 1992',
    offerStanding: 'Construction',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 1991, month: 6, day: 15),
        valueAfterCents: 500000,
        feeCents: 10000,
        note:
            'The placement was taken, and the placement '
            'fee landed.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1993, month: 12, day: 15),
        valueAfterCents: 475000,
        note:
            'The private market is building: the retained '
            'line is serviced at every date, its marks '
            'carrying the restricted form\u2019s discount '
            'through the recovery.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 1999, month: 12, day: 15),
        valueAfterCents: 475000,
        note:
            'The income won at institutional rates, the '
            'retained stake standing whole in principal and '
            'marked below the public market\u2019s '
            'equivalent paper at every date for its form: a '
            'mixed record, and the record that dates the '
            'door — from this record forward the catalog '
            'carries a fourth sizing regime.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E6-09 — a seasoned shelf takedown (1992) (the desk's
  // specific line CONSTRUCTION on a DOCUMENTED form and its
  // documented 1992 easing; the outcome DOCUMENTED by
  // class). Negotiated — Shelf: Offer Range $5,000–$50,000
  // (T-3); allottedCents carries the range's floor.
  // ------------------------------------------------------------
  VentureRecord(
    id: 'seasoned-shelf-takedown-1992',
    catalogRef: 'E6-09',
    name: 'A Seasoned Shelf Takedown',
    instrumentLine:
        'Senior Notes of a Large Seasoned Issuer, '
        'Taken Down off the Shelf Registration',
    offerDate: GameDate(year: 1992, month: 1, day: 1),
    closingDate: GameDate(year: 1992, month: 6, day: 15),
    allottedCents: 500000,
    roleConferred: 'Participant — Negotiated Take-Down',
    offerCopy:
        'A takedown of senior notes of a large seasoned '
        'issuer off its standing shelf registration — the '
        'form this desk\u2019s book dates to the third of '
        'March 1982 — in the year the Commission eases the '
        'shelf\u2019s eligibility requirements and permits '
        'an issuer to register several classes of '
        'securities on a single registration statement. '
        'Housekeeping at speed: a great issuer, a standing '
        'registration, a price set in an afternoon — the '
        'revolutionary instrument of 1982 become, in ten '
        'years, the way the market\u2019s best names borrow '
        'on a Tuesday.',
    citation:
        'European Financial Management (Accelerated '
        'Equity Offers and Firm Quality), 2011 \u00b7 Gao '
        'and Ritter (seasoned offering record), 2010',
    offerStanding: 'Construction',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 1992, month: 6, day: 15),
        valueAfterCents: 500000,
        feeCents: 10000,
        note:
            'The take-down was taken, and the placement '
            'fee landed.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1994, month: 12, day: 15),
        valueAfterCents: 400000,
        note:
            'The bond market\u2019s break: the '
            'class\u2019s marks have fallen with every long '
            'instrument, and recovered with them.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 1999, month: 12, day: 15),
        valueAfterCents: 500000,
        note:
            'Performing at par at the era\u2019s end: the '
            'shelf door stood open through the era entire, '
            'widened once on a dated ruling of the '
            'Commission, and the desk\u2019s seasoned paper '
            'walked through it on negotiated terms as a '
            'matter of routine.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E6-10 — Starbucks Corporation initial public offering
  // (June 1992) (DOCUMENTED in offer and in outcome within
  // the era). Fixed Ticket (T-1).
  // ------------------------------------------------------------
  VentureRecord(
    id: 'starbucks-offering-1992',
    catalogRef: 'E6-10',
    name: 'Starbucks Corporation',
    instrumentLine:
        'Initial Public Offering at \$17 a Share',
    offerDate: GameDate(year: 1992, month: 6, day: 26),
    closingDate: GameDate(year: 1992, month: 6, day: 26),
    allottedCents: 500000,
    offerCopy:
        'Starbucks Corporation — the Seattle coffeehouse '
        'company, founded in 1971 as a roaster and remade '
        'from 1987 under Howard Schultz — offers its '
        'shares at seventeen dollars, listed on the '
        'NASDAQ. A regional chain selling expensive coffee '
        'to a recession\u2019s survivors — a luxury habit '
        'at seventeen dollars a share — and the verifiable '
        'assets are the store economics, unit by unit, in '
        'the circular\u2019s own statements, and a waiting '
        'line at the first shops any visiting holder can '
        'stand in.',
    citation:
        'Starbucks Corporation (investor record), 1992 '
        '\u00b7 Ritter (IPO statistics), 2026',
    offerStanding: 'Documented',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 1992, month: 6, day: 26),
        valueAfterCents: 500000,
        feeCents: 15000,
        note:
            'The offering closed, and the selling '
            'concession landed.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1992, month: 6, day: 26),
        valueAfterCents: 625000,
        note:
            'The shares have risen about a quarter on '
            'their first day.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1997, month: 12, day: 15),
        valueAfterCents: 1500000,
        note:
            'The retained allotment is carried through '
            'the concept\u2019s national career.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 1999, month: 12, day: 15),
        valueAfterCents: 2500000,
        note:
            'The holding stands at a large multiple of '
            'cost at the era\u2019s end: the calendar of '
            '1992 sold a coffee chain at seventeen dollars '
            'in the same form it sold everything else, and '
            'the desk\u2019s work was the reading, and not '
            'the form.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E6-11 — a cellular and cable high-yield debenture
  // (1992) (the desk's specific line CONSTRUCTION on a
  // DOCUMENTED class and its documented revival; the
  // outcome DOCUMENTED in its class and proportions).
  // Negotiated — High-Yield: Offer Range $5,000–$25,000
  // (T-2); allottedCents carries the range's floor.
  // ------------------------------------------------------------
  VentureRecord(
    id: 'cellular-cable-high-yield-1992',
    catalogRef: 'E6-11',
    name: 'A Cellular and Cable High-Yield Debenture',
    instrumentLine:
        'Subordinated Debentures of the Revival '
        'Cohort, Placed by Negotiation',
    offerDate: GameDate(year: 1992, month: 1, day: 1),
    closingDate: GameDate(year: 1992, month: 6, day: 15),
    allottedCents: 500000,
    roleConferred: 'Participant — Negotiated Placement',
    offerCopy:
        'A participation, by negotiated placement, in an '
        'original-issue high-yield debenture of the '
        'revival\u2019s first full year — new issuance '
        'recovering from about ten billion in 1991 toward '
        'the decade\u2019s great volumes, the buyers the '
        'rebuilt institutional network, the issuers in the '
        'documented main the growth companies of the '
        'form\u2019s first life returned: cable systems, '
        'cellular carriers, and gaming houses building '
        'networks the investment-grade calendar will not '
        'finance whole. A survivor\u2019s market — the form '
        'disgraced, its maker bankrupt, its paper cheap — '
        'and the record carries the other sentence entire: '
        'the networks the form financed in its first life '
        'are standing and billing, and the second '
        'life\u2019s issuers are building the same kind of '
        'asset at the first life\u2019s rates.',
    citation:
        'Stern Business (The Action in High-Yield Bond '
        'Markets), Spring 2001 \u00b7 Federal Reserve Bank '
        'of Cleveland, Apr 1990',
    offerStanding: 'Construction',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 1992, month: 6, day: 15),
        valueAfterCents: 500000,
        feeCents: 10000,
        note:
            'The placement was taken, and the placement '
            'fee landed.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1994, month: 12, day: 15),
        valueAfterCents: 400000,
        note:
            'The bond break: the class\u2019s marks have '
            'fallen, and recovered.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1998, month: 12, day: 15),
        valueAfterCents: 475000,
        note:
            'The market this paper helped refound stands '
            'larger than the market that died in 1990, at '
            'sizes no holder of 1992 imagined.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 1999, month: 12, day: 15),
        valueAfterCents: 475000,
        note:
            'The income won at the revival\u2019s rates, '
            'the retained stake standing whole in principal '
            'on a going issuer and marked through two '
            'storms to get there: a mixed record.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E6-12 — Boston Chicken, Inc. initial public offering
  // (November 1993) (DOCUMENTED in offer and in outcome
  // entire). Fixed Ticket (T-1).
  // ------------------------------------------------------------
  VentureRecord(
    id: 'boston-chicken-offering-1993',
    catalogRef: 'E6-12',
    name: 'Boston Chicken, Inc.',
    instrumentLine:
        '1,900,000 Shares at \$20 a Share',
    offerDate: GameDate(year: 1993, month: 11, day: 9),
    closingDate: GameDate(year: 1993, month: 11, day: 9),
    allottedCents: 500000,
    offerCopy:
        'Boston Chicken — the rotisserie-chicken '
        'restaurant company, founded in 1985 in Newton, '
        'Massachusetts, and expanded at speed under a '
        'franchising programme — offers a million nine '
        'hundred thousand shares at twenty dollars. The '
        'next great American restaurant chain, on the '
        'season\u2019s reading: a home-meal replacement '
        'concept, lines at the counters, the most wanted '
        'issue of its season — and the record\u2019s '
        'counterweight stands published in its own '
        'prospectus: the company\u2019s earnings run on '
        'franchise fees and on interest from the developers '
        'it finances, a structure a careful house can trace '
        'in an afternoon.',
    citation:
        'Beck v. Boston Chicken, Inc. (Delaware '
        'Supreme Court record), Aug 1996 \u00b7 The Motley '
        'Fool (Boston Chicken Autopsy), Oct 1998',
    offerStanding: 'Documented',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 1993, month: 11, day: 9),
        valueAfterCents: 500000,
        feeCents: 15000,
        note:
            'The offering closed, and the selling '
            'concession landed; the shares opened at '
            'forty-five and closed their first day at '
            'forty-eight and a half, the most active issue '
            'on the NASDAQ that day.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1996, month: 12, day: 15),
        valueAfterCents: 1000000,
        note:
            'The shares stand at their high, about '
            'forty-one dollars and a half split-adjusted: '
            'the retained allotment is carried to its best '
            'mark on a business already lending its substance '
            'away.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1997, month: 10, day: 15),
        valueAfterCents: 210000,
        note:
            'The shares stand at eight dollars and '
            'forty-seven cents, down eighty-two percent from '
            'the offering\u2019s afterlife.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1998, month: 8, day: 15),
        valueAfterCents: 25000,
        note:
            'A charge of about four hundred million is '
            'announced against the bad loans to the '
            'franchise area developers, and the shares stand '
            'at fifty cents on the announcement.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 1998, month: 10, day: 5),
        valueAfterCents: 12500,
        note:
            'The Chapter 11 filing this day, with about '
            'nine hundred million of debt: the retained '
            'participation stands as a shareholder\u2019s '
            'claim at a fraction of cost. A fallen record — '
            'what stood underneath the first day\u2019s '
            'premium was a lender dressed as a restaurant, '
            'and the filings had said so.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E6-13 — the hot-issue crop of 1993, a class record
  // (the desk's specific line CONSTRUCTION on a DOCUMENTED
  // calendar and its documented proportions; the outcome
  // DOCUMENTED in its class and proportions). Fixed Ticket
  // (T-1).
  // ------------------------------------------------------------
  VentureRecord(
    id: 'hot-issue-crop-1993',
    catalogRef: 'E6-13',
    name: 'The Hot-Issue Crop of 1993',
    instrumentLine:
        'Shares of a Small Growth Company, First '
        'Public Offering of the 1993 Calendar',
    offerDate: GameDate(year: 1993, month: 1, day: 1),
    closingDate: GameDate(year: 1993, month: 6, day: 15),
    allottedCents: 500000,
    offerCopy:
        'A participation in a representative small '
        'offering of the year\u2019s calendar — five '
        'hundred and ten operating-company offerings in '
        '1993, the fullest calendar since 1983, average '
        'first-day returns of about twelve and a half '
        'percent, the offerings in the main small growth '
        'companies sold into the bull market\u2019s third '
        'year. A small offering reads as the bull '
        'market\u2019s ordinary furniture — a growth story, '
        'a known underwriter, a first-day premium the '
        'financial pages report as weather.',
    citation:
        'Ritter and Welch, Journal of Finance, Aug '
        '2002 \u00b7 Ritter (IPO statistics), 2026',
    offerStanding: 'Construction',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 1993, month: 6, day: 15),
        valueAfterCents: 500000,
        feeCents: 15000,
        note:
            'The offering closed, and the selling '
            'concession landed.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1994, month: 12, day: 15),
        valueAfterCents: 450000,
        note:
            'The calendar\u2019s pause: the crop\u2019s '
            'marks are carried through the rate shock.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 1999, month: 12, day: 15),
        valueAfterCents: 400000,
        note:
            'Fees won at closing across the crop, the '
            'retained stakes in the main standing below '
            'what their first seasons promised, the '
            'survivors absorbed or standing small: a mixed '
            'record, by the count\u2019s convention and by '
            'the class\u2019s own arithmetic.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E6-14 — a participation in a convergence fund, the
  // 1994 launch (the desk's participation CONSTRUCTION of
  // form, taken through a client-of-the-firm's
  // institutional account on the E6-08 pattern; the fund,
  // its launch, its capital, and its method DOCUMENTED
  // entire, and the outcome DOCUMENTED entire).
  // Negotiated — Credit / Repo in its bookkeeping form
  // (T-5): Offer Range $5,000–$25,000; allottedCents
  // carries the range's floor.
  // ------------------------------------------------------------
  VentureRecord(
    id: 'convergence-fund-participation-1994',
    catalogRef: 'E6-14',
    name: 'A Participation in a Convergence Fund',
    instrumentLine:
        'Participation in a Private Investment '
        'Partnership of the Convergence Form',
    offerDate: GameDate(year: 1994, month: 3, day: 1),
    closingDate: GameDate(year: 1994, month: 6, day: 15),
    allottedCents: 500000,
    roleConferred:
        'Participant — Negotiated Private '
        'Participation',
    offerCopy:
        'A participation in a private investment '
        'partnership of the new convergence form — '
        'Long-Term Capital Management, which begins '
        'trading this month with about a billion and ten '
        'million of capital, its partners drawn from the '
        'Salomon Brothers arbitrage desk and the '
        'universities, its method the leveraged purchase '
        'and sale of near-identical securities against the '
        'narrowing of their price differences. The '
        'desk\u2019s line stands as a participation taken '
        'through a client-of-the-firm\u2019s institutional '
        'account; a house of this size holds no direct seat '
        'at the fund\u2019s minimums. The closest thing the '
        'market offers to a sure return, on the '
        'season\u2019s reading — the finest arbitrage desk '
        'ever assembled, a method described as harvesting '
        'pennies from the world\u2019s bond markets — and '
        'the record\u2019s counterweight stands in the same '
        'accounts: the pennies are harvested with borrowed '
        'money at ratios no circular emphasizes, and the '
        'lockup means a holder watches, and does not leave.',
    citation:
        'University of Southern California '
        '(Derivatives Debacles: Orange County and LTCM), '
        '2000 \u00b7 Federal Reserve Bank of New York '
        '(LTCM rescue accounts), Sep 1998',
    offerStanding: 'Construction',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 1994, month: 6, day: 15),
        valueAfterCents: 500000,
        feeCents: 10000,
        note:
            'The participation was taken, and the '
            'participation fee landed.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1997, month: 12, day: 15),
        valueAfterCents: 750000,
        note:
            'The fund\u2019s returns of its first years '
            'stand among the finest ever recorded, and '
            'capital is returned to outside investors this '
            'month at the partners\u2019 election: the fund '
            'is made smaller and more leveraged at its own '
            'peak.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1998, month: 8, day: 17),
        valueAfterCents: 300000,
        note:
            'Russia defaults this day, and the spreads '
            'the fund owns are widening as one position.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 1998, month: 9, day: 23),
        valueAfterCents: 100000,
        note:
            'The rescue this day: fourteen banks and '
            'securities firms, gathered by the Federal '
            'Reserve Bank of New York, put three billion '
            'six hundred and twenty-five million into the '
            'fund for ninety percent of it, against losses '
            'of about four billion six hundred million on '
            'four billion eight hundred million of capital. '
            'The retained participation stands in a fund '
            'nine tenths owned by its lenders, at a fraction '
            'of its marks of the previous winter: a fallen '
            'record.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E6-15 — a line in a county investment pool's financing
  // (1994) (the desk's line CONSTRUCTION of form, a small
  // participation in paper of the pool's financing chain
  // taken through its bank; the pool, its size, its
  // leverage, and its course DOCUMENTED entire, and the
  // outcome DOCUMENTED entire). Negotiated — Credit /
  // Repo (T-5 in its form, T-1 in its figure).
  // ------------------------------------------------------------
  VentureRecord(
    id: 'county-investment-pool-line-1994',
    catalogRef: 'E6-15',
    name: 'A Line in a County Investment Pool',
    instrumentLine:
        'Participation in the Short-Term Financing '
        'of a County Investment Pool',
    offerDate: GameDate(year: 1994, month: 1, day: 1),
    closingDate: GameDate(year: 1994, month: 6, day: 15),
    allottedCents: 500000,
    roleConferred:
        'Participant — Participation in the Pooled '
        'Financing',
    offerCopy:
        'A participation in the short-term financing '
        'standing behind a great county\u2019s investment '
        'pool — the Orange County Investment Pool, holding '
        'about seven billion five hundred million deposited '
        'by the county and some hundred and ninety cities, '
        'school districts, and public bodies, its treasurer '
        'having leveraged the deposits through reverse '
        'repurchase agreements into about twenty billion '
        'five hundred million of bonds and structured notes. '
        'The desk\u2019s line is a small participation in '
        'paper of the pool\u2019s financing chain, taken '
        'through its bank; no circular of the standing kind '
        'exists. A public fund with a quarter-century\u2019s '
        'record of the country\u2019s best municipal '
        'returns — and the record\u2019s counterweight is '
        'arithmetic any house can do: returns of that size, '
        'on deposits of that kind, are not earned; they are '
        'borrowed, and the borrowing stands in the '
        'pool\u2019s own published positions.',
    citation:
        'University of Southern California '
        '(Derivatives Debacles), 2000 \u00b7 Jorion '
        '(Orange County post-mortem), 1995',
    offerStanding: 'Construction',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 1994, month: 6, day: 15),
        valueAfterCents: 500000,
        feeCents: 10000,
        note:
            'The line was taken, and the fees landed.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1994, month: 11, day: 15),
        valueAfterCents: 400000,
        note:
            'The rate rises of the year: the collateral '
            'calls are consuming the pool\u2019s cash.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1994, month: 12, day: 1),
        valueAfterCents: 375000,
        note:
            'The pool\u2019s losses are announced at a '
            'billion seven hundred million this day, and '
            'the treasurer resigns the same day.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 1999, month: 12, day: 15),
        valueAfterCents: 375000,
        note:
            'The county has stood out of bankruptcy since '
            'June 1995, the pool\u2019s account standing '
            'fixed at its loss with the recoveries '
            'litigation running on: the retained line '
            'stands carried to the fraction the fixing left. '
            'A fallen record.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E6-16 — Netscape Communications Corporation initial
  // public offering (August 1995) (DOCUMENTED in offer and
  // in outcome within the era). Fixed Ticket (T-1).
  // ------------------------------------------------------------
  VentureRecord(
    id: 'netscape-offering-1995',
    catalogRef: 'E6-16',
    name: 'Netscape Communications Corporation',
    instrumentLine:
        '5,000,000 Shares at \$28 a Share',
    offerDate: GameDate(year: 1995, month: 8, day: 9),
    closingDate: GameDate(year: 1995, month: 8, day: 9),
    allottedCents: 500000,
    offerCopy:
        'Netscape Communications — the maker of the '
        'Navigator browser, founded in April 1994 by Marc '
        'Andreessen and Jim Clark, sixteen months old and '
        'unprofitable at the offering — offers five million '
        'shares at twenty-eight dollars, the price having '
        'been doubled from the fourteen-dollar range the '
        'prospectus first carried. A company giving its '
        'product away, selling the word internet itself — '
        'and the record\u2019s counterweight is checkable '
        'by any house with a modem: the software stands on '
        'every new machine, the standard it sets is the one '
        'the era\u2019s commerce is being built to, and the '
        'offering\u2019s own range has doubled in three '
        'weeks on the book the underwriters built.',
    citation:
        'Ritter (IPOs Doubling on the First Day), 2026 '
        '\u00b7 The Financier (Boom, Bust, Boom: Internet '
        'Company Valuations), 2006',
    offerStanding: 'Documented',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 1995, month: 8, day: 9),
        valueAfterCents: 500000,
        feeCents: 15000,
        note:
            'The offering closed, and the selling '
            'concession landed.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1995, month: 8, day: 9),
        valueAfterCents: 1040000,
        note:
            'The first day entire: the shares opened at '
            'seventy-one, touched seventy-four and three '
            'quarters, and closed at fifty-eight and a '
            'quarter — the era\u2019s signature in a single '
            'session.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1997, month: 12, day: 15),
        valueAfterCents: 600000,
        note:
            'The browser war: the retained allotment is '
            'carried through the challenger\u2019s answer, '
            'given away with its operating system, on a '
            'company whose product the record shows becoming '
            'the era\u2019s doorway even as its price for '
            'the doorway falls.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 1999, month: 12, day: 15),
        valueAfterCents: 750000,
        note:
            'The holding stands above cost in the '
            'acquirer\u2019s shares — the sale to America '
            'Online, announced in November 1998 at about '
            'four billion two hundred million in stock and '
            'completed in March of this year, having '
            'converted it — the original company absorbed: '
            'a mixed record.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E6-17 — Lucent Technologies Inc. initial public
  // offering (April 1996) (DOCUMENTED in offer and in
  // outcome within the era). Fixed Ticket (T-1).
  // ------------------------------------------------------------
  VentureRecord(
    id: 'lucent-technologies-offering-1996',
    catalogRef: 'E6-17',
    name: 'Lucent Technologies Inc.',
    instrumentLine:
        '112,037,037 Shares at \$27 a Share',
    offerDate: GameDate(year: 1996, month: 4, day: 4),
    closingDate: GameDate(year: 1996, month: 4, day: 4),
    allottedCents: 500000,
    offerCopy:
        'Lucent Technologies — the systems and technology '
        'businesses of AT&T, Western Electric and Bell '
        'Laboratories among them, standing with twenty '
        'billion of annual sales at its birth — offers a '
        'hundred and twelve million shares at twenty-seven '
        'dollars, raising about three billion and twenty '
        'million, the largest initial public offering in '
        'the country\u2019s history to this morning, the '
        'underwriting discount standing at a dollar and '
        'five cents a share in the prospectus\u2019s own '
        'table. The telephone system\u2019s own factory '
        'going public — Bell Laboratories, the '
        'transistor\u2019s house, at twenty-seven dollars '
        '— and the skepticism is the conglomerate\u2019s '
        'own history in reverse: a division set free at '
        'the top of its industry\u2019s greatest building '
        'season, priced by a parent that keeps four fifths '
        'of it.',
    citation:
        'Lucent Technologies Inc. (prospectus, Form '
        '424B1), Apr 1996 \u00b7 RCR Wireless (Lucent IPO), '
        'Apr 1996',
    offerStanding: 'Documented',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 1996, month: 4, day: 4),
        valueAfterCents: 500000,
        feeCents: 15000,
        note:
            'The offering closed, and the selling '
            'concession landed; the shares closed their '
            'first day at thirty dollars and five eighths.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1998, month: 12, day: 15),
        valueAfterCents: 1000000,
        note:
            'The retained allotment is carried through '
            'the build-out the offering financed.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 1999, month: 12, day: 15),
        valueAfterCents: 1500000,
        note:
            'The holding stands well above cost at the '
            'era\u2019s end: the largest sale of the century '
            'to its morning was a hundred-year-old telephone '
            'works, priced at twenty-seven dollars, '
            'distributed through the standing syndicate.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E6-18 — Yahoo! Inc. initial public offering (April
  // 1996) (DOCUMENTED in offer and in outcome within the
  // era). Fixed Ticket (T-1).
  // ------------------------------------------------------------
  VentureRecord(
    id: 'yahoo-offering-1996',
    catalogRef: 'E6-18',
    name: 'Yahoo! Inc.',
    instrumentLine:
        '2,600,000 Shares at \$13 a Share',
    offerDate: GameDate(year: 1996, month: 4, day: 12),
    closingDate: GameDate(year: 1996, month: 4, day: 12),
    allottedCents: 500000,
    offerCopy:
        'Yahoo! — the directory of the World Wide Web, '
        'founded in 1994 by Jerry Yang and David Filo — '
        'offers two million six hundred thousand shares at '
        'thirteen dollars. Two men\u2019s list of links, '
        'given away free, against the era\u2019s great media '
        'houses — and the verifiable assets are the '
        'traffic, doubling on the record\u2019s own counts, '
        'and a word becoming a verb in the era\u2019s mouth '
        'while the underwriters price it.',
    citation:
        'Ritter (IPOs Doubling on the First Day), 2026 '
        '\u00b7 Yahoo! Inc. (company record), 1996',
    offerStanding: 'Documented',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 1996, month: 4, day: 12),
        valueAfterCents: 500000,
        feeCents: 15000,
        note:
            'The offering closed, and the selling '
            'concession landed.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1996, month: 4, day: 12),
        valueAfterCents: 1250000,
        note:
            'The first day entire: the shares closed at '
            'thirty-three dollars, the company valued at '
            'about eight hundred and fifty million at the '
            'close — a directory of other men\u2019s pages, '
            'valued for showing the way to them.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1998, month: 12, day: 15),
        valueAfterCents: 2500000,
        note:
            'The retained allotment is carried through '
            'the portal\u2019s career.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 1999, month: 12, day: 15),
        valueAfterCents: 5000000,
        note:
            'The holding stands at a very large multiple '
            'of cost at the era\u2019s end.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E6-19 — Amazon.com, Inc. initial public offering (May
  // 1997) (DOCUMENTED in offer and in outcome within the
  // era). Fixed Ticket (T-1).
  // ------------------------------------------------------------
  VentureRecord(
    id: 'amazon-offering-1997',
    catalogRef: 'E6-19',
    name: 'Amazon.com, Inc.',
    instrumentLine:
        'Initial Public Offering at \$18 a Share',
    offerDate: GameDate(year: 1997, month: 5, day: 15),
    closingDate: GameDate(year: 1997, month: 5, day: 15),
    allottedCents: 500000,
    offerCopy:
        'Amazon.com — the online bookseller, founded in '
        '1994 by Jeff Bezos, selling books over the wire '
        'since July 1995 — offers its shares at eighteen '
        'dollars, raising fifty-four million, the company '
        'valued at about four hundred and thirty-eight '
        'million at the offering, its revenues having grown '
        'from about five hundred thousand in 1995 to just '
        'under sixteen million in 1996. A website selling '
        'the one product every town already sells, at a '
        'discount, by post, against a chain of superstores '
        'on every highway — and the verifiable assets are '
        'the growth, thirty-two-fold in a year in the '
        'circular\u2019s own figures, and a founder who '
        'tells his holders in writing that the losses are '
        'the plan.',
    citation:
        'Amazon.com, Inc. (company record), 1997 '
        '\u00b7 Commoncog (How Amazon Survived), 2023',
    offerStanding: 'Documented',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 1997, month: 5, day: 15),
        valueAfterCents: 500000,
        feeCents: 15000,
        note:
            'The offering closed, and the selling '
            'concession landed.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1997, month: 5, day: 15),
        valueAfterCents: 665000,
        note:
            'The shares have risen about a third on their '
            'first day — a modest mark beside the '
            'season\u2019s, and the record carries the '
            'proportion plainly.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1998, month: 12, day: 15),
        valueAfterCents: 1500000,
        note:
            'The widening: the retained allotment is '
            'carried through the era\u2019s full re-pricing '
            'of the wire\u2019s commerce.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 1999, month: 12, day: 15),
        valueAfterCents: 3000000,
        note:
            'The holding stands at a large multiple of '
            'cost at the era\u2019s end: a bookseller with '
            'sixteen million of sales and no profits, sold '
            'plainly at eighteen dollars with its losses '
            'printed in its own circular, was the '
            'era\u2019s soundest kind of risk, because the '
            'circular had hidden nothing.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E6-20 — an emerging-market dollar bond (1997) (the
  // desk's specific line CONSTRUCTION on a DOCUMENTED class
  // and its documented course; the outcome DOCUMENTED in
  // its class and proportions). Negotiated — High-Yield in
  // its pricing class: Offer Range $5,000–$25,000 (T-2 in
  // its figure, the placement's form governing);
  // allottedCents carries the range's floor.
  // ------------------------------------------------------------
  VentureRecord(
    id: 'emerging-market-dollar-bond-1997',
    catalogRef: 'E6-20',
    name: 'An Emerging-Market Dollar Bond',
    instrumentLine:
        'Dollar Bond of an Asian Sovereign or Its '
        'Standing Agency, Placed by Negotiation',
    offerDate: GameDate(year: 1997, month: 1, day: 1),
    closingDate: GameDate(year: 1997, month: 6, day: 15),
    allottedCents: 500000,
    roleConferred: 'Participant — Negotiated Placement',
    offerCopy:
        'A participation in a dollar bond of an Asian '
        'sovereign or its standing agency, of the calendar '
        'in which the emerging world\u2019s dollar paper '
        'sells at the narrowest spreads of its history — '
        'the Thai baht standing pegged to the dollar as it '
        'has for a decade, the region\u2019s growth the '
        'era\u2019s standing miracle on every account. The '
        'era\u2019s standing compromise, on its reading: '
        'emerging growth at developed-world documentation, '
        'a spread over Treasuries for a peg that has held '
        'ten years — and the record\u2019s counterweight '
        'stands in the region\u2019s own published reserves '
        'and its property markets\u2019 prices, in the same '
        'newspapers that carry the offering.',
    citation:
        'International Monetary Fund (Asian crisis '
        'record), 1997\u20131998 \u00b7 Federal Reserve Bank '
        'of New York (1998 crisis accounts), 1998',
    offerStanding: 'Construction',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 1997, month: 6, day: 15),
        valueAfterCents: 500000,
        feeCents: 10000,
        note:
            'The placement was taken, and the placement '
            'fee landed.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1997, month: 12, day: 15),
        valueAfterCents: 300000,
        note:
            'The crisis: the baht was floated on the '
            'second of July and fell, the contagion ran '
            'through the region by the autumn, and the '
            'retained line is marked down with the whole '
            'class, its coupons paid beneath the marks.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1998, month: 8, day: 17),
        valueAfterCents: 200000,
        note:
            'Russia defaults and devalues this day: the '
            'second repricing, every emerging credit on the '
            'board marked together, the strongest with the '
            'weakest.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 1999, month: 12, day: 15),
        valueAfterCents: 200000,
        note:
            'The retained stake stands at a fraction of '
            'cost at the era\u2019s end on the class\u2019s '
            'own marks: a fallen record. The name was a '
            'country\u2019s, the peg was the security, and '
            'the peg was a policy.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E6-21 — Conoco Inc. initial public offering (October
  // 1998) (DOCUMENTED in offer — the month, the size, and
  // the standing as the largest sale yet made; the
  // per-share terms stand at the catalog's U-4 — and in
  // outcome within the era). Fixed Ticket (T-1).
  // ------------------------------------------------------------
  VentureRecord(
    id: 'conoco-offering-1998',
    catalogRef: 'E6-21',
    name: 'Conoco Inc.',
    instrumentLine:
        'Initial Public Offering of About \$4.4 '
        'Billion — the Largest Sale Yet Made',
    offerDate: GameDate(year: 1998, month: 10, day: 1),
    closingDate: GameDate(year: 1998, month: 10, day: 15),
    allottedCents: 500000,
    offerCopy:
        'Conoco — the petroleum business of E. I. du Pont '
        'de Nemours and Company, offered to the public in '
        'the parent\u2019s separation of it — in an offering '
        'of about four billion four hundred million, the '
        'largest initial public offering in the '
        'country\u2019s history to this date. The offering '
        'is made in the autumn the calendar has shut: six '
        'weeks after the Russian default, four weeks after '
        'the great fund\u2019s rescue, in the season '
        'offerings are being withdrawn whole. A great asset '
        'sold in a frightened market by a parent in a hurry '
        'to be a chemical company: size as its own argument, '
        'at a season when size is the only argument still '
        'selling.',
    citation:
        'Hale and Dorr (The 1999 IPO Report), 1999 '
        '\u00b7 WilmerHale (Internet IPOs Conclude a '
        'Sensational Year in 1999), Dec 1999',
    offerStanding: 'Documented',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 1998, month: 10, day: 15),
        valueAfterCents: 500000,
        feeCents: 15000,
        note:
            'The offering closed, and the selling '
            'concession landed.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1999, month: 6, day: 15),
        valueAfterCents: 550000,
        note:
            'The retained allotment is carried through '
            'the energy recovery.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 1999, month: 12, day: 15),
        valueAfterCents: 600000,
        note:
            'The holding stands whole and above cost at '
            'the era\u2019s end: the largest sale in the '
            'country\u2019s history to its date was made not '
            'in the boom\u2019s weather but in its worst '
            'month, by an oil company.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E6-22 — eBay Inc. initial public offering (September
  // 1998) (DOCUMENTED in offer and in outcome within the
  // era). Fixed Ticket (T-1).
  // ------------------------------------------------------------
  VentureRecord(
    id: 'ebay-offering-1998',
    catalogRef: 'E6-22',
    name: 'eBay Inc.',
    instrumentLine:
        '3,500,000 Shares at \$18 a Share',
    offerDate: GameDate(year: 1998, month: 9, day: 24),
    closingDate: GameDate(year: 1998, month: 9, day: 24),
    allottedCents: 500000,
    offerCopy:
        'eBay — the online auction house, founded in 1995 '
        'by Pierre Omidyar as AuctionWeb — offers three '
        'million five hundred thousand shares at eighteen '
        'dollars. The offering is priced in a hard week in '
        'the markets. A flea market on the wire, on the '
        'standing reading — no inventory, no warehouses, a '
        'fee for other men\u2019s sales — and the '
        'verifiable assets are the profits, printed in the '
        'circular of an internet company that has never '
        'needed to explain a loss, and a growth rate the '
        'same pages carry.',
    citation:
        'Ritter (IPOs Doubling on the First Day), 2026 '
        '\u00b7 eBay Inc. (company record), 1998',
    offerStanding: 'Documented',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 1998, month: 9, day: 24),
        valueAfterCents: 500000,
        feeCents: 15000,
        note:
            'The offering closed, and the selling '
            'concession landed.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1998, month: 9, day: 24),
        valueAfterCents: 1312500,
        note:
            'The first day entire: the shares closed at '
            'forty-seven dollars and three eighths, a gain '
            'of about a hundred and sixty-three percent.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1999, month: 6, day: 15),
        valueAfterCents: 2500000,
        note:
            'The retained allotment is carried through '
            'the boom\u2019s full career.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 1999, month: 12, day: 15),
        valueAfterCents: 4000000,
        note:
            'The holding stands at a very large multiple '
            'of cost at the era\u2019s end.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E6-23 — theglobe.com, inc. initial public offering
  // (November 1998) (DOCUMENTED in offer and in outcome
  // within the era). Fixed Ticket (T-1).
  // ------------------------------------------------------------
  VentureRecord(
    id: 'theglobe-offering-1998',
    catalogRef: 'E6-23',
    name: 'theglobe.com, inc.',
    instrumentLine:
        '3,100,000 Shares at \$9 a Share',
    offerDate: GameDate(year: 1998, month: 11, day: 13),
    closingDate: GameDate(year: 1998, month: 11, day: 13),
    allottedCents: 500000,
    offerCopy:
        'theglobe.com — an online community and chat '
        'company, founded in 1995 by two Cornell students '
        '— offers three million one hundred thousand shares '
        'at nine dollars. The company\u2019s revenues for '
        'the first half of 1998 stand at a million two '
        'hundred thousand against a loss of five million '
        'eight hundred thousand. The wire\u2019s town '
        'square, on the season\u2019s reading — community, '
        'the era\u2019s own word for what it is building — '
        'and the record\u2019s counterweight stands in the '
        'same circular: the revenue, the loss, and the '
        'arithmetic between them.',
    citation:
        'Ritter (IPOs Doubling on the First Day), 2026 '
        '\u00b7 TheStreet (VA Linux Smashes IPO Record), '
        'Dec 1999',
    offerStanding: 'Documented',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 1998, month: 11, day: 13),
        valueAfterCents: 500000,
        feeCents: 15000,
        note:
            'The offering closed, and the selling '
            'concession landed.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1998, month: 11, day: 13),
        valueAfterCents: 3525000,
        note:
            'The first day entire: the shares opened at '
            'eighty-seven, touched ninety-seven, and closed '
            'at sixty-three and a half, a gain of six '
            'hundred and six percent, the largest first-day '
            'gain in the calendar\u2019s history to this '
            'date.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1999, month: 6, day: 15),
        valueAfterCents: 1000000,
        note:
            'The retained allotment is carried down '
            'through the year its own first day advertised, '
            'on a company whose revenues the record shows '
            'growing and whose losses grow beside them.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 1999, month: 12, day: 15),
        valueAfterCents: 750000,
        note:
            'The concession won at closing on the '
            'era\u2019s most extreme first day, the retained '
            'stake standing above its nine-dollar cost and '
            'far below every price its first week printed: a '
            'mixed record.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E6-24 — an offering that never closed (the autumn of
  // 1998) (the specific issuer CONSTRUCTION; the outcome
  // DOCUMENTED by class): the catalog's never-closed
  // record of this era, standing on E2-20's mechanism
  // entire, as E5-27 did — no fees, the commitment released
  // whole. Fixed Ticket (T-1), committed and never called.
  // ------------------------------------------------------------
  VentureRecord(
    id: 'offering-never-closed-1998',
    catalogRef: 'E6-24',
    name: 'An Offering That Never Closed',
    instrumentLine:
        'Shares of an Operating Company, Filed and '
        'Withdrawn',
    offerDate: GameDate(year: 1998, month: 8, day: 1),
    closingDate: GameDate(year: 1998, month: 12, day: 31),
    allottedCents: 500000,
    offerCopy:
        'A representative operating-company offering of '
        'the season, filed and road-shown into the late '
        'summer and autumn calendar — a calendar that made '
        'four hundred and seventy-four offerings last year '
        'and stands cut down this year, its windows '
        'standing shut for weeks at a time. The '
        'desk\u2019s commitment stands allotted and '
        'uncalled. In this season the postponements read, '
        'day by day, as weather.',
    citation:
        'Ritter (IPO statistics), 2026 \u00b7 Hale and '
        'Dorr (The 1999 IPO Report), 1999',
    offerStanding: 'Construction',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1998, month: 8, day: 17),
        valueAfterCents: 500000,
        note:
            'Russia defaults this day, and the sale is '
            'postponed, and postponed again: it has not '
            'occurred, and no fees stand earned.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1998, month: 9, day: 23),
        valueAfterCents: 500000,
        note:
            'The great fund\u2019s rescue is gathered this '
            'day in the Federal Reserve Bank of New '
            'York\u2019s rooms, and the calendar\u2019s '
            'windows stand shut around it.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 1998, month: 12, day: 31),
        valueAfterCents: 500000,
        note:
            'The offering is withdrawn unpriced, the '
            'desk\u2019s commitment returned uncommitted — '
            'nothing lost and nothing made, the record '
            'standing as the book\u2019s one never-closed '
            'line.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E6-25 — priceline.com Incorporated initial public
  // offering (March 1999) (DOCUMENTED in offer and in
  // outcome within the era). Fixed Ticket (T-1).
  // ------------------------------------------------------------
  VentureRecord(
    id: 'priceline-offering-1999',
    catalogRef: 'E6-25',
    name: 'priceline.com Incorporated',
    instrumentLine:
        '10,000,000 Shares at \$16 a Share',
    offerDate: GameDate(year: 1999, month: 3, day: 30),
    closingDate: GameDate(year: 1999, month: 3, day: 30),
    allottedCents: 500000,
    offerCopy:
        'priceline.com — the name-your-price travel '
        'seller, founded in 1997 by Jay Walker — offers ten '
        'million shares at sixteen dollars. The '
        'wire\u2019s answer to the empty airline seat, on '
        'the season\u2019s reading: a reverse auction, a '
        'price the customer names — and the record\u2019s '
        'counterweight stands printed in its own accounts: '
        'the company buys tickets dear and sells them cheap, '
        'and calls the difference marketing, and loses money '
        'on a large share of the tickets it sells on its own '
        'statements.',
    citation:
        'Ritter (money left on the table in IPOs), 2026 '
        '\u00b7 Hale and Dorr (The 1999 IPO Report), 1999',
    offerStanding: 'Documented',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 1999, month: 3, day: 30),
        valueAfterCents: 500000,
        feeCents: 15000,
        note:
            'The offering closed, and the selling '
            'concession landed.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1999, month: 3, day: 30),
        valueAfterCents: 2150000,
        note:
            'The first day entire: the shares opened at '
            'twenty-six and five eighths and closed at '
            'sixty-nine, a gain of about three hundred and '
            'thirty-one percent.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1999, month: 6, day: 15),
        valueAfterCents: 2500000,
        note:
            'The spring\u2019s peak after it: the retained '
            'allotment is carried through a valuation the '
            'era\u2019s own press measures against the '
            'airlines whose tickets the company discounts.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 1999, month: 12, day: 15),
        valueAfterCents: 1000000,
        note:
            'The concession won, the retained stake '
            'standing well above cost and far below its '
            'marks, the issuer alive and unprofitable at the '
            'era\u2019s end: a mixed record.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E6-26 — The Goldman Sachs Group, Inc. initial public
  // offering (May 1999) (DOCUMENTED in offer and in outcome
  // within the era). Fixed Ticket (T-1).
  // ------------------------------------------------------------
  VentureRecord(
    id: 'goldman-sachs-offering-1999',
    catalogRef: 'E6-26',
    name: 'The Goldman Sachs Group, Inc.',
    instrumentLine:
        '69,000,000 Shares at \$53 a Share',
    offerDate: GameDate(year: 1999, month: 5, day: 4),
    closingDate: GameDate(year: 1999, month: 5, day: 4),
    allottedCents: 500000,
    offerCopy:
        'The Goldman Sachs Group — the last great '
        'partnership of the old Wall Street, founded in '
        '1869 — offers sixty-nine million shares at '
        'fifty-three dollars, raising three billion six '
        'hundred and fifty-seven million, a stake of about '
        'fifteen percent of the company, among the largest '
        'financial offerings in the country\u2019s history '
        'to this date. The partnership era\u2019s formal '
        'close, on the season\u2019s reading: a hundred and '
        'thirty years of private capital sold in a morning '
        '— and the skepticism is the sellers\u2019 own '
        'timing, stated in the same newspapers: the partners '
        'are selling at the top of the greatest bull market '
        'in the record, and every reader knows it.',
    citation:
        'Goldman Sachs (company history: the 1999 '
        'offering), 2019 \u00b7 Goldman Sachs (25th '
        'Anniversary of Our IPO), 2024',
    offerStanding: 'Documented',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 1999, month: 5, day: 4),
        valueAfterCents: 500000,
        feeCents: 15000,
        note:
            'The offering closed, and the selling '
            'concession landed.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1999, month: 5, day: 4),
        valueAfterCents: 664000,
        note:
            'The first day entire: the shares opened at '
            'seventy-six and closed at seventy dollars and '
            'three eighths, a gain of about a third.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 1999, month: 12, day: 15),
        valueAfterCents: 750000,
        note:
            'The holding stands whole and above cost at '
            'the era\u2019s end: the greatest private house '
            'on the street has taken the public form, at '
            'fifty-three dollars, in the standing syndicate '
            'form.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E6-27 — United Parcel Service, Inc. initial public
  // offering (November 1999) (DOCUMENTED in offer and in
  // outcome within the era). Fixed Ticket (T-1).
  // ------------------------------------------------------------
  VentureRecord(
    id: 'united-parcel-service-offering-1999',
    catalogRef: 'E6-27',
    name: 'United Parcel Service, Inc.',
    instrumentLine:
        '109,400,000 Shares of Class B Common Stock '
        'at \$50 a Share',
    offerDate: GameDate(year: 1999, month: 11, day: 10),
    closingDate: GameDate(year: 1999, month: 11, day: 10),
    allottedCents: 500000,
    offerCopy:
        'United Parcel Service — the parcel carrier, '
        'founded in 1907, employee-owned for its whole life '
        'to this morning — offers a hundred and nine million '
        'four hundred thousand shares of its class B common '
        'stock at fifty dollars, raising five billion four '
        'hundred and seventy million, the largest domestic '
        'initial public offering in the country\u2019s '
        'history to this date, the underwriting discount '
        'standing at a dollar and three quarters a share in '
        'the prospectus\u2019s own table. The boom\u2019s '
        'certificate of soundness, on the season\u2019s '
        'reading: a ninety-two-year-old company, owned by '
        'its own managers, selling a tenth of itself at '
        'fifty dollars — and its prospectus carries the era '
        'in one line of its own: in the 1998 holiday season '
        'the company shipped fifty-five percent of '
        'everything bought over the internet.',
    citation:
        'United Parcel Service, Inc. (prospectus, Form '
        '424B4), Nov 1999 \u00b7 Hale and Dorr (The 1999 '
        'IPO Report), 1999',
    offerStanding: 'Documented',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 1999, month: 11, day: 10),
        valueAfterCents: 500000,
        feeCents: 15000,
        note:
            'The offering closed, and the selling '
            'concession landed.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 1999, month: 12, day: 15),
        valueAfterCents: 682500,
        note:
            'The holding stands whole and above cost at '
            'the era\u2019s end — the shares having closed '
            'their first day at sixty-eight dollars and a '
            'quarter: the largest sale in the country\u2019s '
            'history ran through the standing machinery, a '
            'manager-set price, a printed discount, a selling '
            'group, and a participant\u2019s standing ticket.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E6-28 — Webvan Group, Inc. initial public offering
  // (November 1999) (DOCUMENTED in offer and in outcome
  // within the era; the company's end stands in Era 7's
  // book and is not borrowed back into this one).
  // Fixed Ticket (T-1).
  // ------------------------------------------------------------
  VentureRecord(
    id: 'webvan-offering-1999',
    catalogRef: 'E6-28',
    name: 'Webvan Group, Inc.',
    instrumentLine:
        '25,000,000 Shares at \$15 a Share',
    offerDate: GameDate(year: 1999, month: 11, day: 5),
    closingDate: GameDate(year: 1999, month: 11, day: 5),
    allottedCents: 500000,
    offerCopy:
        'Webvan Group — the online grocer, founded in 1996 '
        'by Louis Borders, operating in one market, the San '
        'Francisco Bay Area — offers twenty-five million '
        'shares at fifteen dollars, raising three hundred '
        'and seventy-five million, on top of about three '
        'hundred and ninety-six million of venture capital '
        'raised before it, the offering\u2019s expected '
        'range having been raised from eleven to thirteen '
        'dollars to thirteen to fifteen in its final week. '
        'The wire\u2019s answer to the supermarket, on the '
        'season\u2019s reading: a thirty-minute delivery '
        'window, warehouses of robots, the founder of a '
        'great bookstore chain at its head — and the '
        'record\u2019s counterweight stands printed in its '
        'own prospectus: four million two hundred thousand '
        'of sales from its launch through September of this '
        'year, one city served, and a construction '
        'programme of about a billion dollars for automated '
        'warehouses in twenty-six cities promised against '
        'both.',
    citation:
        'Webvan Group, Inc. (prospectus, Form 424B4), '
        'Nov 1999 \u00b7 TheStreet (Cobalt, Webvan Soar in '
        'Their Trading Debuts), Nov 1999',
    offerStanding: 'Documented',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 1999, month: 11, day: 5),
        valueAfterCents: 500000,
        feeCents: 15000,
        note:
            'The offering closed, and the selling '
            'concession landed; the shares opened at '
            'twenty-six and closed their first day at '
            'twenty-four dollars and seven eighths.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1999, month: 11, day: 30),
        valueAfterCents: 1100000,
        note:
            'The shares have touched thirty-four dollars '
            'in their first quarter: the retained allotment '
            'is carried at the boom\u2019s own marks.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 1999, month: 12, day: 15),
        valueAfterCents: 800000,
        note:
            'The holding stands whole and above cost at '
            'the era\u2019s end, the company operating its '
            'one market and building against its programme: '
            'a whole record by this book\u2019s standing '
            'convention — the era\u2019s outcome, on the '
            'era\u2019s dates.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E6-29 — the internet crop of 1999, a class record (the
  // desk's specific line CONSTRUCTION on a DOCUMENTED
  // calendar, its documented proportions, and its
  // documented maximum; the outcome DOCUMENTED in its
  // class and proportions). Fixed Ticket (T-1).
  // ------------------------------------------------------------
  VentureRecord(
    id: 'internet-crop-1999',
    catalogRef: 'E6-29',
    name: 'The Internet Crop of 1999',
    instrumentLine:
        'Shares of a Representative Internet '
        'Offering of the 1999 Calendar',
    offerDate: GameDate(year: 1999, month: 1, day: 1),
    closingDate: GameDate(year: 1999, month: 6, day: 15),
    allottedCents: 500000,
    offerCopy:
        'A participation in a representative internet '
        'offering of the year\u2019s calendar — two hundred '
        'and eighty-nine internet offerings raising '
        'twenty-four billion six hundred and sixty million '
        'on the season\u2019s count, internet offerings '
        'standing at sixty percent of all offerings in the '
        'year, the average internet offering closing about '
        'ninety percent above its price on its first day. '
        'An internet offering reads as the era\u2019s '
        'standing product — a word in the name, a first-day '
        'doubling reported as weather, allotments begged '
        'for as favours.',
    citation:
        'Hale and Dorr (The 1999 IPO Report), 1999 '
        '\u00b7 WilmerHale (Internet IPOs Conclude a '
        'Sensational Year in 1999), Dec 1999 \u00b7 Ritter '
        '(IPOs Doubling on the First Day), 2026',
    offerStanding: 'Construction',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 1999, month: 6, day: 15),
        valueAfterCents: 500000,
        feeCents: 15000,
        note:
            'The offering closed, and the selling '
            'concession landed.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 1999, month: 12, day: 15),
        valueAfterCents: 600000,
        note:
            'The crop stands at the era\u2019s close '
            'exactly as its report counts it: the average '
            'far above cost, the median promise already '
            'fraying, fifty of the counted names below their '
            'prices — and the year\u2019s maximum standing '
            'at VA Linux Systems on the ninth of this month, '
            'at a first-day gain of six hundred and '
            'ninety-eight percent.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 1999, month: 12, day: 31),
        valueAfterCents: 450000,
        note:
            'Fees won at closing entire, the retentions '
            'divided inside the era itself, between names '
            'standing at multiples and names already under '
            'water: a mixed record, by the count\u2019s '
            'convention and by the class\u2019s own '
            'arithmetic.',
      ),
    ],
  ),
];

// ------------------------------------------------------------
// Part II — the carried records' stages in this era
// (ERA6-VENTURE-CATALOG section 5; Ruling R-3; Decision 77's
// one data model: the stages land in the Era 1 records
// themselves, under their Era 1 numbers).
// ------------------------------------------------------------

// E6-C1 — E1-06, the German municipal dollar loan: NO NEW
// STAGE IN THIS ERA. The record was read entire for
// 1988–1999 and no redemption, maturity, early settlement,
// or final settlement stage for a loan of its class (an
// external bond of a Land, a municipality, or a similar
// public body under Annex I, Article 7(1)) is documented as
// landing inside the span, and none is entered — the parent
// build appends NOTHING to the E1-06 record for Era 6. The
// Agreement's own original payment schedule had closed in
// 1983, before this era opened, and that close is a stage
// of the Agreement as a whole, not of this record. What
// the era gives the holding is service alone: interest at
// 75 percent of the contractual rate, paid at every date,
// and the sinking fund at its stepped-up 2 percent
// cumulative annuity — the stage is the service. The
// holding stands at December 31, 1999 exactly as it stood
// at December 31, 1987: $5,000 committed, standing at
// $3,750 (valueAfterCents 375000 on its last landed stage),
// performing, carried into Era 7's book — CARRIED, NOT
// CLOSED. Four neighbouring facts are expressly NOT stages
// of this record (research E6-C1): German reunification,
// October 3, 1990, engaged the Agreement's Article 25
// reservation for the debts of debtors in the eastern
// territory, and this record's loan is not of that class;
// the funding bonds of 1990 for the deferred interest of
// 1945–1952 belong to the Dawes and Young loans' account
// (E1-18's neighbourhood, at E6-C2 below); the secondary
// timeline's last-post-war-debt-settled-in-1988 statement
// belongs to the post-war economic-assistance debts, a
// different class entire; and the German Provincial and
// Communal Banks Consolidated Agricultural Loan bonds of
// June 1928 are a different issuer's instrument, its course
// standing on the eastern-territory reservation besides.

// E6-C2 — E1-18, the Young Loan: the one stage below is
// appended to the 'young-loan' record's stages in
// kEra1VentureCatalog, after its Era 5 stages and AHEAD of
// its standing final stage (the deferred-interest tail's
// last payment, October 3, 2010), exactly as the Era 5
// build appended its two stages to E1-18. The stage is
// interimMark: the record does NOT close here — the
// funding of the deferred interest is NOT the settlement
// — and its finalOutcome remains the 2010 tail stage
// already standing in the record.
//
// U-3 READING (stated prominently, as the catalog's U-3
// and T-6 require): the October 3, 1990 stage's cash
// amount on the firm's line is UNVERIFIED in the research
// — the documented aggregate, some 239.4 million marks of
// deferred interest, covers the deferred interest of the
// Dawes and Young loans together, and no source read
// states the Young dollar tranche's share of it or the
// firm's line's amount, and no figure is borrowed from the
// aggregate. The stage therefore lands valueAfterCents
// 425000 — the holding's standing value after the stage,
// unchanged at its carried mark, the principal-repaid,
// tail-open holding carried at the mark the books have
// carried since Era 5's close — and feeCents 0: NO cash is
// booked on the firm's line at this stage. If a later
// ruling takes the amount from the dollar tranche's
// funding-bond terms, it lands as this stage's feeCents
// and nowhere else; until then the figure stands at zero
// and the gap stands named here, never silently filled.

/// The Era 7 venture catalog (ERA7-VENTURE-CATALOG-2026-
/// 12-17-v1): the era's twenty-eight offerings of 2000 to
/// 2008, in the order the circulars reach the desk, standing
/// in four bands on the catalog's own section groupings —
/// 2000–2002, the peak, the fall, and the frauds; 2003–2005,
/// the reopening at arguable prices; 2006–2007, the second
/// peak, buyouts and housing credit together; 2008, the
/// crisis. The mix stands as the research counts it
/// (section 6): eight whole, ten mixed, eight fallen, and
/// two that never close — the fallen-heaviest book since
/// Era 1, counted at December 31, 2008, with the crisis
/// unresolved and its resolution handed to Era 8 untouched.
/// The two carried records stand in Part II of the research
/// and are NOT in this list (the parent build handles them
/// separately, as in every earlier book): the German
/// municipal loan (E1-06) takes NO stage in this era and
/// carries through performing, not closed, at $3,750; the
/// Young Loan (E1-18) takes nine dated interim stages in
/// its own record — the funding bonds' annual instalments
/// of October 3 in each year 2000 through 2008 — and is
/// expressly NOT CLOSED, its last payment standing on
/// October 3, 2010, in Era 9's book.
///
/// Sizing (the research's section 3; Decision 75 dated by
/// this book): Ruling R-1's $5,000 standard ticket stands —
/// the catalog's T-1 — on every Fixed Ticket record: every
/// initial public offering, hot issue, and small syndicate
/// participation through 2008 entire, Google's auction of
/// August 19, 2004 included (the auction set the price from
/// the public's bids; it negotiated no participant's line,
/// and opened no regime). The three negotiated doors Era 6
/// dated stand confirmed as this era's inheritance, on this
/// era's own record: Negotiated — High-Yield from 1977,
/// carried in standing through the telecom collapse of
/// 2001–2002 and the buyout market's second and larger peak
/// of 2006–2007 (E7-06, E7-17, E7-19, E7-22; ranges
/// $5,000–$25,000, the catalog's T-2); Negotiated — Shelf
/// from March 3, 1982, carried in standing (E7-11; range
/// $5,000–$50,000, the catalog's T-3) and WIDENED ONCE
/// INSIDE THIS SPAN — the Commission's Securities Offering
/// Reform (Securities Act Release No. 33-8591), effective
/// December 1, 2005, created the well-known seasoned issuer
/// ($700 million of worldwide public float, or $1 billion of
/// nonconvertible securities offered for cash in the
/// preceding three years) and gave it the automatic shelf,
/// effective on filing, unallocated as to amount and plan of
/// distribution, with fees payable at takedown; a seasoned
/// takedown dated on or after December 1, 2005 by an issuer
/// of that standing carries the regime in its widened form
/// (E7-16), and no range figure in this book changes for the
/// widening; and Negotiated — 144A from April 30, 1990,
/// carried in standing as the standing institutional route
/// for the buyout era's private paper (E7-14; range
/// $5,000–$25,000, the catalog's T-4). The credit, repo,
/// and structured-credit lines were never syndicate tickets
/// in any era and carry their true forms (E7-07, E7-09,
/// E7-18, E7-23, E7-24, E7-26; the catalog's T-5 and T-6).
/// DATA FORM: allottedCents stands at $5,000 on every
/// record — on the negotiated records that figure is the
/// range's floor, the desk's taken amount being player-sized
/// within the range under Decision 75's offer-range model;
/// the range itself stands in the record's header comment
/// and, on the credit and pooled forms, the form stands in
/// the role line, on the E4-20 pattern. NOTE ON THE REGIMES:
/// the desk build keys no sizing regime in code, exactly as
/// Era 6's book stated for its doors; the regimes stand in
/// the data alone, in the header comments, the role lines,
/// and the allottedCents floor.
///
/// TUNING REGISTER (the catalog's section 7, carried into
/// the data): fee and concession amounts are the desk
/// build's tuning on the documented anchors, as in the
/// earlier books — two percent on bonds (feeCents 10000 on
/// the $5,000 ticket), three percent on stock underwritings
/// (15000). Figures placed on the anchor pattern where the
/// research leaves the figure open, flagged here as the
/// research flags them: (1) the high-yield, shelf, 144A, and
/// credit placement and participation fees (E7-06, E7-07,
/// E7-09, E7-11, E7-14, E7-16, E7-17, E7-18, E7-19, E7-22,
/// E7-23, E7-24, E7-26) at the bond anchor, 10000, computed
/// on the range's $5,000 floor as the data form above
/// states — no syndicate circular existed for the credit and
/// structured forms, and the research prices no figure from
/// those forms' own terms (the catalog's T-5 and T-6).
/// Stage values on documented paths are computed from the
/// record's own figures where the record gives them (Palm's
/// $38 to $44.87 at the first quarter's end and to about
/// sixty cents in August 2002; Google's $85 to its $100.33
/// first-day close; MasterCard's $39 to its $46 first-day
/// close and to $208.65 on March 14, 2008; Fortress's $18.50
/// to its $31 first-day close; Visa's $44 to its $56.50
/// first-day close); on the remaining paths they are tuning
/// in the Era 3 T-6 manner, on the documented class shape
/// the research names.
///
/// JUDGMENTS — every record whose dates or figures needed
/// one, named with its grounds, on the Era 6 addendum's
/// pattern: (1) MONTH-ONLY DATES stand at the standing
/// month convention the earlier catalogs use, named in the
/// Era 2 book's head note and carried through every book
/// since: a month-precision offer stands on the month's
/// first morning and its closing at the month's middle:
/// E7-03 (April 2000), E7-15 (May 2006), E7-19 (February
/// 2007), and E7-22 (agreement February 2007; closing
/// October 2007 — the record's offer date is its agreement
/// date, the financing's closing its October closing, the
/// research dating both events by month only). (2) YEAR-ONLY DATES
/// stand at the standing construction — the circular on
/// January 1, the books closing June 15 — as in Era 4's,
/// Era 5's, and Era 6's books: E7-01, E7-05, E7-06, E7-07,
/// E7-09, E7-10, E7-11, E7-13, E7-14, E7-16, E7-17, E7-18,
/// E7-23, E7-24, and E7-28 — with one exception: E7-26,
/// whose documented interim event (the Bear Stearns sale,
/// March 16, 2008) precedes the June 15 construction, so
/// that record's closing stands at January 15, 2008, the
/// repo line being a rolling line taken at the year's
/// opening, ahead of its March warning. (3) ERA-END final
/// outcomes stand at December 15, 2008, the standing era-end
/// mark convention, except the records whose own dates
/// rule: E7-04 (November 9, 2000), E7-07 (December 2, 2001),
/// E7-09 (July 21, 2002), E7-24 (July 31, 2007), E7-26
/// (September 15, 2008), and the two never-closed records
/// E7-08 (December 31, 2001) and E7-27 (December 31, 2008),
/// on the Era 5 never-closed form. (4) E7-03, AT&T WIRELESS:
/// the offering's per-share price stands unverified in the
/// research (the catalog's U-2 — $25.50 in some accounts,
/// $29.50 in others), so no per-share path is computed; its
/// stage values follow the telecom class's documented shape,
/// and its 2004 stage stands at the Cingular sale on that
/// shape, not at the sale's $15 terms divided by a price the
/// research does not settle. (5) E7-12, E7-15, and E7-25,
/// ERA-END VALUES: the research states the holdings at
/// large multiples of cost, or above cost, at December 31,
/// 2008 without a December 31 price (the catalog's U-6);
/// their era-end values stand as tuning on the documented
/// courses, MasterCard's March 14, 2008 stage alone being
/// computed from a documented figure. (6) E7-02, PALM,
/// ERA-END VALUE: the documented path ends at about sixty
/// cents in August 2002 (computed); the December 2008 value
/// stands as tuning at a fraction of cost, on the research's
/// own statement that the holding was carried to a fraction
/// of its offering price on a company still alive. (7)
/// E7-17, E7-19, and E7-22, THE BUYOUTS' ERA-END MARKS: no
/// verified December 31, 2008 mark for a retained stake in
/// any of the three structures stands in the research (the
/// catalog's U-8 — private structures carry no public mark);
/// their interim and era-end values stand as tuning on the
/// documented courses, the mixed standings resting on fees
/// and income won, the issuers alive, and no default or exit
/// inside the era. (8) THE TWO NEVER-CLOSED RECORDS (E7-08,
/// E7-27) stand on Era 2's E2-20 mechanism entire, as E5-27
/// and E6-24 did: no fees stage, allottedCents at the
/// research's $5,000, the stages as the research gives them,
/// and the commitment released whole at the final stage —
/// nothing lost and nothing made. Their offer dates stand
/// at September 1 of their years — the first morning of
/// the autumn month the research dates them to, on the
/// E6-24 pattern. (9) STAGE PLACEMENTS: an interim stage
/// the research dates by a range, a season, or a month
/// alone stands at a single dated point inside it, on the
/// standing conventions above: E7-03's bust mark at
/// December 15, 2002 and its Cingular stage at December
/// 15, 2004; E7-06's Global Crossing stage at January 15,
/// 2002, the month's middle, its note speaking of the
/// month and not the day; E7-15's first-day mark standing
/// at its closing date, as E7-12's and E7-20's first-day
/// marks stand at theirs; E7-12's second interim, the
/// 2005–2008 carry, standing in its final outcome; E7-22's
/// 2008 interim standing at December 15, 2008 beside its
/// final; E7-24's June 2007 interim at June 15, 2007, its
/// closing date, the month's middle.
const List<VentureRecord> kEra7VentureCatalog = <VentureRecord>[
  // ------------------------------------------------------------
  // E7-01 — a utility new-money bond (2000) (the specific
  // issue CONSTRUCTION; the outcome DOCUMENTED by class).
  // Fixed Ticket (T-1). Values: the class shape — par at
  // the era's end, the autumn 2008 mark fallen with every
  // long instrument and restored by the final stage.
  // ------------------------------------------------------------
  VentureRecord(
    id: 'utility-new-money-bond-2000',
    catalogRef: 'E7-01',
    name: 'A Utility New-Money Bond',
    instrumentLine:
        'New-Money First Mortgage Bonds of an '
        'Operating Electric Utility',
    offerDate: GameDate(year: 2000, month: 1, day: 1),
    closingDate: GameDate(year: 2000, month: 6, day: 15),
    allottedCents: 500000,
    offerCopy:
        'A new-money first mortgage issue of an '
        'operating electric utility, of a calendar in '
        'which three hundred and eighty operating-company '
        'offerings of every kind will be made this year if '
        'the present pace holds — the paper that still '
        'sells when the calendar runs at full career, at '
        'yields the famine years would have recognized. '
        'Utility new money in 2000 reads as refuge at a '
        'price, as it read in 1975 and in 1988, and the '
        'price is the point.',
    citation:
        'Ritter (IPO statistics), 2026 \u00b7 '
        'Moody\u2019s Manual, 2001',
    offerStanding: 'Construction',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 2000, month: 6, day: 15),
        valueAfterCents: 500000,
        feeCents: 10000,
        note:
            'The utility books closed, and the fees '
            'landed.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 2008, month: 10, day: 15),
        valueAfterCents: 400000,
        note:
            'The crisis autumn: the marks have fallen '
            'with every long instrument in the country, '
            'the coupons paid beneath them at every date.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 2008, month: 12, day: 15),
        valueAfterCents: 500000,
        note:
            'Performing at par at the era\u2019s end: the '
            'desk\u2019s steadiest line opens its seventh '
            'era as it opened its sixth.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E7-02 — Palm, Inc. initial public offering (March
  // 2000) (DOCUMENTED in offer and in outcome within the
  // era). Fixed Ticket (T-1). Values computed from the
  // record's own figures: $38 to $44.87 (590395) and to
  // about sixty cents (7895); the era-end value is tuning
  // at a fraction of cost (see the head comment, item 6).
  // ------------------------------------------------------------
  VentureRecord(
    id: 'palm-offering-2000',
    catalogRef: 'E7-02',
    name: 'Palm, Inc.',
    instrumentLine:
        '23,000,000 Shares at \$38 a Share',
    offerDate: GameDate(year: 2000, month: 3, day: 2),
    closingDate: GameDate(year: 2000, month: 3, day: 2),
    allottedCents: 500000,
    offerCopy:
        'Palm — the handheld-computer business of 3Com, '
        'maker of the Palm Pilot line — offers twenty-three '
        'million shares at thirty-eight dollars, raising '
        'eight hundred and seventy-four million, about five '
        'percent of the company, at an underwriting discount '
        'of a dollar and ninety-nine and a half cents a '
        'share. The handheld future entire, on the '
        'season\u2019s reading: the device in every '
        'executive\u2019s pocket, a parent giving the public '
        'its first small taste of it — and the '
        'record\u2019s counterweight is arithmetic any house '
        'can do: the parent still holds about ninety-five '
        'percent of this company, and the part and the whole '
        'cannot both be priced as the season will price '
        'them.',
    citation:
        'Palm, Inc. (prospectus, Form 424B4), Mar 2000 '
        '\u00b7 Lamont and Thaler (Palm\u20133Com record), '
        '2003 \u00b7 WilmerHale (First Quarter 2000 IPO '
        'Report), Apr 2000',
    offerStanding: 'Documented',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 2000, month: 3, day: 2),
        valueAfterCents: 500000,
        feeCents: 15000,
        note:
            'The offering closed, and the selling '
            'concession landed; the shares opened at a '
            'hundred and sixty-five dollars and closed their '
            'first day at ninety-five dollars and six cents, '
            'the company valued at about fifty-three billion '
            '— more than its parent entire.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 2000, month: 3, day: 31),
        valueAfterCents: 590395,
        note:
            'The shares stand at forty-four dollars and '
            'eighty-seven cents at the quarter\u2019s end, '
            'down more than half from their first close in '
            'four weeks.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 2002, month: 8, day: 15),
        valueAfterCents: 7895,
        note:
            'The shares stand at about sixty cents: the '
            'retained allotment is carried at the '
            'bust\u2019s own marks.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 2008, month: 12, day: 15),
        valueAfterCents: 75000,
        note:
            'The holding stands at a fraction of cost at '
            'the era\u2019s end, on a company still alive '
            'as a small maker in a market the telephone is '
            'absorbing: a fallen record.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E7-03 — AT&T Wireless Group initial public offering
  // (April 2000) (DOCUMENTED in offer and in outcome
  // within the era; the per-share price UNVERIFIED, the
  // catalog's U-2). Fixed Ticket (T-1). Dates at the
  // standing month convention. Values on the telecom
  // class's
  // documented shape (see the head comment, item 4).
  // ------------------------------------------------------------
  VentureRecord(
    id: 'att-wireless-offering-2000',
    catalogRef: 'E7-03',
    name: 'AT&T Wireless Group',
    instrumentLine:
        'Shares Offered as a Tracking Stock, an '
        'Offering of About \$10.6 Billion',
    offerDate: GameDate(year: 2000, month: 4, day: 1),
    closingDate: GameDate(year: 2000, month: 4, day: 15),
    allottedCents: 500000,
    offerCopy:
        'AT&T Wireless Group — the wireless business of '
        'AT&T, offered to the public as a tracking stock in '
        'the parent\u2019s separation of it — in an offering '
        'of about ten billion six hundred million, the '
        'largest initial public offering in the '
        'country\u2019s history to this date. The boom\u2019s '
        'certificate of soundness in reverse, on the '
        'season\u2019s reading: a real network, real '
        'subscribers, a household name, sold at a record '
        'size — and the skepticism is the calendar\u2019s '
        'own: the record size is achieved by a parent '
        'separating its growth business at the top of that '
        'business\u2019s market, six weeks after the '
        'Nasdaq\u2019s peak, into a market already falling.',
    citation:
        'AT&T Wireless Group (offering record), Apr 2000 '
        '\u00b7 Visa Inc. (offering accounts, on the record '
        'surpassed), Mar 2008',
    offerStanding: 'Documented',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 2000, month: 4, day: 15),
        valueAfterCents: 500000,
        feeCents: 15000,
        note:
            'The offering closed, and the selling '
            'concession landed — on the largest sale yet '
            'made.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 2002, month: 12, day: 15),
        valueAfterCents: 150000,
        note:
            'The telecom bust: the retained allotment is '
            'carried through the class\u2019s collapse, on a '
            'carrier whose subscribers grow through the same '
            'years its paper falls.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 2004, month: 12, day: 15),
        valueAfterCents: 250000,
        note:
            'The business is sold to Cingular Wireless '
            'this year and absorbed, the holding converted '
            'at the sale\u2019s terms and ending as a '
            'separate name.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 2008, month: 12, day: 15),
        valueAfterCents: 250000,
        note:
            'The concession won at closing on the largest '
            'sale yet made, the retained stake ending in an '
            'acquisition at terms below the season that sold '
            'it, the business standing inside its buyer: a '
            'mixed record.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E7-04 — Pets.com, Inc. initial public offering
  // (February 2000) (DOCUMENTED in offer and in outcome
  // entire). Fixed Ticket (T-1). Values on the class
  // shape to the documented liquidation: the retained
  // participation approaching nothing at the end.
  // ------------------------------------------------------------
  VentureRecord(
    id: 'pets-com-offering-2000',
    catalogRef: 'E7-04',
    name: 'Pets.com, Inc.',
    instrumentLine:
        '7,500,000 Shares at \$11 a Share',
    offerDate: GameDate(year: 2000, month: 2, day: 11),
    closingDate: GameDate(year: 2000, month: 2, day: 11),
    allottedCents: 500000,
    offerCopy:
        'Pets.com — the online pet-supplies seller, '
        'founded in 1998, famous for a sock-puppet mascot '
        'and a Super Bowl advertisement — offers seven '
        'million five hundred thousand shares at eleven '
        'dollars. The wire\u2019s claim on a great category, '
        'on the season\u2019s reading: pet supplies, bought '
        'by devoted owners, in a market measured in tens of '
        'billions — and the record\u2019s counterweight '
        'stands in the same circular: the company sells '
        'heavy goods cheap and ships them dear, at prices '
        'below its cost of delivery, and its most valuable '
        'asset, by its own marketing\u2019s account, is a '
        'puppet.',
    citation:
        'Pets.com, Inc. (company record), 2000 \u00b7 '
        'Contemporary accounts (liquidation), Nov 2000',
    offerStanding: 'Documented',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 2000, month: 2, day: 11),
        valueAfterCents: 500000,
        feeCents: 15000,
        note:
            'The offering closed, and the selling '
            'concession landed.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 2000, month: 8, day: 15),
        valueAfterCents: 100000,
        note:
            'The retained allotment is carried down '
            'through the spring and summer as the '
            'company\u2019s cash burns on the schedule its '
            'own circular printed.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 2000, month: 11, day: 9),
        valueAfterCents: 10000,
        note:
            'The company is out of business this day, '
            'nine months after its offering, its board '
            'having adopted a plan of liquidation on the '
            'fourth: the retained participation stands as a '
            'shareholder\u2019s claim at a fraction of cost '
            'approaching nothing. A fallen record.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E7-05 — the internet crop of 2000, a class record
  // (the desk's specific line CONSTRUCTION on a DOCUMENTED
  // calendar; the outcome DOCUMENTED in its class and
  // proportions). Fixed Ticket (T-1). Values on the
  // class's documented shape: the index down about 78
  // percent at the trough stage.
  // ------------------------------------------------------------
  VentureRecord(
    id: 'internet-crop-2000',
    catalogRef: 'E7-05',
    name: 'The Internet Crop of 2000',
    instrumentLine:
        'Shares of a Representative Internet '
        'Offering of the 2000 Calendar',
    offerDate: GameDate(year: 2000, month: 1, day: 1),
    closingDate: GameDate(year: 2000, month: 6, day: 15),
    allottedCents: 500000,
    offerCopy:
        'A participation in a representative internet '
        'offering of the year\u2019s calendar — three '
        'hundred and eighty operating-company offerings '
        'this year, at an average first-day return of about '
        'fifty-six percent, two hundred and sixty-one of '
        'them technology offerings, of which fourteen '
        'percent are profitable at their offerings. An '
        'internet offering reads, in its first season, as '
        'the era\u2019s standing product entire — and a '
        'calendar of three hundred and eighty offerings at '
        'a fifty-six percent average first day is itself a '
        'venture fact, whatever any single name in it '
        'proves to be.',
    citation:
        'Ritter (IPO statistics and technology table), '
        '2026 \u00b7 Federal Reserve (Nasdaq series, peak '
        'and trough), 2000\u20132002',
    offerStanding: 'Construction',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 2000, month: 6, day: 15),
        valueAfterCents: 500000,
        feeCents: 15000,
        note:
            'The offering closed, and the selling '
            'concession landed.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 2002, month: 10, day: 9),
        valueAfterCents: 110000,
        note:
            'The index\u2019s trough this day: the Nasdaq '
            'stands down about seventy-eight percent from '
            'its March 2000 peak, about five trillion of '
            'market value gone, and the crop stands at the '
            'era\u2019s low entire.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 2008, month: 12, day: 15),
        valueAfterCents: 300000,
        note:
            'Fees won at closing across the crop, the '
            'retained stakes in the main standing at a '
            'fraction of their first seasons\u2019 marks, '
            'the survivors standing among the era\u2019s '
            'great names: a mixed record, by the '
            'class\u2019s own arithmetic.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E7-06 — a telecom original-issue high-yield debenture
  // (2001) (the desk's specific line CONSTRUCTION on a
  // DOCUMENTED class; the outcome DOCUMENTED in its class
  // and proportions). Negotiated — High-Yield: Offer Range
  // $5,000–$25,000 (T-2); allottedCents carries the floor.
  // Values on the class's documented shape.
  // ------------------------------------------------------------
  VentureRecord(
    id: 'telecom-high-yield-debenture-2001',
    catalogRef: 'E7-06',
    name: 'A Telecom High-Yield Debenture',
    instrumentLine:
        'Original-Issue High-Yield Debentures of a '
        'Telecom Carrier, Placed by Negotiation',
    offerDate: GameDate(year: 2001, month: 1, day: 1),
    closingDate: GameDate(year: 2001, month: 6, day: 15),
    allottedCents: 500000,
    roleConferred: 'Participant — Negotiated Placement',
    offerCopy:
        'An original-issue high-yield debenture of the '
        'telecom build-out\u2019s refinancing season — the '
        'carriers and fibre builders of the last decade '
        'rolling their construction debt into a market that '
        'has stopped believing the construction\u2019s '
        'revenue, at yields that admit the doubt and pay '
        'for it in the same coupon. A survivor\u2019s market '
        'in reverse, on the season\u2019s reading: the form '
        'disgraced a second time in a decade, its paper '
        'cheap, its issuers\u2019 assets real and gleaming '
        'in the ground — and the demand the fibre was built '
        'for is real, and will arrive; what the bond has '
        'bought is the capital structure\u2019s timetable, '
        'not the technology\u2019s.',
    citation:
        'Federal Reserve Bank of Cleveland (high-yield '
        'record), 1990\u20132002 \u00b7 Contemporary '
        'accounts (Global Crossing filing), Jan 2002',
    offerStanding: 'Construction',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 2001, month: 6, day: 15),
        valueAfterCents: 500000,
        feeCents: 10000,
        note:
            'The placement was taken, and the placement '
            'fee landed.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 2002, month: 1, day: 15),
        valueAfterCents: 200000,
        note:
            'Global Crossing files this month, among the '
            'largest bankruptcies in the country\u2019s '
            'history to this date: the class\u2019s marks '
            'stand in one carrier\u2019s balance sheet, '
            'revealed as such in a season.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 2008, month: 12, day: 15),
        valueAfterCents: 100000,
        note:
            'The cohort\u2019s paper stands carried '
            'through the default wave of 2001 and 2002 to a '
            'fraction of cost in the main, on a class whose '
            'fibre, sold out of the bankruptcies at cents, '
            'carries the next decade\u2019s traffic whole: '
            'a fallen record.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E7-07 — a line in an energy trader's paper (the 2001
  // filing) (the desk form CONSTRUCTION, stated in the
  // record's own text; the house and its course DOCUMENTED
  // entire). Negotiated — Credit / Repo in its bookkeeping
  // form (T-5 in its form, T-1 in its figure);
  // allottedCents carries the $5,000 line. Values on the
  // documented course to the filing.
  // ------------------------------------------------------------
  VentureRecord(
    id: 'energy-trader-paper-2001',
    catalogRef: 'E7-07',
    name: 'Enron Corporation',
    instrumentLine:
        'A Participation in the Paper of the '
        'House\u2019s Financing Chain, Taken Through '
        'the Desk\u2019s Bank',
    offerDate: GameDate(year: 2001, month: 1, day: 1),
    closingDate: GameDate(year: 2001, month: 6, day: 15),
    allottedCents: 500000,
    roleConferred: 'Participant — Financing-Chain Participation',
    offerCopy:
        'A small participation in the short-term and term '
        'paper standing behind a great energy-trading house '
        '— Enron Corporation of Houston, the country\u2019s '
        'seventh-largest company by revenue, named its most '
        'innovative company six years running, its trading '
        'floors the model of the deregulated energy market. '
        'No circular of the standing kind exists for a line '
        'of this form; the desk\u2019s line stands through '
        'its bank, in the house\u2019s financing chain. The '
        'future of energy itself, on the season\u2019s '
        'reading: an asset-light trader among asset-heavy '
        'utilities — and for any house that traces the '
        'related parties in its filings, the profits stand '
        'where the losses have been put, in entities its '
        'chief financial officer runs.',
    citation:
        'Securities and Exchange Commission (Enron '
        'record), 2001\u20132002 \u00b7 Contemporary '
        'accounts (filing, \$63.4 billion of assets), '
        'Dec 2001',
    offerStanding: 'Construction',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 2001, month: 6, day: 15),
        valueAfterCents: 500000,
        feeCents: 10000,
        note:
            'The line was taken, and the fees landed.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 2001, month: 11, day: 8),
        valueAfterCents: 150000,
        note:
            'The house restates four years of profits '
            'this day, its earnings shown to have stood in '
            'partnerships it controlled and did not '
            'consolidate, a six hundred and eighteen million '
            'quarterly loss having been reported on the '
            'sixteenth of October: the partnerships\u2019 '
            'disclosure stands entire.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 2001, month: 12, day: 2),
        valueAfterCents: 50000,
        note:
            'The house files Chapter 11 this day, with '
            'about sixty-three billion four hundred million '
            'of assets, the largest bankruptcy in American '
            'history to this date: the retained line stands '
            'as a creditor\u2019s claim at a fraction of '
            'its face. A fallen record.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E7-08 — an offering that never closed (the autumn of
  // 2001) (the desk's specific line CONSTRUCTION on a
  // DOCUMENTED calendar, its documented interruption, and
  // a DOCUMENTED closure; the outcome DOCUMENTED by
  // class): the book's first never-closed line, standing
  // on E2-20's mechanism entire, as E5-27 and E6-24 did —
  // no fees, the commitment released whole. Fixed Ticket
  // (T-1), committed and never called.
  // ------------------------------------------------------------
  VentureRecord(
    id: 'offering-never-closed-2001',
    catalogRef: 'E7-08',
    name: 'An Offering That Never Closed',
    instrumentLine:
        'Shares of an Operating Company, Filed and '
        'Withdrawn',
    offerDate: GameDate(year: 2001, month: 9, day: 1),
    closingDate: GameDate(year: 2001, month: 12, day: 31),
    allottedCents: 500000,
    offerCopy:
        'A representative operating-company offering of '
        'the season, filed and road-shown into the market '
        'the bust has already halved — a calendar that will '
        'make eighty offerings for the year entire against '
        'three hundred and eighty the year before. The '
        'desk\u2019s commitment stands allotted and '
        'uncalled. In this season the postponements read, '
        'day by day, as weather.',
    citation:
        'Ritter (IPO statistics), 2026 \u00b7 '
        'Contemporary accounts (exchange closure and '
        'reopening), Sep 2001',
    offerStanding: 'Construction',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 2001, month: 9, day: 17),
        valueAfterCents: 500000,
        note:
            'The exchanges reopen this day, having stood '
            'closed for four trading days after the eleventh '
            '— the longest closure in the desk\u2019s '
            'records, stated as a closure and not a fall — '
            'and the sale is postponed, and postponed again: '
            'it has not occurred, and no fees stand earned.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 2001, month: 12, day: 31),
        valueAfterCents: 500000,
        note:
            'The offering is withdrawn unpriced, the '
            'desk\u2019s commitment returned uncommitted — '
            'nothing lost and nothing made, the record '
            'standing as the book\u2019s first never-closed '
            'line.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E7-09 — a line in a long-distance carrier's paper (the
  // 2002 filing) (the desk form CONSTRUCTION, on the E7-07
  // pattern; the carrier and its course DOCUMENTED
  // entire). Negotiated — Credit / Repo in its bookkeeping
  // form (T-5 in its form, T-1 in its figure). Values on
  // the documented course to the filing.
  // ------------------------------------------------------------
  VentureRecord(
    id: 'long-distance-carrier-paper-2002',
    catalogRef: 'E7-09',
    name: 'WorldCom, Inc.',
    instrumentLine:
        'A Participation in the Debt of the '
        'House\u2019s Financing Chain, Taken Through '
        'the Desk\u2019s Bank',
    offerDate: GameDate(year: 2002, month: 1, day: 1),
    closingDate: GameDate(year: 2002, month: 6, day: 15),
    allottedCents: 500000,
    roleConferred: 'Participant — Financing-Chain Participation',
    offerCopy:
        'A small participation in the debt standing '
        'behind the country\u2019s second-largest '
        'long-distance carrier — WorldCom, built by '
        'acquisition into a telecommunications giant, its '
        'shares once among the market\u2019s standing growth '
        'names. No circular of the standing kind exists for '
        'a line of this form; the desk\u2019s line stands '
        'through its bank, in the house\u2019s financing '
        'chain. A fallen giant at a survivor\u2019s price, on '
        'the season\u2019s reading: the telecom bust\u2019s '
        'largest living carrier, its troubles the '
        'industry\u2019s troubles — and a carrier whose '
        'costs are its business is reporting margins its '
        'competitors, paying the same costs, cannot '
        'approach.',
    citation:
        'Securities and Exchange Commission (WorldCom '
        'record), Jun 2002 \u00b7 Contemporary accounts '
        '(filing, about \$107 billion of assets), Jul 2002 '
        '\u00b7 Sarbanes-Oxley Act (Public Law 107-204), '
        'Jul 30, 2002',
    offerStanding: 'Construction',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 2002, month: 6, day: 15),
        valueAfterCents: 500000,
        feeCents: 10000,
        note:
            'The line was taken, and the fees landed.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 2002, month: 6, day: 25),
        valueAfterCents: 200000,
        note:
            'The company discloses this day that about '
            'three billion eight hundred million of ordinary '
            'operating costs — line costs, the fees a carrier '
            'pays to use other carriers\u2019 networks — have '
            'been recorded as capital investment, inflating '
            'its profits by the same amount.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 2002, month: 7, day: 21),
        valueAfterCents: 50000,
        note:
            'The company files Chapter 11 this day, with '
            'about a hundred and seven billion of assets, '
            'the largest bankruptcy in American history, '
            'taking the record Enron held for seven months: '
            'the retained line stands as a creditor\u2019s '
            'claim at a fraction of its face. A fallen '
            'record.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E7-10 — an equipment trust participation (2002) (the
  // specific trust CONSTRUCTION; the outcome DOCUMENTED by
  // class). Fixed Ticket (T-1). Values: the class shape —
  // the serials retired or retiring on schedule at par.
  // ------------------------------------------------------------
  VentureRecord(
    id: 'equipment-trust-2002',
    catalogRef: 'E7-10',
    name: 'An Equipment Trust Participation',
    instrumentLine:
        'Equipment Trust Certificates of a '
        'First-Class Railroad, Against Diesel Locomotives '
        'and Freight Cars',
    offerDate: GameDate(year: 2002, month: 1, day: 1),
    closingDate: GameDate(year: 2002, month: 6, day: 15),
    allottedCents: 500000,
    offerCopy:
        'Equipment trust certificates of a first-class '
        'railroad under the Philadelphia plan, against '
        'diesel locomotives and freight cars — the form in '
        'its eighth decade on this desk\u2019s books, sold in '
        'the fraud season\u2019s year at the era\u2019s '
        'yields. The trustee holds the equipment, and the '
        'road pays for its equipment or stops running: the '
        'paper a house buys when it has stopped believing '
        'circulars, as it read in 1932, in 1950, in 1977, in '
        '1987, and in 1989.',
    citation:
        'Moody\u2019s Manual, 2003 \u00b7 Commercial '
        'and Financial Chronicle, 2002',
    offerStanding: 'Construction',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 2002, month: 6, day: 15),
        valueAfterCents: 500000,
        feeCents: 10000,
        note:
            'The equipment trust closed, and the fees '
            'landed.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 2005, month: 12, day: 15),
        valueAfterCents: 500000,
        note:
            'Serial principal and dividend warrants paid '
            'at each maturity to this date: the collateral '
            'is the security, in the era of the journal '
            'entry as in every era before it.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 2008, month: 12, day: 15),
        valueAfterCents: 500000,
        note:
            'The serials stand retired or retiring on '
            'schedule at par at the era\u2019s end: a whole '
            'record.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E7-11 — a seasoned shelf takedown (2003) (the desk's
  // specific line CONSTRUCTION on a DOCUMENTED form; the
  // outcome DOCUMENTED by class). Negotiated — Shelf:
  // Offer Range $5,000–$50,000 (T-3); allottedCents
  // carries the range's floor. Values: the class shape —
  // performing at par.
  // ------------------------------------------------------------
  VentureRecord(
    id: 'seasoned-shelf-takedown-2003',
    catalogRef: 'E7-11',
    name: 'A Seasoned Shelf Takedown',
    instrumentLine:
        'Senior Notes of a Large Seasoned Issuer, '
        'Taken Down off a Standing Shelf Registration',
    offerDate: GameDate(year: 2003, month: 1, day: 1),
    closingDate: GameDate(year: 2003, month: 6, day: 15),
    allottedCents: 500000,
    roleConferred: 'Participant — Negotiated Take-Down',
    offerCopy:
        'A takedown of senior notes of a large seasoned '
        'issuer off its standing shelf registration, in the '
        'thinnest calendar year of the century\u2019s book '
        'since the 1930s — sixty-three offerings entire — '
        'when the paper that sells is the paper of houses '
        'that have never stopped being able to sell it. '
        'Housekeeping at speed in a silent market, on the '
        'season\u2019s reading: a great issuer, a standing '
        'registration, a price set in an afternoon — and '
        'that plainness, in a year of sixty-three offerings, '
        'is the form\u2019s whole argument.',
    citation:
        'Ritter (IPO statistics), 2026 \u00b7 Gao and '
        'Ritter (seasoned offering record), 2010',
    offerStanding: 'Construction',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 2003, month: 6, day: 15),
        valueAfterCents: 500000,
        feeCents: 10000,
        note:
            'The takedown was placed, and the placement '
            'fee landed.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 2005, month: 6, day: 15),
        valueAfterCents: 500000,
        note:
            'The reopening: the class\u2019s marks have '
            'recovered with the calendar\u2019s, the line '
            'serviced at every date.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 2008, month: 12, day: 15),
        valueAfterCents: 500000,
        note:
            'Performing at par at the era\u2019s end: a '
            'whole record, and the era\u2019s evidence that '
            'the shelf door stood open through its thinnest '
            'years entire, on negotiated terms, as a matter '
            'of routine.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E7-12 — Google Inc. initial public offering (August
  // 2004) (DOCUMENTED in offer and in outcome within the
  // era). Fixed Ticket (T-1) — the auction set the price
  // and negotiated no participant's line. Values computed
  // from the record's own figures at the first day ($85 to
  // $100.33, 590176); the era-end value is tuning at a
  // large multiple (see the head comment, item 5).
  // ------------------------------------------------------------
  VentureRecord(
    id: 'google-offering-2004',
    catalogRef: 'E7-12',
    name: 'Google Inc.',
    instrumentLine:
        '19,605,052 Shares at \$85 a Share, Priced by '
        'Modified Dutch Auction',
    offerDate: GameDate(year: 2004, month: 8, day: 19),
    closingDate: GameDate(year: 2004, month: 8, day: 19),
    allottedCents: 500000,
    offerCopy:
        'Google — the search company, founded in 1998, '
        'profitable and growing at rates its circular '
        'prints — offers nineteen million six hundred and '
        'five thousand shares at eighty-five dollars, '
        'raising about a billion six hundred and seventy '
        'million, the company valued at about twenty-three '
        'billion at the offering. The price is set by a '
        'modified Dutch auction, bids taken from the public '
        'through participating brokers, the first range of '
        'a hundred and eight to a hundred and thirty-five '
        'dollars cut in the offering\u2019s final days. The '
        'wire\u2019s toll booth entire, on the '
        'season\u2019s reading: a search page, an advertising '
        'auction behind it, profits printed in its own '
        'statements — and an auction that cuts its price by '
        'a third in its final week reads, to the standing '
        'houses, as a sale going wrong.',
    citation:
        'Google Inc. (prospectus), Aug 2004 \u00b7 Choo '
        '(Going Dutch: The Google IPO), 2005',
    offerStanding: 'Documented',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 2004, month: 8, day: 19),
        valueAfterCents: 500000,
        feeCents: 15000,
        note:
            'The offering closed, and the selling '
            'concession landed.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 2004, month: 8, day: 19),
        valueAfterCents: 590176,
        note:
            'The first day entire: the shares close at a '
            'hundred dollars and thirty-three cents, a gain '
            'of about eighteen percent — reported as a '
            'disappointment by a press still calibrated to '
            '1999.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 2008, month: 12, day: 15),
        valueAfterCents: 1500000,
        note:
            'The holding stands at a large multiple of '
            'cost at the era\u2019s end, the company '
            'compounding through the era as search became '
            'the wire\u2019s standing doorway: a whole '
            'record.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E7-13 — the post-bust crop of 2004, a class record
  // (the desk's specific line CONSTRUCTION on a DOCUMENTED
  // calendar; the outcome DOCUMENTED in its class and
  // proportions). Fixed Ticket (T-1). Values on the
  // class's documented shape.
  // ------------------------------------------------------------
  VentureRecord(
    id: 'post-bust-crop-2004',
    catalogRef: 'E7-13',
    name: 'The Post-Bust Crop of 2004',
    instrumentLine:
        'Shares of a Representative Offering of the '
        '2004 Calendar',
    offerDate: GameDate(year: 2004, month: 1, day: 1),
    closingDate: GameDate(year: 2004, month: 6, day: 15),
    allottedCents: 500000,
    offerCopy:
        'A participation in a representative offering of '
        'the reopening\u2019s first full calendar — a '
        'hundred and seventy-three offerings this year, at '
        'an average first-day return of about twelve '
        'percent, the offerings in the main operating '
        'companies with revenues, sold under a new '
        'statute\u2019s certifications. A new offering reads '
        'as work again, on the season\u2019s reading: a '
        'prospectus read for its revenues, a roadshow asked '
        'about its margins, a first-day gain reported in '
        'single figures without embarrassment.',
    citation:
        'Ritter (IPO statistics), 2026 \u00b7 '
        'Sarbanes-Oxley Act (Public Law 107-204), '
        'Jul 30, 2002',
    offerStanding: 'Construction',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 2004, month: 6, day: 15),
        valueAfterCents: 500000,
        feeCents: 15000,
        note:
            'The offering closed, and the selling '
            'concession landed.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 2006, month: 12, day: 15),
        valueAfterCents: 600000,
        note:
            'The crop is carried through the middle '
            'years\u2019 rise, at the reopening\u2019s own '
            'temper.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 2008, month: 12, day: 15),
        valueAfterCents: 400000,
        note:
            'Fees won at closing across the crop, the '
            'retained stakes carried through the '
            'crisis\u2019s marks at the era\u2019s end, the '
            'survivors standing as going companies: a mixed '
            'record.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E7-14 — a Rule 144A private placement (2005) (the
  // desk's specific line CONSTRUCTION on a DOCUMENTED
  // regime; the outcome DOCUMENTED by class). Negotiated
  // — 144A: Offer Range $5,000–$25,000 (T-4);
  // allottedCents carries the floor. The desk's line
  // stands through its bank's or correspondent's
  // institutional account, on the E6-08 pattern. Values
  // on the class's documented shape.
  // ------------------------------------------------------------
  VentureRecord(
    id: 'rule-144a-placement-2005',
    catalogRef: 'E7-14',
    name: 'A Rule 144A Private Placement',
    instrumentLine:
        'Restricted Debentures of a Growing '
        'Industrial Issuer, Placed Among Qualified '
        'Institutions',
    offerDate: GameDate(year: 2005, month: 1, day: 1),
    closingDate: GameDate(year: 2005, month: 6, day: 15),
    allottedCents: 500000,
    roleConferred: 'Participant — Negotiated Placement',
    offerCopy:
        'A private placement of restricted debentures of '
        'a growing industrial issuer, sold without '
        'registration under the institutional resale regime '
        'of April 30, 1990 — Rule 144A, under which '
        'restricted securities are resold freely among '
        'qualified institutional buyers. A house of this '
        'firm\u2019s size is not itself a qualified buyer at '
        'the rule\u2019s hundred-million line, and its line '
        'in such a placement stands through its bank\u2019s '
        'or its correspondent\u2019s institutional account. '
        'The market\u2019s ordinary private form, on the '
        'season\u2019s reading: a deal documented for '
        'institutions, traded among institutions, priced '
        'off the public curve with a discount for its '
        'papers.',
    citation:
        'Securities and Exchange Commission (Release '
        'No. 33-6862), Apr 1990 \u00b7 Fordham Law Review, '
        '1992',
    offerStanding: 'Construction',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 2005, month: 6, day: 15),
        valueAfterCents: 500000,
        feeCents: 10000,
        note:
            'The placement was taken, and the placement '
            'fee landed.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 2007, month: 12, day: 15),
        valueAfterCents: 500000,
        note:
            'The private market\u2019s peak years: the '
            'retained line stands serviced at every date.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 2008, month: 12, day: 15),
        valueAfterCents: 425000,
        note:
            'The income won at institutional rates, the '
            'retained stake standing whole in principal and '
            'marked, at the era\u2019s end, in a market that '
            'has stopped pricing restricted paper at any '
            'spread a holder would accept: a mixed record.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E7-15 — MasterCard Incorporated initial public
  // offering (May 2006) (DOCUMENTED in offer and in
  // outcome within the era). Fixed Ticket (T-1). Dates at
  // the standing month convention. Values computed from the
  // record's own figures: $39 to $46 (589744) and to
  // $208.65 on March 14, 2008 (2675000); the era-end value
  // is tuning at a large multiple (head comment, item 5).
  // ------------------------------------------------------------
  VentureRecord(
    id: 'mastercard-offering-2006',
    catalogRef: 'E7-15',
    name: 'MasterCard Incorporated',
    instrumentLine:
        '61,500,000 Shares at \$39 a Share',
    offerDate: GameDate(year: 2006, month: 5, day: 1),
    closingDate: GameDate(year: 2006, month: 5, day: 15),
    allottedCents: 500000,
    offerCopy:
        'MasterCard Incorporated — the payments network, '
        'owned for its whole life to this morning by the '
        'banks that use it — offers sixty-one million five '
        'hundred thousand shares at thirty-nine dollars, '
        'raising about two billion four hundred million. A '
        'toll road offered by its own users, on the '
        'season\u2019s reading: the banks selling a network '
        'whose volumes compound with the card economy — and '
        'the skepticism is the sellers\u2019 identity in '
        'reverse from 1999: these sellers are not promoters '
        'exiting a story but owners converting an '
        'association, and the circular\u2019s volumes are '
        'checkable at every register in the country.',
    citation:
        'MasterCard Incorporated (company record), 2006 '
        '\u00b7 Contemporary accounts (MasterCard course, '
        'in the Visa offering\u2019s record), Mar 2008',
    offerStanding: 'Documented',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 2006, month: 5, day: 15),
        valueAfterCents: 500000,
        feeCents: 15000,
        note:
            'The offering closed, and the selling '
            'concession landed.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 2006, month: 5, day: 15),
        valueAfterCents: 589744,
        note:
            'The shares closed their first day at '
            'forty-six dollars, a gain of about eighteen '
            'percent.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 2008, month: 3, day: 14),
        valueAfterCents: 2675000,
        note:
            'The shares stand at two hundred and eight '
            'dollars and sixty-five cents this day, up about '
            'four hundred and thirty-five percent from the '
            'offering price.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 2008, month: 12, day: 15),
        valueAfterCents: 2000000,
        note:
            'The holding stands at a large multiple of '
            'cost at the era\u2019s end, the network '
            'extending no credit itself and standing among '
            'the crisis\u2019s few financial names above '
            'their marks: a whole record.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E7-16 — a well-known seasoned issuer's automatic shelf
  // takedown (2006) (the desk's specific line CONSTRUCTION
  // on a DOCUMENTED form, its documented effective date,
  // and its documented terms; the outcome DOCUMENTED by
  // class). Negotiated — Shelf, in its widened form of
  // December 1, 2005: Offer Range $5,000–$50,000 (T-3);
  // allottedCents carries the range's floor. Values: the
  // class shape — performing at par.
  // ------------------------------------------------------------
  VentureRecord(
    id: 'automatic-shelf-takedown-2006',
    catalogRef: 'E7-16',
    name: 'An Automatic Shelf Takedown',
    instrumentLine:
        'Senior Notes of a Well-Known Seasoned '
        'Issuer, Taken Down off an Automatic Shelf '
        'Registration',
    offerDate: GameDate(year: 2006, month: 1, day: 1),
    closingDate: GameDate(year: 2006, month: 6, day: 15),
    allottedCents: 500000,
    roleConferred: 'Participant — Negotiated Take-Down',
    offerCopy:
        'A takedown of senior notes of a large seasoned '
        'issuer off an automatic shelf registration '
        'statement — the form the Securities Offering '
        'Reform created effective December 1, 2005, under '
        'which a well-known seasoned issuer files a shelf '
        'that is effective on filing, unallocated as to '
        'amount and plan of distribution, and takes paper '
        'down at the market\u2019s moment with the fees '
        'payable at the takedown. The registration system '
        'arriving at the speed of the market it regulates, '
        'on the season\u2019s reading: a great issuer, a '
        'filing effective before the ink is dry, a price '
        'set the same afternoon.',
    citation:
        'Securities and Exchange Commission (Release '
        'No. 33-8591, Securities Offering Reform), 2005 '
        '\u00b7 Securities and Exchange Commission '
        '(Transition Questions and Answers), Dec 2005',
    offerStanding: 'Construction',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 2006, month: 6, day: 15),
        valueAfterCents: 500000,
        feeCents: 10000,
        note:
            'The takedown was placed, and the placement '
            'fee landed.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 2008, month: 10, day: 15),
        valueAfterCents: 450000,
        note:
            'The crisis autumn: the retained line stands '
            'serviced at every date, its marks fallen with '
            'every long instrument in the country.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 2008, month: 12, day: 15),
        valueAfterCents: 500000,
        note:
            'Performing at par at the era\u2019s end: a '
            'whole record, and the era\u2019s evidence that '
            'the shelf door was rebuilt, once, on a dated '
            'rule, for the largest issuers in the market — '
            'and the desk\u2019s seasoned paper walked '
            'through the rebuilt door on the same negotiated '
            'terms as through the old one.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E7-17 — the HCA buyout paper (2006) (DOCUMENTED in
  // offer and in outcome within the era). Negotiated —
  // High-Yield: Offer Range $5,000–$25,000 (T-2);
  // allottedCents carries the floor. No selling-group
  // circular of the standing kind carried this paper. The
  // era-end mark is tuning (head comment, item 7).
  // ------------------------------------------------------------
  VentureRecord(
    id: 'hca-buyout-paper-2006',
    catalogRef: 'E7-17',
    name: 'The HCA Buyout Paper',
    instrumentLine:
        'Acquisition Financing for HCA Inc., Placed '
        'by Negotiation',
    offerDate: GameDate(year: 2006, month: 1, day: 1),
    closingDate: GameDate(year: 2006, month: 6, day: 15),
    allottedCents: 500000,
    roleConferred: 'Participant — Negotiated Placement',
    offerCopy:
        'The acquisition financing of the buyout of HCA '
        '— the country\u2019s largest hospital company — by '
        'Bain Capital, Kohlberg Kravis Roberts, Merrill '
        'Lynch Global Private Equity, and the Frist family, '
        'at fifty-one dollars a share, in a merger valued '
        'at about thirty-three billion including about '
        'eleven billion seven hundred million of assumed or '
        'repaid debt, the largest leveraged buyout in '
        'history at its signing. Buyout paper of this size '
        'is placed with the underwriters\u2019 institutional '
        'network on negotiated terms, and no selling-group '
        'circular of the standing kind carries it. The '
        'buyout market\u2019s maturity entire, on the '
        'season\u2019s reading: a great operating company, a '
        'founding family inside the buying group, the '
        'market\u2019s leading houses on the financing.',
    citation:
        'HCA Inc. (merger record), 2006 \u00b7 '
        'Contemporary accounts (the 2006 buyout), 2006',
    offerStanding: 'Documented',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 2006, month: 6, day: 15),
        valueAfterCents: 500000,
        feeCents: 10000,
        note:
            'The placement was taken, and the placement '
            'fee landed.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 2008, month: 6, day: 15),
        valueAfterCents: 450000,
        note:
            'The retained stake stands in a private '
            'structure, serviced from hospital revenues '
            'among the era\u2019s most recession-resistant, '
            'its marks a private valuation\u2019s and not a '
            'market\u2019s through the crisis.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 2008, month: 12, day: 15),
        valueAfterCents: 450000,
        note:
            'The income won at the second peak\u2019s rates '
            'on the era\u2019s largest name to its date, the '
            'retained stake standing illiquid in a loaded '
            'structure at the era\u2019s end, the issuer '
            'alive and billing: a mixed record.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E7-18 — a structured mortgage paper participation
  // (2006) (the desk form CONSTRUCTION, stated in the
  // record's own text; the structure, its scale, and its
  // course DOCUMENTED entire). Negotiated — Credit / Repo
  // in its bookkeeping form: Offer Range $5,000–$25,000
  // (T-6); allottedCents carries the floor. Values on the
  // class's documented index course: the mezzanine marks
  // in single digits by the end of 2007.
  // ------------------------------------------------------------
  VentureRecord(
    id: 'structured-mortgage-participation-2006',
    catalogRef: 'E7-18',
    name: 'A Structured Mortgage Paper Participation',
    instrumentLine:
        'A Participation in a Collateralized Debt '
        'Obligation, Taken Through an Institutional '
        'Account',
    offerDate: GameDate(year: 2006, month: 1, day: 1),
    closingDate: GameDate(year: 2006, month: 6, day: 15),
    allottedCents: 500000,
    roleConferred: 'Participant — Structured Participation',
    offerCopy:
        'A participation in a collateralized debt '
        'obligation of the housing boom\u2019s peak year — '
        'a security assembled from tranches of '
        'mortgage-backed securities, themselves assembled '
        'from mortgages, the whole sliced into tranches of '
        'descending claim and ascending yield, the senior '
        'tranches carrying the highest ratings of the '
        'rating agencies. A house of this firm\u2019s size '
        'holds no direct seat in such a structure\u2019s '
        'placement, and the desk\u2019s line stands through '
        'a bank\u2019s or a correspondent\u2019s '
        'institutional account. The era\u2019s standing '
        'compromise entire, on the season\u2019s reading: '
        'mortgage yield at a government bond\u2019s rating, '
        'diversification printed as mathematics, the '
        'agencies\u2019 letters on the cover.',
    citation:
        'Financial Crisis Inquiry Commission (subprime '
        'and CDO record), 2011 \u00b7 Markit (ABX.HE index '
        'record), 2006\u20132008 \u00b7 Case-Shiller '
        '(twenty-city index), Jul 2006',
    offerStanding: 'Construction',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 2006, month: 6, day: 15),
        valueAfterCents: 500000,
        feeCents: 10000,
        note:
            'The participation was taken, and the '
            'placement fee landed.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 2006, month: 7, day: 15),
        valueAfterCents: 500000,
        note:
            'The Case-Shiller twenty-city house-price '
            'index peaks this month, inside the '
            'record\u2019s own year, unremarked at the time '
            'in any account the desk has read.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 2007, month: 12, day: 15),
        valueAfterCents: 50000,
        note:
            'The index\u2019s fall: the BBB-minus series of '
            'the 2006 structures stands in the low sixties '
            'by late February of this year and in single '
            'digits by its end, on the index record.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 2008, month: 12, day: 15),
        valueAfterCents: 25000,
        note:
            'The retained participation stands at a '
            'fraction of cost, on a structure whose senior '
            'claims are themselves impaired, the mortgages '
            'beneath it defaulting in proportions the '
            'offering\u2019s models treated as impossible in '
            'combination: a fallen record.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E7-19 — the Equity Office buyout paper (February 2007)
  // (DOCUMENTED in offer and in outcome within the era).
  // Negotiated — High-Yield: Offer Range $5,000–$25,000
  // (T-2); allottedCents carries the floor. Dates at the
  // standing month convention. The era-end mark is tuning
  // (head comment, item 7).
  // ------------------------------------------------------------
  VentureRecord(
    id: 'equity-office-buyout-paper-2007',
    catalogRef: 'E7-19',
    name: 'The Equity Office Buyout Paper',
    instrumentLine:
        'Acquisition Financing for Equity Office '
        'Properties Trust, Placed by Negotiation',
    offerDate: GameDate(year: 2007, month: 2, day: 1),
    closingDate: GameDate(year: 2007, month: 2, day: 15),
    allottedCents: 500000,
    roleConferred: 'Participant — Negotiated Placement',
    offerCopy:
        'The acquisition financing of the Blackstone '
        'Group\u2019s purchase of Equity Office Properties '
        'Trust — the country\u2019s largest owner of office '
        'buildings — at fifty-five dollars and a half a '
        'share, in a transaction valued at about '
        'thirty-nine billion including assumed debt, closed '
        'this month after a bidding contest with Vornado '
        'Realty Trust raised the price, the largest buyout '
        'yet made at its closing. Real estate itself going '
        'private, on the season\u2019s reading: the '
        'country\u2019s office stock, a bidding war won by '
        'the era\u2019s greatest buyer, rents rising in every '
        'market the trust owns in — and the contest has '
        'raised the price in public, in weeks, and the debt '
        'stands at the contest\u2019s price, not the '
        'buildings\u2019.',
    citation:
        'Contemporary accounts (the Equity Office buyout '
        'and sales), 2007 \u00b7 Retrospective accounts '
        '(the 2007 exit), 2008',
    offerStanding: 'Documented',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 2007, month: 2, day: 15),
        valueAfterCents: 500000,
        feeCents: 10000,
        note:
            'The placement was taken, and the placement '
            'fee landed.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 2007, month: 12, day: 15),
        valueAfterCents: 550000,
        note:
            'The buyer has sold roughly two thirds of the '
            'properties within months of the closing, at '
            'the boom\u2019s last prices: the best-timed '
            'exit of the second peak entire.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 2008, month: 12, day: 15),
        valueAfterCents: 450000,
        note:
            'The income won, the retained stake standing '
            'in a structure two thirds liquidated at the top '
            'and one third carried into the fall, the '
            'financing\u2019s early paper serviced by the '
            'sales: a mixed record.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E7-20 — Fortress Investment Group LLC initial public
  // offering (February 2007) (DOCUMENTED in offer and in
  // outcome within the era). Fixed Ticket (T-1). Values
  // computed from the record's own figures at the first
  // day ($18.50 to $31, 837838); the era-end value is
  // tuning on the documented course, at a fraction of the
  // first day's close and below cost.
  // ------------------------------------------------------------
  VentureRecord(
    id: 'fortress-offering-2007',
    catalogRef: 'E7-20',
    name: 'Fortress Investment Group LLC',
    instrumentLine:
        'About 34,300,000 Shares at \$18.50 a Share',
    offerDate: GameDate(year: 2007, month: 2, day: 9),
    closingDate: GameDate(year: 2007, month: 2, day: 9),
    allottedCents: 500000,
    offerCopy:
        'Fortress Investment Group — an alternative asset '
        'manager of private equity and hedge funds, founded '
        'in 1998 — offers about thirty-four million three '
        'hundred thousand shares at eighteen dollars and a '
        'half, raising about six hundred and thirty-four '
        'million, the first such manager to sell itself to '
        'the American public. A new kind of company entire, '
        'on the season\u2019s reading: the fees of private '
        'funds, made perpetual and public — and the fees '
        'stand on funds whose assets are marked by the '
        'manager itself, at the top of the greatest credit '
        'market in the record, and a buyer of the manager is '
        'buying the marks twice over.',
    citation:
        'Fortress Investment Group LLC (offering record), '
        'Feb 2007 \u00b7 Contemporary accounts (first day), '
        'Feb 2007',
    offerStanding: 'Documented',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 2007, month: 2, day: 9),
        valueAfterCents: 500000,
        feeCents: 15000,
        note:
            'The offering closed, and the selling '
            'concession landed.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 2007, month: 2, day: 9),
        valueAfterCents: 837838,
        note:
            'The first day entire: the shares close at '
            'thirty-one dollars, a gain of about sixty-eight '
            'percent — the sellers of the second '
            'peak\u2019s paper selling themselves, in the '
            'peak\u2019s own form.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 2008, month: 12, day: 15),
        valueAfterCents: 125000,
        note:
            'The concession won at closing, the retained '
            'stake standing below cost at the era\u2019s end '
            'on a going firm, carried down with the whole '
            'class of asset managers: a mixed record.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E7-21 — The Blackstone Group L.P. initial public
  // offering (June 2007) (DOCUMENTED in offer and in
  // outcome within the era). Fixed Ticket (T-1). Values
  // on the documented course: below cost and far below
  // the first marks at the era's end (tuning, no era-end
  // price standing in the research).
  // ------------------------------------------------------------
  VentureRecord(
    id: 'blackstone-offering-2007',
    catalogRef: 'E7-21',
    name: 'The Blackstone Group L.P.',
    instrumentLine:
        '133,333,334 Common Units at \$31.00 a Unit',
    offerDate: GameDate(year: 2007, month: 6, day: 21),
    closingDate: GameDate(year: 2007, month: 6, day: 21),
    allottedCents: 500000,
    offerCopy:
        'The Blackstone Group — the largest alternative '
        'asset manager of the era, founded in 1985 — offers '
        'a hundred and thirty-three million three hundred '
        'and thirty-three thousand common units at '
        'thirty-one dollars, raising four billion a hundred '
        'and thirty-three million, at the top of its range, '
        'with a concurrent sale of three billion of '
        'non-voting units to an investment vehicle of the '
        'People\u2019s Republic of China standing beside the '
        'offering, the largest American offering in five '
        'years. The private-equity era\u2019s formal '
        'monument, on the season\u2019s reading: the firm '
        'that took Equity Office at thirty-nine billion in '
        'February selling itself in June — and the '
        'skepticism is the sellers\u2019 own timing, stated '
        'in the same newspapers: the partners are selling at '
        'the top of the greatest credit market in the '
        'record, and every reader knows it, and buys.',
    citation:
        'The Blackstone Group L.P. (pricing release), '
        'Jun 21, 2007 \u00b7 Contemporary accounts (the '
        'offering and valuation), Jun 2007',
    offerStanding: 'Documented',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 2007, month: 6, day: 21),
        valueAfterCents: 500000,
        feeCents: 15000,
        note:
            'The offering closed, and the selling '
            'concession landed; the units begin trading on '
            'the twenty-second.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 2007, month: 8, day: 15),
        valueAfterCents: 400000,
        note:
            'The credit seizure: the offering stands, '
            'within six weeks, as the peak\u2019s dated '
            'monument entire, the buyout calendar the '
            'firm\u2019s own product fed standing shut by '
            'the autumn.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 2008, month: 12, day: 15),
        valueAfterCents: 150000,
        note:
            'The concession won, the retained stake '
            'standing below cost and far below its first '
            'marks, the issuer standing first in its '
            'industry at the era\u2019s end: a mixed record.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E7-22 — the TXU buyout paper (2007) (DOCUMENTED in
  // offer and in outcome within the era). Negotiated —
  // High-Yield: Offer Range $5,000–$25,000 (T-2);
  // allottedCents carries the floor. Dates at the
  // standing month convention: the offer on the first
  // morning of the February 2007 agreement month, the
  // closing at the middle of the October 2007 closing
  // month.
  // The era-end mark is tuning (head comment, item 7).
  // ------------------------------------------------------------
  VentureRecord(
    id: 'txu-buyout-paper-2007',
    catalogRef: 'E7-22',
    name: 'The TXU Buyout Paper',
    instrumentLine:
        'Acquisition Financing for TXU Corporation, '
        'Placed by Negotiation',
    offerDate: GameDate(year: 2007, month: 2, day: 1),
    closingDate: GameDate(year: 2007, month: 10, day: 15),
    allottedCents: 500000,
    roleConferred: 'Participant — Negotiated Placement',
    offerCopy:
        'The acquisition financing of the purchase of TXU '
        'Corporation — the Texas electric utility, holding '
        'company of the former Dallas Power and Light — by '
        'Kohlberg Kravis Roberts, TPG Capital, and Goldman '
        'Sachs Capital Partners, agreed this month in a '
        'transaction valued at about forty-five billion '
        'including assumed debt, the largest leveraged '
        'buyout in history, the buyers contributing about '
        'eight billion of equity against more than '
        'thirty-seven billion of debt. The buyout '
        'form\u2019s apotheosis entire, on the '
        'season\u2019s reading: a utility, the steadiest '
        'cash flows in the market\u2019s oldest industry, '
        'taken at the largest size ever financed, by the '
        'form\u2019s three greatest houses — and the '
        'steadiness is the wager\u2019s collateral, not its '
        'substance; the substance is a gas price, and gas '
        'prices are not a utility\u2019s to promise.',
    citation:
        'Contemporary accounts (the TXU buyout, \$45 '
        'billion), Feb 2007 \u00b7 Retrospective accounts '
        '(the deal\u2019s structure), 2014',
    offerStanding: 'Documented',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 2007, month: 10, day: 15),
        valueAfterCents: 500000,
        feeCents: 10000,
        note:
            'The purchase closed this month, the company '
            'renamed Energy Future Holdings at the closing, '
            'and the placement fee landed.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 2008, month: 12, day: 15),
        valueAfterCents: 450000,
        note:
            'The retained stake stands in a private '
            'structure whose wager — gas prices — the record '
            'shows already turning against it inside the '
            'era, the shale fields\u2019 supply rising in '
            'the same newspapers that carry the crisis: no '
            'default, no restructuring, and no exit stands '
            'inside the era.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 2008, month: 12, day: 15),
        valueAfterCents: 450000,
        note:
            'The income won at the second peak\u2019s '
            'fullest rates on the largest name in the '
            'form\u2019s history, the retained stake standing '
            'illiquid in the most leveraged structure the '
            'desk\u2019s books have ever carried, the issuer '
            'alive and generating: a mixed record.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E7-23 — a covenant-lite leveraged loan participation
  // (2007) (the desk's specific line CONSTRUCTION on a
  // DOCUMENTED form, its documented volumes, and its
  // documented course; the outcome DOCUMENTED in its class
  // and proportions). Negotiated — Credit / Repo in its
  // bookkeeping form: Offer Range $5,000–$25,000 (T-5);
  // allottedCents carries the floor. Values on the class's
  // documented shape: whole in principal, marked at the
  // crisis's prices.
  // ------------------------------------------------------------
  VentureRecord(
    id: 'covenant-lite-loan-participation-2007',
    catalogRef: 'E7-23',
    name: 'A Covenant-Lite Leveraged Loan Participation',
    instrumentLine:
        'A Participation in a Leveraged Loan Carrying '
        'No Maintenance Covenants, Placed by Negotiation',
    offerDate: GameDate(year: 2007, month: 1, day: 1),
    closingDate: GameDate(year: 2007, month: 6, day: 15),
    allottedCents: 500000,
    roleConferred: 'Participant — Negotiated Placement',
    offerCopy:
        'A participation in a leveraged loan of the '
        'buyout market\u2019s peak year — a loan to a '
        'leveraged borrower carrying no maintenance '
        'covenants, the lender\u2019s standing right to test '
        'the borrower\u2019s condition quarterly surrendered '
        'at the form\u2019s own altar, in the year '
        'covenant-lite issuance reaches about a hundred and '
        'eight billion, against about a billion six hundred '
        'million in 2005. The borrower\u2019s market entire, '
        'on the season\u2019s reading: strong sponsors, '
        'competing lenders, terms set by the taker of the '
        'money — and the loans are called light because '
        'something has been taken out of them, and the '
        'something is the lender\u2019s.',
    citation:
        'Federal Reserve Board (covenant-lite issuance '
        'series), Feb 2013 \u00b7 Federal Reserve Bank of '
        'Dallas (leveraged lending), Sep 2014',
    offerStanding: 'Construction',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 2007, month: 6, day: 15),
        valueAfterCents: 500000,
        feeCents: 10000,
        note:
            'The placement was taken, and the placement '
            'fee landed.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 2008, month: 6, day: 15),
        valueAfterCents: 400000,
        note:
            'The leveraged loan market\u2019s seizure and '
            'fall: the retained line stands serviced through '
            'the era by a borrower whose condition no '
            'covenant obliges it to report in the '
            'form\u2019s own terms, covenant-lite issuance '
            'having fallen to about three billion this year.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 2008, month: 12, day: 15),
        valueAfterCents: 400000,
        note:
            'The income won at the peak\u2019s spreads, the '
            'retained stake standing whole in principal on a '
            'going borrower and marked at the crisis\u2019s '
            'prices, its protection standing, by the '
            'form\u2019s own design, at the borrower\u2019s '
            'goodwill: a mixed record.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E7-24 — a line in two structured-credit funds (the
  // summer of 2007) (the desk form CONSTRUCTION, on the
  // E6-14 pattern; the funds, their strategy, and their
  // course DOCUMENTED entire). Negotiated — Credit / Repo
  // in its bookkeeping form: Offer Range $5,000–$25,000
  // (T-5); allottedCents carries the floor. Values on the
  // documented course to the funds' bankruptcy.
  // ------------------------------------------------------------
  VentureRecord(
    id: 'structured-credit-funds-2007',
    catalogRef: 'E7-24',
    name: 'The Bear Stearns Structured Credit Funds',
    instrumentLine:
        'A Participation in Two Structured-Credit '
        'Funds, Taken Through an Institutional Account',
    offerDate: GameDate(year: 2007, month: 1, day: 1),
    closingDate: GameDate(year: 2007, month: 6, day: 15),
    allottedCents: 500000,
    roleConferred: 'Participant — Negotiated Private Participation',
    offerCopy:
        'A participation in two hedge funds of a great '
        'securities house — the Bear Stearns High-Grade '
        'Structured Credit Strategies Fund and its Enhanced '
        'Leverage companion — funds holding leveraged '
        'positions in collateralized debt obligations '
        'backed in the main by subprime mortgages. A house '
        'of this firm\u2019s size holds no direct seat at '
        'such funds\u2019 minimums, and the desk\u2019s line '
        'stands through a client-of-the-firm\u2019s '
        'institutional account. The housing market\u2019s '
        'arbitrage entire, on the season\u2019s reading: '
        'senior tranches, agency-grade ratings, a great '
        'house\u2019s own money beside the investors\u2019 — '
        'and the collateral\u2019s price has been falling '
        'in public since February, and a leveraged holder of '
        'a falling price does not have a valuation problem; '
        'it has a calendar.',
    citation:
        'Contemporary accounts (the Bear Stearns funds), '
        'Jun\u2013Jul 2007 \u00b7 Standard accounts (losses '
        'of about \$1.8 billion), 2007',
    offerStanding: 'Construction',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 2007, month: 6, day: 15),
        valueAfterCents: 500000,
        feeCents: 10000,
        note:
            'The participation was taken, and the '
            'participation fee landed.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 2007, month: 6, day: 15),
        valueAfterCents: 200000,
        note:
            'The collateral calls: the funds\u2019 '
            'collateral is seized and sold by their lenders '
            'through June, and the house lends one fund three '
            'billion two hundred million in an attempt to '
            'hold the position.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 2007, month: 7, day: 31),
        valueAfterCents: 10000,
        note:
            'Both funds file for bankruptcy this day, with '
            'total investor losses estimated at about a '
            'billion eight hundred million: the retained '
            'participation stands at a fraction of its marks '
            'of the previous winter approaching nothing. A '
            'fallen record.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E7-25 — Visa Inc. initial public offering (March 2008)
  // (DOCUMENTED in offer and in outcome within the era).
  // Fixed Ticket (T-1). Values computed from the record's
  // own figures at the first day ($44 to $56.50, 642045);
  // the era-end value is tuning above cost (head comment,
  // item 5).
  // ------------------------------------------------------------
  VentureRecord(
    id: 'visa-offering-2008',
    catalogRef: 'E7-25',
    name: 'Visa Inc.',
    instrumentLine:
        '406,000,000 Shares of Class A Common Stock '
        'at \$44 a Share',
    offerDate: GameDate(year: 2008, month: 3, day: 18),
    closingDate: GameDate(year: 2008, month: 3, day: 18),
    allottedCents: 500000,
    offerCopy:
        'Visa — the payments network, owned for its whole '
        'life to this morning by the banks that use it — '
        'offers four hundred and six million shares of its '
        'class A common stock at forty-four dollars, two '
        'dollars above the high end of its expected range '
        'of thirty-seven to forty-two, raising seventeen '
        'billion nine hundred million, the largest initial '
        'public offering in the country\u2019s history to '
        'this date. The crisis\u2019s own sorting made '
        'visible, on the season\u2019s reading: the one '
        'great financial asset whose business is the '
        'movement of money rather than the lending of it, '
        'offered by the banks that own it in the week they '
        'most need the proceeds, two days after the Federal '
        'Reserve\u2019s rescue sale of Bear Stearns — and '
        'its prospectus states that the network handled more '
        'than forty-four billion transactions in its prior '
        'year.',
    citation:
        'Visa Inc. (company record), Mar 2008 \u00b7 '
        'Contemporary accounts (the offering, \$17.9 '
        'billion), Mar 2008',
    offerStanding: 'Documented',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 2008, month: 3, day: 18),
        valueAfterCents: 500000,
        feeCents: 15000,
        note:
            'The offering closed, and the selling '
            'concession landed; the underwriters exercise '
            'their overallotment for forty million six '
            'hundred thousand further shares on the '
            'twentieth, bringing the proceeds to about '
            'nineteen billion one hundred million.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 2008, month: 3, day: 19),
        valueAfterCents: 642045,
        note:
            'The first day entire: the shares close at '
            'fifty-six dollars and a half, a gain of about '
            'twenty-eight percent — the market paying above '
            'a raised price for a payments network in the '
            'week it buried an investment bank.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 2008, month: 12, day: 15),
        valueAfterCents: 550000,
        note:
            'The holding stands whole and above cost at '
            'the era\u2019s end, through the crisis\u2019s '
            'worst autumn: a whole record.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E7-26 — a repo line to a great investment bank (the
  // September 2008 filing) (the desk form CONSTRUCTION,
  // on the E6-15 pattern; the house, its funding, and its
  // course DOCUMENTED entire). Negotiated — Credit / Repo
  // (T-5 in its form, T-1 in its figure). Values on the
  // documented course to the filing. The closing stands
  // at January 15, 2008, ahead of the documented March
  // interim event (see the head comment, item 2).
  // ------------------------------------------------------------
  VentureRecord(
    id: 'repo-line-investment-bank-2008',
    catalogRef: 'E7-26',
    name: 'Lehman Brothers Holdings Inc.',
    instrumentLine:
        'A Participation in the Overnight Repurchase '
        'Financing of a Great Investment Bank, Taken '
        'Through the Desk\u2019s Bank',
    offerDate: GameDate(year: 2008, month: 1, day: 1),
    closingDate: GameDate(year: 2008, month: 1, day: 15),
    allottedCents: 500000,
    roleConferred: 'Participant — Participation in the Pooled Financing',
    offerCopy:
        'A participation in the overnight repurchase '
        'financing standing behind a great investment bank '
        '— Lehman Brothers Holdings, the country\u2019s '
        'fourth-largest, a house of about six hundred and '
        'thirty-nine billion of assets funded in the main '
        'in the repo market, rolling its borrowings nightly '
        'against collateral whose largest part is the '
        'era\u2019s mortgage paper. No circular of the '
        'standing kind exists for a line of this form; the '
        'desk\u2019s line stands through its bank. The money '
        'market\u2019s own furniture, on the season\u2019s '
        'reading: overnight, collateralized, a great name, '
        'a rate a fraction over the government\u2019s — and '
        'a balance sheet of six hundred and thirty-nine '
        'billion standing on equity of about twenty-six '
        'billion, funded nightly, is not a credit decision '
        'renewed each morning; it is a confidence decision, '
        'and confidence is the one collateral that cannot be '
        'inspected.',
    citation:
        'Lehman Brothers Holdings Inc. (bankruptcy '
        'petition, S.D.N.Y. Case No. 08-13555), Sep 15, '
        '2008 \u00b7 Federal Reserve (AIG facility), '
        'Sep 16, 2008',
    offerStanding: 'Construction',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 2008, month: 1, day: 15),
        valueAfterCents: 500000,
        feeCents: 10000,
        note:
            'The line was taken, and the fees landed.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 2008, month: 3, day: 16),
        valueAfterCents: 450000,
        note:
            'The Bear Stearns sale is gathered this day '
            'under Federal Reserve support: the form\u2019s '
            'warning, in the open, six months early.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 2008, month: 9, day: 15),
        valueAfterCents: 25000,
        note:
            'The house files Chapter 11 in the early '
            'morning of this day, listing about six hundred '
            'and thirty-nine billion of assets and about six '
            'hundred and thirteen billion of debts, the '
            'largest bankruptcy in the country\u2019s '
            'history: the retained line stands as a claim at '
            'a fraction of its face. A fallen record.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E7-27 — an offering that never closed (the autumn of
  // 2008) (the desk's specific line CONSTRUCTION on a
  // DOCUMENTED calendar and its documented interruption;
  // the outcome DOCUMENTED by class): the book's second
  // never-closed line, on the pattern of E7-08 — no fees,
  // the commitment released whole. Fixed Ticket (T-1),
  // committed and never called.
  // ------------------------------------------------------------
  VentureRecord(
    id: 'offering-never-closed-2008',
    catalogRef: 'E7-27',
    name: 'An Offering That Never Closed',
    instrumentLine:
        'Shares of an Operating Company, Filed and '
        'Withdrawn',
    offerDate: GameDate(year: 2008, month: 9, day: 1),
    closingDate: GameDate(year: 2008, month: 12, day: 31),
    allottedCents: 500000,
    offerCopy:
        'A representative operating-company offering of '
        'the season, filed into the market the September '
        'filings have frozen — a calendar that will make '
        'twenty-one offerings for the year entire, the '
        'great majority of the year\u2019s proceeds standing '
        'in a single March sale. The desk\u2019s commitment '
        'stands allotted and uncalled. In this season the '
        'postponements read, day by day, as weather.',
    citation:
        'Ritter (IPO statistics), 2026 \u00b7 Emergency '
        'Economic Stabilization Act (Public Law 110-343), '
        'Oct 3, 2008',
    offerStanding: 'Construction',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 2008, month: 9, day: 15),
        valueAfterCents: 500000,
        note:
            'Lehman Brothers files this day, and the sale '
            'is postponed, and postponed again: it has not '
            'occurred, and no fees stand earned.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 2008, month: 10, day: 3),
        valueAfterCents: 500000,
        note:
            'The Emergency Economic Stabilization Act is '
            'signed this day, authorizing the seven hundred '
            'billion Troubled Asset Relief Program, and the '
            'calendar\u2019s windows stand shut around it.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 2008, month: 12, day: 31),
        valueAfterCents: 500000,
        note:
            'The offering is withdrawn unpriced, the '
            'desk\u2019s commitment returned uncommitted — '
            'nothing lost and nothing made, the record '
            'standing as the book\u2019s second never-closed '
            'line.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E7-28 — a utility new-money bond (2008) (the specific
  // issue CONSTRUCTION; the outcome DOCUMENTED by class).
  // Fixed Ticket (T-1). Values: the class shape — par at
  // the era's end.
  // ------------------------------------------------------------
  VentureRecord(
    id: 'utility-new-money-bond-2008',
    catalogRef: 'E7-28',
    name: 'A Utility New-Money Bond',
    instrumentLine:
        'New-Money First Mortgage Bonds of an '
        'Operating Electric Utility',
    offerDate: GameDate(year: 2008, month: 1, day: 1),
    closingDate: GameDate(year: 2008, month: 6, day: 15),
    allottedCents: 500000,
    offerCopy:
        'A new-money first mortgage issue of an '
        'operating electric utility, of a calendar in '
        'which twenty-one operating-company offerings of '
        'every kind will be made this year if the present '
        'pace holds — the paper that still sells when the '
        'calendar has nearly stopped, at yields the famine '
        'years would have recognized. Utility new money in '
        'the autumn of 2008 reads as refuge at a price, as '
        'it read in 2000, and the price is the point.',
    citation:
        'Ritter (IPO statistics), 2026 \u00b7 '
        'Moody\u2019s Manual, 2009',
    offerStanding: 'Construction',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 2008, month: 6, day: 15),
        valueAfterCents: 500000,
        feeCents: 10000,
        note:
            'The utility books closed, and the fees '
            'landed.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 2008, month: 10, day: 15),
        valueAfterCents: 400000,
        note:
            'The crisis at its height: the marks have '
            'fallen with every long instrument in the '
            'country, the coupons paid beneath them at '
            'every date.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 2008, month: 12, day: 15),
        valueAfterCents: 500000,
        note:
            'Performing at par at the era\u2019s end: the '
            'desk\u2019s steadiest line closes its seventh '
            'era as it opened it, in the same form, eight '
            'years and two crashes apart.',
      ),
    ],
  ),
];

// ------------------------------------------------------------
// Part II — the carried records' stages in this era
// (ERA7-VENTURE-CATALOG section 5; Ruling R-3; Decision 77's
// one data model: the stages land in the Era 1 records
// themselves, under their Era 1 numbers).
// ------------------------------------------------------------

// E7-C1 — E1-06, the German municipal dollar loan: NO NEW
// STAGE IN THIS ERA. The record was read entire for
// 2000–2008 and no dated stage lands inside the span — the
// parent build appends NOTHING to the E1-06 record for
// Era 7. The holding stands at December 31, 2008 exactly
// as it stood at December 31, 1999: $5,000 committed,
// standing at $3,750 (valueAfterCents 375000 on its last
// landed stage, March 31, 1963 — still its last dated
// stage of any kind), its service the era's only stage
// for it, carried into Era 8's book — CARRIED THROUGH
// PERFORMING, NOT CLOSED.

// E7-C2 — E1-18, the Young Loan: the nine stages above are
// appended to the 'young-loan' record's stages in
// kEra1VentureCatalog, after its Era 6 stage and AHEAD of
// its standing final stage (the deferred-interest tail's
// last payment, October 3, 2010), exactly as the Era 5
// and Era 6 builds appended their stages to E1-18. The
// stages are interimMark: the record does NOT close here
// — no instalment is a settlement — and its finalOutcome
// remains the 2010 tail stage already standing in the
// record.
//
// U-4 READING (stated prominently, as the catalog's U-4
// and the U-10 precedent require): the instalments' cash
// amounts on the firm's line are UNVERIFIED in the
// research — the funding-bond terms stand documented in
// the aggregate, and no source read states the Young
// dollar tranche's per-instalment amount or the firm's
// line's share of one. The stages therefore land
// valueAfterCents 425000 — the holding's standing value,
// unchanged at its carried mark — and feeCents 0: NO cash
// is booked on the firm's line at any of the nine stages.
// If a later ruling takes an amount from validated terms,
// it lands as these stages' feeCents and nowhere else;
// until then the figure stands at zero and the gap stands
// named here, never silently filled.

/// The Era 8 venture catalog (ERA8-VENTURE-CATALOG-2026-
/// 12-17-v1): the era's twenty-eight offerings of 2009 to
/// 2019, in the order the circulars reach the desk, standing
/// in three bands on the catalog's own section groupings —
/// 2009–2012, the low, the silence, and the slow reopening;
/// 2013–2016, the middle years at the calm's measure;
/// 2017–2019, the late calm, the unicorn calendar, and the
/// floor. The mix stands as the research counts it
/// (section 6): ten whole, eight mixed, eight fallen, and
/// two that never close — the whole-heaviest book since
/// Era 6, counted at December 31, 2019, with the calm
/// unbroken and its breaking handed to Era 9 untouched.
/// The two carried records stand in Part II of the research
/// and are NOT in this list (the parent build handles them
/// separately, as in every earlier book): the German
/// municipal loan (E1-06) takes NO stage in this era and
/// carries through performing, not closed, at $3,750; the
/// Young Loan (E1-18) takes two dated interim stages in
/// its own record — the funding bonds' annual instalments
/// of October 3, 2009 and October 3, 2010, the second of
/// them the last payment — and is expressly NOT CLOSED,
/// not even at its last payment, its closing reserved to
/// Era 9's book.
///
/// Sizing (the research's section 3; Decision 75 dated by
/// this book): Ruling R-1's $5,000 standard ticket stands —
/// the catalog's T-1 — on every Fixed Ticket record: every
/// initial public offering, hot issue, and small syndicate
/// participation through 2019 entire. The ticket did not
/// move in Era 8: no new dated door opened inside
/// 2009–2019 on any source the research read. The
/// Jumpstart Our Business Startups Act, signed April 5,
/// 2012, changed how an offering is filed and disclosed,
/// not how a participant's line is sized, and is expressly
/// not a sizing door; the direct listing, carried to the
/// market by Spotify on April 3, 2018 and by Slack on
/// June 20, 2019, is not an offering at all — no capital
/// raised, no underwriter's allotment, no selling group —
/// and this book takes no record in that form. The three
/// negotiated doors Era 6 dated and Era 7 confirmed stand
/// confirmed as this era's inheritance, on this era's own
/// record: Negotiated — High-Yield from 1977, carried in
/// standing through the recovery's reopening of the
/// leveraged markets and the calm's ordinary volumes
/// (E8-14; range $5,000–$25,000, the catalog's T-2);
/// Negotiated — Shelf from March 3, 1982, carried in
/// standing, in the automatic shelf's widened form of
/// December 1, 2005, as the standing machinery of the
/// recovery's first sales (E8-06; range $5,000–$50,000,
/// the catalog's T-3); and Negotiated — 144A from
/// April 30, 1990, carried in standing as the standing
/// institutional route beside the public one through the
/// era entire (E8-12; range $5,000–$25,000, the catalog's
/// T-4). The credit, repo, and financing-chain lines were
/// never syndicate tickets in any era and carry their
/// true forms (E8-03, E8-08, E8-10, E8-16; the catalog's
/// T-5 and T-6). DATA FORM: allottedCents stands at
/// $5,000 on every record — on the negotiated records
/// that figure is the range's floor, the desk's taken
/// amount being player-sized within the range under
/// Decision 75's offer-range model; the range itself
/// stands in the record's header comment and, on the
/// credit and financing-chain forms, the form stands in
/// the role line, on the E4-20 pattern. NOTE ON THE
/// REGIMES: the desk build keys no sizing regime in code,
/// exactly as Era 6's and Era 7's books stated for their
/// doors; the regimes stand in the data alone, in the
/// header comments, the role lines, and the
/// allottedCents floor.
///
/// TUNING REGISTER (the catalog's section 7, carried into
/// the data): fee and concession amounts are the desk
/// build's tuning on the documented anchors, as in the
/// earlier books — two percent on bonds (feeCents 10000
/// on the $5,000 ticket), three percent on stock
/// underwritings (15000). Stage values on documented
/// paths are computed from the record's own figures
/// where the record gives them (General Motors' $33 to
/// its $34.19 first-day close; Tesla's $17 to $23.89;
/// Facebook's $38 to $38.23 and to about half the price
/// in September 2012; Alibaba's $68 to $93.89; Square's
/// $9 to $13.07; Snap's $17 to $24.48; Dropbox's $21 to
/// $28.48; Fitbit's exit priced at the November 2019
/// agreement's $7.35 against its $20 price; Lyft's $72
/// to $78.29 and to its $43.02 year-end price; Beyond
/// Meat's $25 to $65.75; Uber's $45 to $41.57 and to its
/// $29.74 year-end price). Figures placed as tuning
/// where the research leaves the figure open, flagged
/// here as the research flags them: (1) the high-yield,
/// shelf, 144A, and credit placement and participation
/// fees (E8-03, E8-06, E8-08, E8-10, E8-12, E8-14,
/// E8-16) at the bond anchor, 10000, computed on the
/// range's $5,000 floor as the data form above states —
/// no syndicate circular existed for the credit and
/// financing-chain forms, and the research prices no
/// figure from those forms' own terms (the catalog's
/// T-5 and T-6). (2) THE ERA-END MULTIPLES WITHOUT A
/// FIGURE (the catalog's U-5): for Tesla, HCA, Facebook,
/// Alibaba, and Square the research states the holdings
/// at large multiples of cost at December 31, 2019
/// without a December 31 price; their era-end values
/// stand as tuning on the documented courses — Tesla at
/// three times cost (1500000), HCA at four times
/// (2000000), Facebook at four times (2000000), Alibaba
/// at three times (1500000), and Square at four times
/// (2000000) — and their interim carry stages stand as
/// tuning on the same courses. (3) General Motors'
/// era-end value (550000) is tuning above cost on the
/// documented course, the research stating the holding
/// above its offering price at the era's end without a
/// figure (the catalog's U-8). (4) Snap's and Dropbox's
/// era-end values (400000 and 475000) and Beyond Meat's
/// interim and era-end values (1000000 and 1500000) are
/// tuning on their documented courses, the research
/// stating the standings — below cost, near cost, and
/// above cost far below the summer's marks — without
/// era-end figures.
///
/// JUDGMENTS — every record whose dates or figures needed
/// one, named with its grounds, on the Era 6 addendum's
/// pattern: (1) MONTH-ONLY DATES stand at the standing
/// month convention the earlier catalogs use: a
/// month-precision offer stands on the month's first
/// morning and its closing at the month's middle:
/// E8-07 (March 2011). Exact days stand where the
/// research gives them: E8-04 (November 18, 2010), E8-05
/// (June 29, 2010), E8-09 (November 4, 2011), and E8-11
/// (May 18, 2012), with the remaining dated offerings on
/// their own documented days. (2) YEAR-ONLY DATES stand
/// at the standing construction — the circular on
/// January 1, the books closing June 15 — as in Era 4's,
/// Era 5's, Era 6's, and Era 7's books: E8-01, E8-03,
/// E8-06, E8-08, E8-12, E8-13, E8-14, E8-16, E8-20, and
/// E8-28; E8-10's offer stands in 2011 and E8-16's in
/// 2013 on the research's own dating of those lines.
/// (3) ERA-END final outcomes stand at December 15,
/// 2019, the standing era-end mark convention, except
/// the records whose own dates rule: E8-03 (November 1,
/// 2009), E8-08 (October 31, 2011), E8-10 (January 19,
/// 2012), E8-16 (April 29, 2014), E8-24 and E8-26
/// (December 31, 2019, on the research's own year-end
/// dating), and the two never-closed records E8-02
/// (December 31, 2009) and E8-27 (September 30, 2019,
/// the withdrawal's own date). (4) THE TWO NEVER-CLOSED
/// RECORDS (E8-02, E8-27) stand on the E7-08 and E7-27
/// mechanism entire: no fees stage, allottedCents at
/// the research's $5,000, interim marks at full value,
/// and the commitment released whole at the final stage
/// — nothing lost and nothing made. E8-27's offer date
/// is its registration's public filing date, August 14,
/// 2019. (5) STAGE PLACEMENTS: an interim stage the
/// research dates by a range, a season, or a month
/// alone stands at a single dated point inside it, on
/// the standing conventions above, its note speaking of
/// the range and not the day: the multi-year carries of
/// E8-05, E8-07, E8-11, E8-12, E8-13, E8-14, E8-18,
/// E8-22, and E8-23; E8-03's July to October 2009 stage
/// at October 15, 2009; E8-06's 2011–2012 stage at
/// December 15, 2012; E8-16's 2013–2014 stage at
/// March 15, 2014; E8-18's November 2019 stage at
/// November 15, 2019; and E8-25's July to December 2019
/// stage at October 15, 2019.
const List<VentureRecord> kEra8VentureCatalog = <VentureRecord>[
  // ------------------------------------------------------------
  // E8-01 — a utility new-money bond (2009) (the specific
  // issue CONSTRUCTION; the outcome DOCUMENTED by class).
  // Fixed Ticket (T-1). Values: the class shape — par at the
  // era's end.
  // ------------------------------------------------------------
  VentureRecord(
    id: 'utility-new-money-bond-2009',
    catalogRef: 'E8-01',
    name: 'A Utility New-Money Bond',
    instrumentLine:
        'New-Money First Mortgage Bonds of an Operating '
        'Electric Utility',
    offerDate: GameDate(year: 2009, month: 1, day: 1),
    closingDate: GameDate(year: 2009, month: 6, day: 15),
    allottedCents: 500000,
    offerCopy:
        'A new-money first mortgage issue of an operating '
        'electric utility, of a calendar in which '
        'forty-one operating-company offerings of every '
        'kind will be made this year if the present pace '
        'holds — the paper that still sells when the '
        'calendar has nearly stopped, at yields the '
        'famine years would have recognized. Utility new '
        'money in 2009 reads as refuge at a price, as it '
        'read in 2000 and in 2008, and the price is the '
        'point.',
    citation:
        'Ritter (IPO statistics), 2026 \u00b7 '
        'Moody\u2019s Manual, 2010',
    offerStanding: 'Construction',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 2009, month: 6, day: 15),
        valueAfterCents: 500000,
        feeCents: 10000,
        note:

            'The utility books closed, and the fees landed.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 2015, month: 12, day: 15),
        valueAfterCents: 500000,
        note:
            'Coupons paid at every date through the low, the '
            'recovery, and the long calm, the marks rising '
            'with every long instrument in the country as the '
            'calm lengthens.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 2019, month: 12, day: 15),
        valueAfterCents: 500000,
        note:
            'Performing at par at the era\u2019s end: the '
            'desk\u2019s steadiest line opens its eighth era '
            'as it opened its seventh. A whole record.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E8-02 — an offering that never closed (2009) (the desk's
  // specific line CONSTRUCTION on a DOCUMENTED calendar and
  // its documented interruption; the outcome DOCUMENTED by
  // class): the book's first never-closed line, standing on
  // the E7-08 and E7-27 mechanism entire — no fees, the
  // commitment released whole. Fixed Ticket (T-1), committed
  // and never called.
  // ------------------------------------------------------------
  VentureRecord(
    id: 'offering-never-closed-2009',
    catalogRef: 'E8-02',
    name: 'An Offering That Never Closed',
    instrumentLine:
        'Shares of an Operating Company, Filed and '
        'Withdrawn',
    offerDate: GameDate(year: 2009, month: 1, day: 1),
    closingDate: GameDate(year: 2009, month: 12, day: 31),
    allottedCents: 500000,
    offerCopy:
        'A representative operating-company offering of '
        'the season, filed into the market the crisis has '
        'frozen — a calendar that will make forty-one '
        'offerings for the year entire against three '
        'hundred and eighty in 2000. Seasoned houses '
        'themselves are selling paper to the government '
        'under the programmes of the season before they '
        'sell it to the public at any price. The '
        'desk\u2019s commitment stands allotted and '
        'uncalled. In this season the postponements read, '
        'day by day, as weather.',
    citation:
        'Ritter (IPO statistics), 2026 \u00b7 Standard '
        'and Poor (index record, Mar 9, 2009)',
    offerStanding: 'Construction',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 2009, month: 3, day: 9),
        valueAfterCents: 500000,
        note:
            'The market\u2019s crisis low this day, the '
            'Standard and Poor 500 closing at 676.53: the '
            'sale is postponed, and postponed again — it has '
            'not occurred, and no fees stand earned.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 2009, month: 12, day: 31),
        valueAfterCents: 500000,
        note:
            'The offering is withdrawn unpriced, the '
            'desk\u2019s commitment returned uncommitted — '
            'nothing lost and nothing made, the record '
            'standing as the book\u2019s first never-closed '
            'line.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E8-03 — a line in a commercial lender's paper (the 2009
  // filing) (the desk form CONSTRUCTION, stated in the
  // record's own text, on the E7-07 pattern; the house and its
  // course DOCUMENTED entire). Negotiated — Credit / Repo in
  // its bookkeeping form (T-5 in its form, T-1 in its figure).
  // Values on the documented course to the filing.
  // ------------------------------------------------------------
  VentureRecord(
    id: 'commercial-lender-paper-2009',
    catalogRef: 'E8-03',
    name: 'CIT Group Inc.',
    instrumentLine:
        'A Participation in the Paper of the House\u2019s '
        'Financing Chain, Taken Through the Desk\u2019s '
        'Bank',
    offerDate: GameDate(year: 2009, month: 1, day: 1),
    closingDate: GameDate(year: 2009, month: 6, day: 15),
    allottedCents: 500000,
    roleConferred: 'Participant — Financing-Chain Participation',
    offerCopy:
        'A small participation in the paper standing '
        'behind a great commercial lender — CIT Group, '
        'founded in 1908, a lender to small and '
        'middle-market businesses across the country, '
        'standing on short-term funding its markets will '
        'no longer roll. No circular of the standing kind '
        'exists for a line of this form; the desk\u2019s '
        'line stands through its bank, in the '
        'house\u2019s financing chain. The '
        'recovery\u2019s own wager, on the season\u2019s '
        'reading: a century-old lender, a government '
        'facility standing behind it — and a house that '
        'funds long loans in a market that has stopped '
        'funding anything long.',
    citation:
        'CIT Group Inc. (bankruptcy record), Nov 1, 2009 '
        '\u00b7 Contemporary accounts (the 2009 rescue '
        'and exchange), 2009',
    offerStanding: 'Construction',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 2009, month: 6, day: 15),
        valueAfterCents: 500000,
        feeCents: 10000,
        note:

            'The line was taken, and the fees landed.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 2009, month: 10, day: 15),
        valueAfterCents: 150000,
        note:
            'The rescue, the exchange, and its failure stand '
            'in the open through these months, the '
            'exchange\u2019s own terms stating in figures '
            'what the old paper is expected to be worth.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 2009, month: 11, day: 1),
        valueAfterCents: 50000,
        note:
            'The house files a pre-arranged Chapter 11 this '
            'day, after its bondholders decline the exchange: '
            'the retained line stands as a creditor\u2019s '
            'claim at a fraction of its face. A fallen '
            'record.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E8-04 — General Motors Company initial public offering
  // (November 2010) (DOCUMENTED in offer and in outcome within
  // the era; the offering's total including the preferred and
  // the overallotment UNVERIFIED, the catalog's U-2). Fixed
  // Ticket (T-1). Values computed from the record's own
  // figures at the first day ($33 to $34.19, 518030); the era-
  // end value is tuning above cost (see the head comment).
  // ------------------------------------------------------------
  VentureRecord(
    id: 'general-motors-offering-2010',
    catalogRef: 'E8-04',
    name: 'General Motors Company',
    instrumentLine:

        'Common Stock at \$33 a Share',
    offerDate: GameDate(year: 2010, month: 11, day: 18),
    closingDate: GameDate(year: 2010, month: 11, day: 18),
    allottedCents: 500000,
    offerCopy:
        'General Motors — the reorganized motor company, '
        'standing seventeen months out of the old '
        'company\u2019s Chapter 11 of June 1, 2009 — '
        'offers common stock at thirty-three dollars, '
        'raising about fifteen billion eight hundred '
        'million in common stock, with preferred stock '
        'sold beside it, the largest American offering of '
        'its year; the United States Treasury stands '
        'among the sellers, reducing the holding it took '
        'in the rescue. The crisis\u2019s certificate of '
        'resolution in a single offering, on the '
        'season\u2019s reading: the government selling, '
        'the public buying, the price argued in single '
        'figures — and the skepticism is the '
        'seller\u2019s identity in reverse from '
        '2007\u2019s, a rescuer exiting a rescue, with '
        'figures checkable at every dealership in the '
        'country.',
    citation:
        'General Motors Company (offering record), Nov '
        '2010 \u00b7 United States Treasury (exit '
        'record), Dec 2013',
    offerStanding: 'Documented',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 2010, month: 11, day: 18),
        valueAfterCents: 500000,
        feeCents: 15000,
        note:
            'The offering closed, and the selling concession '
            'landed — on the largest sale of its year.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 2010, month: 11, day: 18),
        valueAfterCents: 518030,
        note:
            'The first day entire: the shares close at '
            'thirty-four dollars and nineteen cents, a gain '
            'of about 3.6 percent — a rescued company sold at '
            'the largest size of its year and gained less '
            'than four percent, in a season when four percent '
            'reads as a certificate.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 2013, month: 12, day: 15),
        valueAfterCents: 525000,
        note:
            'The Treasury completes its exit this month, the '
            'rescue\u2019s account closing on its own record.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 2019, month: 12, day: 15),
        valueAfterCents: 550000,
        note:
            'The concession won at closing on the year\u2019s '
            'largest sale, the retained stake standing above '
            'cost at the era\u2019s end on a company whose '
            'survival, at the offering, had been a public act '
            'rather than a market judgement: a mixed record, '
            'on the standing convention for rescued issuers.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E8-05 — Tesla Motors, Inc. initial public offering (June
  // 2010) (DOCUMENTED in offer and in outcome within the era).
  // Fixed Ticket (T-1). Values computed from the record's own
  // figures at the first day ($17 to $23.89, 702647); the era-
  // end value is tuning at a large multiple (the catalog's U-5
  // — see the head comment).
  // ------------------------------------------------------------
  VentureRecord(
    id: 'tesla-offering-2010',
    catalogRef: 'E8-05',
    name: 'Tesla Motors, Inc.',
    instrumentLine:

        '13,300,000 Shares at \$17 a Share',
    offerDate: GameDate(year: 2010, month: 6, day: 29),
    closingDate: GameDate(year: 2010, month: 6, day: 29),
    allottedCents: 500000,
    offerCopy:
        'Tesla Motors — the electric motor company, '
        'founded in 2003, the first American motor '
        'company to sell itself to the public since Ford '
        'in 1956 — offers thirteen million three hundred '
        'thousand shares at seventeen dollars, above its '
        'range of fourteen to sixteen, raising two '
        'hundred and twenty-six million one hundred '
        'thousand, at an underwriting discount of a '
        'dollar and ten and a half cents a share. A wager '
        'entire, on the season\u2019s reading: a motor '
        'company with one model, losses printed in its '
        'own statements, and a technology the industry '
        'has declined for a century — and the cars exist, '
        'and the price, at two hundred and twenty-six '
        'million entire, is the smallest great argument '
        'of the reopening.',
    citation:
        'Tesla Motors, Inc. (prospectus, Form 424B4), Jun '
        '28, 2010 \u00b7 Contemporary accounts (first '
        'day), Jun 29, 2010',
    offerStanding: 'Documented',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 2010, month: 6, day: 29),
        valueAfterCents: 500000,
        feeCents: 15000,
        note:
            'The offering closed, and the selling concession '
            'landed.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 2010, month: 6, day: 29),
        valueAfterCents: 702647,
        note:
            'The first day entire: the shares close at '
            'twenty-three dollars and eighty-nine cents, a '
            'gain of about 40.5 percent, on a day the general '
            'market falls by more than two percent.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 2015, month: 12, day: 15),
        valueAfterCents: 1000000,
        note:
            'The retained allotment is carried through the '
            'company\u2019s era course at marks the record '
            'carries entire, this stage standing at a single '
            'dated point inside the 2011–2019 carry.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 2019, month: 12, day: 15),
        valueAfterCents: 1500000,
        note:
            'The holding stands at a large multiple of cost '
            'at the era\u2019s end: a whole record.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E8-06 — a seasoned shelf takedown (2010) (the desk's
  // specific line CONSTRUCTION on a DOCUMENTED form and its
  // documented standing; the outcome DOCUMENTED by class).
  // Negotiated — Shelf, in its widened form of December 1,
  // 2005: Offer Range $5,000–$50,000 (T-3); allottedCents
  // carries the range's floor. Values: the class shape —
  // performing at par.
  // ------------------------------------------------------------
  VentureRecord(
    id: 'seasoned-shelf-takedown-2010',
    catalogRef: 'E8-06',
    name: 'A Seasoned Shelf Takedown',
    instrumentLine:
        'Senior Notes of a Large Seasoned Issuer, Taken '
        'Down off an Automatic Shelf Registration',
    offerDate: GameDate(year: 2010, month: 1, day: 1),
    closingDate: GameDate(year: 2010, month: 6, day: 15),
    allottedCents: 500000,
    roleConferred: 'Participant — Negotiated Take-Down',
    offerCopy:
        'A takedown of senior notes of a large seasoned '
        'issuer off an automatic shelf registration '
        'statement — the form the Securities Offering '
        'Reform widened on December 1, 2005 — in the '
        'recovery\u2019s first full calendar year, when '
        'the paper that sells first is the paper of '
        'houses that have never stopped being able to '
        'sell it. Housekeeping at speed in a reopening '
        'market, on the season\u2019s reading: a great '
        'issuer, a standing registration, a price set in '
        'an afternoon — and that plainness, in a year of '
        'ninety-one offerings, is the form\u2019s whole '
        'argument.',
    citation:
        'Ritter (IPO statistics), 2026 \u00b7 Gao and '
        'Ritter (seasoned offering record), 2010',
    offerStanding: 'Construction',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 2010, month: 6, day: 15),
        valueAfterCents: 500000,
        feeCents: 10000,
        note:
            'The takedown was placed, and the placement fee '
            'landed.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 2012, month: 12, day: 15),
        valueAfterCents: 500000,
        note:
            'The recovery\u2019s second and third years: the '
            'class\u2019s marks have recovered with the '
            'calendar\u2019s, the line serviced at every '
            'date, this stage standing at a single dated '
            'point inside the 2011–2012 carry.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 2019, month: 12, day: 15),
        valueAfterCents: 500000,
        note:
            'Performing at par at the era\u2019s end: a whole '
            'record, and the era\u2019s evidence that the '
            'shelf door stood open through its opening '
            'seasons entire, on negotiated terms, as a matter '
            'of routine.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E8-07 — HCA Holdings, Inc. initial public offering (March
  // 2011) (DOCUMENTED in offer and in outcome within the era).
  // Fixed Ticket (T-1). Dates at the standing month
  // convention. The era-end value is tuning at a large
  // multiple (the catalog's U-5 — see the head comment).
  // ------------------------------------------------------------
  VentureRecord(
    id: 'hca-offering-2011',
    catalogRef: 'E8-07',
    name: 'HCA Holdings, Inc.',
    instrumentLine:

        'Shares at \$30 a Share',
    offerDate: GameDate(year: 2011, month: 3, day: 1),
    closingDate: GameDate(year: 2011, month: 3, day: 15),
    allottedCents: 500000,
    offerCopy:
        'HCA Holdings — the country\u2019s largest '
        'hospital company, taken private in 2006 in the '
        'buyout this desk\u2019s Era 7 book carries — '
        'offers shares at thirty dollars, raising about '
        'three billion seven hundred and ninety million, '
        'the largest buyout-backed offering in the '
        'country\u2019s history to this date. The buyout '
        'market\u2019s certificate of survival entire, on '
        'the season\u2019s reading: the largest name of '
        '2006, sold back to the public by the same houses '
        'that took it private — and the counterweight is '
        'the debt the company still carries, stated in '
        'its circular in figures no reader of 2006\u2019s '
        'needs explained twice.',
    citation:
        'HCA Holdings, Inc. (offering record), Mar 2011 '
        '\u00b7 Contemporary accounts (the 2011 '
        'offering), Mar 2011',
    offerStanding: 'Documented',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 2011, month: 3, day: 15),
        valueAfterCents: 500000,
        feeCents: 15000,
        note:
            'The offering closed, and the selling concession '
            'landed.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 2015, month: 12, day: 15),
        valueAfterCents: 1000000,
        note:
            'The retained allotment is carried through the '
            'company\u2019s whole era course as a public '
            'company, this stage standing at a single dated '
            'point inside the 2011–2019 carry.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 2019, month: 12, day: 15),
        valueAfterCents: 2000000,
        note:
            'The holding stands at a large multiple of cost '
            'at the era\u2019s end: a whole record.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E8-08 — a line in a futures broker's paper (the 2011
  // filing) (the desk form CONSTRUCTION, stated in the
  // record's own text, on the E7-07 pattern; the house and its
  // course DOCUMENTED entire). Negotiated — Credit / Repo in
  // its bookkeeping form (T-5 in its form, T-1 in its figure).
  // Values on the documented course to the filing.
  // ------------------------------------------------------------
  VentureRecord(
    id: 'futures-broker-paper-2011',
    catalogRef: 'E8-08',
    name: 'MF Global Holdings Ltd.',
    instrumentLine:
        'A Participation in the Paper of the House\u2019s '
        'Financing Chain, Taken Through the Desk\u2019s '
        'Bank',
    offerDate: GameDate(year: 2011, month: 1, day: 1),
    closingDate: GameDate(year: 2011, month: 6, day: 15),
    allottedCents: 500000,
    roleConferred: 'Participant — Financing-Chain Participation',
    offerCopy:
        'A small participation in the paper standing '
        'behind a great futures and securities broker — '
        'MF Global, a house standing at the centre of the '
        'country\u2019s futures markets, its chief '
        'executive a former governor and senator, its '
        'book carrying a position of about six billion '
        'three hundred million in the short-term debt of '
        'European governments. No circular of the '
        'standing kind exists for a line of this form; '
        'the desk\u2019s line stands through its bank. A '
        'survivor\u2019s market entire, on the '
        'season\u2019s reading: a great franchise, a '
        'famous chief executive, a position in government '
        'paper of the kind the era calls a sure thing in '
        'print — and the sure thing stands at a multiple '
        'of the equity beneath it.',
    citation:
        'MF Global Holdings Ltd. (bankruptcy record), Oct '
        '31, 2011 \u00b7 Trustee\u2019s record (customer '
        'segregated funds), 2011–2012',
    offerStanding: 'Construction',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 2011, month: 6, day: 15),
        valueAfterCents: 500000,
        feeCents: 10000,
        note:

            'The line was taken, and the fees landed.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 2011, month: 10, day: 15),
        valueAfterCents: 150000,
        note:
            'The disclosure, the downgrades, and the '
            'withdrawal of the counterparties stand in a '
            'single week of this month, in the open.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 2011, month: 10, day: 31),
        valueAfterCents: 50000,
        note:
            'The house files Chapter 11 this day, a shortfall '
            'in customer segregated funds, estimated at about '
            'a billion six hundred million, found in the '
            'filing\u2019s first days: the retained line '
            'stands as a creditor\u2019s claim at a fraction '
            'of its face. A fallen record.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E8-09 — Groupon, Inc. initial public offering (November
  // 2011) (DOCUMENTED in offer and in outcome within the era).
  // Fixed Ticket (T-1). Values on the documented course: the
  // retained participation to a fraction of cost.
  // ------------------------------------------------------------
  VentureRecord(
    id: 'groupon-offering-2011',
    catalogRef: 'E8-09',
    name: 'Groupon, Inc.',
    instrumentLine:

        '35,000,000 Shares at \$20 a Share',
    offerDate: GameDate(year: 2011, month: 11, day: 4),
    closingDate: GameDate(year: 2011, month: 11, day: 4),
    allottedCents: 500000,
    offerCopy:
        'Groupon — the daily-deals company, founded in '
        '2008, the fastest-growing company of its season '
        'on the era\u2019s own accounts — offers '
        'thirty-five million shares at twenty dollars, '
        'above its range, raising seven hundred million. '
        'The wire\u2019s claim on local commerce entire, '
        'on the season\u2019s reading: tens of millions '
        'of subscribers, growth at rates the era measures '
        'in hundreds of percent, a refusal of a great '
        'search company\u2019s purchase offer standing in '
        'its story as a certificate — and the '
        'counterweight is arithmetic any house can do '
        'from the same circular: the company pays more to '
        'acquire each subscriber than the '
        'subscriber\u2019s deals, in the main, return.',
    citation:
        'Groupon, Inc. (offering record), Nov 2011 \u00b7 '
        'Contemporary accounts (first day and 2012 '
        'course), 2011–2012',
    offerStanding: 'Documented',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 2011, month: 11, day: 4),
        valueAfterCents: 500000,
        feeCents: 15000,
        note:
            'The offering closed, and the selling concession '
            'landed; the shares close their first day at '
            'twenty-six dollars and eleven cents, a gain of '
            'about 31 percent.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 2012, month: 4, day: 15),
        valueAfterCents: 400000,
        note:
            'The shares stand below the offering price, the '
            'company\u2019s accounts restated in the same '
            'season.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 2019, month: 12, day: 15),
        valueAfterCents: 50000,
        note:
            'The retained participation stands at a fraction '
            'of cost at the era\u2019s end, on a company '
            'still alive as a small name in a market that has '
            'absorbed its form: a fallen record.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E8-10 — a line in a great name's paper (the 2012 filing)
  // (the desk form CONSTRUCTION, stated in the record's own
  // text, on the E7-07 pattern; the company and its course
  // DOCUMENTED entire). Negotiated — Credit / Repo in its
  // bookkeeping form (T-5 in its form, T-1 in its figure). The
  // offer stands in 2011 on the research's own dating. Values
  // on the documented course to the filing.
  // ------------------------------------------------------------
  VentureRecord(
    id: 'great-name-paper-2011',
    catalogRef: 'E8-10',
    name: 'Eastman Kodak Company',
    instrumentLine:
        'A Participation in the Debt of the House\u2019s '
        'Financing Chain, Taken Through the Desk\u2019s '
        'Bank',
    offerDate: GameDate(year: 2011, month: 1, day: 1),
    closingDate: GameDate(year: 2011, month: 6, day: 15),
    allottedCents: 500000,
    roleConferred: 'Participant — Financing-Chain Participation',
    offerCopy:
        'A small participation in the debt standing '
        'behind a great name of the print century — '
        'Eastman Kodak, founded in the nineteenth '
        'century, the standing name in photography for a '
        'hundred years, standing in the networked century '
        'with a portfolio of patents where its film '
        'business stood. No circular of the standing kind '
        'exists for a line of this form; the desk\u2019s '
        'line stands through its bank. A patent sale '
        'waiting to happen, on the season\u2019s reading: '
        'a great name, a portfolio the technology houses '
        'are said to need, a price that assumes the '
        'auction — and the company burns cash in every '
        'quarter the auction is awaited.',
    citation:
        'Eastman Kodak Company (bankruptcy record), Jan '
        '19, 2012 \u00b7 Contemporary accounts (the '
        'patent sale), 2012',
    offerStanding: 'Construction',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 2011, month: 6, day: 15),
        valueAfterCents: 500000,
        feeCents: 10000,
        note:

            'The line was taken, and the fees landed.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 2011, month: 12, day: 15),
        valueAfterCents: 150000,
        note:
            'The company\u2019s cash falls through the year, '
            'in the open.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 2012, month: 1, day: 19),
        valueAfterCents: 50000,
        note:
            'The company files Chapter 11 this day: the '
            'retained line stands as a creditor\u2019s claim '
            'at a fraction of its face. A fallen record.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E8-11 — Facebook, Inc. initial public offering (May 2012)
  // (DOCUMENTED in offer and in outcome within the era). Fixed
  // Ticket (T-1). Values computed from the record's own
  // figures at the first day ($38 to $38.23, 503026) and at
  // the September 2012 mark (about half the price, 250000);
  // the era-end value is tuning at a large multiple (the
  // catalog's U-5 — see the head comment).
  // ------------------------------------------------------------
  VentureRecord(
    id: 'facebook-offering-2012',
    catalogRef: 'E8-11',
    name: 'Facebook, Inc.',
    instrumentLine:

        '421,233,615 Shares at \$38 a Share',
    offerDate: GameDate(year: 2012, month: 5, day: 18),
    closingDate: GameDate(year: 2012, month: 5, day: 18),
    allottedCents: 500000,
    offerCopy:
        'Facebook — the social network, founded in 2004 — '
        'offers four hundred and twenty-one million two '
        'hundred and thirty-three thousand six hundred '
        'and fifteen shares at thirty-eight dollars, at '
        'the top of a range raised from twenty-eight to '
        'thirty-five dollars to thirty-four to '
        'thirty-eight in the offering\u2019s final week, '
        'raising sixteen billion and valuing the company '
        'at about a hundred and four billion, the largest '
        'valuation for a newly public company to this '
        'date and the largest technology offering in the '
        'country\u2019s history to this date. The '
        'wire\u2019s standing doorway entire, on the '
        'season\u2019s reading: a billion users standing '
        'in its own statements — and the price has been '
        'raised, and the size increased by a quarter, in '
        'the sale\u2019s final week, by sellers a part of '
        'whose shares are their own.',
    citation:
        'Facebook, Inc. (offering record), May 2012 '
        '\u00b7 Contemporary accounts (the offering and '
        'first day), May 2012',
    offerStanding: 'Documented',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 2012, month: 5, day: 18),
        valueAfterCents: 500000,
        feeCents: 15000,
        note:
            'The offering closed, and the selling concession '
            'landed.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 2012, month: 5, day: 18),
        valueAfterCents: 503026,
        note:
            'The first day entire: the shares open at '
            'forty-two dollars and five cents after an '
            'exchange systems failure delays the opening, and '
            'close at thirty-eight dollars and twenty-three '
            'cents, a gain of twenty-three cents, held at the '
            'price in the main by the lead manager\u2019s '
            'support.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 2012, month: 9, day: 15),
        valueAfterCents: 250000,
        note:
            'The shares stand at about half the offering '
            'price this month.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 2016, month: 12, day: 15),
        valueAfterCents: 1000000,
        note:
            'The price recovered in the summer of 2013, and '
            'the retained allotment is carried through the '
            'company\u2019s whole era course, this stage '
            'standing at a single dated point inside the '
            '2013–2019 carry.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 2019, month: 12, day: 15),
        valueAfterCents: 2000000,
        note:
            'The holding stands at a large multiple of cost '
            'at the era\u2019s end: a whole record.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E8-12 — a Rule 144A private placement (2012) (the desk's
  // specific line CONSTRUCTION on a DOCUMENTED regime and its
  // documented terms; the outcome DOCUMENTED by class).
  // Negotiated — 144A: Offer Range $5,000–$25,000 (T-4);
  // allottedCents carries the range's floor. The desk's line
  // stands through its bank's or its correspondent's
  // institutional account, on the E6-08 and E7-14 pattern
  // stated in the record's own text. Values: the class shape —
  // whole in principal, marked at the private market's
  // standing discount (425000, on the E7-14 pattern).
  // ------------------------------------------------------------
  VentureRecord(
    id: 'rule-144a-placement-2012',
    catalogRef: 'E8-12',
    name: 'A Rule 144A Private Placement',
    instrumentLine:
        'Restricted Debentures of a Growing Industrial '
        'Issuer, Placed Without Registration',
    offerDate: GameDate(year: 2012, month: 1, day: 1),
    closingDate: GameDate(year: 2012, month: 6, day: 15),
    allottedCents: 500000,
    roleConferred: 'Participant — Negotiated Placement',
    offerCopy:
        'A participation in a private placement of '
        'restricted debentures of a growing industrial '
        'issuer, sold without registration under the '
        'institutional resale regime dated to April 30, '
        '1990 — Rule 144A, under which restricted '
        'securities are resold freely among qualified '
        'institutional buyers, institutions owning and '
        'investing a hundred million of securities or '
        'more. A house of this firm\u2019s size is not '
        'itself a qualified institutional buyer at the '
        'rule\u2019s hundred-million line, and its line '
        'in such a placement stands through its '
        'bank\u2019s or its correspondent\u2019s '
        'institutional account. The market\u2019s '
        'ordinary private form, on the season\u2019s '
        'reading: a deal documented for institutions, '
        'traded among institutions, priced off the public '
        'curve with a discount for its papers.',
    citation:
        'Securities and Exchange Commission (Release No. '
        '33-6862), Apr 1990 \u00b7 Fordham Law Review, '
        '1992',
    offerStanding: 'Construction',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 2012, month: 6, day: 15),
        valueAfterCents: 500000,
        feeCents: 10000,
        note:
            'The placement was taken, and the placement fee '
            'landed.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 2016, month: 12, day: 15),
        valueAfterCents: 475000,
        note:
            'The retained line is serviced at every date '
            'through the calm, this stage standing at a '
            'single dated point inside the 2013–2019 carry.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 2019, month: 12, day: 15),
        valueAfterCents: 425000,
        note:
            'The income won at institutional rates, the '
            'retained stake standing whole in principal and '
            'marked, at the era\u2019s end, at the private '
            'market\u2019s standing discount for its form: a '
            'mixed record.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E8-13 — the recovery crop of 2013, a class record (the
  // desk's specific line CONSTRUCTION on a DOCUMENTED calendar
  // and its documented proportions; the outcome DOCUMENTED in
  // its class and proportions). Fixed Ticket (T-1). Values on
  // the class's documented shape.
  // ------------------------------------------------------------
  VentureRecord(
    id: 'recovery-crop-2013',
    catalogRef: 'E8-13',
    name: 'The Recovery Crop of 2013',
    instrumentLine:
        'Shares of a Representative Offering of the 2013 '
        'Calendar',
    offerDate: GameDate(year: 2013, month: 1, day: 1),
    closingDate: GameDate(year: 2013, month: 6, day: 15),
    allottedCents: 500000,
    offerCopy:
        'A participation in a representative offering of '
        'the calm\u2019s first full calendar — a hundred '
        'and fifty-eight offerings this year, at an '
        'average first-day return of about 20.5 percent, '
        'the offerings in the main operating companies '
        'with revenues, sold into the bull market\u2019s '
        'fifth year under the Jumpstart Our Business '
        'Startups Act\u2019s new filing forms standing '
        'beside the old ones. A new offering reads as '
        'work again, on the season\u2019s reading: a '
        'prospectus read for its revenues, a roadshow '
        'asked about its margins — and the calendar '
        'stands below its 2000 count still, the '
        'difference being the companies that would have '
        'sold in 2000 and do not need to sell in 2013.',
    citation:
        'Ritter (IPO statistics), 2026 \u00b7 Jumpstart '
        'Our Business Startups Act (Public Law 112-106), '
        'Apr 5, 2012',
    offerStanding: 'Construction',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 2013, month: 6, day: 15),
        valueAfterCents: 500000,
        feeCents: 15000,
        note:
            'The offering closed, and the selling concession '
            'landed.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 2016, month: 12, day: 15),
        valueAfterCents: 400000,
        note:
            'The crop is carried through the calm\u2019s '
            'middle years, this stage standing at a single '
            'dated point inside the 2014–2019 carry.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 2019, month: 12, day: 15),
        valueAfterCents: 350000,
        note:
            'Fees won at closing across the crop, the '
            'retained stakes dividing in the ordinary '
            'proportions, the survivors standing as going '
            'companies: a mixed record.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E8-14 — an original-issue high-yield debenture (2013) (the
  // desk's specific line CONSTRUCTION on a DOCUMENTED class
  // and its documented course; the outcome DOCUMENTED in its
  // class and proportions). Negotiated — High-Yield: Offer
  // Range $5,000–$25,000 (T-2); allottedCents carries the
  // range's floor. Values on the class's documented shape.
  // ------------------------------------------------------------
  VentureRecord(
    id: 'high-yield-debenture-2013',
    catalogRef: 'E8-14',
    name: 'A High-Yield Debenture',
    instrumentLine:
        'Original-Issue High-Yield Debentures of a '
        'Leveraged Borrower, Placed by Negotiation',
    offerDate: GameDate(year: 2013, month: 1, day: 1),
    closingDate: GameDate(year: 2013, month: 6, day: 15),
    allottedCents: 500000,
    roleConferred: 'Participant — Negotiated Placement',
    offerCopy:
        'A participation in an original-issue high-yield '
        'debenture of the leveraged markets\u2019 '
        'reopened season — the borrowers of the '
        'calm\u2019s middle years refinancing and raising '
        'in a market that has relearned the form after '
        'its second disgrace, at yields that have '
        'compressed, year by year of the calm, toward the '
        'levels the form carried before the crisis. A '
        'refinancing market entire, on the season\u2019s '
        'reading: the form restored, its paper priced, '
        'its issuers\u2019 assets real — and a holder is '
        'paid, in this season, about what a holder was '
        'paid in 2005 for the same promise, which is what '
        'a long calm does to a price of risk.',
    citation:
        'Federal Reserve (high-yield record), 2013–2019 '
        '\u00b7 Moody\u2019s Manual, 2014',
    offerStanding: 'Construction',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 2013, month: 6, day: 15),
        valueAfterCents: 500000,
        feeCents: 10000,
        note:
            'The placement was taken, and the placement fee '
            'landed.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 2016, month: 12, day: 15),
        valueAfterCents: 475000,
        note:
            'The retained line is serviced at every date '
            'through the calm, this stage standing at a '
            'single dated point inside the 2014–2019 carry.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 2019, month: 12, day: 15),
        valueAfterCents: 450000,
        note:
            'The income won at the calm\u2019s compressed '
            'rates, the retained stake standing whole in '
            'principal on a going borrower and marked at the '
            'calm\u2019s prices: a mixed record.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E8-15 — Alibaba Group Holding Limited initial public
  // offering (September 2014) (DOCUMENTED in offer and in
  // outcome within the era). Fixed Ticket (T-1). Values
  // computed from the record's own figures at the first day
  // ($68 to $93.89, 690368); the era-end value is tuning at a
  // large multiple (the catalog's U-5 — see the head comment).
  // ------------------------------------------------------------
  VentureRecord(
    id: 'alibaba-offering-2014',
    catalogRef: 'E8-15',
    name: 'Alibaba Group Holding Limited',
    instrumentLine:

        'American Depositary Shares at \$68 a Share',
    offerDate: GameDate(year: 2014, month: 9, day: 19),
    closingDate: GameDate(year: 2014, month: 9, day: 19),
    allottedCents: 500000,
    offerCopy:
        'Alibaba Group Holding — the Chinese commerce '
        'company, founded in 1999 — offers American '
        'depositary shares at sixty-eight dollars on the '
        'New York Stock Exchange, raising about '
        'twenty-one billion eight hundred million at '
        'pricing and about twenty-five billion with the '
        'underwriters\u2019 overallotment, the largest '
        'initial public offering in the country\u2019s '
        'history to this date. The calm\u2019s '
        'certificate of scale entire, on the '
        'season\u2019s reading: the largest commerce '
        'market in the world, sold in New York because '
        'New York\u2019s rules admit its structure — its '
        'marketplaces having handled, in its prior year, '
        'a volume of commerce larger than the two great '
        'American online sellers\u2019 combined.',
    citation:
        'Alibaba Group Holding Limited (offering record), '
        'Sep 2014 \u00b7 Contemporary accounts (the '
        'offering, about \$25 billion with the '
        'overallotment), Sep 2014',
    offerStanding: 'Documented',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 2014, month: 9, day: 19),
        valueAfterCents: 500000,
        feeCents: 15000,
        note:
            'The offering closed, and the selling concession '
            'landed — on the largest sale yet made.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 2014, month: 9, day: 19),
        valueAfterCents: 690368,
        note:
            'The first day entire: the shares close at '
            'ninety-three dollars and eighty-nine cents, a '
            'gain of about 38 percent, in the calm\u2019s '
            'fullest season.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 2019, month: 12, day: 15),
        valueAfterCents: 1500000,
        note:
            'The holding stands at a large multiple of cost '
            'at the era\u2019s end: a whole record.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E8-16 — a line in a buyout structure's paper (the 2014
  // filing) (the desk form CONSTRUCTION, stated in the
  // record's own text, on the E7-07 pattern; the structure and
  // its course DOCUMENTED entire). Negotiated — Credit / Repo
  // in its bookkeeping form (T-5 in its form, T-1 in its
  // figure). The offer stands in 2013 on the research's own
  // dating. Values on the documented course to the filing.
  // ------------------------------------------------------------
  VentureRecord(
    id: 'buyout-structure-paper-2013',
    catalogRef: 'E8-16',
    name: 'Energy Future Holdings Corp.',
    instrumentLine:
        'A Participation in the Debt of the '
        'Structure\u2019s Financing Chain, Taken Through '
        'the Desk\u2019s Bank',
    offerDate: GameDate(year: 2013, month: 1, day: 1),
    closingDate: GameDate(year: 2013, month: 6, day: 15),
    allottedCents: 500000,
    roleConferred: 'Participant — Financing-Chain Participation',
    offerCopy:
        'A small participation in the debt standing '
        'behind the largest buyout structure of the '
        'second peak — Energy Future Holdings, the '
        'renamed TXU Corporation of this desk\u2019s Era '
        '7 book, taken private in October 2007 at about '
        'forty-five billion with about eight billion of '
        'equity against more than thirty-seven billion of '
        'debt, its wager standing, in the '
        'financing\u2019s own terms, on the price of '
        'natural gas. No circular of the standing kind '
        'exists for a line of this form; the desk\u2019s '
        'line stands through its bank. A maturity '
        'negotiation entire, on the season\u2019s '
        'reading: a great regulated franchise standing '
        'beside a competitive business whose wager has '
        'failed, creditors arguing over a restructuring '
        'in print.',
    citation:
        'Energy Future Holdings Corp. (restructuring '
        'announcement and Chapter 11 petitions, District '
        'of Delaware), Apr 29, 2014 \u00b7 Contemporary '
        'accounts (the TXU buyout, \$45 billion), Feb '
        '2007',
    offerStanding: 'Construction',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 2013, month: 6, day: 15),
        valueAfterCents: 500000,
        feeCents: 10000,
        note:

            'The line was taken, and the fees landed.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 2014, month: 3, day: 15),
        valueAfterCents: 150000,
        note:
            'The retained line is carried through the '
            'structure\u2019s last year, the gas price\u2019s '
            'course standing in the same newspapers that '
            'carry the calm, this stage standing at a single '
            'dated point inside the 2013–2014 carry.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 2014, month: 4, day: 29),
        valueAfterCents: 50000,
        note:
            'The company files Chapter 11 this day, with '
            'about forty billion of debt, to restructure '
            'under an agreement with its principal creditors '
            'reached before the filing, the regulated '
            'delivery business, Oncor, standing outside the '
            'filing: the retained line stands as a '
            'creditor\u2019s claim in the restructuring. A '
            'fallen record.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E8-17 — LendingClub Corporation initial public offering
  // (December 2014) (DOCUMENTED in offer and in outcome within
  // the era). Fixed Ticket (T-1). Values on the documented
  // course: the retained participation to a fraction of cost.
  // ------------------------------------------------------------
  VentureRecord(
    id: 'lendingclub-offering-2014',
    catalogRef: 'E8-17',
    name: 'LendingClub Corporation',
    instrumentLine:

        'Shares at \$15 a Share',
    offerDate: GameDate(year: 2014, month: 12, day: 11),
    closingDate: GameDate(year: 2014, month: 12, day: 11),
    allottedCents: 500000,
    offerCopy:
        'LendingClub — the online lending marketplace, '
        'founded in 2006, matching borrowers with '
        'investors who fund their loans through its '
        'platform — offers shares at fifteen dollars, '
        'above its range, raising about eight hundred and '
        'seventy million. The bank\u2019s successor '
        'entire, on the season\u2019s reading: a '
        'marketplace in place of a balance sheet, '
        'technology in place of branches — and the '
        'platform bears none of the loans\u2019 risk and '
        'all of the loans\u2019 reputation, and a holder '
        'is buying the second of those.',
    citation:
        'LendingClub Corporation (offering record), Dec '
        '2014 \u00b7 LendingClub Corporation '
        '(announcement), May 9, 2016',
    offerStanding: 'Documented',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 2014, month: 12, day: 11),
        valueAfterCents: 500000,
        feeCents: 15000,
        note:
            'The offering closed, and the selling concession '
            'landed; the shares close their first day at '
            'twenty-three dollars and forty-three cents, a '
            'gain of about 56 percent.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 2016, month: 5, day: 9),
        valueAfterCents: 200000,
        note:
            'The company\u2019s founder and chief executive '
            'resigns this day after an internal review finds '
            'sales of loans that did not conform to the '
            'buyer\u2019s instructions and a failure to '
            'disclose a personal interest, on the '
            'company\u2019s own announcement: the shares fall '
            'by about a third on the announcement.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 2019, month: 12, day: 15),
        valueAfterCents: 100000,
        note:
            'The retained participation stands at a fraction '
            'of cost at the era\u2019s end, on a company '
            'still operating: a fallen record.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E8-18 — Fitbit, Inc. initial public offering (June 2015)
  // (DOCUMENTED in offer and in outcome within the era). Fixed
  // Ticket (T-1). Values: the era-end value computed from the
  // record's own figures (the November 2019 acquisition
  // agreement at $7.35 against the $20 price, 183750).
  // ------------------------------------------------------------
  VentureRecord(
    id: 'fitbit-offering-2015',
    catalogRef: 'E8-18',
    name: 'Fitbit, Inc.',
    instrumentLine:

        'Shares at \$20 a Share',
    offerDate: GameDate(year: 2015, month: 6, day: 18),
    closingDate: GameDate(year: 2015, month: 6, day: 18),
    allottedCents: 500000,
    offerCopy:
        'Fitbit — the wearable-device company, founded in '
        '2007, standing at the head of its category — '
        'offers shares at twenty dollars, above its '
        'range, raising about seven hundred and '
        'thirty-two million. The wearable future entire, '
        'on the season\u2019s reading: the device on '
        'every wrist of the season, a category created in '
        'the open, profits printed in its own statements '
        '— and the device stands on the wrist the '
        'telephone\u2019s makers have already claimed as '
        'their next territory, and the circular\u2019s '
        'risk pages say so.',
    citation:
        'Fitbit, Inc. (offering record), Jun 2015 \u00b7 '
        'Contemporary accounts (the acquisition '
        'agreement, \$7.35 a share), Nov 2019',
    offerStanding: 'Documented',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 2015, month: 6, day: 18),
        valueAfterCents: 500000,
        feeCents: 15000,
        note:
            'The offering closed, and the selling concession '
            'landed; the shares close their first day at '
            'twenty-nine dollars and sixty-eight cents, a '
            'gain of about 48 percent.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 2017, month: 12, day: 15),
        valueAfterCents: 200000,
        note:
            'The retained allotment is carried down through '
            'the category\u2019s absorption, this stage '
            'standing at a single dated point inside the '
            '2016–2019 carry.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 2019, month: 11, day: 15),
        valueAfterCents: 183750,
        note:
            'The company agrees this month to be acquired by '
            'a great search company at seven dollars and '
            'thirty-five cents a share — an era event, the '
            'acquisition itself closing after the era\u2019s '
            'end.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 2019, month: 12, day: 15),
        valueAfterCents: 183750,
        note:
            'The retained participation stands at a fraction '
            'of cost, its exit priced inside the era at about '
            'a third of the offering price: a fallen record.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E8-19 — Square, Inc. initial public offering (November
  // 2015) (DOCUMENTED in offer and in outcome within the era).
  // Fixed Ticket (T-1). Values computed from the record's own
  // figures at the first day ($9 to $13.07, 726111); the era-
  // end value is tuning at a large multiple (the catalog's U-5
  // — see the head comment).
  // ------------------------------------------------------------
  VentureRecord(
    id: 'square-offering-2015',
    catalogRef: 'E8-19',
    name: 'Square, Inc.',
    instrumentLine:
        'Shares at \$9 a Share, Below a Range of \$11 to '
        '\$13',
    offerDate: GameDate(year: 2015, month: 11, day: 19),
    closingDate: GameDate(year: 2015, month: 11, day: 19),
    allottedCents: 500000,
    offerCopy:
        'Square — the payments company, founded in 2009, '
        'standing behind the small merchants\u2019 card '
        'readers of the era — offers shares at nine '
        'dollars, below its range of eleven to thirteen, '
        'raising about two hundred and forty-three '
        'million. A priced-down promise entire, on the '
        'season\u2019s reading: a famous founder, a '
        'payments franchise among the smallest merchants, '
        'losses printed in its own statements, and a '
        'price its managers cut before they sold it — and '
        'a seller who lowers a price in public has told '
        'the buyers the one thing a roadshow exists to '
        'avoid telling them.',
    citation:
        'Square, Inc. (offering record), Nov 2015 \u00b7 '
        'Contemporary accounts (first day), Nov 2015',
    offerStanding: 'Documented',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 2015, month: 11, day: 19),
        valueAfterCents: 500000,
        feeCents: 15000,
        note:
            'The offering closed, and the selling concession '
            'landed.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 2015, month: 11, day: 19),
        valueAfterCents: 726111,
        note:
            'The first day entire: the shares close at '
            'thirteen dollars and seven cents, a gain of '
            'about 45 percent from the offering price and a '
            'price standing at the range\u2019s own top.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 2019, month: 12, day: 15),
        valueAfterCents: 2000000,
        note:
            'The holding stands at a large multiple of cost '
            'at the era\u2019s end: a whole record.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E8-20 — an equipment trust participation (2016) (the
  // specific trust CONSTRUCTION; the outcome DOCUMENTED by
  // class). Fixed Ticket (T-1). Values: the class shape — the
  // serials retired or retiring on schedule at par.
  // ------------------------------------------------------------
  VentureRecord(
    id: 'equipment-trust-2016',
    catalogRef: 'E8-20',
    name: 'An Equipment Trust Participation',
    instrumentLine:
        'Equipment Trust Certificates of a First-Class '
        'Railroad, Against Diesel Locomotives and Freight '
        'Cars',
    offerDate: GameDate(year: 2016, month: 1, day: 1),
    closingDate: GameDate(year: 2016, month: 6, day: 15),
    allottedCents: 500000,
    offerCopy:
        'Equipment trust certificates of a first-class '
        'railroad under the Philadelphia plan, against '
        'diesel locomotives and freight cars — the form '
        'in its ninth decade on this desk\u2019s books, '
        'sold in the calm\u2019s thinnest calendar year, '
        'seventy-five offerings entire, at the era\u2019s '
        'yields. The trustee holds the equipment, and the '
        'road pays for its equipment or stops running: '
        'the paper a house buys when it has stopped '
        'believing circulars, as it read in 1932, in '
        '1950, in 1977, in 1987, in 1989, and in 2002.',
    citation:
        'Moody\u2019s Manual, 2017 \u00b7 Commercial and '
        'Financial Chronicle, 2016',
    offerStanding: 'Construction',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 2016, month: 6, day: 15),
        valueAfterCents: 500000,
        feeCents: 10000,
        note:

            'The equipment trust closed, and the fees landed.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 2018, month: 12, day: 15),
        valueAfterCents: 500000,
        note:
            'Serial principal and dividend warrants paid at '
            'each maturity to this date: the collateral is '
            'the security.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 2019, month: 12, day: 15),
        valueAfterCents: 500000,
        note:
            'The serials stand retired or retiring on '
            'schedule at par at the era\u2019s end: a whole '
            'record.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E8-21 — Snap Inc. initial public offering (March 2017)
  // (DOCUMENTED in offer and in outcome within the era). Fixed
  // Ticket (T-1). Values computed from the record's own
  // figures at the first day ($17 to $24.48, 720000); the era-
  // end value is tuning below cost on the documented course.
  // ------------------------------------------------------------
  VentureRecord(
    id: 'snap-offering-2017',
    catalogRef: 'E8-21',
    name: 'Snap Inc.',
    instrumentLine:
        'Shares at \$17 a Share, Carrying No Voting '
        'Rights',
    offerDate: GameDate(year: 2017, month: 3, day: 2),
    closingDate: GameDate(year: 2017, month: 3, day: 2),
    allottedCents: 500000,
    offerCopy:
        'Snap — the camera and messaging company, founded '
        'in 2011 — offers shares at seventeen dollars, '
        'above its range, raising about three billion '
        'four hundred million, the shares carrying no '
        'voting rights, a term the circular states in its '
        'own pages. The young audience\u2019s own network '
        'entire, on the season\u2019s reading: the camera '
        'as the era\u2019s first page, growth printed in '
        'its own statements, a founder\u2019s control '
        'stated as a feature — and the shares carry no '
        'vote at all, in the plainest type of the era, on '
        'the offering\u2019s cover.',
    citation:
        'Snap Inc. (offering record), Mar 2017 \u00b7 '
        'Contemporary accounts (first day), Mar 2017',
    offerStanding: 'Documented',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 2017, month: 3, day: 2),
        valueAfterCents: 500000,
        feeCents: 15000,
        note:
            'The offering closed, and the selling concession '
            'landed; the shares close their first day at '
            'twenty-four dollars and forty-eight cents, a '
            'gain of about 44 percent.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 2017, month: 12, day: 15),
        valueAfterCents: 350000,
        note:
            'The shares stand below the offering price, on a '
            'restated count of the company\u2019s own users '
            'standing in the same seasons\u2019 accounts.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 2019, month: 12, day: 15),
        valueAfterCents: 400000,
        note:
            'The concession won at closing on the late '
            'calm\u2019s emblematic sale, the retained stake '
            'standing below cost at the era\u2019s end on a '
            'going firm: a mixed record.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E8-22 — Blue Apron Holdings, Inc. initial public offering
  // (June 2017) (DOCUMENTED in offer and in outcome within the
  // era). Fixed Ticket (T-1). Values on the documented course:
  // the retained participation to a fraction of cost.
  // ------------------------------------------------------------
  VentureRecord(
    id: 'blue-apron-offering-2017',
    catalogRef: 'E8-22',
    name: 'Blue Apron Holdings, Inc.',
    instrumentLine:
        'Shares at \$10 a Share, at the Bottom of a Cut '
        'Range',
    offerDate: GameDate(year: 2017, month: 6, day: 29),
    closingDate: GameDate(year: 2017, month: 6, day: 29),
    allottedCents: 500000,
    offerCopy:
        'Blue Apron — the meal-kit company, founded in '
        '2012, delivering measured ingredients and '
        'recipes by post — offers shares at ten dollars, '
        'at the bottom of a range cut from fifteen to '
        'seventeen dollars to ten to eleven in the '
        'offering\u2019s final week, raising about three '
        'hundred million. The wire\u2019s claim on the '
        'kitchen entire, on the season\u2019s reading: '
        'subscribers, growth, a great grocer\u2019s '
        'purchase of a rival standing in the same '
        'month\u2019s news as the category\u2019s '
        'certificate — and the company sells heavy goods '
        'cheap and ships them dear, pays more to win each '
        'subscriber than the subscriber\u2019s boxes '
        'return, and has cut its own price by a third in '
        'the week it sells.',
    citation:
        'Blue Apron Holdings, Inc. (offering record), Jun '
        '2017 \u00b7 Contemporary accounts (the offering '
        'and its course), 2017',
    offerStanding: 'Documented',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 2017, month: 6, day: 29),
        valueAfterCents: 500000,
        feeCents: 15000,
        note:
            'The offering closed, and the selling concession '
            'landed.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 2018, month: 12, day: 15),
        valueAfterCents: 100000,
        note:
            'The retained allotment is carried down through '
            'the era, this stage standing at a single dated '
            'point inside the 2017–2019 carry.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 2019, month: 12, day: 15),
        valueAfterCents: 25000,
        note:
            'The retained participation stands at a fraction '
            'of cost at the era\u2019s end, on a company '
            'still alive as a small name: a fallen record.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E8-23 — Dropbox, Inc. initial public offering (March 2018)
  // (DOCUMENTED in offer and in outcome within the era). Fixed
  // Ticket (T-1). Values computed from the record's own
  // figures at the first day ($21 to $28.48, 678095); the era-
  // end value is tuning near cost on the documented course.
  // ------------------------------------------------------------
  VentureRecord(
    id: 'dropbox-offering-2018',
    catalogRef: 'E8-23',
    name: 'Dropbox, Inc.',
    instrumentLine:

        'Shares at \$21 a Share',
    offerDate: GameDate(year: 2018, month: 3, day: 23),
    closingDate: GameDate(year: 2018, month: 3, day: 23),
    allottedCents: 500000,
    offerCopy:
        'Dropbox — the file-storage company, founded in '
        '2007, standing among the first of the '
        'wire\u2019s household names to sell itself — '
        'offers shares at twenty-one dollars, above its '
        'raised range, raising about seven hundred and '
        'fifty-six million. The platform era\u2019s own '
        'seasoned name entire, on the season\u2019s '
        'reading: a decade old, revenues in its own '
        'statements, a household word for its category — '
        'and its rivals are the largest houses in the '
        'market, giving its product away inside their '
        'own, and the price assumes the toll will hold '
        'anyway.',
    citation:
        'Dropbox, Inc. (offering record), Mar 2018 \u00b7 '
        'Contemporary accounts (first day), Mar 2018',
    offerStanding: 'Documented',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 2018, month: 3, day: 23),
        valueAfterCents: 500000,
        feeCents: 15000,
        note:
            'The offering closed, and the selling concession '
            'landed.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 2018, month: 3, day: 23),
        valueAfterCents: 678095,
        note:
            'The first day entire: the shares close at '
            'twenty-eight dollars and forty-eight cents, a '
            'gain of about 36 percent.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 2019, month: 6, day: 15),
        valueAfterCents: 550000,
        note:
            'The retained allotment is carried through the '
            'late calm at marks on both sides of its price, '
            'this stage standing at a single dated point '
            'inside the 2018–2019 carry.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 2019, month: 12, day: 15),
        valueAfterCents: 475000,
        note:
            'The concession won, the retained stake standing '
            'near cost at the era\u2019s end on a going firm, '
            'its verdict standing in the next era\u2019s '
            'book: a mixed record.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E8-24 — Lyft, Inc. initial public offering (March 2019)
  // (DOCUMENTED in offer and in outcome within the era). Fixed
  // Ticket (T-1). Values computed from the record's own
  // figures: the first day ($72 to $78.29, 543681) and the
  // year-end price ($43.02, 298750).
  // ------------------------------------------------------------
  VentureRecord(
    id: 'lyft-offering-2019',
    catalogRef: 'E8-24',
    name: 'Lyft, Inc.',
    instrumentLine:

        '32,500,000 Shares at \$72 a Share',
    offerDate: GameDate(year: 2019, month: 3, day: 29),
    closingDate: GameDate(year: 2019, month: 3, day: 29),
    allottedCents: 500000,
    offerCopy:
        'Lyft — the ride-hailing company, founded in '
        '2012, the smaller of the country\u2019s two '
        'great networks of its form — offers thirty-two '
        'million five hundred thousand shares at '
        'seventy-two dollars, at the top of its range, '
        'raising about two billion three hundred and '
        'forty million, the first of its form to sell '
        'itself to the public. The future of the '
        'city\u2019s movement entire, on the '
        'season\u2019s reading: a network in every '
        'market, growth printed in its own statements, '
        'the form\u2019s first sale standing as the '
        'category\u2019s certificate — and the company '
        'has lost more, in its last full year before the '
        'sale, than it raised in several of its private '
        'rounds, in figures its own circular prints.',
    citation:
        'Lyft, Inc. (offering record), Mar 2019 \u00b7 '
        'Contemporary accounts (first day and year-end), '
        '2019',
    offerStanding: 'Documented',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 2019, month: 3, day: 29),
        valueAfterCents: 500000,
        feeCents: 15000,
        note:
            'The offering closed, and the selling concession '
            'landed.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 2019, month: 3, day: 29),
        valueAfterCents: 543681,
        note:
            'The first day entire: the shares close at '
            'seventy-eight dollars and twenty-nine cents, a '
            'gain of about 8.7 percent.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 2019, month: 12, day: 31),
        valueAfterCents: 298750,
        note:
            'The concession won at closing on the form\u2019s '
            'first sale, the retained stake standing at three '
            'fifths of its price — forty-three dollars and '
            'two cents a share — at the era\u2019s end on a '
            'going company, its verdict standing in the next '
            'era\u2019s book entire: a mixed record.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E8-25 — Beyond Meat, Inc. initial public offering (May
  // 2019) (DOCUMENTED in offer and in outcome within the era).
  // Fixed Ticket (T-1). Values computed from the record's own
  // figures at the first day ($25 to $65.75, 1315000); the
  // interim and era-end values are tuning on the documented
  // course (above $200 in the summer, above the price at the
  // era's end).
  // ------------------------------------------------------------
  VentureRecord(
    id: 'beyond-meat-offering-2019',
    catalogRef: 'E8-25',
    name: 'Beyond Meat, Inc.',
    instrumentLine:

        'Shares at \$25 a Share',
    offerDate: GameDate(year: 2019, month: 5, day: 2),
    closingDate: GameDate(year: 2019, month: 5, day: 2),
    allottedCents: 500000,
    offerCopy:
        'Beyond Meat — the plant-based food company, '
        'founded in 2009 — offers shares at twenty-five '
        'dollars, above a range raised in the '
        'offering\u2019s final days, raising about two '
        'hundred and forty-one million. A category\u2019s '
        'creation in the open entire, on the '
        'season\u2019s reading: a product on every menu '
        'of the season, growth at rates the food industry '
        'does not produce, a market measured in the '
        'trillions of the meat trade\u2019s own figures — '
        'and the sale itself is small, about two hundred '
        'and forty-one million of stock, a small float, '
        'and a price set by the queue for it.',
    citation:
        'Beyond Meat, Inc. (offering record), May 2019 '
        '\u00b7 Contemporary accounts (first day and 2019 '
        'course), 2019',
    offerStanding: 'Documented',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 2019, month: 5, day: 2),
        valueAfterCents: 500000,
        feeCents: 15000,
        note:
            'The offering closed, and the selling concession '
            'landed.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 2019, month: 5, day: 2),
        valueAfterCents: 1315000,
        note:
            'The first day entire: the shares close at '
            'sixty-five dollars and seventy-five cents, a '
            'gain of about 163 percent, the largest first-day '
            'gain of the era\u2019s last year.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 2019, month: 10, day: 15),
        valueAfterCents: 1000000,
        note:
            'The summer\u2019s peak above two hundred dollars '
            'and the autumn\u2019s return, this stage '
            'standing at a single dated point inside the July '
            'to December 2019 course.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 2019, month: 12, day: 15),
        valueAfterCents: 1500000,
        note:
            'The holding stands above cost at the era\u2019s '
            'end, far below the first day\u2019s close and '
            'the summer\u2019s marks: a whole record.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E8-26 — Uber Technologies, Inc. initial public offering
  // (May 2019) (DOCUMENTED in offer and in outcome within the
  // era). Fixed Ticket (T-1). Values computed from the
  // record's own figures: the first day ($45 to $41.57,
  // 461889) and the year-end price ($29.74, 330444).
  // ------------------------------------------------------------
  VentureRecord(
    id: 'uber-offering-2019',
    catalogRef: 'E8-26',
    name: 'Uber Technologies, Inc.',
    instrumentLine:

        '180,000,000 Shares at \$45 a Share',
    offerDate: GameDate(year: 2019, month: 5, day: 10),
    closingDate: GameDate(year: 2019, month: 5, day: 10),
    allottedCents: 500000,
    offerCopy:
        'Uber Technologies — the ride-hailing company, '
        'founded in 2009, the largest of its form in the '
        'world — offers a hundred and eighty million '
        'shares at forty-five dollars, toward the lower '
        'end of its range of forty-four to fifty, raising '
        'eight billion one hundred million and valuing '
        'the company at about eighty-two billion, the '
        'largest American offering of its year. The '
        'private market\u2019s formal monument entire, on '
        'the season\u2019s reading: the largest of the '
        'era\u2019s privately valued companies, sold at a '
        'valuation below its last private marks, by '
        'managers who price it, in the open, as a '
        'concession to the season — and its losses stand '
        'printed in its own circular.',
    citation:
        'Uber Technologies, Inc. (offering record), May '
        '2019 \u00b7 Contemporary accounts (the offering, '
        'first day, and year-end), 2019',
    offerStanding: 'Documented',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 2019, month: 5, day: 10),
        valueAfterCents: 500000,
        feeCents: 15000,
        note:
            'The offering closed, and the selling concession '
            'landed.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 2019, month: 5, day: 10),
        valueAfterCents: 461889,
        note:
            'The first day entire: the shares open at '
            'forty-two dollars and close at forty-one dollars '
            'and fifty-seven cents, below the price, in the '
            'calm\u2019s tenth year.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 2019, month: 12, day: 31),
        valueAfterCents: 330444,
        note:
            'The concession won, the retained stake standing '
            'at two thirds of its price — twenty-nine dollars '
            'and seventy-four cents a share — at the '
            'era\u2019s end on a going company, its verdict '
            'standing in the next era\u2019s book: a mixed '
            'record.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E8-27 — an offering that never closed (the autumn of 2019)
  // (DOCUMENTED in offer and in outcome entire): the book's
  // second never-closed line, on the E7-08 and E7-27 mechanism
  // entire — no fees, the commitment released whole. Fixed
  // Ticket (T-1), committed and never called. The offer date
  // is the registration's public filing date, August 14, 2019,
  // and the closing date the withdrawal's, September 30, 2019,
  // on the research's own dating.
  // ------------------------------------------------------------
  VentureRecord(
    id: 'offering-never-closed-2019',
    catalogRef: 'E8-27',
    name: 'The We Company',
    instrumentLine:

        'Shares Registered and Withdrawn Before Pricing',
    offerDate: GameDate(year: 2019, month: 8, day: 14),
    closingDate: GameDate(year: 2019, month: 9, day: 30),
    allottedCents: 500000,
    offerCopy:
        'The We Company — the office-leasing company, '
        'founded in 2010 as WeWork, standing at a private '
        'valuation of about forty-seven billion on its '
        'last private round — files a public registration '
        'statement in a calendar open for every other '
        'name of the season. The filing reads, in its own '
        'pages, as a leasing company standing on long '
        'leases and short memberships, with losses '
        'doubling as its revenues do and a founder\u2019s '
        'transactions with the company stated in its own '
        'pages. The desk\u2019s commitment stands '
        'allotted and uncalled.',
    citation:
        'The We Company (registration statement), Aug 14, '
        '2019 \u00b7 The We Company (withdrawal of '
        'registration statement), Sep 30, 2019 \u00b7 '
        'Contemporary accounts (the rescue), Oct 2019',
    offerStanding: 'Documented',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 2019, month: 8, day: 14),
        valueAfterCents: 500000,
        note:
            'The registration is made public this day; the '
            'circular is read, in the open, by the whole '
            'market at once — and no fees stand earned.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 2019, month: 9, day: 24),
        valueAfterCents: 500000,
        note:
            'The company\u2019s founder stands down as chief '
            'executive this day.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 2019, month: 9, day: 30),
        valueAfterCents: 500000,
        note:
            'The registration is withdrawn this day, the '
            'desk\u2019s commitment returned uncommitted — '
            'nothing lost and nothing made, the record '
            'standing as the book\u2019s second never-closed '
            'line.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E8-28 — a utility new-money bond (2019) (the specific
  // issue CONSTRUCTION; the outcome DOCUMENTED by class).
  // Fixed Ticket (T-1). Values: the class shape — par at the
  // era's end.
  // ------------------------------------------------------------
  VentureRecord(
    id: 'utility-new-money-bond-2019',
    catalogRef: 'E8-28',
    name: 'A Utility New-Money Bond',
    instrumentLine:
        'New-Money First Mortgage Bonds of an Operating '
        'Electric Utility',
    offerDate: GameDate(year: 2019, month: 1, day: 1),
    closingDate: GameDate(year: 2019, month: 6, day: 15),
    allottedCents: 500000,
    offerCopy:
        'A new-money first mortgage issue of an operating '
        'electric utility, of a calendar in which a '
        'hundred and twelve operating-company offerings '
        'of every kind will be made this year if the '
        'present pace holds — the paper that still sells '
        'when the calendar runs at its late measure, at '
        'yields the calm itself has compressed to the '
        'lowest of the game\u2019s span. Utility new '
        'money in 2019 reads as refuge at the calm\u2019s '
        'price, as it read in 2009, and the price is the '
        'point.',
    citation:
        'Ritter (IPO statistics), 2026 \u00b7 '
        'Moody\u2019s Manual, 2020',
    offerStanding: 'Construction',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 2019, month: 6, day: 15),
        valueAfterCents: 500000,
        feeCents: 10000,
        note:

            'The utility books closed, and the fees landed.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 2019, month: 12, day: 15),
        valueAfterCents: 500000,
        note:
            'Performing at par at the era\u2019s end: the '
            'desk\u2019s steadiest line closes its eighth era '
            'as it opened it, in the same form, eleven years '
            'and one long calm apart. A whole record.',
      ),
    ],
  ),
];

// ------------------------------------------------------------
// ERA 9 — THE PANDEMIC AND THE AI ERA, 2020–2026 (the Era 9
// transition build, Dec 18, 2026; Decisions 170–187 stand
// over the line entire). The catalog's ninth and last book:
// thirty records, E9-01 to E9-30, on ERA9-VENTURE-CATALOG-
// 2026-12-18-v1 — counted 10 whole, 8 mixed, 8 fallen, 3
// never closed, and one (E9-30) standing open at its mark
// at the century's close, counted in no column, on the
// staged inward offering's precedent (Decision 126). The
// $5,000 ticket of Ruling R-1 stands unmoved (the catalog's
// T-1); the negotiated ranges stand at their carried
// figures (T-2 to T-5, T-7). The two carried readings of
// Part II stand after the list: the Young Loan CLOSES in
// this book at its opening standing (Decision 181), and the
// municipal loan stands at the century's close as a final
// standing, not an unfinished one (Decision 182). No record
// carries out of this book, and no book follows it.
// ------------------------------------------------------------
const List<VentureRecord> kEra9VentureCatalog = <VentureRecord>[
  // ------------------------------------------------------------
  // E9-01 — a utility new-money bond (2020) (the specific
  // issue CONSTRUCTION; the outcome DOCUMENTED by class).
  // Fixed Ticket (T-1). Values: the class shape — par at
  // the century's end.
  // ------------------------------------------------------------
  VentureRecord(
    id: 'utility-new-money-bond-2020',
    catalogRef: 'E9-01',
    name: 'A Utility New-Money Bond',
    instrumentLine:
        'New-Money First Mortgage Bonds of an Operating '
        'Electric Utility',
    offerDate: GameDate(year: 2020, month: 1, day: 1),
    closingDate: GameDate(year: 2020, month: 6, day: 15),
    allottedCents: 500000,
    offerCopy:
        'A new-money first mortgage issue of an operating '
        'electric utility, of the calendar in which the '
        'operating-company count stood at 165 in the '
        'flood\u2019s first year — the paper that sold in '
        'the pandemic\u2019s spring, when the calendar had '
        'stopped for everything else, at yields set in a '
        'market the central bank was buying entire. '
        'Utility new money in 2020 reads as refuge at a '
        'price, as it read in 2009 and in 2000, and the '
        'price is the point.',
    citation:
        'Ritter (IPO statistics), 2026 \u00b7 '
        'Moody\u2019s Manual, 2021',
    offerStanding: 'Construction',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 2020, month: 6, day: 15),
        valueAfterCents: 500000,
        feeCents: 10000,
        note:
            'The utility books closed, and the fees landed.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 2026, month: 12, day: 15),
        valueAfterCents: 500000,
        note:
            'Performing at its mark at the century\u2019s '
            'end: coupons paid at every date through the '
            'fall, the flood, the tightening, and the '
            'machine years. The desk\u2019s steadiest line '
            'opens its ninth era as it opened its eighth, '
            'and closes the century on the same line. A '
            'whole record.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E9-02 — an offering that never closed (the spring of
  // 2020) (the desk's specific line CONSTRUCTION on a
  // DOCUMENTED calendar and its documented interruption;
  // the outcome DOCUMENTED by class): the book's first
  // never-closed line of the era, on the E7-08 and E8-02
  // mechanism entire — no fees, the commitment released
  // whole. Fixed Ticket (T-1), committed and never called.
  // ------------------------------------------------------------
  VentureRecord(
    id: 'offering-never-closed-2020',
    catalogRef: 'E9-02',
    name: 'An Offering That Never Closed',
    instrumentLine:
        'Shares of an Operating Company, Filed and '
        'Postponed',
    offerDate: GameDate(year: 2020, month: 1, day: 1),
    closingDate: GameDate(year: 2020, month: 12, day: 31),
    allottedCents: 500000,
    offerCopy:
        'A representative operating-company offering of '
        'the season, filed into the calm the last era '
        'handed this one — and postponed unpriced as the '
        'fall arrived, in the weeks when the market-wide '
        'breakers fired four times and the calendar '
        'stopped entire. In the spring of 2020 an '
        'unpriced offering reads as the season\u2019s '
        'ordinary casualty entire: sound companies and '
        'promotions alike standing in the same queue at '
        'the same shut window.',
    citation:
        'Ritter (IPO statistics), 2026 \u00b7 Standard '
        'and Poor (index record), Mar 23, 2020',
    offerStanding: 'Construction',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 2020, month: 3, day: 23),
        valueAfterCents: 500000,
        note:
            'The market\u2019s pandemic low: the standard '
            'measure closing at 2,237.40, and the offering '
            'standing postponed in a calendar that has '
            'stopped entire.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 2020, month: 12, day: 15),
        valueAfterCents: 500000,
        note:
            'The offering postponed and never repriced in '
            'the form the desk was offered, the desk\u2019s '
            'commitment returned uncommitted — nothing '
            'lost and nothing made, the record standing '
            'as the book\u2019s first never-closed line of '
            'the era. A venture book that shows only '
            'closings teaches a market that always '
            'clears; this era\u2019s opening market did '
            'not clear — it closed, by act of a virus, in '
            'a fortnight.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E9-03 — Snowflake Inc. initial public offering
  // (September 2020) (DOCUMENTED entire). Fixed Ticket
  // (T-1). Values TUNING on the documented course: the
  // first day at its documented close, the era's end
  // standing on the documented course without a December
  // 2026 price (the catalog's U-5).
  // ------------------------------------------------------------
  VentureRecord(
    id: 'snowflake-ipo-2020',
    catalogRef: 'E9-03',
    name: 'Snowflake Inc.',
    instrumentLine: 'Initial Public Offering of Common Shares',
    offerDate: GameDate(year: 2020, month: 9, day: 16),
    closingDate: GameDate(year: 2020, month: 9, day: 16),
    allottedCents: 500000,
    offerCopy:
        'Snowflake Inc. — the cloud data company, '
        'founded 2012 — offers 28,000,000 shares at \$120 '
        'a share, above a range raised twice in the '
        'offering\u2019s final week, raising \$3.36 billion '
        'in the offering proper, the largest software '
        'offering yet made. In September 2020 Snowflake '
        'reads as the pandemic economy\u2019s own '
        'infrastructure entire — every company in the '
        'country moving its figures into the cloud at '
        'once, the toll standing in the same statements '
        '— and the counterweight is the price\u2019s own '
        'arithmetic: above one hundred times the '
        'company\u2019s trailing sales at the first '
        'day\u2019s close.',
    citation:
        'Snowflake Inc. (offering record), Sep 2020 '
        '\u00b7 Contemporary accounts (first day), '
        'Sep 16, 2020',
    offerStanding: 'Documented',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 2020, month: 9, day: 16),
        valueAfterCents: 500000,
        feeCents: 15000,
        note:
            'The offering closed, and the selling '
            'concession landed.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 2020, month: 9, day: 16),
        valueAfterCents: 1058000,
        note:
            'The first day entire: \$120 to \$253.93, the '
            'flood\u2019s signature in a single session — '
            'a company priced above a twice-raised range '
            'doubling before the close, in a season when '
            'the calendar had been shut five months '
            'before.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 2026, month: 12, day: 15),
        valueAfterCents: 750000,
        note:
            'The holding standing as a whole record on '
            'its documented course: carried through the '
            'fall of the whole growth calendar in 2022 '
            'and standing at the era\u2019s close among '
            'the class\u2019s survivors in their own '
            'right. A whole record.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E9-04 — Airbnb, Inc. initial public offering
  // (December 2020) (DOCUMENTED entire). Fixed Ticket
  // (T-1). Values TUNING on the documented course.
  // ------------------------------------------------------------
  VentureRecord(
    id: 'airbnb-ipo-2020',
    catalogRef: 'E9-04',
    name: 'Airbnb, Inc.',
    instrumentLine: 'Initial Public Offering of Common Shares',
    offerDate: GameDate(year: 2020, month: 12, day: 10),
    closingDate: GameDate(year: 2020, month: 12, day: 10),
    allottedCents: 500000,
    offerCopy:
        'Airbnb, Inc. — the lodging marketplace, '
        'founded 2008 — offers shares at \$68 a share, '
        'above its range, raising about \$3.5 billion and '
        'valuing the company at about \$47 billion at the '
        'price. In December 2020 Airbnb reads as the '
        'travel trade\u2019s claim on its own recovery '
        'entire — a marketplace with no buildings, '
        'standing in its statements with its hosts\u2019 '
        'properties as its inventory — and the '
        'skepticism is the spring\u2019s own figures, '
        'printed in the same circular: the company had '
        'cut a quarter of its staff in May and raised '
        'emergency capital at a valuation near half the '
        'offering\u2019s.',
    citation:
        'Airbnb, Inc. (offering record), Dec 2020 '
        '\u00b7 Contemporary accounts (the offering and '
        'first day), Dec 2020',
    offerStanding: 'Documented',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 2020, month: 12, day: 10),
        valueAfterCents: 500000,
        feeCents: 15000,
        note:
            'The offering closed, and the selling '
            'concession landed.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 2020, month: 12, day: 10),
        valueAfterCents: 1064000,
        note:
            'The first day entire: the shares opened at '
            '\$146 and closed at \$144.71 — a company whose '
            'bookings had fallen by four fifths in the '
            'pandemic\u2019s spring, sold in its winter at '
            'twice its price before the close.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 2026, month: 12, day: 15),
        valueAfterCents: 1000000,
        note:
            'The holding standing at a multiple of cost '
            'on its documented course, the company a '
            'going concern of the first rank in its '
            'trade. A whole record — the era\u2019s '
            'standing proof that the pandemic\u2019s own '
            'casualties and the pandemic\u2019s own '
            'beneficiaries were sometimes the same '
            'company in the same year, at dates eight '
            'months apart.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E9-05 — DoorDash, Inc. initial public offering
  // (December 2020) (DOCUMENTED entire). Fixed Ticket
  // (T-1). Values TUNING on the documented course.
  // ------------------------------------------------------------
  VentureRecord(
    id: 'doordash-ipo-2020',
    catalogRef: 'E9-05',
    name: 'DoorDash, Inc.',
    instrumentLine: 'Initial Public Offering of Common Shares',
    offerDate: GameDate(year: 2020, month: 12, day: 9),
    closingDate: GameDate(year: 2020, month: 12, day: 9),
    allottedCents: 500000,
    offerCopy:
        'DoorDash, Inc. — the food delivery company, '
        'founded 2013 — offers 33,000,000 shares at \$102 '
        'a share, above its range, raising about \$3.37 '
        'billion. In December 2020 DoorDash reads as the '
        'pandemic\u2019s own toll road entire — every '
        'closed dining room in the country paying it a '
        'share of every delivered meal — and the '
        'counterweight stands in the same circular: the '
        'company had never made a profit, and the price '
        'assumed the pandemic\u2019s habits would '
        'outlast the pandemic at the pandemic\u2019s own '
        'measure.',
    citation:
        'DoorDash, Inc. (offering record), Dec 2020 '
        '\u00b7 Contemporary accounts (first day), '
        'Dec 9, 2020',
    offerStanding: 'Documented',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 2020, month: 12, day: 9),
        valueAfterCents: 500000,
        feeCents: 15000,
        note:
            'The offering closed, and the selling '
            'concession landed.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 2020, month: 12, day: 9),
        valueAfterCents: 929000,
        note:
            'The first day entire: \$102 to \$189.51, the '
            'flood\u2019s second signature in two days.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 2022, month: 12, day: 15),
        valueAfterCents: 400000,
        note:
            'The shares below the offering price, the '
            'flood\u2019s whole calendar repriced in the '
            'same seasons.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 2026, month: 12, day: 15),
        valueAfterCents: 600000,
        note:
            'A mixed record by the count\u2019s '
            'convention — the concession won at closing '
            'on one of the year\u2019s great sales, the '
            'retained stake carried through a fall below '
            'cost and a recovery on the company\u2019s own '
            'standing as its trade\u2019s surviving great '
            'name.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E9-06 — a blank-check offering (2020), liquidated
  // (2022) (the desk's specific line CONSTRUCTION on a
  // DOCUMENTED form, calendar, and course; the outcome
  // DOCUMENTED by class). Fixed Ticket (T-1) at the
  // form's own standard price. The trust returned at its
  // measure: a never-closed line in the form this era
  // invented for the purpose.
  // ------------------------------------------------------------
  VentureRecord(
    id: 'blank-check-offering-2020',
    catalogRef: 'E9-06',
    name: 'A Blank-Check Offering',
    instrumentLine:
        'Units of a Special Purpose Acquisition Company, '
        'at \$10 a Unit',
    offerDate: GameDate(year: 2020, month: 6, day: 15),
    closingDate: GameDate(year: 2020, month: 6, day: 15),
    allottedCents: 500000,
    offerCopy:
        'A special purpose acquisition company — a '
        'blank-check company, a shell with no business '
        'of its own — offers units at \$10 a unit entire, '
        'its proceeds held in trust for an acquisition '
        'to be found within its stated term, of the '
        'calendar in which 248 such offerings raised '
        'about \$83 billion in the flood\u2019s first year '
        'against 59 in the year before. To its '
        'defenders the form reads as the public '
        'market\u2019s answer to the private one\u2019s '
        'prices — and the counterweight stands printed '
        'in every prospectus in the same type: the '
        'sponsor\u2019s founder shares cost almost '
        'nothing and pay only if a merger closes, at '
        'any price the merged company can be sold at.',
    citation:
        'Ritter (SPAC statistics), 2026 \u00b7 '
        'SPACInsider (the form\u2019s calendar), '
        '2020\u20132023',
    offerStanding: 'Construction',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 2020, month: 6, day: 15),
        valueAfterCents: 500000,
        feeCents: 15000,
        note:
            'The offering closed, and the selling '
            'concession landed.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 2021, month: 12, day: 15),
        valueAfterCents: 500000,
        note:
            'The form\u2019s season at its height: 613 '
            'further offerings, the desk\u2019s shell '
            'seeking its acquisition among hundreds '
            'standing in the same queue, its sponsor\u2019s '
            'term running.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 2022, month: 12, day: 15),
        valueAfterCents: 500000,
        note:
            'The term expired unmerged, the trust '
            'returned at its measure, the desk\u2019s '
            'commitment returned with the trust\u2019s '
            'interest and without a venture standing in '
            'any company — the record standing as a '
            'never-closed line in the form this era '
            'invented for the purpose.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E9-07 — a line in an electric truck company's merger
  // paper (the 2020 merger, the 2025 filing) (the desk
  // form CONSTRUCTION on the E7-07 pattern; the company
  // and its course DOCUMENTED entire). Negotiated — PIPE
  // (T-7).
  // ------------------------------------------------------------
  VentureRecord(
    id: 'nikola-pipe-2020',
    catalogRef: 'E9-07',
    name: 'Nikola Corporation',
    instrumentLine:
        'A Participation in the Private Investment '
        'Standing Beside a Blank-Check Merger',
    offerDate: GameDate(year: 2020, month: 6, day: 4),
    closingDate: GameDate(year: 2020, month: 6, day: 4),
    allottedCents: 500000,
    offerCopy:
        'A participation in the private investment '
        'standing beside a blank-check merger — Nikola '
        'Corporation, the electric truck company, '
        'founded 2014, which reached the market on June '
        '4, 2020 by merger with a blank-check company, '
        'at a value that carried it, within days, to a '
        'market standing of about \$29 billion, above the '
        'Ford Motor Company\u2019s, on no delivered '
        'vehicles and no revenue standing in its '
        'accounts. The record\u2019s counterweight stands '
        'in the same accounts, for any reader who prices '
        'the standing against the deliveries: the '
        'company had sold nothing.',
    citation:
        'Nikola Corporation (merger record), Jun 2020 '
        '\u00b7 Contemporary accounts (the September '
        '2020 report and the resignation), Sep 2020 '
        '\u00b7 Nikola Corporation (bankruptcy record), '
        'Feb 2025',
    offerStanding: 'Construction',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 2020, month: 6, day: 4),
        valueAfterCents: 500000,
        feeCents: 7500,
        note:
            'The merger closed, and the fees landed.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 2020, month: 9, day: 15),
        valueAfterCents: 250000,
        note:
            'A short seller\u2019s report stating, in '
            'terms, that the company\u2019s demonstrations '
            'were staged and its orders and technology '
            'misstated; the founder\u2019s resignation in '
            'the same month and the investigations '
            'opened, in a single season.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 2022, month: 12, day: 15),
        valueAfterCents: 100000,
        note:
            'The founder\u2019s conviction on securities '
            'fraud charges, December 2022.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 2025, month: 2, day: 19),
        valueAfterCents: 25000,
        note:
            'The filing: the company\u2019s Chapter 11 of '
            'February 2025, its assets sold in the case, '
            'its shares extinguished in substance, the '
            'retained line standing as a claim at a '
            'fraction of its face. A fallen record — '
            'the blank-check season\u2019s central '
            'lesson: the merger form let the price stand '
            'first and the proof arrive by short seller, '
            'prosecutor, and bankruptcy court, in that '
            'order, over five years.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E9-08 — Robinhood Markets, Inc. initial public
  // offering (July 2021) (DOCUMENTED entire). Fixed
  // Ticket (T-1). Values TUNING on the documented course.
  // ------------------------------------------------------------
  VentureRecord(
    id: 'robinhood-ipo-2021',
    catalogRef: 'E9-08',
    name: 'Robinhood Markets, Inc.',
    instrumentLine: 'Initial Public Offering of Common Shares',
    offerDate: GameDate(year: 2021, month: 7, day: 29),
    closingDate: GameDate(year: 2021, month: 7, day: 29),
    allottedCents: 500000,
    offerCopy:
        'Robinhood Markets, Inc. — the app-native '
        'brokerage house of the last era\u2019s record, '
        'founded 2013, the wire\u2019s app form standing '
        'as a great house in its own right — offers '
        'shares at \$38 a share, at the bottom of its '
        'range. In July 2021 the house reads as the '
        'telephone crowd\u2019s own doorway selling '
        'shares in itself — twenty-two million funded '
        'accounts standing in its statements, the '
        'January season\u2019s restrictions and hearings '
        'standing in its story in the same pages — and '
        'the counterweight stands in the offering\u2019s '
        'own allocation: a large share of the sale set '
        'aside for its own customers, at the offering '
        'price, without the standing lock-up.',
    citation:
        'Robinhood Markets, Inc. (offering record), '
        'Jul 2021 \u00b7 Contemporary accounts (the '
        'first week and the 2022 course), 2021\u20132022',
    offerStanding: 'Documented',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 2021, month: 7, day: 29),
        valueAfterCents: 500000,
        feeCents: 15000,
        note:
            'The offering closed, and the selling '
            'concession landed.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 2021, month: 7, day: 29),
        valueAfterCents: 458000,
        note:
            'The first day entire: the crowd\u2019s own '
            'house, sold to the crowd at the range\u2019s '
            'bottom, falling on its first day to \$34.82 '
            'and doubling within a week — the crowd '
            'season\u2019s temper stated in a single '
            'name, six months after the season itself.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 2022, month: 12, day: 15),
        valueAfterCents: 104000,
        note:
            'The shares below \$8, the flood\u2019s '
            'repricing entire in one line.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 2026, month: 12, day: 15),
        valueAfterCents: 400000,
        note:
            'A mixed record by the count\u2019s '
            'convention — the concession won at closing, '
            'the retained stake carried through a fall '
            'to a fifth of cost and a recovery on the '
            'house\u2019s own standing.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E9-09 — Rivian Automotive, Inc. initial public
  // offering (November 2021) (DOCUMENTED entire). Fixed
  // Ticket (T-1). Values TUNING on the documented course.
  // ------------------------------------------------------------
  VentureRecord(
    id: 'rivian-ipo-2021',
    catalogRef: 'E9-09',
    name: 'Rivian Automotive, Inc.',
    instrumentLine: 'Initial Public Offering of Common Shares',
    offerDate: GameDate(year: 2021, month: 11, day: 10),
    closingDate: GameDate(year: 2021, month: 11, day: 10),
    allottedCents: 500000,
    offerCopy:
        'Rivian Automotive, Inc. — the electric motor '
        'company, founded 2009, backed by a great '
        'commerce house and a great motor company — '
        'offers 153,000,000 shares at \$78 a share, above '
        'its raised range, raising \$11.9 billion in the '
        'offering proper, the largest American sale of '
        'the flood\u2019s fullest year. In November 2021 '
        'Rivian reads as the motor trade\u2019s second '
        'coming entire — and the counterweight is '
        'arithmetic any house can do from the same '
        'circular: the company had delivered, at the '
        'pricing, a number of vehicles in the low '
        'hundreds, and its valuation stood above motor '
        'companies delivering millions.',
    citation:
        'Rivian Automotive, Inc. (offering record), '
        'Nov 2021 \u00b7 Contemporary accounts (the '
        'offering, the first day, and the 2022 course), '
        '2021\u20132022',
    offerStanding: 'Documented',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 2021, month: 11, day: 10),
        valueAfterCents: 500000,
        feeCents: 15000,
        note:
            'The offering closed, and the selling '
            'concession landed.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 2021, month: 11, day: 10),
        valueAfterCents: 645500,
        note:
            'The first day entire: \$78 to \$100.73, the '
            'flood\u2019s largest sale gaining more than '
            'a quarter of its price in a session.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 2026, month: 12, day: 15),
        valueAfterCents: 75000,
        note:
            'A fallen record by the count\u2019s '
            'convention — the shares at a fraction of '
            'the price from the tightening of 2022 '
            'onward, the retained participation standing '
            'at a fraction of cost on a company still '
            'producing at the era\u2019s end, its '
            'factories real and its price, at the '
            'offering, having capitalized a decade of '
            'production that had not occurred.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E9-10 — Coupang, Inc. initial public offering (March
  // 2021) (DOCUMENTED entire). Fixed Ticket (T-1).
  // Values TUNING on the documented course.
  // ------------------------------------------------------------
  VentureRecord(
    id: 'coupang-ipo-2021',
    catalogRef: 'E9-10',
    name: 'Coupang, Inc.',
    instrumentLine: 'Initial Public Offering of Common Shares',
    offerDate: GameDate(year: 2021, month: 3, day: 11),
    closingDate: GameDate(year: 2021, month: 3, day: 11),
    allottedCents: 500000,
    offerCopy:
        'Coupang, Inc. — the Korean commerce company, '
        'founded 2010, listing in New York — offers '
        'shares at \$35 a share, raising about \$4.6 '
        'billion, the largest foreign listing of the '
        'flood\u2019s season. In March 2021 Coupang reads '
        'as its home market\u2019s commerce toll entire '
        '— a delivery network built at a decade\u2019s '
        'losses standing in its statements as a moat — '
        'and the counterweight is the distance in every '
        'sense: a foreign issuer, a home market\u2019s '
        'economics, and a price set in the flood\u2019s '
        'fullest spring.',
    citation:
        'Coupang, Inc. (offering record), Mar 2021 '
        '\u00b7 Contemporary accounts (first day), '
        'Mar 11, 2021',
    offerStanding: 'Documented',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 2021, month: 3, day: 11),
        valueAfterCents: 500000,
        feeCents: 15000,
        note:
            'The offering closed, and the selling '
            'concession landed.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 2021, month: 3, day: 11),
        valueAfterCents: 703500,
        note:
            'The first day entire: \$35 to \$49.25.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 2022, month: 12, day: 15),
        valueAfterCents: 350000,
        note:
            'The shares below the offering price in the '
            'tightening.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 2026, month: 12, day: 15),
        valueAfterCents: 550000,
        note:
            'A mixed record by the count\u2019s '
            'convention — the concession won, the '
            'retained stake carried below cost and back '
            'on the company\u2019s own course, in the '
            'mixed column beside E9-05 and E9-08, the '
            'flood\u2019s honest median standing in three '
            'names across three trades.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E9-11 — DiDi Global Inc. initial public offering
  // (June 2021) (DOCUMENTED entire). Fixed Ticket (T-1).
  // Values TUNING on the documented course.
  // ------------------------------------------------------------
  VentureRecord(
    id: 'didi-ipo-2021',
    catalogRef: 'E9-11',
    name: 'DiDi Global Inc.',
    instrumentLine: 'Initial Public Offering of American Depositary Shares',
    offerDate: GameDate(year: 2021, month: 6, day: 30),
    closingDate: GameDate(year: 2021, month: 6, day: 30),
    allottedCents: 500000,
    offerCopy:
        'DiDi Global Inc. — the Chinese ride-hailing '
        'company, founded 2012 — offers shares at \$14 a '
        'share in New York, raising about \$4.4 billion. '
        'In June 2021 DiDi reads as the ride-hailing '
        'trade\u2019s other great house entire — the '
        'survivor of its home market\u2019s own subsidy '
        'wars, its scale standing in its statements '
        'beside the American houses\u2019 — and the '
        'counterweight is jurisdictional, printed in '
        'the circular\u2019s risk pages in the standing '
        'language every foreign issuer carries: that '
        'its home government\u2019s rules could change '
        'the company\u2019s standing entire.',
    citation:
        'DiDi Global Inc. (offering record), Jun 2021 '
        '\u00b7 Contemporary accounts (the review, the '
        'fine, and the delisting), 2021\u20132022',
    offerStanding: 'Documented',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 2021, month: 6, day: 30),
        valueAfterCents: 500000,
        feeCents: 15000,
        note:
            'The offering closed, and the selling '
            'concession landed.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 2021, month: 7, day: 2),
        valueAfterCents: 400000,
        note:
            'The review, two days after the pricing, in '
            'the open: the home government\u2019s '
            'cybersecurity review of the company '
            'announced, its applications removed from '
            'the stores in the same week.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 2022, month: 6, day: 15),
        valueAfterCents: 75000,
        note:
            'The delisting: the shares delisted from the '
            'New York Stock Exchange in June 2022, '
            'standing thereafter in the over-the-counter '
            'market at a fraction of the offering price.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 2026, month: 12, day: 15),
        valueAfterCents: 50000,
        note:
            'A fallen record — the retained '
            'participation standing at a fraction of '
            'cost in a delisted line. The era\u2019s '
            'standing lesson in a risk no circular in '
            'this book had ever had to price at this '
            'size: not the company\u2019s trade, not its '
            'accounts, not its custody — its '
            'sovereign\u2019s displeasure, announced '
            'after the price was set and before the '
            'first week closed.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E9-12 — a line in an office company's merger paper
  // (the 2021 merger, the 2023 filing) (the desk form
  // CONSTRUCTION on the E7-07 pattern; the company and
  // its course DOCUMENTED entire). Negotiated — PIPE
  // (T-7). The sequel of E8-27, entered where this era's
  // record puts it.
  // ------------------------------------------------------------
  VentureRecord(
    id: 'wework-merger-paper-2021',
    catalogRef: 'E9-12',
    name: 'WeWork Inc.',
    instrumentLine:
        'A Participation in the Paper Standing Behind a '
        'Blank-Check Merger',
    offerDate: GameDate(year: 2021, month: 10, day: 21),
    closingDate: GameDate(year: 2021, month: 10, day: 21),
    allottedCents: 500000,
    offerCopy:
        'A participation in the paper standing behind a '
        'flexible-office company — WeWork Inc., founded '
        '2010, the company whose 2019 registration the '
        'last era\u2019s book carries as its never-closed '
        'record — which reached the market on October '
        '21, 2021 by merger with a blank-check company, '
        'at a value of about \$9 billion, against the '
        'about \$47 billion private standing of 2019. '
        'The counterweight stands in the lease book, '
        'unchanged in substance since 2019: long leases '
        'taken at the market\u2019s prices, short '
        'memberships sold at the tenants\u2019 '
        'convenience.',
    citation:
        'WeWork Inc. (merger record), Oct 2021 \u00b7 '
        'WeWork Inc. (bankruptcy record), Nov 6, 2023 '
        '\u00b7 Contemporary accounts (the emergence), '
        'Jun 2024',
    offerStanding: 'Construction',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 2021, month: 10, day: 21),
        valueAfterCents: 500000,
        feeCents: 7500,
        note:
            'The merger closed, and the fees landed.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 2023, month: 8, day: 15),
        valueAfterCents: 200000,
        note:
            'The merged shares falling through both '
            'years, the company\u2019s going-concern doubt '
            'stated in its own filing of August 2023, in '
            'the open.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 2023, month: 11, day: 6),
        valueAfterCents: 0,
        note:
            'The filing: Chapter 11 on November 6, 2023, '
            'with about \$19 billion of liabilities '
            'standing in its petition, the company never '
            'having made a profit in any year of its '
            'life, and emerging in June 2024 as a private '
            'company with its old public shares '
            'cancelled. A fallen record — the offering '
            'the calm\u2019s market refused in 2019 at '
            '\$47 billion was sold by the flood\u2019s '
            'form in 2021 at \$9 billion to substantially '
            'the same result.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E9-13 — an original-issue high-yield debenture
  // (2021) (the desk's specific line CONSTRUCTION on a
  // DOCUMENTED form and its documented standing; the
  // outcome DOCUMENTED by class). Negotiated — High-Yield
  // (T-2: the offer range $5,000–$25,000; the desk's
  // taken amount stands at the ticket).
  // ------------------------------------------------------------
  VentureRecord(
    id: 'high-yield-debenture-2021',
    catalogRef: 'E9-13',
    name: 'An Original-Issue High-Yield Debenture',
    instrumentLine:
        'Original-Issue High-Yield Debentures of a '
        'Leveraged Issuer',
    offerDate: GameDate(year: 2021, month: 6, day: 15),
    closingDate: GameDate(year: 2021, month: 6, day: 15),
    allottedCents: 500000,
    offerCopy:
        'An original-issue high-yield debenture of a '
        'leveraged issuer, sold in the flood\u2019s '
        'fullest credit season — the leveraged markets '
        'standing open at the floor\u2019s prices, in a '
        'year when the form the fifth era\u2019s book '
        'dated to 1977 funded the era\u2019s buyouts and '
        'refinancings in ordinary course. In 2021 a '
        'high-yield line reads as the floor\u2019s own '
        'arithmetic entire — cash yielding nothing, the '
        'class yielding its standing spread over '
        'governments, the tightening standing in every '
        'forecast and in no price — and that plainness '
        'is the form\u2019s whole argument and its whole '
        'risk stated in one sentence.',
    citation:
        'Contemporary accounts (the leveraged markets), '
        '2021\u20132023 \u00b7 Moody\u2019s Manual, 2022',
    offerStanding: 'Construction',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 2021, month: 6, day: 15),
        valueAfterCents: 500000,
        feeCents: 7500,
        note:
            'The placement closed, and the placement fee '
            'landed.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 2022, month: 12, day: 15),
        valueAfterCents: 425000,
        note:
            'The tightening: the class\u2019s marks fell '
            'with every credit instrument in the country.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 2026, month: 12, day: 15),
        valueAfterCents: 500000,
        note:
            'A mixed record by the class\u2019s standing '
            '— income won at the flood\u2019s spreads, '
            'the retained stake carried through the '
            'tightening\u2019s marks and standing '
            'serviced at the era\u2019s end.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E9-14 — a seasoned shelf takedown (2020) (the desk's
  // specific line CONSTRUCTION on a DOCUMENTED form and
  // its documented standing; the outcome DOCUMENTED by
  // class). Negotiated — Shelf, in its widened form of
  // December 1, 2005 (T-3: the offer range $5,000–
  // $50,000; the desk's taken amount stands at the
  // ticket).
  // ------------------------------------------------------------
  VentureRecord(
    id: 'shelf-takedown-2020',
    catalogRef: 'E9-14',
    name: 'A Seasoned Shelf Takedown',
    instrumentLine:
        'Senior Notes of a Large Seasoned Issuer, Taken '
        'Down off an Automatic Shelf',
    offerDate: GameDate(year: 2020, month: 4, day: 15),
    closingDate: GameDate(year: 2020, month: 4, day: 15),
    allottedCents: 500000,
    offerCopy:
        'A takedown of senior notes of a large seasoned '
        'issuer off an automatic shelf registration '
        'statement — the form the seventh era\u2019s '
        'book dated in its widening to December 1, 2005 '
        '— in the pandemic\u2019s own spring, when the '
        'era\u2019s great issuers raised, in days and at '
        'sizes standing among the largest corporate '
        'sales ever made, the cash the shutdown\u2019s '
        'length could not be priced without. In the '
        'spring of 2020 a shelf takedown reads as '
        'housekeeping at speed in a falling market, and '
        'that plainness, in a season of four '
        'market-wide halts, is the form\u2019s whole '
        'argument: it is the machinery that runs in the '
        'season when no other machinery does.',
    citation:
        'Ritter (IPO statistics), 2026 \u00b7 Gao and '
        'Ritter (seasoned offering record), 2010 \u00b7 '
        'Contemporary accounts (the spring 2020 '
        'corporate calendar), 2020',
    offerStanding: 'Construction',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 2020, month: 4, day: 15),
        valueAfterCents: 500000,
        feeCents: 7500,
        note:
            'The takedown closed, and the placement fee '
            'landed.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 2021, month: 12, day: 15),
        valueAfterCents: 500000,
        note:
            'The support\u2019s seasons; the class\u2019s '
            'marks recovered with the calendar\u2019s.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 2026, month: 12, day: 15),
        valueAfterCents: 500000,
        note:
            'Performing at its mark — a whole record, '
            'and the era\u2019s evidence for the '
            'inheritance question: the shelf door the '
            'fifth era dated and the seventh saw widened '
            'stood open through the era\u2019s worst '
            'spring entire, on negotiated terms, as the '
            'machinery of first resort.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E9-15 — a Rule 144A private placement (2021) (the
  // desk's specific line CONSTRUCTION on a DOCUMENTED
  // regime and its documented terms; the outcome
  // DOCUMENTED by class). Negotiated — 144A (T-4: the
  // offer range $5,000–$25,000; the desk's taken amount
  // stands at the ticket).
  // ------------------------------------------------------------
  VentureRecord(
    id: 'rule-144a-placement-2021',
    catalogRef: 'E9-15',
    name: 'A Rule 144A Private Placement',
    instrumentLine:
        'Restricted Debentures of a Growing Industrial '
        'Issuer, Placed under Rule 144A',
    offerDate: GameDate(year: 2021, month: 9, day: 15),
    closingDate: GameDate(year: 2021, month: 9, day: 15),
    allottedCents: 500000,
    offerCopy:
        'A participation in a private placement of '
        'restricted debentures of a growing industrial '
        'issuer, sold without registration under the '
        'institutional resale regime the sixth era\u2019s '
        'book dated to April 30, 1990 — Rule 144A, under '
        'which restricted securities are resold freely '
        'among qualified institutional buyers. In 2021 '
        'a 144A line reads as the flood\u2019s quiet room '
        'entire — the same growth paper the public '
        'calendar was pricing at the flood\u2019s temper, '
        'placed among institutions at the private '
        'market\u2019s discount — and the counterweight '
        'is the restriction itself, which in 2022\u2019s '
        'seasons was worth exactly what it had always '
        'been worth: the difference between a mark and '
        'a bid.',
    citation:
        'Securities Act Release No. 33-6862 (Rule '
        '144A), Apr 1990 \u00b7 Contemporary accounts '
        '(the private placement market), 2021',
    offerStanding: 'Construction',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 2021, month: 9, day: 15),
        valueAfterCents: 500000,
        feeCents: 7500,
        note:
            'The placement closed, and the placement fee '
            'landed.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 2022, month: 12, day: 15),
        valueAfterCents: 450000,
        note:
            'The tightening\u2019s marks, carried in the '
            'private market\u2019s own slower hand.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 2026, month: 12, day: 15),
        valueAfterCents: 475000,
        note:
            'A mixed record by the class\u2019s standing '
            '— the fee and income won, the retained '
            'stake standing in its illiquid private '
            'structure at the era\u2019s end, on the '
            'standing convention for the form.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E9-16 — an offering that never closed (2022) (the
  // desk's specific line CONSTRUCTION on a DOCUMENTED
  // calendar and its documented interruption; the outcome
  // DOCUMENTED by class): the book's second never-closed
  // line of the era, on the E7-08 and E8-02 mechanism
  // entire. Fixed Ticket (T-1), committed and never
  // called.
  // ------------------------------------------------------------
  VentureRecord(
    id: 'offering-never-closed-2022',
    catalogRef: 'E9-16',
    name: 'An Offering That Never Closed',
    instrumentLine:
        'Shares of an Operating Company, Filed and '
        'Withdrawn',
    offerDate: GameDate(year: 2022, month: 1, day: 1),
    closingDate: GameDate(year: 2022, month: 12, day: 31),
    allottedCents: 500000,
    offerCopy:
        'A representative operating-company offering of '
        'the season, filed into the reopening that had '
        'not come — and withdrawn unpriced as the window '
        'stayed shut, in a year that made 38 '
        'operating-company offerings entire against 311 '
        'in the year before. In 2022 an unpriced '
        'offering reads as the season\u2019s ordinary '
        'casualty entire — the flood\u2019s companies and '
        'the sound ones standing in the same queue at '
        'the same shut window — and the record\u2019s '
        'proportion is the count\u2019s: 38 offerings, in '
        'a country that had made 311 the year before.',
    citation:
        'Ritter (IPO statistics), 2026 \u00b7 '
        'Contemporary accounts (the 2022 calendar), 2022',
    offerStanding: 'Construction',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 2022, month: 6, day: 15),
        valueAfterCents: 500000,
        note:
            'The rate road\u2019s whole course, the window '
            'shut at every month of it.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 2022, month: 12, day: 15),
        valueAfterCents: 500000,
        note:
            'The offering withdrawn, the desk\u2019s '
            'commitment returned uncommitted — nothing '
            'lost and nothing made, the record standing '
            'as the book\u2019s second never-closed line. '
            'Set beside E9-02 as the era\u2019s pair of '
            'silences, at their difference entire: the '
            'first was a market closed by a virus in a '
            'fortnight; the second was a market closed '
            'by arithmetic over a year, and no support '
            'was coming for it, because the arithmetic '
            'was the support\u2019s withdrawal.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E9-17 — a line in a crypto exchange's private rounds
  // (the 2021 rounds, the 2022 filing) (the desk form
  // CONSTRUCTION on the E7-07 pattern; the company and
  // its course DOCUMENTED entire). Negotiated — PIPE /
  // Private Round (T-7). Decision 157's line stands over
  // the record entire: the adjacency stands here as a
  // venture record and a lesson, never as a desk
  // instrument (Decision 186).
  // ------------------------------------------------------------
  VentureRecord(
    id: 'ftx-private-rounds-2021',
    catalogRef: 'E9-17',
    name: 'FTX Trading Ltd.',
    instrumentLine:
        'A Participation in the Late Private Rounds of a '
        'Crypto-Asset Exchange',
    offerDate: GameDate(year: 2021, month: 7, day: 15),
    closingDate: GameDate(year: 2021, month: 7, day: 15),
    allottedCents: 500000,
    offerCopy:
        'A participation in the late private rounds of a '
        'crypto-asset exchange — FTX Trading Ltd., '
        'founded 2019, standing in July 2021 at a '
        'valuation of \$18 billion in its Series B and in '
        'January 2022 at \$32 billion in its Series C, '
        'with the era\u2019s standing venture houses '
        'standing in its register in the open. In 2021 a '
        'line in these rounds reads as the '
        'adjacency\u2019s claim on the market\u2019s own '
        'future entire — and the counterweight is '
        'structural, visible to any reader who asks the '
        'standing question: the exchange and the trading '
        'house that traded on it were one man\u2019s two '
        'pockets, its token was its own creation '
        'standing as its own collateral, and its '
        'accounts were audited by no house whose name '
        'the era\u2019s readers knew.',
    citation:
        'FTX Trading Ltd. (bankruptcy record), Nov 11, '
        '2022 \u00b7 Contemporary accounts (the '
        '2021\u20132022 rounds and the November 2022 '
        'week), 2021\u20132022 \u00b7 Sequoia Capital '
        '(letter to its investors), Nov 9, 2022',
    offerStanding: 'Construction',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 2021, month: 7, day: 15),
        valueAfterCents: 500000,
        feeCents: 7500,
        note:
            'The rounds closed, and the fees landed.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 2022, month: 11, day: 2),
        valueAfterCents: 100000,
        note:
            'The affiliated house\u2019s balance sheet '
            'published, November 2, 2022.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 2022, month: 11, day: 11),
        valueAfterCents: 0,
        note:
            'The filing: Chapter 11 on November 11, '
            '2022, days after its affiliated trading '
            'house\u2019s balance sheet was published and '
            'its rival\u2019s rescue was offered and '
            'withdrawn; customer funds standing missing '
            'in the billions on the estate\u2019s own '
            'record, the standing venture houses writing '
            'their lines to zero in the filing\u2019s own '
            'week, the founder convicted on fraud '
            'charges in November 2023. A fallen record '
            '— the era\u2019s custody lesson entire: '
            'what failed was not the arithmetic, but the '
            'custody, and custody is a practice before '
            'it is a rule in every era the nine books '
            'cover.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E9-18 — a line in a venture bank's paper (the 2023
  // failure) (the desk form CONSTRUCTION on the E7-07
  // pattern; the house and its course DOCUMENTED
  // entire). Negotiated — Credit / Repo (T-5; the
  // amount at the ticket on T-1's figure).
  // ------------------------------------------------------------
  VentureRecord(
    id: 'venture-bank-paper-2022',
    catalogRef: 'E9-18',
    name: 'Silicon Valley Bank',
    instrumentLine:
        'A Participation in the Paper Standing Behind '
        'the Venture Economy\u2019s Own Bank',
    offerDate: GameDate(year: 2022, month: 6, day: 15),
    closingDate: GameDate(year: 2022, month: 6, day: 15),
    allottedCents: 500000,
    offerCopy:
        'A participation in the paper standing behind '
        'the venture economy\u2019s own bank — Silicon '
        'Valley Bank, the banking house of the '
        'era\u2019s founders and their funds, standing at '
        'about \$209 billion of assets at its last '
        'year-end, its deposits gathered in the '
        'flood\u2019s seasons from the very companies '
        'this book\u2019s other records sold, about 94 '
        'percent of them uninsured at the end of 2022 '
        'on the supervisory record. The counterweight '
        'stands in the same statements, in figures any '
        'reader can price: deposits gathered at the '
        'floor, invested at the longest maturities, '
        'uninsured in their nine-tenths, and '
        'concentrated in a single trade whose own '
        'fortunes had already turned.',
    citation:
        'Silicon Valley Bank (closure record), Mar 10, '
        '2023 \u00b7 Federal Reserve (review of the '
        'failure), 2023 \u00b7 Contemporary accounts '
        '(the March 2023 week), Mar 2023',
    offerStanding: 'Construction',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 2022, month: 6, day: 15),
        valueAfterCents: 500000,
        feeCents: 7500,
        note:
            'The line was taken, and the fees landed.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 2023, month: 3, day: 8),
        valueAfterCents: 400000,
        note:
            'The announcement: the sale of about \$21 '
            'billion of securities at a loss of about '
            '\$1.8 billion, and a capital raise to '
            'follow.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 2023, month: 3, day: 9),
        valueAfterCents: 150000,
        note:
            'The run, in a day: the depositors — '
            'networked by their funds\u2019 own messages '
            'at a speed no earlier run in the record '
            'approached — seeking about \$42 billion.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 2023, month: 3, day: 10),
        valueAfterCents: 100000,
        note:
            'The closure: the house closed by its state '
            'regulator on March 10, 2023, the '
            'second-largest bank failure in the '
            'country\u2019s history to that date, the '
            'retained line standing as a claim in the '
            'receivership at a fraction of its face. A '
            'fallen record — the bank that held the '
            'flood\u2019s proceeds had invested them, at '
            'the floor\u2019s prices, in the longest '
            'paper in its market, so that the rate '
            'road\u2019s turn took the deposits\u2019 '
            'value and the deposits themselves in the '
            'same two days.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E9-19 — Arm Holdings plc initial public offering
  // (September 2023) (DOCUMENTED entire). Fixed Ticket
  // (T-1). Values TUNING on the documented course.
  // ------------------------------------------------------------
  VentureRecord(
    id: 'arm-ipo-2023',
    catalogRef: 'E9-19',
    name: 'Arm Holdings plc',
    instrumentLine:
        'Initial Public Offering of American Depositary '
        'Shares',
    offerDate: GameDate(year: 2023, month: 9, day: 14),
    closingDate: GameDate(year: 2023, month: 9, day: 14),
    allottedCents: 500000,
    offerCopy:
        'Arm Holdings plc — the chip designer, founded '
        '1990, standing in the ownership of a great '
        'Japanese holding house since 2016 — offers '
        '95,500,000 American depositary shares at \$51 a '
        'share, at the top of its range, raising \$4.87 '
        'billion and valuing the company at about \$54.5 '
        'billion, the largest offering in the country '
        'since Rivian. In September 2023 Arm reads as '
        'the reopening\u2019s test entire — a profitable '
        'company, a real toll, a price argued in the '
        'open — and the counterweight is the float '
        'itself: barely a tenth of the company sold, the '
        'owner standing behind the price with nine '
        'tenths of the register.',
    citation:
        'Arm Holdings plc (offering record), Sep 2023 '
        '\u00b7 Contemporary accounts (first day), '
        'Sep 14, 2023',
    offerStanding: 'Documented',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 2023, month: 9, day: 14),
        valueAfterCents: 500000,
        feeCents: 15000,
        note:
            'The offering closed, and the selling '
            'concession landed.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 2023, month: 9, day: 14),
        valueAfterCents: 623500,
        note:
            'The first day entire: \$51 to \$63.59, a '
            'quarter\u2019s gain on the year\u2019s '
            'largest sale, in a calendar of 54 — the '
            'reopening\u2019s temper stated in a single '
            'session.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 2026, month: 12, day: 15),
        valueAfterCents: 750000,
        note:
            'The holding standing as a whole record on '
            'its documented course: the reading '
            'machine\u2019s standing toll — its designs '
            'standing in the era\u2019s telephones and, '
            'increasingly, in its machine rooms. A '
            'whole record.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E9-20 — Maplebear Inc. (Instacart) initial public
  // offering (September 2023) (DOCUMENTED entire). Fixed
  // Ticket (T-1). Values TUNING on the documented course.
  // ------------------------------------------------------------
  VentureRecord(
    id: 'instacart-ipo-2023',
    catalogRef: 'E9-20',
    name: 'Maplebear Inc.',
    instrumentLine: 'Initial Public Offering of Common Shares',
    offerDate: GameDate(year: 2023, month: 9, day: 19),
    closingDate: GameDate(year: 2023, month: 9, day: 19),
    allottedCents: 500000,
    offerCopy:
        'Maplebear Inc., trading as Instacart — the '
        'grocery delivery company, founded 2012, a '
        'pandemic beneficiary of the first rank — '
        'offers 22,000,000 shares at \$30 a share, '
        'raising \$660 million and valuing the company at '
        'about \$10 billion, against a private standing '
        'of \$39 billion at the flood\u2019s height. In '
        'September 2023 Instacart reads as the '
        'flood\u2019s survivor at the reopening\u2019s '
        'price entire — and the skepticism is the '
        'growth\u2019s own course, printed in the same '
        'circular: the pandemic\u2019s order volumes '
        'levelled, the company\u2019s second trade '
        'carrying the argument the first trade no longer '
        'could.',
    citation:
        'Maplebear Inc. (offering record), Sep 2023 '
        '\u00b7 Contemporary accounts (first day), '
        'Sep 19, 2023',
    offerStanding: 'Documented',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 2023, month: 9, day: 19),
        valueAfterCents: 500000,
        feeCents: 15000,
        note:
            'The offering closed, and the selling '
            'concession landed.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 2023, month: 9, day: 19),
        valueAfterCents: 561500,
        note:
            'The first day entire: a gain of an eighth '
            'on a price set at a quarter of the private '
            'peak — the reopening\u2019s discipline '
            'stated in a single pair of figures.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 2026, month: 12, day: 15),
        valueAfterCents: 490000,
        note:
            'A mixed record by the count\u2019s '
            'convention — the concession won, the '
            'retained stake standing near its cost at '
            'the era\u2019s end on a company whose flood '
            'standing the offering itself had written '
            'down by three quarters before the desk was '
            'asked to pay it.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E9-21 — Kenvue Inc. initial public offering (May
  // 2023) (DOCUMENTED entire). Fixed Ticket (T-1).
  // Values TUNING on the documented course.
  // ------------------------------------------------------------
  VentureRecord(
    id: 'kenvue-ipo-2023',
    catalogRef: 'E9-21',
    name: 'Kenvue Inc.',
    instrumentLine: 'Initial Public Offering of Common Shares',
    offerDate: GameDate(year: 2023, month: 5, day: 4),
    closingDate: GameDate(year: 2023, month: 5, day: 4),
    allottedCents: 500000,
    offerCopy:
        'Kenvue Inc. — the consumer health company, '
        'separated from its great pharmaceutical parent '
        'in the largest separation sale of the '
        'reopening\u2019s season — offers shares at \$22 '
        'a share, raising about \$3.8 billion, the '
        'largest offering of 2023 until Arm\u2019s. In '
        'May 2023 the sale reads as the reopening\u2019s '
        'first draft entire — a household name of a '
        'century\u2019s standing, profits in its '
        'statements, a parent selling a part and '
        'keeping the rest — and the counterweight '
        'stands in the separation\u2019s own arithmetic: '
        'the parent\u2019s retained stake and the new '
        'company\u2019s borrowings stand in the same '
        'figures as its brands.',
    citation:
        'Kenvue Inc. (offering record), May 2023 '
        '\u00b7 Contemporary accounts (the 2023 '
        'offering), May 2023',
    offerStanding: 'Documented',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 2023, month: 5, day: 4),
        valueAfterCents: 500000,
        feeCents: 15000,
        note:
            'The offering closed, and the selling '
            'concession landed.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 2026, month: 12, day: 15),
        valueAfterCents: 490000,
        note:
            'A mixed record by the count\u2019s '
            'convention — the concession and the income '
            'won, the retained stake standing near cost '
            'at the era\u2019s end: a seasoned, '
            'profitable, slow company sold in a shut '
            'season at a defensible price, which is '
            'what the calendar of 54 was mostly for.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E9-22 — Cava Group, Inc. initial public offering
  // (June 2023) (DOCUMENTED entire; the issue size
  // stands without a single reconciled figure, at the
  // catalog's U-7). Fixed Ticket (T-1). Values TUNING on
  // the documented course.
  // ------------------------------------------------------------
  VentureRecord(
    id: 'cava-ipo-2023',
    catalogRef: 'E9-22',
    name: 'Cava Group, Inc.',
    instrumentLine: 'Initial Public Offering of Common Shares',
    offerDate: GameDate(year: 2023, month: 6, day: 15),
    closingDate: GameDate(year: 2023, month: 6, day: 15),
    allottedCents: 500000,
    offerCopy:
        'Cava Group, Inc. — the Mediterranean '
        'restaurant company, founded 2006 — offers '
        'shares at \$22 a share. In June 2023 Cava reads '
        'as the reopening\u2019s proof that the window '
        'was open for businesses entire and not only '
        'for the machine\u2019s — a restaurant '
        'company\u2019s unit figures, printed and '
        'checkable at every location in the country — '
        'and the counterweight is the first day\u2019s '
        'own arithmetic, standing ready in every '
        'reader\u2019s mind: a doubling prices a decade '
        'of openings in a session, and the openings '
        'still have to happen one dining room at a '
        'time.',
    citation:
        'Cava Group, Inc. (offering record), Jun 2023 '
        '\u00b7 Contemporary accounts (first day), '
        'Jun 15, 2023',
    offerStanding: 'Documented',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 2023, month: 6, day: 15),
        valueAfterCents: 500000,
        feeCents: 15000,
        note:
            'The offering closed, and the selling '
            'concession landed.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 2023, month: 6, day: 15),
        valueAfterCents: 1000000,
        note:
            'The first day entire: the price doubled, in '
            'a calendar of 54, for a restaurant company '
            'with its units\u2019 economics standing in '
            'its statements — the reopening\u2019s '
            'appetite stated in its plainest form.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 2026, month: 12, day: 15),
        valueAfterCents: 1000000,
        note:
            'The holding standing as a whole record on '
            'its documented course. A whole record — '
            'set in the book beside E9-19 and E9-20 as '
            'the reopening\u2019s range entire: a toll, '
            'a write-down, and a dining room.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E9-23 — Birkenstock Holding plc initial public
  // offering (October 2023) (DOCUMENTED entire). Fixed
  // Ticket (T-1). Values TUNING on the documented course.
  // ------------------------------------------------------------
  VentureRecord(
    id: 'birkenstock-ipo-2023',
    catalogRef: 'E9-23',
    name: 'Birkenstock Holding plc',
    instrumentLine: 'Initial Public Offering of Ordinary Shares',
    offerDate: GameDate(year: 2023, month: 10, day: 11),
    closingDate: GameDate(year: 2023, month: 10, day: 11),
    allottedCents: 500000,
    offerCopy:
        'Birkenstock Holding plc — the German sandal '
        'maker, founded in the eighteenth century, '
        'standing in a private equity house\u2019s '
        'ownership since 2021 — offers 32,300,000 shares '
        'at \$46 a share, raising about \$1.49 billion and '
        'valuing the company at about \$7.5 billion at '
        'the price. In October 2023 Birkenstock reads as '
        'a luxury argument entire — and the '
        'counterweight is the product itself, standing '
        'in every shop window in the country at a '
        'working price: a company can be both a sound '
        'maker and an overpriced offering.',
    citation:
        'Birkenstock Holding plc (offering record), '
        'Oct 2023 \u00b7 Contemporary accounts (first '
        'day), Oct 11, 2023',
    offerStanding: 'Documented',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 2023, month: 10, day: 11),
        valueAfterCents: 500000,
        feeCents: 15000,
        note:
            'The offering closed, and the selling '
            'concession landed.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 2023, month: 10, day: 11),
        valueAfterCents: 437000,
        note:
            'The first day entire: the reopening\u2019s '
            'only great sale to fall on its first day, '
            'closing at \$40.20 — a two-hundred-and-'
            'fifty-year-old company priced like a '
            'fashion house and marked, by the close, '
            'like a shoe company.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 2026, month: 12, day: 15),
        valueAfterCents: 550000,
        note:
            'A mixed record by the count\u2019s '
            'convention — the concession won, the '
            'retained stake carried below cost and back '
            'on the company\u2019s own course, the '
            'shares recovering their offering price '
            'across the following seasons and standing '
            'above it at the era\u2019s end.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E9-24 — Reddit, Inc. initial public offering (March
  // 2024) (DOCUMENTED entire). Fixed Ticket (T-1). Values
  // TUNING on the documented course, the late standing on
  // the November 2026 scorecard (the catalog's U-5).
  // ------------------------------------------------------------
  VentureRecord(
    id: 'reddit-ipo-2024',
    catalogRef: 'E9-24',
    name: 'Reddit, Inc.',
    instrumentLine: 'Initial Public Offering of Common Shares',
    offerDate: GameDate(year: 2024, month: 3, day: 21),
    closingDate: GameDate(year: 2024, month: 3, day: 21),
    allottedCents: 500000,
    offerCopy:
        'Reddit, Inc. — the community platform, founded '
        '2005, nineteen years a private company — offers '
        'shares at \$34 a share, valuing the company at '
        'about \$6.4 billion at the price, with a '
        'standing share of the offering reserved for the '
        'platform\u2019s own users and moderators in the '
        'offering\u2019s own terms. In March 2024 Reddit '
        'reads as the era\u2019s own archive selling '
        'itself entire — two decades of the crowd\u2019s '
        'writing standing in its statements as an asset '
        'the machine\u2019s houses would pay to read — '
        'and the counterweight stands in the '
        'company\u2019s own history, printed in the same '
        'circular: nineteen years, in the main, without '
        'a profit.',
    citation:
        'Reddit, Inc. (offering record), Mar 2024 '
        '\u00b7 Contemporary accounts (first day), '
        'Mar 21, 2024',
    offerStanding: 'Documented',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 2024, month: 3, day: 21),
        valueAfterCents: 500000,
        feeCents: 15000,
        note:
            'The offering closed, and the selling '
            'concession landed.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 2024, month: 3, day: 21),
        valueAfterCents: 742000,
        note:
            'The first day entire: \$34 to \$50.44, the '
            'crowd season\u2019s own platform sold to its '
            'crowd and to the public in one register, '
            'three years after the season.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 2026, month: 12, day: 15),
        valueAfterCents: 1500000,
        note:
            'The holding standing at a large multiple of '
            'cost on its documented course — its '
            'advertising growth and its data-licensing '
            'sales to the machine\u2019s own houses '
            'standing in its statements. A whole record.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E9-25 — Astera Labs, Inc. initial public offering
  // (March 2024) (DOCUMENTED entire; the issue size at
  // the catalog's U-7). Fixed Ticket (T-1). Values
  // TUNING on the documented course, the late standing
  // on the November 2026 scorecard (U-5).
  // ------------------------------------------------------------
  VentureRecord(
    id: 'astera-labs-ipo-2024',
    catalogRef: 'E9-25',
    name: 'Astera Labs, Inc.',
    instrumentLine: 'Initial Public Offering of Common Shares',
    offerDate: GameDate(year: 2024, month: 3, day: 20),
    closingDate: GameDate(year: 2024, month: 3, day: 20),
    allottedCents: 500000,
    offerCopy:
        'Astera Labs, Inc. — the connectivity chip '
        'company, founded 2017, its products standing '
        'between the reading machine\u2019s processors '
        'and their data — offers shares at \$36 a share. '
        'In March 2024 Astera Labs reads as the '
        'machine\u2019s plumbing entire — a small '
        'revenue standing in its statements beside a '
        'valuation that priced the machine rooms\u2019 '
        'whole build-out — and the counterweight is '
        'concentration, printed in the same circular: a '
        'handful of great buyers standing for the main '
        'of its sales, whose own building programmes '
        'were the price\u2019s whole foundation.',
    citation:
        'Astera Labs, Inc. (offering record), Mar 2024 '
        '\u00b7 Contemporary accounts (first day and '
        'the November 2026 scorecard), 2024\u20132026',
    offerStanding: 'Documented',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 2024, month: 3, day: 20),
        valueAfterCents: 500000,
        feeCents: 15000,
        note:
            'The offering closed, and the selling '
            'concession landed.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 2024, month: 3, day: 20),
        valueAfterCents: 860000,
        note:
            'The first day entire: the shares gaining '
            'about 72 percent — the machine\u2019s toll '
            'sold beside the crowd\u2019s archive in the '
            'same week, at the same counters, in the '
            'same form.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 2026, month: 12, day: 15),
        valueAfterCents: 3080000,
        note:
            'The holding standing at a large multiple of '
            'cost on its documented course — in a '
            'November 2026 scorecard standing at '
            '\$221.83, a gain of about 516 percent on the '
            'offering price. A whole record — set beside '
            'E9-19 as the machine\u2019s pair entire: '
            'the designer whose toll stood in every '
            'telephone, and the connector whose toll '
            'stood in every machine room.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E9-26 — CoreWeave, Inc. initial public offering
  // (March 2025) (DOCUMENTED entire). Fixed Ticket
  // (T-1). Values TUNING on the documented course, the
  // late standing on the November 2026 scorecard (U-5).
  // ------------------------------------------------------------
  VentureRecord(
    id: 'coreweave-ipo-2025',
    catalogRef: 'E9-26',
    name: 'CoreWeave, Inc.',
    instrumentLine: 'Initial Public Offering of Common Shares',
    offerDate: GameDate(year: 2025, month: 3, day: 28),
    closingDate: GameDate(year: 2025, month: 3, day: 28),
    allottedCents: 500000,
    offerCopy:
        'CoreWeave, Inc. — the machine cloud company, '
        'founded 2017 as a crypto-asset mining house and '
        'rebuilt entire as the reading machine\u2019s '
        'landlord, renting the era\u2019s scarce '
        'processors by the hour to the machine\u2019s own '
        'great houses — offers 37,500,000 shares at \$40 '
        'a share, at the bottom of a range cut from '
        '\$47\u2013\$55 in the offering\u2019s final week, '
        'raising \$1.5 billion at a valuation of about '
        '\$23 billion. The counterweight is the circle '
        'in that arithmetic, visible to every reader: '
        'the landlord\u2019s tenants were also its '
        'suppliers\u2019 other customers, and its '
        'machines were bought with debt against '
        'contracts with the very houses whose spending '
        'was the machine\u2019s own wager.',
    citation:
        'CoreWeave, Inc. (offering record), Mar 2025 '
        '\u00b7 Contemporary accounts (the offering, '
        'the first day, and the November 2026 '
        'scorecard), 2025\u20132026',
    offerStanding: 'Documented',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 2025, month: 3, day: 28),
        valueAfterCents: 500000,
        feeCents: 15000,
        note:
            'The offering closed, and the selling '
            'concession landed.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 2025, month: 3, day: 28),
        valueAfterCents: 500000,
        note:
            'The first day entire: a cut price, a cut '
            'size, and a flat close at \$40.00, on the '
            'machine\u2019s own signature sale — the '
            'reopening\u2019s discipline holding at the '
            'machine\u2019s measure.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 2026, month: 12, day: 15),
        valueAfterCents: 665000,
        note:
            'The holding standing as a whole record on '
            'its documented course, its standing above '
            'cost at the era\u2019s close carried on the '
            'scorecard\u2019s figure — \$53.13 in November '
            '2026 — and not on any price this book sets. '
            'A whole record.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E9-27 — Circle Internet Group, Inc. initial public
  // offering (June 2025) (DOCUMENTED entire). Fixed
  // Ticket (T-1). Values TUNING on the documented
  // course, the late standing on the November 2026
  // scorecard (U-5). Decision 157's line stands over the
  // record entire (Decision 186).
  // ------------------------------------------------------------
  VentureRecord(
    id: 'circle-ipo-2025',
    catalogRef: 'E9-27',
    name: 'Circle Internet Group, Inc.',
    instrumentLine: 'Initial Public Offering of Common Shares',
    offerDate: GameDate(year: 2025, month: 6, day: 5),
    closingDate: GameDate(year: 2025, month: 6, day: 5),
    allottedCents: 500000,
    offerCopy:
        'Circle Internet Group, Inc. — the stablecoin '
        'house, founded 2013, issuer of the era\u2019s '
        'standing dollar token under the era\u2019s new '
        'statute for such instruments — offers '
        '34,000,000 shares at \$31 a share, above its '
        'range, raising about \$1.05 billion in the '
        'offering proper, a first blank-check attempt of '
        '2021 standing abandoned in its history. In June '
        '2025 Circle reads as the adjacency grown '
        'respectable entire — a reserve standing in '
        'Treasury paper, an auditor\u2019s name standing '
        'in its statements, a statute standing behind '
        'its instrument — and the counterweight is the '
        'reserve\u2019s own arithmetic: the company\u2019s '
        'income was, in the main, the interest on other '
        'people\u2019s dollars, standing at the rate '
        'road\u2019s measure.',
    citation:
        'Circle Internet Group, Inc. (offering record), '
        'Jun 2025 \u00b7 Contemporary accounts (the '
        'offering and first day), Jun 2025',
    offerStanding: 'Documented',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 2025, month: 6, day: 5),
        valueAfterCents: 500000,
        feeCents: 15000,
        note:
            'The offering closed, and the selling '
            'concession landed.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 2025, month: 6, day: 5),
        valueAfterCents: 1342500,
        note:
            'The first day entire: \$31 to \$83.23, the '
            'adjacency\u2019s vindication stated in a '
            'single session, three years after its '
            'winter.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 2025, month: 6, day: 30),
        valueAfterCents: 4193500,
        note:
            'The shares above \$260 within the month, the '
            'fever\u2019s own measure.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 2026, month: 12, day: 15),
        valueAfterCents: 1003000,
        note:
            'The holding standing at a multiple of cost '
            'on its documented course — \$62.20 in the '
            'November 2026 scorecard, a gain of about '
            '101 percent on the offering price. A whole '
            'record — set beside E9-17 as the '
            'adjacency\u2019s pair entire: the house '
            'that took its customers\u2019 funds and lent '
            'them to itself fell to zero; the house that '
            'held its customers\u2019 funds in the '
            'government\u2019s own paper, under a '
            'statute, and printed the holdings, stood '
            'at the era\u2019s end at twice its price. '
            'The difference, in both records, is not '
            'the token. It is the custody.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E9-28 — Figma, Inc. initial public offering (July
  // 2025) (DOCUMENTED entire). Fixed Ticket (T-1).
  // Values TUNING on the documented course, the late
  // standing on the November 2026 scorecard (U-5).
  // ------------------------------------------------------------
  VentureRecord(
    id: 'figma-ipo-2025',
    catalogRef: 'E9-28',
    name: 'Figma, Inc.',
    instrumentLine: 'Initial Public Offering of Common Shares',
    offerDate: GameDate(year: 2025, month: 7, day: 31),
    closingDate: GameDate(year: 2025, month: 7, day: 31),
    allottedCents: 500000,
    offerCopy:
        'Figma, Inc. — the design software company, '
        'founded 2012, standing in the market after a '
        'great software house\u2019s \$20 billion purchase '
        'of it was stopped by the regulators in December '
        '2023 — offers shares at \$33 a share, above its '
        'range. In July 2025 Figma reads as the machine '
        'years\u2019 first love entire — a beloved '
        'product, a stopped purchase standing in its '
        'story as a certificate of value — and the '
        'counterweight is the float\u2019s arithmetic: '
        'a small supply against the whole market\u2019s '
        'demand manufactures a first day, and the first '
        'day\u2019s price then stands in every later '
        'account as the measure the company failed, '
        'when the company had never set it.',
    citation:
        'Figma, Inc. (offering record), Jul 2025 '
        '\u00b7 Contemporary accounts (the offering, '
        'the first day, and the November 2026 '
        'scorecard), 2025\u20132026',
    offerStanding: 'Documented',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 2025, month: 7, day: 31),
        valueAfterCents: 500000,
        feeCents: 15000,
        note:
            'The offering closed, and the selling '
            'concession landed.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 2025, month: 7, day: 31),
        valueAfterCents: 1750000,
        note:
            'The first day entire: \$33 to \$115.50 — the '
            'era\u2019s standing proof that the '
            'flood\u2019s temper had survived the flood, '
            'dormant through the tightening and standing '
            'ready in the machine years\u2019 first fever.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 2026, month: 12, day: 15),
        valueAfterCents: 239000,
        note:
            'A fallen record by the count\u2019s '
            'convention — the shares falling, across '
            'the era\u2019s remainder, through their '
            'offering price and standing at \$15.77 in '
            'the November 2026 scorecard, below half '
            'the offering price, on a company still '
            'standing, its product still the '
            'trade\u2019s standard. The fall stands in '
            'the price and not in the business: an '
            'offering price is a season\u2019s opinion.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E9-29 — Klarna Group plc initial public offering
  // (September 2025) (DOCUMENTED entire). Fixed Ticket
  // (T-1). Values TUNING on the documented course, the
  // late standing on the November 2026 scorecard (U-5).
  // ------------------------------------------------------------
  VentureRecord(
    id: 'klarna-ipo-2025',
    catalogRef: 'E9-29',
    name: 'Klarna Group plc',
    instrumentLine: 'Initial Public Offering of Ordinary Shares',
    offerDate: GameDate(year: 2025, month: 9, day: 10),
    closingDate: GameDate(year: 2025, month: 9, day: 10),
    allottedCents: 500000,
    offerCopy:
        'Klarna Group plc — the Swedish '
        'buy-now-pay-later house, founded 2005, standing '
        'in the record with a private valuation cut of '
        'about 85 percent standing in its 2022 down '
        'round, from about \$45 billion to about \$6.7 '
        'billion — offers 34,300,000 shares at \$40 a '
        'share, above its \$35\u2013\$37 range, raising '
        'about \$1.37 billion and valuing the company at '
        'about \$15 billion. The counterweight is the '
        'company\u2019s own history, printed in its '
        'accounts: a valuation that stood at \$45 '
        'billion, at \$6.7 billion, and at \$15 billion '
        'inside four years is a price discovering its '
        'measure in public, and the offering was the '
        'third of those standings, not the last of them.',
    citation:
        'Klarna Group plc (offering record), Sep 2025 '
        '\u00b7 Contemporary accounts (the offering, '
        'the first day, and the November 2026 '
        'scorecard), 2025\u20132026',
    offerStanding: 'Documented',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 2025, month: 9, day: 10),
        valueAfterCents: 500000,
        feeCents: 15000,
        note:
            'The offering closed, and the selling '
            'concession landed.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 2025, month: 9, day: 10),
        valueAfterCents: 573000,
        note:
            'The first day entire: the shares opened at '
            '\$52 and closed at \$45.82 — the '
            'offering\u2019s own morning was the '
            'stock\u2019s best, a standing no later '
            'session of the era matched.',
      ),
      VentureStage(
        kind: VentureStageKind.finalOutcome,
        date: GameDate(year: 2026, month: 12, day: 15),
        valueAfterCents: 150000,
        note:
            'A fallen record by the count\u2019s '
            'convention — the shares falling below their '
            'offering price inside a fortnight and '
            'standing at about \$12 in the November 2026 '
            'scorecard, about a third of the offering '
            'price, on a company standing a going '
            'concern at the era\u2019s end. Set beside '
            'E9-28 as the machine years\u2019 pair of '
            'fevers entire.',
      ),
    ],
  ),
  // ------------------------------------------------------------
  // E9-30 — the century's largest offering (June 2026),
  // standing open at its mark (DOCUMENTED on the
  // contemporary accounts; the filing figures at the
  // catalog's U-9). Fixed Ticket (T-1). The record
  // carries NO final outcome: the holding stands open at
  // its mark at the century's close, on the staged
  // inward offering's precedent (Decision 126), and
  // stands in no column of the count.
  // ------------------------------------------------------------
  VentureRecord(
    id: 'largest-offering-2026',
    catalogRef: 'E9-30',
    name: 'The Century\u2019s Largest Offering',
    instrumentLine: 'Initial Public Offering of Common Shares',
    offerDate: GameDate(year: 2026, month: 6, day: 12),
    closingDate: GameDate(year: 2026, month: 6, day: 12),
    allottedCents: 500000,
    offerCopy:
        'The space and machine company\u2019s offering — '
        'the era\u2019s great private house of both '
        'trades, founded in the century\u2019s first '
        'decade, standing in the record as the largest '
        'private company of the era\u2019s last years — '
        'offers shares at \$135 a share, raising about '
        '\$75 billion, the largest offering in the '
        'record\u2019s whole span by a measure exceeding '
        'every great sale in the nine books before it. '
        'The counterweight is the size itself: at \$75 '
        'billion the sale is not a price discovery but '
        'a transfer of the era\u2019s savings at a scale '
        'no syndicate in the nine books had attempted.',
    citation:
        'Contemporary accounts (the offering and first '
        'day), Jun 2026',
    offerStanding: 'Documented',
    outcomeStanding: 'Documented',
    stages: <VentureStage>[
      VentureStage(
        kind: VentureStageKind.feesAtClosing,
        date: GameDate(year: 2026, month: 6, day: 12),
        valueAfterCents: 500000,
        feeCents: 15000,
        note:
            'The offering closed, and the selling '
            'concession landed.',
      ),
      VentureStage(
        kind: VentureStageKind.interimMark,
        date: GameDate(year: 2026, month: 6, day: 12),
        valueAfterCents: 596000,
        note:
            'The first day entire: \$135 to \$160.95, a '
            'gain of a fifth on the largest sale ever '
            'made — the century\u2019s last first day, '
            'and its temper, after a hundred years of '
            'them, standing at the measure of a great '
            'company\u2019s ordinary sale. The holding '
            'stands open at its mark: no final outcome '
            'stands entered, and none stands in any '
            'column of the count.',
      ),
    ],
  ),
];


// ------------------------------------------------------------
// Part II — the carried records' stages in this era
// (ERA8-VENTURE-CATALOG section 5; Ruling R-3; Decision 77's
// one data model: the stages land in the Era 1 records
// themselves, under their Era 1 numbers).
// ------------------------------------------------------------

// E8-C1 — E1-06, the German municipal dollar loan: NO NEW
// STAGE IN THIS ERA. The record was read entire for
// 2009–2019 and no dated stage lands inside the span — the
// parent build appends NOTHING to the E1-06 record for
// Era 8. The holding takes NO stage in this era and stands
// at December 31, 2019 exactly as it stood at December 31,
// 2008: $5,000 committed, standing at $3,750
// (valueAfterCents 375000 on its last landed stage,
// March 31, 1963 — still its last dated stage of any
// kind), performing since March 31, 1953 at 75 percent of
// its contractual interest rate under the Agreement on
// German External Debts, its service the era's only stage
// for it, carried into Era 9's book — CARRIED THROUGH
// PERFORMING, NOT CLOSED. The reading stands as the
// research states it: the Agreement's own original
// payment schedule had closed in 1983, before Era 6
// opened, and no redemption, maturity, or final
// settlement for a loan of this record's class and
// construction is dated inside 2009–2019. Three
// neighbouring facts of the era are expressly NOT stages
// of this record, stated here so no later line enters
// them by mistake: (i) the funding bonds' last payment
// of October 3, 2010 belongs to the Dawes and Young
// loans' deferred-interest account — it is E1-18's stage,
// at E8-C2 below — and no source read extends it to the
// Article 7(1) municipal class; (ii) the statement in
// the later litigation record that Germany finished
// paying the holders who settled under the Agreement on
// October 3, 2010 is a statement about the
// deferred-interest account's close and that case's own
// classes, and is not a maturity, redemption, or
// settlement of this record; (iii) the litigation
// record's municipal-class instruments and their courses
// through this era are different issuers' instruments,
// and nothing in their courses is a stage of this
// record. A stage the record does not carry is not
// entered, and the gap is stated plainly: this record
// has no Era 8 stage.

// E8-C2 — E1-18, the Young Loan: the two stages of this
// era are appended to the 'young-loan' record's stages by
// the parent build, after its Era 7 stages — the funding
// bonds' annual instalments of October 3, 2009 and
// October 3, 2010, the second of them the LAST PAYMENT of
// the deferred-interest tail. The stages are interimMark,
// at valueAfterCents 425000 — the holding's standing
// value, unchanged at its carried mark — and feeCents 0.
//
// THE DISTINCTION, STATED ENTIRE, as the research states
// it: no event of 2009–2019 is this record's settlement,
// and none is entered as one — not even the last payment
// of October 3, 2010. What lands inside this era is the
// tail's own closing course: the last two annual payments
// of deferred interest on the twenty-year funding bonds
// issued by the reunified Federal Republic on October 3,
// 1990 for the deferred sum of some 239.4 million marks,
// the payments running in annual instalments across the
// twenty years — eleven standing made or falling due
// before Era 7 opened (1990–1999), nine inside Era 7
// (2000–2008), and the last two inside this era, the
// twentieth and last on October 3, 2010, of about
// €69.9 million on the Federal Republic's published
// record, stated as the schedule's closing figure and
// not as any instalment's amount on the firm's line. With
// that payment the funding bonds' course stands complete
// and the deferred-interest tail's payments stand
// finished, in fact, entire — and the record is expressly
// NOT CLOSED in this era: Decisions 112 and 113 reserved
// the tail to Era 9's book, the record is expressly not
// closed before that book's own era, not even at its last
// payment, and its closing stands reserved to Era 9's
// book, in that book's own era, on that line's ruling.
// The record carries into Era 9's book under Ruling R-3
// as what it is, in the words every book since Era 2 has
// carried for it: CARRIED, NOT CLOSED.
//
// U-4 READING (stated prominently, as the catalog's U-4
// and the U-10 precedent require): the instalments' cash
// amounts on the firm's line are UNVERIFIED in the
// research — the 239.4 million marks is the whole
// deferred account's figure across the Dawes and Young
// loans together, and no source read states the Young
// dollar tranche's share of it, the funding bonds'
// per-bond terms for that tranche, or the firm's line's
// amount at either instalment, and no figure is borrowed
// from the aggregate or divided out of it. The stages
// therefore land valueAfterCents 425000 and feeCents 0:
// NO cash is booked on the firm's line at either stage.
// If a later ruling takes an amount from the dollar
// tranche's funding-bond terms, it lands as these
// stages' feeCents and nowhere else; until then the
// figure stands at zero and the gap stands named here,
// never silently filled.
// ------------------------------------------------------------
// Part II — the carried records' standings in this era
// (ERA9-VENTURE-CATALOG section 5; Ruling R-3; Decision
// 77's one data model). These are the last carried
// entries the series will make: no record carries out of
// this book, because no book follows it.
// ------------------------------------------------------------

// E9-C1 — E1-06, the German municipal dollar loan: NO NEW
// STAGE IN THIS ERA, AND A FINAL STANDING (Decision 182,
// Dec 18, 2026). The record was read entire for
// 2020–2026 and no dated stage lands inside the span —
// this build appends NOTHING to the E1-06 record for
// Era 9. The holding stands at December 31, 2026 exactly
// as it has stood since March 31, 1963: $5,000
// committed, standing at $3,750 (valueAfterCents 375000
// on its last landed stage, March 31, 1963 — still its
// last dated stage of any kind), performing at 75
// percent of its contractual interest rate under the
// Agreement on German External Debts, its service the
// era's only stage for it — CARRIED THROUGH PERFORMING,
// NOT CLOSED, stated in the closing account as A FINAL
// STANDING, AND NOT AN UNFINISHED ONE: the loan stands
// at the century's close as it has stood since 1963, a
// hundred years old in the firm's book and older in its
// own, its extended maturity still undatable from the
// record in hand (the catalog's U-3, restated for the
// last time). No later book reads for its settlement,
// because no later book stands in the game. The three
// neighbouring facts the earlier books read and declined
// stand declined here on the same grounds, in their
// final form: the funding bonds' last payment of
// October 3, 2010 belongs to the Dawes and Young loans'
// account; the litigation record's statement about
// October 3, 2010 concerns the deferred-interest
// account's close and that case's own classes; and the
// litigation record's municipal-class instruments are
// different issuers' instruments. A stage the record
// does not carry is not entered: this record has no
// Era 9 stage, and its standing at the close is final.

// E9-C2 — E1-18, the Young Loan: THE RECORD CLOSES IN
// THIS BOOK (Decision 181, Dec 18, 2026). The closing
// stage is appended to the 'young-loan' record's stages
// by this build, after its Era 8 stages, as the record's
// last stage, standing at Era 9's book's OPENING
// standing (January 1, 2020), with the stage word
// 'Closed' — the first closing word the changeover line
// has ever carried for this record. The stage's kind
// stands as a mark, not a final outcome, on the U-10
// precedent: a final outcome would credit its value to
// the firm's cash, and the closing credits nothing. The form is the reservation's
// own letter (Decisions 112 and 113 reserved the closing
// to this book, entered as the book's act, at the
// opening standing the reservation itself fixed): no
// dated closing act stands inside 2020–2026 in any
// source read — no settlement, no final accounting, no
// trustee's closing act — and the dated form was
// therefore excluded by the record entire; the payments
// stand complete in fact since October 3, 2010, the
// tail's course run, and the record closes in the book
// the rulings reserved it to. The stage lands
// valueAfterCents 425000 and feeCents 0: NO cash is
// booked on the firm's line at the closing — the
// per-instalment and maturity cash stands UNVERIFIED
// (the catalog's U-4, on the U-10 precedent entire; this
// era's pass read for the figure expressly and found
// none, and no figure is borrowed from the 239.4
// million marks aggregate or divided out of it). The
// game's longest-carried record's last stage: a record
// entered in Era 1's catalog in 1930's standing, carried
// through nine books, whose payments ran from the Hoover
// moratorium's eve to a morning in October 2010, closes
// the century's venture book's oldest line in the
// century's last book, as the rulings always said it
// would.

/// The whole venture catalog, every era in its order: the
/// list every lookup, offer, and band reads, so an Era 4
/// holding resolves against its record exactly as an Era 1
/// or Era 2 holding does.
const List<VentureRecord> kVentureCatalog = <VentureRecord>[
  ...kEra1VentureCatalog,
  ...kEra2VentureCatalog,
  ...kEra3VentureCatalog,
  ...kEra4VentureCatalog,
  ...kEra5VentureCatalog,
  ...kEra6VentureCatalog,
  ...kEra7VentureCatalog,
  ...kEra8VentureCatalog,
  ...kEra9VentureCatalog,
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
// The desk's four ventures of E1-02 stood outside the counted
// mix while they stood as the seeded book, the research
// setting them aside (section 5): since the venture opening
// fix they stand in the 1926 band's pool and in its counted
// mix as the band's own records, dealt like any other
// offering of the band.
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
  if (year <= 1962) {
    return '1960-1962';
  }
  // Era 4's bands stand on the Era 4 catalog's own section
  // groupings (ERA4-VENTURE-CATALOG section 4): the full
  // career opens, the gunslingers and the peak and the turn,
  // the collapse of the calendar, and the revival that was
  // not and the second fall.
  if (year <= 1965) {
    return '1963-1965';
  }
  if (year <= 1968) {
    return '1966-1968';
  }
  if (year <= 1970) {
    return '1969-1970';
  }
  if (year <= 1974) {
    return '1971-1974';
  }
  // Era 5's bands stand on the Era 5 catalog's own section
  // groupings (ERA5-VENTURE-CATALOG section 6): the famine
  // and the rescues, the reopening and the new wrecks, the
  // bull market, the shelf, and the breakup, and the
  // takeover decade's paper and the last year.
  if (year <= 1979) {
    return '1975-1979';
  }
  if (year <= 1982) {
    return '1980-1982';
  }
  if (year <= 1984) {
    return '1983-1984';
  }
  if (year <= 1987) {
    return '1985-1987';
  }
  // Era 6's bands stand on the Era 6 catalog's own section
  // groupings (ERA6-VENTURE-CATALOG, the four bands of its
  // section 1): the peak and the fall, the reopening and
  // the leverage's new houses, the internet's arrival, and
  // the rescue and the boom at full career.
  if (year <= 1990) {
    return '1988-1990';
  }
  if (year <= 1994) {
    return '1991-1994';
  }
  if (year <= 1997) {
    return '1995-1997';
  }
  if (year <= 1999) {
    return '1998-1999';
  }
  // Era 7's bands stand on the Era 7 catalog's own section
  // groupings (ERA7-VENTURE-CATALOG, the four bands of its
  // head note): the peak, the fall, and the frauds; the
  // reopening at arguable prices; the second peak, buyouts
  // and housing credit together; and the crisis.
  if (year <= 2002) {
    return '2000-2002';
  }
  if (year <= 2005) {
    return '2003-2005';
  }
  if (year <= 2007) {
    return '2006-2007';
  }
  if (year <= 2008) {
    return '2008';
  }
  // Era 8's bands stand on the Era 8 catalog's own section
  // groupings (ERA8-VENTURE-CATALOG section 4): the low,
  // the silence, and the slow reopening; the middle years
  // at the calm's measure; and the late calm, the unicorn
  // calendar, and the floor.
  if (year <= 2012) {
    return '2009-2012';
  }
  if (year <= 2016) {
    return '2013-2016';
  }
  if (year <= 2019) {
    return '2017-2019';
  }
  // Era 9's bands stand on the Era 9 catalog's own section
  // groupings (ERA9-VENTURE-CATALOG section 4): the fall,
  // the silence, and the flood; the shut window, the bills,
  // and the reopening; and the machine years and the close.
  if (year <= 2021) {
    return '2020-2021';
  }
  if (year <= 2023) {
    return '2022-2024';
  }
  return '2024-2026';
}

/// One era band's offer records, in the catalog's order: the
/// pool the band's outcomes are dealt among. Every offering
/// of the band stands in its pool: the four of E1-02 have
/// stood in the 1926 pool since the venture opening fix,
/// when they stopped standing aside as the seeded book.
List<VentureRecord> ventureEraBand(String bandKey) {
  return <VentureRecord>[
    for (final VentureRecord record in kVentureCatalog)
      if (record.allottedCents > 0 &&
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
  // The house's own offering stands in every mode: its
  // figures are computed from the run's own house at its
  // taking, and its one post-closing stage carries no
  // value movement for a deal to deal (the own-offering
  // section above).
  if (record.id == kOwnOfferingRecordID) {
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
