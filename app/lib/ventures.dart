// Stocks Dynasty — the Venture Desk: the working surface of
// Decisions 49 to 77, drawn in Mockup 23 at its sixth
// composition and approved there — the firm's syndicate
// participations, offered as dated circulars, taken or passed
// at a fixed ticket, and settled in stages on the record's
// own dates.
//
// The desk's law, briefly. An offering arrives as a circular
// on its date and stands open until its closing (Decision
// 73: real dates only, and a step that jumps past a closing
// finds the offer lapsed, as a house that slept through the
// books finds them shut). The circular states the allotted
// participation and the role it confers, and the player's
// decision is take it or pass (Decision 75) — the plaque
// reads Accept Participation, the settled syndicate wording.
// Taking it pledges the allotted sum from firm capital; the
// money itself is called at the closing, and each stage then
// lands on its real date as the turns cross it (Decision
// 76): the fees at the closing, the marks between, and the
// final outcome at the end. A holding with no stage landed
// stands as Not Yet Closed, its awaited stage named beside
// it. What the record does not decide, the desk does not
// invent (Decision 50): the circular speaks in its own day's
// feelings (Decision 52), the citation stands under it
// (Decision 56), and nothing on the page telegraphs an
// outcome. On Hardcore the outcomes themselves are dealt
// again from the run's seed (Decision 51) — the calendar,
// the fees, and the page stand exactly as they stand in
// every mode; only the values the landings carry are the
// run's own, and the memoranda state them as they land.
//
// The purses stay apart through all of it (Decisions 49 and
// 98): a venture is carried on the capital of the firm alone,
// its money moves through the firm's cash by the portfolio's
// standing mutation points, and no client purse is read or
// touched here — the footer's settled words state the law on
// the page itself. The desk and the firm book's Venture
// Ledger are one data model in two views (Decision 77): the
// holdings table below is the ledger's own table, drawn from
// the same book the ledger screen reads.
//
// The help stands in the two layers of the standing rule:
// the brief glosses on the page — what the role means, what
// the stages mean — and the encyclopedia behind the four
// dotted terms, its summary card on hover or focus and the
// full article one tap past it.

import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:stocks_dynasty_engine/stocks_dynasty_engine.dart';

import 'advance.dart';
import 'brand.dart';
import 'encyclopedia.dart';
import 'founding.dart' show formatCents, kEraDeepRust, kEraGreen;
import 'links.dart';
import 'saves.dart';
import 'trading.dart' show formatFullDate;
import 'tray_state.dart';
import 'variation.dart';
import 'venture_catalog.dart';
import 'venture_state.dart';

/// The outcome of an attempt to take a participation.
enum VentureAcceptOutcome {
  /// The firm stands behind the venture: the holding stands
  /// on the book at its committed amount, its money to be
  /// called at the closing.
  accepted,

  /// The firm's cash cannot carry the allotted participation:
  /// nothing is pledged, and the refusal is stated in words.
  insufficientCapital,
}

/// Takes one record's participation for the firm (Decision
/// 75): the holding stands on the book at the record's
/// allotted sum, Not Yet Closed, its money still in the
/// firm's cash until the closing calls it. Refused, in the
/// outcome, where the firm's cash cannot carry the allotment
/// — the desk states the refusal in words and shows no other
/// road, as the fixture buying refuses.
VentureAcceptOutcome acceptVenture({
  required GameEngine engine,
  required VentureBookState book,
  required VentureRecord record,
  required GameDate today,
}) {
  if (engine.firmPortfolio.cashCents < record.allottedCents) {
    return VentureAcceptOutcome.insufficientCapital;
  }
  book.holdings.add(
    VentureHolding(
      recordID: record.id,
      committedCents: record.allottedCents,
      paidCents: 0,
      valueCents: record.allottedCents,
      stagesLanded: 0,
      acceptedOn: today,
    ),
  );
  return VentureAcceptOutcome.accepted;
}

/// Passes on one record's offering: the offer is passed for
/// good, as a syndicate's books do not reopen for a house
/// that declined.
void passVenture({
  required VentureBookState book,
  required VentureRecord record,
}) {
  if (!book.passedOfferIDs.contains(record.id)) {
    book.passedOfferIDs.add(record.id);
  }
}

/// Seats the house's own public offering on its venture
/// book (Decision 126; the staged build, Dec 16, 2026): the
/// record is synthesized from the taking and seated in the
/// catalog's seat, and the holding stands on the book at
/// the whole proceeds — committed, and paid in full from
/// the first morning, the subscription being the public's
/// pledge rather than the firm's, so no closing call ever
/// stands against the firm's cash on this holding. Its
/// stages then land through [reconcileVentures] as their
/// mornings come: the closing credits the primary proceeds
/// into the firm's cash, and the listing marks the sold
/// stake at its offering value, where it stands open.
///
/// Nothing is seated where the offering raised nothing —
/// the form stands taken and no sum stands to stage — and
/// nothing is seated twice: a book already carrying the
/// holding (every book saved since the staged build) takes
/// only the record's reseating. A firm whose offering
/// settled whole at its taking under the form built before
/// this one seats with [settledAtTaking]: every stage
/// counted landed behind the seating, so its book states
/// the offering as it stands — the primary proceeds in its
/// settled-in-cash, the stake at its offering value — and
/// no figure moves a second time.
void seatOwnOfferingOnBook({
  required VentureBookState book,
  required String firmName,
  required GameDate takenOn,
  required int proceedsCents,
  required int primaryCents,
  bool settledAtTaking = false,
}) {
  final VentureRecord record = ownOfferingRecord(
    firmName: firmName,
    takenOn: takenOn,
    proceedsCents: proceedsCents,
    primaryCents: primaryCents,
  );
  seatOwnOfferingRecord(record);
  if (proceedsCents <= 0 || book.holdsRecord(record.id)) {
    return;
  }
  book.holdings.add(
    VentureHolding(
      recordID: record.id,
      committedCents: proceedsCents,
      paidCents: proceedsCents,
      valueCents: proceedsCents,
      stagesLanded: settledAtTaking ? record.stages.length : 0,
      acceptedOn: takenOn,
    ),
  );
}

/// The offerings standing open to the firm on [today]: the
/// catalog's records whose circular has arrived and whose
/// closing has not passed, that the firm neither holds nor
/// has passed — in the catalog's own order, which is the
/// era's order. The four of E1-02 stand here on their own
/// dates since the venture opening fix: the firm opens
/// holding nothing, and every venture it ever holds comes
/// through this door.
List<VentureRecord> standingVentureOffers({
  required VentureBookState book,
  required GameDate today,
}) {
  return <VentureRecord>[
    for (final VentureRecord record in kVentureCatalog)
      if (record.allottedCents > 0 &&
          record.offerDate <= today &&
          today <= record.closingDate &&
          !book.holdsRecord(record.id) &&
          !book.passedRecord(record.id))
        record,
  ];
}

/// Brings one firm's venture book forward to [today]: the
/// closings call their commitments and the stages land, each
/// on the record's own date, in the turn observer's chain
/// after the circle and ahead of the era record (the founding
/// and restore wiring, lib/founding.dart and lib/firms.dart).
///
/// The closing call pays the commitment out of firm cash up
/// to what stands there; a remainder stands owing on the
/// holding, stated on the desk, and is paid at later mornings
/// as the cash stands — the household owing's own discipline,
/// and no borrowing is invented for a venture's sake. The
/// fees credit at their stage; a mark resets the holding's
/// standing value; the final outcome pays the holding's last
/// value into firm cash and settles it. Each landing lays its
/// house memorandum where the tray and the banks stand — a
/// load that failed leaves the memorandum unmade and the
/// landing itself untouched, the fixture buying's precedent.
/// Nothing lands before its date, and nothing lands twice:
/// the stages are counted on the holding as they land.
///
/// The stages a holding lands are its record's effective
/// stages (Decision 51): the record's own on Classroom and
/// Standard, and on Hardcore the same calendar carrying the
/// outcome path the run's seed dealt it — so the values, the
/// memoranda, and the ledger's standings all speak of the one
/// outcome the run dealt, and the run's world stays consistent
/// with itself. The deal is a pure function of the seed, read
/// fresh at every reconciliation, so nothing is kept for it
/// and a restored run deals exactly as the run left it.
void reconcileVentures({
  required VentureBookState book,
  required GameEngine engine,
  required GameDate today,
  MessageTrayState? tray,
  LineBanks? banks,
  required int firmSeed,
}) {
  for (final VentureHolding holding in book.holdings) {
    final VentureRecord? record = holding.record;
    if (record == null || holding.settled) {
      continue;
    }
    if (today >= record.closingDate && holding.paidCents < holding.committedCents) {
      final int cash = engine.firmPortfolio.cashCents;
      if (cash > 0) {
        final int owing = holding.unpaidCents;
        final int payment = owing < cash ? owing : cash;
        engine.firmPortfolio.debitCash(payment);
        holding.paidCents += payment;
      }
    }
    final List<VentureStage> stages = effectiveVentureStages(
      record,
      difficulty: engine.config.difficulty,
      firmSeed: firmSeed,
    );
    while (!holding.settled && holding.stagesLanded < stages.length) {
      final VentureStage stage = stages[holding.stagesLanded];
      if (stage.date > today) {
        break;
      }
      // An election stage (Decision 113) does not land of
      // itself: it stands at the desk until the player
      // decides, and the reconciliation leaves it standing
      // — the stages behind it wait with it, in the
      // record's order.
      final bool? electionChoice =
          holding.electionChoices[holding.stagesLanded];
      if (stage.election != null && electionChoice == null) {
        break;
      }
      final int stageIndex = holding.stagesLanded;
      // The branch the landing runs on: an election stage
      // decided takes its value and its statement from the
      // branch chosen — the taken value and the taken
      // statement, or the stage's own mark and note where
      // the player held out.
      final int landingValue = electionChoice == true
          ? stage.election!.takenValueCents
          : stage.valueAfterCents;
      switch (stage.kind) {
        case VentureStageKind.feesAtClosing:
          if (stage.feeCents > 0) {
            engine.firmPortfolio.creditCash(stage.feeCents);
          }
        case VentureStageKind.interimMark:
          holding.valueCents = landingValue;
        case VentureStageKind.finalOutcome:
          engine.firmPortfolio.creditCash(landingValue);
          holding.valueCents = landingValue;
          holding.settled = true;
      }
      holding.stagesLanded += 1;
      if (tray != null && banks != null) {
        addHouseMemorandum(
          tray: tray,
          banks: banks,
          firmSeed: firmSeed,
          id: 'memo-venture-${record.id}-$stageIndex',
          date: today,
          subject: _stageMemorandumSubject(stage.kind, record),
          fact: _stageMemorandumFact(
            stage,
            record,
            holding,
            electionChoice: electionChoice,
          ),
        );
      }
    }
  }
}

/// Decides the election standing on one holding (Decision
/// 113): the choice is recorded on the holding, and the
/// stage lands at once on the branch chosen, by the same
/// reconciliation that lands every stage — the memorandum
/// laid, the value set, the count advanced. Returns false
/// where no election stands undecided on the holding.
bool decideVentureElection({
  required VentureBookState book,
  required GameEngine engine,
  required VentureHolding holding,
  required bool taken,
  required GameDate today,
  MessageTrayState? tray,
  LineBanks? banks,
  required int firmSeed,
}) {
  if (holding.pendingElection == null) {
    return false;
  }
  holding.electionChoices[holding.stagesLanded] = taken;
  reconcileVentures(
    book: book,
    engine: engine,
    today: today,
    tray: tray,
    banks: banks,
    firmSeed: firmSeed,
  );
  return true;
}

String _stageMemorandumSubject(VentureStageKind kind, VentureRecord record) {
  // The house's own offering states its own landings
  // (Decision 126): its closing is the offering's, not a
  // syndicate's fees, and its mark is the house's own
  // shares standing traded.
  if (record.id == kOwnOfferingRecordID) {
    switch (kind) {
      case VentureStageKind.feesAtClosing:
        return 'The House\u2019s Own Offering Has Closed';
      case VentureStageKind.interimMark:
        return 'The House\u2019s Shares Stand Traded';
      case VentureStageKind.finalOutcome:
        return 'A Venture Settled';
    }
  }
  switch (kind) {
    case VentureStageKind.feesAtClosing:
      return 'Fees Settled at a Closing';
    case VentureStageKind.interimMark:
      return 'A Venture Marked Again';
    case VentureStageKind.finalOutcome:
      return 'A Venture Settled';
  }
}

String _stageMemorandumFact(
  VentureStage stage,
  VentureRecord record,
  VentureHolding holding, {
  bool? electionChoice,
}) {
  // The house's own offering states its own landings
  // (Decision 126): at its closing, the primary part of
  // what it raised stands as new capital in the firm and
  // the rest went to the selling owners; at its listing,
  // the public mark on the house's own shares.
  if (record.id == kOwnOfferingRecordID) {
    switch (stage.kind) {
      case VentureStageKind.feesAtClosing:
        return 'The offering of the house\u2019s own shares '
            'has closed. Of the '
            '${formatCents(holding.committedCents)} it '
            'raised, ${formatCents(stage.feeCents)} stands '
            'as new capital in the firm, and the rest went '
            'to the selling owners.';
      case VentureStageKind.interimMark:
        return 'The house\u2019s own shares stand traded on '
            'the Exchange, and the public mark stands at '
            '${formatCents(stage.valueAfterCents)}.';
      case VentureStageKind.finalOutcome:
        break;
    }
  }
  // An election landing states its branch (Decision 113):
  // the taken statement where the player took the offer,
  // the holdout statement where the player held out — the
  // stage's own words for each, in the memorandum's form.
  if (stage.election != null && electionChoice != null) {
    return electionChoice
        ? stage.election!.takenNote
        : stage.note;
  }
  switch (stage.kind) {
    case VentureStageKind.feesAtClosing:
      final String paidStanding = holding.paidCents >= holding.committedCents
          ? 'The commitment of ${formatCents(holding.committedCents)} '
              'stands paid in full.'
          : 'Of the commitment of '
              '${formatCents(holding.committedCents)}, '
              '${formatCents(holding.unpaidCents)} stands owing and '
              'will be paid as the cash stands.';
      return 'The ${record.name} venture has closed, and its fees of '
          '${formatCents(stage.feeCents)} stand in the firm cash. '
          '$paidStanding';
    case VentureStageKind.interimMark:
      return 'The ${record.name} venture stands marked at '
          '${formatCents(stage.valueAfterCents)}.';
    case VentureStageKind.finalOutcome:
      return 'The ${record.name} venture has reached its final '
          'outcome, and its last value of '
          '${formatCents(stage.valueAfterCents)} stands in the firm '
          'cash.';
  }
}

/// The short month names of the ledger's Next Stage column,
/// as the approved drawing carries them.
const List<String> _kShortMonths = <String>[
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

const List<String> _kFullMonths = <String>[
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
];

/// The Next Stage column's words for one holding: the awaited
/// stage and its month where one stands in the era, Settled
/// where the final outcome has landed, and Carried into Era 2
/// where the record's stages have all landed and the holding
/// stands open at the era's end (Ruling R-3).
String ventureNextStageLabel(VentureHolding holding) {
  if (holding.settled) {
    return 'Settled';
  }
  final VentureStage? next = holding.nextStage;
  if (next == null) {
    return 'Carried into Era 2';
  }
  if (holding.pendingElection != null) {
    return 'An Election Stands · '
        '${_kShortMonths[next.date.month - 1]} ${next.date.year}';
  }
  return '${next.kind.label} · '
      '${_kShortMonths[next.date.month - 1]} ${next.date.year}';
}

/// The Venture Desk page, in the form of Mockup 23 as
/// approved: the Firm Capital plaque over the two panels —
/// the Current Offers with their dated circulars at the left,
/// the Venture Holdings ledger at the right — the stage gloss
/// and the ledger's standing line beneath the table, and the
/// footer's settled words at the foot of the page. The page
/// carries the shared Advance control (Decision 82), so a
/// step taken here reconciles the book exactly as a step
/// taken anywhere does.
class VentureDeskPage extends StatefulWidget {
  const VentureDeskPage({super.key, required this.session});

  final FirmSession session;

  @override
  State<VentureDeskPage> createState() => _VentureDeskPageState();
}

class _VentureDeskPageState extends State<VentureDeskPage> {
  FirmSession get _session => widget.session;
  GameEngine get _engine => _session.engine;
  GameDate get _today => _engine.clock.currentDate;

  /// The last taking's or passing's outcome, stated on the
  /// page in plain words until the next one.
  String? _notice;

  /// The line banks, for the memorandum an election's
  /// landing lays: a load that fails leaves the memorandum
  /// unmade and the landing itself untouched.
  LineBanks? _banks;

  @override
  void initState() {
    super.initState();
    loadLineBanks().then(
      (LineBanks banks) {
        if (mounted) {
          setState(() {
            _banks = banks;
          });
        }
      },
      onError: (Object _) {},
    );
  }

  /// Decides the election standing on one holding
  /// (Decision 113): the stage lands on the branch chosen,
  /// and the page states the landing in plain words.
  void _decideElection(VentureHolding holding, bool taken) {
    final VentureBookState? book = _session.ventures;
    if (book == null) {
      return;
    }
    final VentureRecord? record = holding.record;
    final bool decided = decideVentureElection(
      book: book,
      engine: _engine,
      holding: holding,
      taken: taken,
      today: _today,
      tray: _session.messageTray,
      banks: _banks,
      firmSeed: _engine.config.seed,
    );
    if (decided && record != null) {
      _notice = taken
          ? 'The firm takes the offer on the ${record.name} '
              'venture: the holding stands at '
              '${formatCents(holding.valueCents)} on the new '
              'terms.'
          : 'The firm holds out on the ${record.name} '
              'venture: the claim stands at '
              '${formatCents(holding.valueCents)}, the '
              'election\u2019s window passed.';
      unawaited(_session.saveNow());
    }
    if (mounted) {
      setState(() {});
    }
  }

  void _accept(VentureRecord record) {
    final VentureBookState? book = _session.ventures;
    if (book == null) {
      return;
    }
    final VentureAcceptOutcome outcome = acceptVenture(
      engine: _engine,
      book: book,
      record: record,
      today: _today,
    );
    switch (outcome) {
      case VentureAcceptOutcome.accepted:
        _notice = 'The firm stands behind the ${record.name} venture '
            'for ${formatCents(record.allottedCents)}. The commitment '
            'is called at the closing on '
            '${formatFullDate(record.closingDate)}.';
        unawaited(_session.saveNow());
      case VentureAcceptOutcome.insufficientCapital:
        _notice = 'The firm cash of '
            '${formatCents(_engine.firmPortfolio.cashCents)} cannot '
            'carry the allotted participation of '
            '${formatCents(record.allottedCents)}.';
    }
    if (mounted) {
      setState(() {});
    }
  }

  void _pass(VentureRecord record) {
    final VentureBookState? book = _session.ventures;
    if (book == null) {
      return;
    }
    passVenture(book: book, record: record);
    _notice = 'The firm passes on the ${record.name} offering.';
    unawaited(_session.saveNow());
    if (mounted) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final VentureBookState? book = _session.ventures;
    return Scaffold(
      backgroundColor: kPaperCream,
      appBar: AppBar(
        backgroundColor: kBrandNavy,
        foregroundColor: kBrassGold,
        title: Text(
          'Venture Desk',
          style: brandSerif(
            fontSize: 22,
            color: kBrassGold,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1060),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 28,
                  vertical: 32,
                ),
                child: book == null
                    ? Text(
                        'The venture book is not standing for this '
                        'firm.',
                        style: brandSerif(fontSize: 17, color: kInkBrown),
                      )
                    : _body(book),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _body(VentureBookState book) {
    final List<VentureRecord> offers = standingVentureOffers(
      book: book,
      today: _today,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Text(
                  'In-Game Date • '
                  '${_kFullMonths[_today.month - 1]} ${_today.year}',
                  style: brandSerif(
                    fontSize: 16,
                    color: kInkBrown.withValues(alpha: 0.75),
                    letterSpacing: 1.2,
                  ),
                ),
              ),
            ),
            _firmCapitalPlaque(),
          ],
        ),
        const SizedBox(height: 22),
        AdvanceControl(
          session: _session,
          paperBackLabel: 'Back to the Venture Desk',
          onChanged: () {
            if (mounted) {
              setState(() {});
            }
          },
        ),
        if (_notice != null) ...<Widget>[
          const SizedBox(height: 18),
          Semantics(
            liveRegion: true,
            child: Text(
              _notice!,
              style: brandSerif(fontSize: 16, color: kInkBrown, height: 1.5),
            ),
          ),
        ],
        const SizedBox(height: 26),
        for (final VentureHolding holding in book.holdings)
          if (holding.pendingElection != null) ...<Widget>[
            _electionCard(holding),
            const SizedBox(height: 26),
          ],
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Expanded(flex: 5, child: _offersPanel(offers)),
            const SizedBox(width: 26),
            Expanded(flex: 6, child: _holdingsPanel(book)),
          ],
        ),
        const SizedBox(height: 30),
        Text(
          'Ventures are carried on the capital of the firm alone. '
          'Client money is never used for a venture.',
          textAlign: TextAlign.center,
          style: brandSerif(
            fontSize: 14.5,
            color: kInkBrown.withValues(alpha: 0.75),
            height: 1.5,
          ).copyWith(fontStyle: FontStyle.italic),
        ),
        const SizedBox(height: 22),
        Align(
          alignment: Alignment.centerRight,
          child: DeskPlaque(
            label: 'Back to Office',
            onPressed: () {
              Navigator.of(context).pop();
            },
          ),
        ),
      ],
    );
  }

  /// The Firm Capital plaque of the drawing: the firm's cash,
  /// stated as the capital the desk may pledge — client money
  /// stands in no figure on this page.
  Widget _firmCapitalPlaque() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 10),
      decoration: BoxDecoration(
        color: kBrandNavy,
        border: Border.all(color: kBrassGold, width: 1.5),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Column(
        children: <Widget>[
          Text(
            'Firm Capital',
            style: brandSerif(
              fontSize: 12,
              color: kBrassGold,
              fontWeight: FontWeight.w600,
              letterSpacing: 2.2,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            formatCents(_engine.firmPortfolio.cashCents),
            style: brandSerif(
              fontSize: 24,
              color: kPaperCream,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionHeading(String label) {
    return Text(
      label,
      style: brandSerif(
        fontSize: 19,
        color: kBrandNavy,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.6,
      ),
    );
  }

  /// One standing election's card (Decision 113): the
  /// adjustment's terms as the desk presents them — the
  /// record's name, the election's own copy, and the two
  /// plaques of the choice. The stage does not land until
  /// the player decides, and the card stands here until
  /// then, ahead of the desk's panels.
  Widget _electionCard(VentureHolding holding) {
    final VentureRecord record = holding.record!;
    final VentureElection election = holding.pendingElection!.election!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        _sectionHeading('An Election at the Desk'),
        const SizedBox(height: 12),
        Container(
          decoration: BoxDecoration(
            color: const Color(0xFFFBF4DF),
            border: Border.all(color: kInkBrown, width: 1),
            borderRadius: BorderRadius.circular(3),
          ),
          padding: const EdgeInsets.all(3),
          child: Container(
            decoration: BoxDecoration(
              border: Border.all(color: kBrassGold, width: 1),
              borderRadius: BorderRadius.circular(2),
            ),
            padding: const EdgeInsets.symmetric(
              horizontal: 20,
              vertical: 18,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Text(
                  'An Adjustment Offered',
                  textAlign: TextAlign.center,
                  style: brandSerif(
                    fontSize: 13,
                    color: kEraDeepRust,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 2.6,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  formatFullDate(holding.pendingElection!.date),
                  textAlign: TextAlign.center,
                  style: brandSerif(fontSize: 14.5, color: kInkBrown),
                ),
                const SizedBox(height: 12),
                const Divider(color: kBrassGold, thickness: 1, height: 1),
                const SizedBox(height: 14),
                Text(
                  record.name,
                  style: brandSerif(
                    fontSize: 19,
                    color: kBrandNavy,
                    fontWeight: FontWeight.w600,
                    height: 1.25,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  record.instrumentLine,
                  style: brandSerif(
                    fontSize: 14.5,
                    color: kInkBrown.withValues(alpha: 0.75),
                    height: 1.35,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  election.offerCopy,
                  style: brandSerif(
                    fontSize: 15.5,
                    color: kInkBrown,
                    height: 1.55,
                  ),
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 12,
                  runSpacing: 8,
                  children: <Widget>[
                    DeskPlaque(
                      label: 'Take the Offer',
                      width: 260,
                      onPressed: () => _decideElection(holding, true),
                    ),
                    DeskPlaque(
                      label: 'Hold Out',
                      width: 260,
                      onPressed: () => _decideElection(holding, false),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _offersPanel(List<VentureRecord> offers) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        _sectionHeading('Current Offers'),
        const SizedBox(height: 12),
        if (offers.isEmpty)
          Text(
            'No offering stands open to the firm today. Circulars '
            'arrive as the houses bring their issues to market, and '
            'each stands open until its closing.',
            style: brandSerif(fontSize: 16, color: kInkBrown, height: 1.5),
          )
        else
          for (final VentureRecord record in offers) ...<Widget>[
            _circularCard(record),
            const SizedBox(height: 18),
          ],
      ],
    );
  }

  /// One offering's circular, as the drawing carries it: the
  /// New Issue Offering head and the circular's date, the name
  /// and the instrument, the era's own copy, the ruled terms
  /// with their two dotted terms, the role gloss, the two
  /// plaques, and the citation standing under the card.
  Widget _circularCard(VentureRecord record) {
    final bool canCarry =
        _engine.firmPortfolio.cashCents >= record.allottedCents;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Container(
          decoration: BoxDecoration(
            color: const Color(0xFFFBF4DF),
            border: Border.all(color: kInkBrown, width: 1),
            borderRadius: BorderRadius.circular(3),
          ),
          padding: const EdgeInsets.all(3),
          child: Container(
            decoration: BoxDecoration(
              border: Border.all(color: kBrassGold, width: 1),
              borderRadius: BorderRadius.circular(2),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Text(
                  'New Issue Offering',
                  textAlign: TextAlign.center,
                  style: brandSerif(
                    fontSize: 13,
                    color: kEraDeepRust,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 2.6,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  formatFullDate(record.offerDate),
                  textAlign: TextAlign.center,
                  style: brandSerif(fontSize: 14.5, color: kInkBrown),
                ),
                const SizedBox(height: 12),
                const Divider(color: kBrassGold, thickness: 1, height: 1),
                const SizedBox(height: 14),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    // The seal is dressing, not content: the
                    // name beside it carries the meaning, and
                    // the mark stands outside the semantics.
                    ExcludeSemantics(
                      child: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: kBrassGold,
                            width: 1.5,
                          ),
                        ),
                        child: Center(
                          child: Text(
                            '✶',
                            style: brandSerif(
                              fontSize: 18,
                              color: kBrassGold,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            record.name,
                            style: brandSerif(
                              fontSize: 19,
                              color: kBrandNavy,
                              fontWeight: FontWeight.w600,
                              height: 1.25,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            record.instrumentLine,
                            style: brandSerif(
                              fontSize: 14.5,
                              color: kInkBrown.withValues(alpha: 0.75),
                              height: 1.35,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  record.offerCopy,
                  style: brandSerif(
                    fontSize: 15.5,
                    color: kInkBrown,
                    height: 1.55,
                  ),
                ),
                const SizedBox(height: 14),
                _termRow(
                  label: EncyclopediaLink(
                    term: 'Allotted Participation',
                    date: _today,
                    fontSize: 15,
                  ),
                  value: formatCents(record.allottedCents),
                ),
                _termRow(
                  label: Text(
                    'Role Conferred',
                    style: brandSerif(fontSize: 15, color: kInkBrown),
                  ),
                  valueWidget: EncyclopediaLink(
                    term: 'Participant',
                    date: _today,
                    fontSize: 15,
                  ),
                ),
                _termRow(
                  label: Text(
                    'Closing Date',
                    style: brandSerif(fontSize: 15, color: kInkBrown),
                  ),
                  value: formatFullDate(record.closingDate),
                  last: true,
                ),
                const SizedBox(height: 14),
                _glossHeading('What the Role Means'),
                const SizedBox(height: 4),
                _roleGloss(),
                const SizedBox(height: 16),
                if (canCarry)
                  Wrap(
                    spacing: 12,
                    runSpacing: 8,
                    children: <Widget>[
                      DeskPlaque(
                        label: 'Accept Participation',
                        fill: kEraGreen,
                        ink: kPaperCream,
                        fontSize: 15.5,
                        onPressed: () {
                          _accept(record);
                        },
                      ),
                      DeskPlaque(
                        label: 'Pass',
                        fontSize: 15.5,
                        onPressed: () {
                          _pass(record);
                        },
                      ),
                    ],
                  )
                else
                  Text(
                    'The firm cash of '
                    '${formatCents(_engine.firmPortfolio.cashCents)} '
                    'cannot carry the allotted participation of '
                    '${formatCents(record.allottedCents)}.',
                    style: brandSerif(
                      fontSize: 15,
                      color: kEraDeepRust,
                      height: 1.5,
                    ),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        CitationLink(citation: record.citation),
      ],
    );
  }

  /// One ruled line of the circular's terms: the name at the
  /// left, the figure at the right, a hairline above.
  Widget _termRow({
    required Widget label,
    String? value,
    Widget? valueWidget,
    bool last = false,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 7),
      decoration: BoxDecoration(
        border: Border(
          top: const BorderSide(color: Color(0xFF9A8A72), width: 0.75),
          bottom: last
              ? const BorderSide(color: Color(0xFF9A8A72), width: 0.75)
              : BorderSide.none,
        ),
      ),
      child: Row(
        children: <Widget>[
          Expanded(child: Align(alignment: Alignment.centerLeft, child: label)),
          valueWidget ??
              Text(
                value ?? '',
                style: brandSerif(
                  fontSize: 15,
                  color: kInkBrown,
                  fontWeight: FontWeight.w600,
                ),
              ),
        ],
      ),
    );
  }

  Widget _glossHeading(String label) {
    return Text(
      label,
      style: brandSerif(
        fontSize: 13,
        color: kBrandNavy,
        fontWeight: FontWeight.w600,
        letterSpacing: 1.6,
      ),
    );
  }

  /// The role gloss of the drawing, in its settled words,
  /// with the word syndicate carrying its dotted link into
  /// the encyclopedia.
  Widget _roleGloss() {
    final TextStyle base = brandSerif(
      fontSize: 14.5,
      color: kInkBrown.withValues(alpha: 0.85),
      height: 1.55,
    );
    return Text.rich(
      TextSpan(
        style: base,
        children: <InlineSpan>[
          const TextSpan(
            text: 'A Participant holds one allotted share in the ',
          ),
          WidgetSpan(
            alignment: PlaceholderAlignment.baseline,
            baseline: TextBaseline.alphabetic,
            child: EncyclopediaLink(
              term: 'Syndicate',
              label: 'syndicate',
              date: _today,
              fontSize: 14.5,
            ),
          ),
          const TextSpan(
            text: ' that brings this issue to market. The firm pledges '
                'the allotted sum from its own capital and shares in '
                'the result in that same proportion: the fees at '
                'closing, the marks between, and the final outcome, '
                'whether gain or loss. A participant does not manage '
                'the offering, does not set its price or its terms, '
                'and answers for no part of the issue beyond the '
                'allotment named above.',
          ),
        ],
      ),
    );
  }

  Widget _holdingsPanel(VentureBookState book) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        _sectionHeading('Venture Holdings'),
        const SizedBox(height: 12),
        if (book.holdings.isEmpty)
          Text(
            'The firm holds no ventures. A participation taken at '
            'the desk stands here from the morning it is taken.',
            style: brandSerif(fontSize: 16, color: kInkBrown, height: 1.5),
          )
        else
          _ledgerTable(book),
        const SizedBox(height: 16),
        _glossHeading('What the Stages Mean'),
        const SizedBox(height: 4),
        Text(
          'A venture settles in stages, each upon the date the record '
          'names. Fees at Closing are the underwriting fees, paid when '
          'the deal closes; once they rest in the firm book, the stage '
          'stands as Fees Settled. An Interim Mark values the holding '
          'again between the closing and the end. The Final Outcome '
          'closes the venture and settles its last value. A holding '
          'with no stage landed as yet stands as Not Yet Closed; the '
          'stage it awaits stands named in the Next Stage column.',
          style: brandSerif(
            fontSize: 14.5,
            color: kInkBrown.withValues(alpha: 0.85),
            height: 1.55,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          'Each stage lands upon the date the record names, and the '
          'Venture Ledger in the firm book carries the same holdings '
          'at their committed amounts.',
          style: brandSerif(
            fontSize: 14,
            color: kInkBrown.withValues(alpha: 0.75),
            height: 1.5,
          ).copyWith(fontStyle: FontStyle.italic),
        ),
      ],
    );
  }

  /// The holdings ledger, under the standing table rules: the
  /// same hairline on every border, vertical rules between the
  /// columns, plain one-line headers, uniform rows with the
  /// long names wrapping to two lines inside them, and the
  /// totals row under its rule. The Stage Reached header
  /// carries its dotted encyclopedia term, as drawn.
  Widget _ledgerTable(VentureBookState book) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final Widget table = SizedBox(
          width: 580,
          child: Container(
            decoration: const BoxDecoration(
              border: Border(
                top: BorderSide(color: Color(0xFF9A8A72), width: 1),
                left: BorderSide(color: Color(0xFF9A8A72), width: 1),
                right: BorderSide(color: Color(0xFF9A8A72), width: 1),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                _ledgerRow(
                  isHeader: true,
                  cells: <Widget>[
                    _ledgerHeaderCell('Venture', TextAlign.left),
                    _ledgerHeaderCell('Committed', TextAlign.right),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: EncyclopediaLink(
                        term: 'Stage Reached',
                        date: _today,
                        fontSize: 13,
                      ),
                    ),
                    _ledgerHeaderCell('Next Stage', TextAlign.left),
                    _ledgerHeaderCell('Value', TextAlign.right),
                  ],
                ),
                for (final VentureHolding holding in book.holdings)
                  _holdingRow(holding),
                _ledgerRow(
                  isHeader: false,
                  totals: true,
                  cells: <Widget>[
                    _ledgerTextCell('Totals', TextAlign.left, strong: true),
                    _ledgerTextCell(
                      formatCents(book.totalCommittedCents),
                      TextAlign.right,
                      strong: true,
                    ),
                    const SizedBox.shrink(),
                    const SizedBox.shrink(),
                    _ledgerTextCell(
                      formatCents(book.totalValueCents),
                      TextAlign.right,
                      strong: true,
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
        if (constraints.maxWidth >= 580) {
          return table;
        }
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: table,
        );
      },
    );
  }

  static const List<int> _ledgerFlexes = <int>[4, 2, 3, 3, 2];

  Widget _ledgerRow({
    required bool isHeader,
    required List<Widget> cells,
    bool totals = false,
  }) {
    return Container(
      decoration: BoxDecoration(
        border: Border(
          bottom: const BorderSide(color: Color(0xFF9A8A72), width: 1),
          top: totals
              ? const BorderSide(color: Color(0xFF9A8A72), width: 1)
              : BorderSide.none,
        ),
      ),
      child: Row(
        children: <Widget>[
          for (int i = 0; i < cells.length; i++)
            Expanded(
              flex: _ledgerFlexes[i],
              child: Container(
                height: isHeader ? 42 : 56,
                padding: const EdgeInsets.symmetric(horizontal: 10),
                decoration: BoxDecoration(
                  border: i < cells.length - 1
                      ? const Border(
                          right: BorderSide(
                            color: Color(0xFF9A8A72),
                            width: 1,
                          ),
                        )
                      : null,
                ),
                child: cells[i],
              ),
            ),
        ],
      ),
    );
  }

  Widget _ledgerHeaderCell(String label, TextAlign align) {
    return Align(
      alignment: align == TextAlign.left
          ? Alignment.centerLeft
          : Alignment.centerRight,
      child: Text(
        label,
        maxLines: 1,
        softWrap: false,
        style: brandSerif(
          fontSize: 13,
          color: kInkBrown.withValues(alpha: 0.75),
          fontWeight: FontWeight.w600,
          letterSpacing: 1.5,
        ),
      ),
    );
  }

  Widget _ledgerTextCell(String text, TextAlign align, {bool strong = false}) {
    return Align(
      alignment: align == TextAlign.left
          ? Alignment.centerLeft
          : Alignment.centerRight,
      child: Text(
        text,
        maxLines: 1,
        softWrap: false,
        style: brandSerif(
          fontSize: 14.5,
          color: kInkBrown,
          fontWeight: strong ? FontWeight.w600 : FontWeight.w400,
        ),
      ),
    );
  }

  /// One holding's row: its name wrapped to two lines inside
  /// the uniform row, its committed sum, the stage it has
  /// reached, the stage it awaits, and its standing value —
  /// with the commitment owing stated on the line where a
  /// closing has come and could not be paid in full. A
  /// commitment whose closing still stands ahead is not
  /// owing: it is simply not yet called, as the drawing's
  /// Caribbean Sugar Bonds stand.
  Widget _holdingRow(VentureHolding holding) {
    final VentureRecord? record = holding.record;
    final String name = record?.name ?? holding.recordID;
    final bool owingStands = record != null &&
        _today >= record.closingDate &&
        holding.unpaidCents > 0 &&
        !holding.settled;
    return _ledgerRow(
      isHeader: false,
      cells: <Widget>[
        Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              name,
              maxLines: owingStands ? 1 : 2,
              style: brandSerif(
                fontSize: 14.5,
                color: kInkBrown,
                height: 1.3,
              ),
            ),
            if (owingStands)
              Text(
                '${formatCents(holding.unpaidCents)} owing',
                style: brandSerif(fontSize: 12, color: kEraDeepRust),
              ),
          ],
        ),
        _ledgerTextCell(
          formatCents(holding.committedCents),
          TextAlign.right,
        ),
        _ledgerTextCell(holding.stageReachedLabel, TextAlign.left),
        _ledgerTextCell(ventureNextStageLabel(holding), TextAlign.left),
        _ledgerTextCell(formatCents(holding.valueCents), TextAlign.right),
      ],
    );
  }
}
