// Stocks Dynasty — the New Issues Desk: the working surface
// of the 0.15.x line (Decisions 231 to 240), drawn in Mockup
// 50 — the era's offerings of new shares, announced ahead of
// their mornings on the era's own calendar, taken as
// allotments at the offering price on the offering morning,
// and held to the second morning, when the name joins the
// board.
//
// The desk's law, briefly. The offering record stands in the
// pack (the engine's offering.dart): its two mornings, its
// price, its allotment terms, its population kind, its
// announcement lead, and its date standing are data the
// research settled, and the machinery reads them and invents
// nothing — no era's lead stands hardcoded here, no sizing
// transition stands switched here, and no offering stands in
// this file at all. An offering stands visible from the
// morning its own lead earns it (Decision 237), open on its
// offering morning alone — a step that jumps past the
// morning finds it lapsed, on Decision 73's discipline — and
// the taking is the fixed ticket whole or, where the record
// states the offer-range form, a size named inside the range
// (Decisions 231 and 235). The money moves at the taking,
// out of the purse that takes: the firm's cash in the firm
// name, a client's own cash in the client's own name, and
// the wall of Decision 98 stands entire between them in both
// directions (Decision 236). A roster taking seats as a
// position on the first-trading morning; an off-roster
// taking resolves in stages on its record's dates and is
// never a held position (Decision 232); a taking in an
// offering that never completes settles with its money
// returned entire on the withdrawal morning, and no loss
// stands booked on the subscription (Decision 238).
//
// The desk is the first seat of the line (Decision 239): the
// offering stands here to be met, examined, and taken, and
// it stands again on the arriving name's company screen —
// the order ticket on the Trading Floor (lib/trading.dart) —
// over this same book and the pack's same records, on the
// Venture Desk and Venture Ledger precedent of Decision 77.
//
// The venture desk's underwritings stand apart (Decision
// 232's recorded consequence, reconciled): a venture record
// is the firm standing inside a syndicate for fees and a
// participation outcome, carried in the venture catalog's own
// data and settled by the venture book; an offering record
// is an era offering carried in the pack, met at this desk,
// whose taking delivers shares or a staged resolution under
// the line's own book. The two populations stand in two data
// stores — the venture catalog in the app layer, the offering
// records in the pack — under two books, and no offering
// stands in both places: the catalog's underwriting entries
// keep their venture form and their fees entire, and the
// pack's offerings are this desk's alone.

import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:stocks_dynasty_engine/stocks_dynasty_engine.dart';

import 'advance.dart';
import 'brand.dart';
import 'client_state.dart';
import 'encyclopedia.dart';
import 'clients.dart' show ClientRoster, loadClientRoster;
import 'founding.dart' show formatCents;
import 'news.dart' show kWeekdayNames;
import 'offering_state.dart';
import 'saves.dart';
import 'trading.dart' show formatFullDate;
import 'tray_state.dart';
import 'variation.dart' show LineBanks;

/// The outcome of an attempt to take an allotment.
enum OfferingTakeOutcome {
  /// The taking stands: the participation stands on the
  /// book, its money moved out of the purse that took it.
  taken,

  /// The purse cannot carry the taking: nothing is taken,
  /// and the refusal is stated in words.
  insufficientFunds,

  /// The offering does not stand open on this morning: its
  /// morning is not today, or its withdrawal has landed.
  notOpen,

  /// The purse already stands behind this offering.
  alreadyTaken,

  /// The purse has passed this offering, for good.
  alreadyPassed,

  /// The size named stands outside the range the offer
  /// states (the offer-range form alone).
  outOfRange,

  /// The purse named does not stand: no client account of
  /// that name stands in the book.
  noPurse,
}

/// True where an offering's failure has landed by [today]:
/// the record states it never completes, and its withdrawal
/// morning has come. Before that morning the offering stands
/// as any other — the desk does not telegraph an outcome the
/// date has not earned.
bool offeringStandsWithdrawn(OfferingRecord offering, GameDate today) {
  return !offering.completes &&
      offering.withdrawalDate != null &&
      today >= offering.withdrawalDate!;
}

/// True where an offering stands open on [today]: its
/// offering morning, with its withdrawal not landed — an
/// offering withdrawn before its morning never opens.
bool offeringStandsOpen(OfferingRecord offering, GameDate today) {
  return offering.offeringDate == today &&
      !offeringStandsWithdrawn(offering, today);
}

/// The offerings standing announced ahead of their mornings
/// on [today], in the pack's own order: visible by the lead
/// each record carries (Decision 237), their mornings still
/// to come, and no withdrawal landed.
List<OfferingRecord> offeringsStandingAhead({
  required MarketDataPack pack,
  required GameDate today,
}) {
  return <OfferingRecord>[
    for (final OfferingRecord offering in pack.offerings)
      if (offering.standsAnnouncedOn(today) &&
          offering.offeringDate > today &&
          !offeringStandsWithdrawn(offering, today))
        offering,
  ];
}

/// The offerings standing open on [today], in the pack's own
/// order.
List<OfferingRecord> offeringsOpenToday({
  required MarketDataPack pack,
  required GameDate today,
}) {
  return <OfferingRecord>[
    for (final OfferingRecord offering in pack.offerings)
      if (offeringStandsOpen(offering, today)) offering,
  ];
}

/// The offerings whose failure has landed by [today] and
/// which stood announced: the withdrawn population of
/// Decision 238, stated once its morning has come.
List<OfferingRecord> offeringsWithdrawn({
  required MarketDataPack pack,
  required GameDate today,
}) {
  return <OfferingRecord>[
    for (final OfferingRecord offering in pack.offerings)
      if (offeringStandsWithdrawn(offering, today) &&
          offering.standsAnnouncedOn(today))
        offering,
  ];
}

/// The full date of the desk's statements, with its weekday:
/// "Wednesday, October 10, 1928".
String formatDeskDate(GameDate date) {
  final String weekday =
      kWeekdayNames[DateTime(date.year, date.month, date.day).weekday - 1];
  return '$weekday, ${formatFullDate(date)}';
}

/// Takes one offering's allotment in one purse (Decisions
/// 231, 235, and 236): on the offering morning, at the
/// offering price — the fixed ticket whole, or, where the
/// record states the offer-range form, [shares] named inside
/// the range the offer states. The money moves at the
/// taking, out of the purse named: the firm's cash where
/// [clientID] stands null, and that client's own cash, in
/// that client's own account, where it names one. Refused,
/// in the outcome, where the offering does not stand open,
/// where the purse already stands behind it or has passed
/// it, where the size stands outside the range, or where
/// the purse cannot carry the sum — the desk states each
/// refusal in words and shows no other road.
OfferingTakeOutcome takeOfferingAllotment({
  required GameEngine engine,
  required OfferingBookState book,
  required ClientBookState? clientBook,
  required OfferingRecord offering,
  required GameDate today,
  String? clientID,
  int? shares,
}) {
  if (!offeringStandsOpen(offering, today)) {
    return OfferingTakeOutcome.notOpen;
  }
  if (book.participationFor(offering.id, clientID: clientID) != null) {
    return OfferingTakeOutcome.alreadyTaken;
  }
  if (book.passedOffering(offering.id, clientID: clientID)) {
    return OfferingTakeOutcome.alreadyPassed;
  }
  final int takingShares;
  switch (offering.sizingForm) {
    case OfferingSizingForm.fixedTicket:
      takingShares = offering.allottedShares ?? 0;
    case OfferingSizingForm.offerRange:
      if (shares == null ||
          shares < (offering.rangeMinShares ?? 0) ||
          shares > (offering.rangeMaxShares ?? 0)) {
        return OfferingTakeOutcome.outOfRange;
      }
      takingShares = shares;
  }
  if (takingShares <= 0) {
    return OfferingTakeOutcome.outOfRange;
  }
  final int totalCents = takingShares * offering.offeringPriceCents;
  if (clientID == null) {
    if (engine.firmPortfolio.cashCents < totalCents) {
      return OfferingTakeOutcome.insufficientFunds;
    }
    engine.firmPortfolio.debitCash(totalCents);
  } else {
    final ClientAccountState? account = clientBook?.accountFor(clientID);
    if (account == null) {
      return OfferingTakeOutcome.noPurse;
    }
    if (account.cashCents < totalCents) {
      return OfferingTakeOutcome.insufficientFunds;
    }
    account.cashCents -= totalCents;
  }
  book.participations.add(
    OfferingParticipation(
      offeringID: offering.id,
      clientID: clientID,
      shares: takingShares,
      priceCents: offering.offeringPriceCents,
      takenOn: today,
      valueCents: totalCents,
    ),
  );
  return OfferingTakeOutcome.taken;
}

/// Passes on one offering in one purse: the offer is passed
/// for good in that purse, as a syndicate's books do not
/// reopen for a house that declined.
void passOffering({
  required OfferingBookState book,
  required OfferingRecord offering,
  String? clientID,
}) {
  final String key = OfferingBookState.passKey(offering.id, clientID);
  if (!book.passedKeys.contains(key)) {
    book.passedKeys.add(key);
  }
}

/// Brings one firm's New Issues book forward to [today]: the
/// withdrawals return their takings entire, the roster
/// takings seat as positions on their first-trading
/// mornings, and the off-roster stages land, each on the
/// record's own date, in the turn observer's chain with the
/// venture book and ahead of the era record (the founding and
/// restore wiring, lib/founding.dart and lib/firms.dart).
///
/// Every movement lands in the purse that took the
/// participation: a seating puts the shares into the firm's
/// portfolio or the client's own holdings, a fee or an
/// outcome credits the firm's cash or the client's own cash,
/// and a refund returns the taking's whole sum to the purse
/// it came from — Decision 98's wall stands entire through
/// all of it, and no movement in this reconciliation crosses
/// it in either direction. Each landing lays its house
/// memorandum where the tray and the banks stand — a load
/// that failed leaves the memorandum unmade and the landing
/// itself untouched, the fixture buying's precedent. Nothing
/// lands before its date, and nothing lands twice: the
/// standings are carried on the participation as they land.
void reconcileOfferings({
  required OfferingBookState book,
  required GameEngine engine,
  required ClientBookState? clientBook,
  required GameDate today,
  MessageTrayState? tray,
  LineBanks? banks,
  required int firmSeed,
}) {
  final MarketDataPack pack = engine.pack;
  for (final OfferingParticipation participation in book.participations) {
    final OfferingRecord? offering = pack.offering(participation.offeringID);
    if (offering == null || participation.settled || participation.refunded) {
      continue;
    }
    // The purse this participation stands in: the firm's
    // portfolio, or one client's account. A client account
    // the book no longer carries leaves its participation
    // standing as it stands — its money has nowhere honest
    // to land, and the reconciliation invents none.
    final ClientAccountState? account = participation.clientID == null
        ? null
        : clientBook?.accountFor(participation.clientID!);
    if (participation.clientID != null && account == null) {
      continue;
    }
    void creditPurse(int amountCents) {
      if (amountCents <= 0) {
        return;
      }
      if (participation.clientID == null) {
        engine.firmPortfolio.creditCash(amountCents);
      } else {
        account!.cashCents += amountCents;
      }
    }

    void layMemorandum(String id, String subject, String fact) {
      if (tray != null && banks != null) {
        addHouseMemorandum(
          tray: tray,
          banks: banks,
          firmSeed: firmSeed,
          id: id,
          date: today,
          subject: subject,
          fact: fact,
        );
      }
    }

    final String purseKey = participation.clientID ?? 'firm';
    // The withdrawal lands ahead of every other standing
    // (Decision 238): an offering that never completes
    // returns its takings entire on the withdrawal morning,
    // and a seated position is never unseated by it — a name
    // that has seated has completed, whatever a later record
    // says, and the loader's coherence stands behind that.
    if (!offering.completes &&
        !participation.seated &&
        offering.withdrawalDate != null &&
        today >= offering.withdrawalDate!) {
      creditPurse(participation.totalCents);
      participation.refunded = true;
      layMemorandum(
        'memo-offering-${offering.id}-$purseKey-refund',
        'An Offering Did Not Complete',
        'The offering of ${offering.name} did not complete: it '
            'stands ${offering.withdrawalWord?.toLowerCase() ?? 'withdrawn'} '
            'on ${formatFullDate(offering.withdrawalDate!)}. The '
            'participation of ${formatCents(participation.totalCents)} '
            'stands returned entire to '
            '${participation.clientID == null ? 'the firm cash' : 'the client account'}, '
            'and no share was ever issued.',
      );
      continue;
    }
    switch (offering.kind) {
      case OfferingKind.rosterArrival:
        // The second morning (Decision 233): the taking
        // seats as a position in the book that took it, at
        // its offering cost, and trades thereafter on the
        // standing gate.
        if (!participation.seated &&
            offering.firstTradingDate != null &&
            today >= offering.firstTradingDate!) {
          final String companyID = offering.companyID!;
          if (participation.clientID == null) {
            engine.firmPortfolio.applyPurchase(
              companyID: companyID,
              shares: participation.shares,
              totalCostCents: participation.totalCents,
            );
          } else {
            final ClientHolding? standing = account!.holdings[companyID];
            account.holdings[companyID] = ClientHolding(
              shares: (standing?.shares ?? 0) + participation.shares,
              totalCostCents:
                  (standing?.totalCostCents ?? 0) + participation.totalCents,
              urgedShares: standing?.urgedShares ?? 0,
              urgedCostCents: standing?.urgedCostCents ?? 0,
            );
          }
          participation.seated = true;
          layMemorandum(
            'memo-offering-${offering.id}-$purseKey-seated',
            'A New Name Joins the Board',
            '${offering.name} joins the board this morning. The '
                'allotment of ${participation.shares} shares taken at '
                'the offering price of '
                '${formatCents(participation.priceCents)} a share '
                'stands as a position '
                '${participation.clientID == null ? 'in the firm book' : 'in the client account'}, '
                'at its offering cost of '
                '${formatCents(participation.totalCents)}.',
          );
        }
      case OfferingKind.offRosterStaged:
        // The staged resolution (Decision 232): the fees
        // credit the purse, a mark resets the standing
        // value, and the final outcome pays the last value
        // and settles the participation. It is never a held
        // position, in either book.
        while (!participation.settled &&
            participation.stagesLanded < offering.stages.length) {
          final OfferingStage stage =
              offering.stages[participation.stagesLanded];
          if (stage.date > today) {
            break;
          }
          final int stageIndex = participation.stagesLanded;
          switch (stage.kind) {
            case OfferingStageKind.feesAtClosing:
              creditPurse(stage.feeCents);
            case OfferingStageKind.interimMark:
              participation.valueCents = stage.valueAfterCents;
            case OfferingStageKind.finalOutcome:
              creditPurse(stage.valueAfterCents);
              participation.valueCents = stage.valueAfterCents;
              participation.settled = true;
          }
          participation.stagesLanded += 1;
          layMemorandum(
            'memo-offering-${offering.id}-$purseKey-stage-$stageIndex',
            _stageMemorandumSubject(stage.kind),
            _stageMemorandumFact(
              stage,
              offering,
              participation,
            ),
          );
        }
    }
  }
}

String _stageMemorandumSubject(OfferingStageKind kind) {
  switch (kind) {
    case OfferingStageKind.feesAtClosing:
      return 'Fees Settled at a Closing';
    case OfferingStageKind.interimMark:
      return 'A Participation Marked Again';
    case OfferingStageKind.finalOutcome:
      return 'A Participation Settled';
  }
}

String _stageMemorandumFact(
  OfferingStage stage,
  OfferingRecord offering,
  OfferingParticipation participation,
) {
  final String purse = participation.clientID == null
      ? 'the firm cash'
      : 'the client account';
  switch (stage.kind) {
    case OfferingStageKind.feesAtClosing:
      return 'The ${offering.name} participation has closed, and '
          'its fees of ${formatCents(stage.feeCents)} stand in '
          '$purse.';
    case OfferingStageKind.interimMark:
      return 'The ${offering.name} participation stands marked at '
          '${formatCents(stage.valueAfterCents)}.';
    case OfferingStageKind.finalOutcome:
      return 'The ${offering.name} participation has reached its '
          'final outcome, and its last value of '
          '${formatCents(stage.valueAfterCents)} stands in $purse.';
  }
}

/// The standing words of one offering's allotment, as the
/// desk states them: the fixed ticket's participation whole,
/// or the range the offer states with the taking naming its
/// size (Decisions 75 and 235).
String offeringAllotmentLine(OfferingRecord offering) {
  switch (offering.sizingForm) {
    case OfferingSizingForm.fixedTicket:
      return 'Allotted Participation — ${offering.allottedShares} Shares · '
          '${formatCents(offering.ticketCents)} · Stated by the Offer '
          'Under the Fixed Ticket';
    case OfferingSizingForm.offerRange:
      return 'The Offer States a Range — ${offering.rangeMinShares} to '
          '${offering.rangeMaxShares} Shares at '
          '${formatCents(offering.offeringPriceCents)} a Share · The '
          'Taking Names Its Size';
  }
}

/// The offering standing of one company, stated in words for
/// the arriving name's company screen (Decision 239, the
/// second seat): the same records and the same book the desk
/// reads, stated beside the gate words on the order ticket
/// (lib/trading.dart). Null where no offering of the name
/// stands announced on [today] — the screen states nothing
/// of an offering a broker of the morning could not have
/// known was coming.
String? companyScreenOfferingLine({
  required MarketDataPack pack,
  required OfferingBookState? book,
  required Company company,
  required GameDate today,
}) {
  for (final OfferingRecord offering in pack.offeringsForCompany(company.id)) {
    if (!offering.standsAnnouncedOn(today)) {
      continue;
    }
    final String price = formatCents(offering.offeringPriceCents);
    final String bounded = offering.dateStanding ==
                OfferingDateStanding.boundedClaim &&
            offering.dateStandingWords != null
        ? ' The dates stand at the bounded tier: '
            '${offering.dateStandingWords}'
        : '';
    if (offeringStandsWithdrawn(offering, today)) {
      return 'The offering of this name did not complete: it '
          'stands ${offering.withdrawalWord?.toLowerCase() ?? 'withdrawn'} '
          'on ${formatFullDate(offering.withdrawalDate!)}, and money '
          'taken at it stands returned entire.';
    }
    if (today < offering.offeringDate) {
      return 'A new issue of this name stands announced. The '
          'offering morning is ${formatFullDate(offering.offeringDate)}, '
          'at $price a share; first trading follows on '
          '${formatFullDate(offering.firstTradingDate!)}. The New '
          'Issues Desk carries the offering.$bounded';
    }
    if (today == offering.offeringDate) {
      return 'The offering of this name stands open this morning '
          'at $price a share, at the New Issues Desk. First trading '
          'follows on ${formatFullDate(offering.firstTradingDate!)}.';
    }
    if (offering.firstTradingDate != null &&
        today < offering.firstTradingDate!) {
      final OfferingParticipation? firmTaking =
          book?.participationFor(offering.id);
      final String held = firmTaking != null && !firmTaking.refunded
          ? ' The firm holds an allotment of ${firmTaking.shares} '
              'shares taken at the offering price.'
          : '';
      return 'This name was offered on '
          '${formatFullDate(offering.offeringDate)} at $price a '
          'share.$held First trading follows on '
          '${formatFullDate(offering.firstTradingDate!)}.';
    }
    return 'This name came to market on '
        '${formatFullDate(offering.firstTradingDate!)}: offered on '
        '${formatFullDate(offering.offeringDate)} at $price a share.';
  }
  return null;
}

/// The short month names of the off-roster cards' stage
/// lines, as the venture ledger carries them.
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

/// The New Issues Desk page, in the form of Mockup 50 as
/// approved: the date line and the Firm Capital plaque over
/// the legend of standings, then the panels in the drawing's
/// order — the offering open this morning, the allotments
/// held between their two mornings, the offerings standing
/// ahead on the era's calendar, the off-roster names settling
/// in stages, and the offerings that did not complete — and
/// the footer's settled words at the foot of the page. The
/// page carries the shared Advance control (Decision 82), so
/// a step taken here reconciles the book exactly as a step
/// taken anywhere does.
class NewIssuesDeskPage extends StatefulWidget {
  const NewIssuesDeskPage({super.key, required this.session});

  final FirmSession session;

  @override
  State<NewIssuesDeskPage> createState() => _NewIssuesDeskPageState();
}

class _NewIssuesDeskPageState extends State<NewIssuesDeskPage> {
  FirmSession get _session => widget.session;
  GameEngine get _engine => _session.engine;
  MarketDataPack get _pack => _engine.pack;
  GameDate get _today => _engine.clock.currentDate;

  /// The last taking's or passing's outcome, stated on the
  /// page in plain words until the next one.
  String? _notice;

  /// The client roster, for the client rows' names: a load
  /// that fails leaves the rows stated by their standing
  /// alone, and the desk itself untouched.
  ClientRoster? _roster;

  /// The size each open offer-range card's taking stands at,
  /// by offering identifier: seated at the range's foot when
  /// the card is first read, and moved by the card's stepper
  /// within the range the offer states.
  final Map<String, int> _rangeShares = <String, int>{};

  @override
  void initState() {
    super.initState();
    loadClientRoster().then(
      (ClientRoster roster) {
        if (mounted) {
          setState(() {
            _roster = roster;
          });
        }
      },
      onError: (Object _) {},
    );
  }

  String _clientName(String clientID) {
    return _roster?.forClient(clientID)?.name ?? clientID;
  }

  void _take(OfferingRecord offering, {String? clientID}) {
    final OfferingBookState? book = _session.offerings;
    if (book == null) {
      return;
    }
    final int? shares = offering.sizingForm == OfferingSizingForm.offerRange
        ? (_rangeShares[offering.id] ?? offering.rangeMinShares)
        : null;
    final OfferingTakeOutcome outcome = takeOfferingAllotment(
      engine: _engine,
      book: book,
      clientBook: _session.clientBook,
      offering: offering,
      today: _today,
      clientID: clientID,
      shares: shares,
    );
    final OfferingParticipation? taking =
        book.participationFor(offering.id, clientID: clientID);
    switch (outcome) {
      case OfferingTakeOutcome.taken:
        final String tail = offering.kind == OfferingKind.offRosterStaged
            ? ' The participation resolves in stages on the '
                'record\u2019s dates.'
            : ' First trading follows on '
                '${formatFullDate(offering.firstTradingDate!)}.';
        _notice = clientID == null
            ? 'The firm takes the allotment in ${offering.name}: '
                '${taking!.shares} shares at '
                '${formatCents(offering.offeringPriceCents)} a share, '
                '${formatCents(taking.totalCents)} from the firm cash.'
                '$tail'
            : 'The allotment in ${offering.name} stands taken in the '
                'name of ${_clientName(clientID)}: ${taking!.shares} '
                'shares at '
                '${formatCents(offering.offeringPriceCents)} a share, '
                '${formatCents(taking.totalCents)} from the client '
                'account.$tail';
        unawaited(_session.saveNow());
      case OfferingTakeOutcome.insufficientFunds:
        _notice = clientID == null
            ? 'The firm cash of '
                '${formatCents(_engine.firmPortfolio.cashCents)} cannot '
                'carry this allotment.'
            : 'The account of ${_clientName(clientID)} cannot carry '
                'this allotment from its own cash.';
      case OfferingTakeOutcome.notOpen:
        _notice = 'The offering of ${offering.name} does not stand '
            'open this morning.';
      case OfferingTakeOutcome.alreadyTaken:
        _notice = 'The allotment in ${offering.name} already stands '
            'taken in this name.';
      case OfferingTakeOutcome.alreadyPassed:
        _notice = 'The offering of ${offering.name} stands passed in '
            'this name, for good.';
      case OfferingTakeOutcome.outOfRange:
        _notice = 'The size named stands outside the range the '
            'offer states.';
      case OfferingTakeOutcome.noPurse:
        _notice = 'No account of that name stands in the client '
            'book.';
    }
    if (mounted) {
      setState(() {});
    }
  }

  void _pass(OfferingRecord offering, {String? clientID}) {
    final OfferingBookState? book = _session.offerings;
    if (book == null) {
      return;
    }
    passOffering(book: book, offering: offering, clientID: clientID);
    _notice = clientID == null
        ? 'The firm passes on the ${offering.name} offering.'
        : 'The offering of ${offering.name} stands passed in the '
            'name of ${_clientName(clientID)}.';
    unawaited(_session.saveNow());
    if (mounted) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final OfferingBookState? book = _session.offerings;
    return Scaffold(
      backgroundColor: kPaperCream,
      appBar: AppBar(
        backgroundColor: kBrandNavy,
        foregroundColor: kBrassGold,
        title: Text(
          'The New Issues Desk',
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
                        'The New Issues book is not standing for '
                        'this firm.',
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

  Widget _body(OfferingBookState book) {
    final List<OfferingRecord> open = offeringsOpenToday(
      pack: _pack,
      today: _today,
    );
    final List<OfferingRecord> ahead = offeringsStandingAhead(
      pack: _pack,
      today: _today,
    );
    final List<OfferingRecord> withdrawn = offeringsWithdrawn(
      pack: _pack,
      today: _today,
    );
    final List<OfferingRecord> openRoster = <OfferingRecord>[
      for (final OfferingRecord offering in open)
        if (offering.kind == OfferingKind.rosterArrival) offering,
    ];
    final List<OfferingRecord> aheadRoster = <OfferingRecord>[
      for (final OfferingRecord offering in ahead)
        if (offering.kind == OfferingKind.rosterArrival) offering,
    ];
    final List<OfferingRecord> offRoster = <OfferingRecord>[
      for (final OfferingRecord offering in _pack.offerings)
        if (offering.kind == OfferingKind.offRosterStaged &&
            offering.standsAnnouncedOn(_today) &&
            !offeringStandsWithdrawn(offering, _today))
        offering,
    ];
    final List<OfferingParticipation> held = <OfferingParticipation>[
      for (final OfferingParticipation participation in book.participations)
        if (!participation.seated &&
            !participation.refunded &&
            !participation.settled &&
            _pack.offering(participation.offeringID)?.kind ==
                OfferingKind.rosterArrival)
          participation,
    ];
    final bool deskEmpty = open.isEmpty &&
        ahead.isEmpty &&
        withdrawn.isEmpty &&
        offRoster.isEmpty &&
        held.isEmpty;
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
                  'In-Game Date • ${formatDeskDate(_today)}',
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
          paperBackLabel: 'Back to the New Issues Desk',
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
        _legend(),
        const SizedBox(height: 18),
        // The first layer of the two-layer rule (Decision
        // 107), stood here by the 0.16.x audit (Decision 251):
        // the desk carried its legend and its panels, and no
        // sentence of its own saying what the desk is for.
        const InMomentHelpLine(
          'New issues stand here as the record announces them. '
          'On an offering morning the firm may take its allotted '
          'participation at the offering price, or pass; the '
          'name joins the board on its first-trading morning.',
        ),
        if (deskEmpty) ...<Widget>[
          const SizedBox(height: 26),
          Text(
            'No offering stands on the desk this morning. The '
            'era\u2019s offerings stand announced here as the record '
            'carries them, each by the lead its own morning earns.',
            style: brandSerif(fontSize: 16, color: kInkBrown, height: 1.5),
          ),
        ],
        if (openRoster.isNotEmpty) ...<Widget>[
          const SizedBox(height: 26),
          _panelPlaque('Open This Morning'),
          const SizedBox(height: 14),
          for (final OfferingRecord offering in openRoster) ...<Widget>[
            _offeringCard(offering, book: book, open: true),
            const SizedBox(height: 16),
          ],
        ],
        if (held.isNotEmpty) ...<Widget>[
          const SizedBox(height: 10),
          _panelPlaque('Held — Awaiting First Trading'),
          const SizedBox(height: 14),
          for (final OfferingParticipation participation
              in held) ...<Widget>[
            _heldCard(participation),
            const SizedBox(height: 16),
          ],
        ],
        if (aheadRoster.isNotEmpty) ...<Widget>[
          const SizedBox(height: 10),
          _panelPlaque('Standing Ahead — Announced Offerings'),
          const SizedBox(height: 14),
          for (final OfferingRecord offering in aheadRoster) ...<Widget>[
            _offeringCard(offering, book: book, open: false),
            const SizedBox(height: 16),
          ],
        ],
        if (offRoster.isNotEmpty) ...<Widget>[
          const SizedBox(height: 10),
          _panelPlaque('Off the Roster — Settled in Stages'),
          const SizedBox(height: 14),
          for (final OfferingRecord offering in offRoster) ...<Widget>[
            _offRosterCard(offering, book),
            const SizedBox(height: 16),
          ],
        ],
        if (withdrawn.isNotEmpty) ...<Widget>[
          const SizedBox(height: 10),
          _panelPlaque('Withdrawn — The Offering Did Not Complete'),
          const SizedBox(height: 14),
          for (final OfferingRecord offering in withdrawn) ...<Widget>[
            _withdrawnCard(offering, book),
            const SizedBox(height: 16),
          ],
        ],
        const SizedBox(height: 14),
        Text(
          'An allotment is taken in the name of the book that '
          'takes it, from that book\u2019s own money. Client money '
          'stands behind its wall entire, and the firm\u2019s '
          'settlements never touch it.',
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

  /// The legend of standings, as the drawing carries it: each
  /// standing's mark before its label, and the words carrying
  /// every standing entire — no state rides on the mark or
  /// on color alone.
  Widget _legend() {
    return Wrap(
      spacing: 22,
      runSpacing: 8,
      children: <Widget>[
        _legendItem(_ringMark(), 'Open — Ready to Take'),
        _legendItem(_ringMark(), 'Standing Ahead — Announced, Its Morning to Come'),
        _legendItem(_heldMark(), 'Held — Allotment Taken, Trading to Come'),
        _legendItem(_barredMark(), 'Withdrawn — Money Returned Entire'),
      ],
    );
  }

  Widget _legendItem(Widget mark, String label) {
    return Semantics(
      label: label,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          mark,
          const SizedBox(width: 8),
          Text(
            label,
            style: brandSerif(fontSize: 14.5, color: kInkBrown),
          ),
        ],
      ),
    );
  }

  Widget _ringMark() {
    return Container(
      width: 17,
      height: 17,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: kInkBrown, width: 2),
      ),
    );
  }

  Widget _heldMark() {
    return Container(
      width: 17,
      height: 17,
      decoration: const BoxDecoration(
        color: kBrassGold,
        shape: BoxShape.circle,
      ),
      child: const Center(
        child: Text(
          '\u2713',
          style: TextStyle(
            fontSize: 11,
            color: kBrandNavy,
            fontWeight: FontWeight.w700,
            height: 1,
          ),
        ),
      ),
    );
  }

  Widget _barredMark() {
    return Container(
      width: 17,
      height: 17,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: kInkBrown, width: 2),
      ),
      child: Center(
        child: Transform.rotate(
          angle: 0.7853981633974483,
          child: Container(width: 13, height: 2, color: kInkBrown),
        ),
      ),
    );
  }

  /// One panel's plaque: the navy band with its brass title,
  /// in the drawing's dress.
  Widget _panelPlaque(String label) {
    return Semantics(
      header: true,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
        decoration: BoxDecoration(
          color: kBrandNavy,
          border: Border.all(color: kBrassGold, width: 1),
          borderRadius: BorderRadius.circular(3),
        ),
        child: Text(
          label,
          style: brandSerif(
            fontSize: 16.5,
            color: kBrassGold,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.8,
          ),
        ),
      ),
    );
  }

  /// The card frame of the desk, in the venture desk's own
  /// form: the cream paper, the ink frame, and the brass rule
  /// inside it.
  Widget _cardFrame({required List<Widget> children}) {
    return Container(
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
          children: children,
        ),
      ),
    );
  }

  Widget _cardTitle(String name, String tradeLine) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Semantics(
          header: true,
          child: Text(
            name,
            style: brandSerif(
              fontSize: 20,
              color: kBrandNavy,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        const SizedBox(height: 2),
        Text(
          tradeLine,
          style: brandSerif(
            fontSize: 14.5,
            color: kInkBrown.withValues(alpha: 0.75),
          ).copyWith(fontStyle: FontStyle.italic),
        ),
      ],
    );
  }

  Widget _cardLine(String text, {bool emphasis = false}) {
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Text(
        text,
        style: brandSerif(
          fontSize: 15.5,
          color: kInkBrown,
          height: 1.45,
          fontWeight: emphasis ? FontWeight.w600 : FontWeight.w400,
        ),
      ),
    );
  }

  /// The allotment line of a card, with the covered concept
  /// standing as its dotted encyclopedia link (Decision 246:
  /// the links at Decision 64(b)'s widest, the New Issues Desk
  /// among the screens). The fixed ticket's line opens with the
  /// Allotted Participation itself, so the term leads the line
  /// as a link and the offer's figures follow it; the range
  /// form's line names no covered term and stands as a card
  /// line entire. The words are the standing line's own —
  /// offeringAllotmentLine states them, and this widget only
  /// seats the link inside them.
  Widget _allotmentLine(OfferingRecord offering) {
    if (offering.sizingForm != OfferingSizingForm.fixedTicket) {
      return _cardLine(offeringAllotmentLine(offering));
    }
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        children: <Widget>[
          EncyclopediaLink(
            term: 'Allotted Participation',
            date: _today,
            fontSize: 15.5,
          ),
          Text(
            ' — ${offering.allottedShares} Shares · '
            '${formatCents(offering.ticketCents)} · Stated by the '
            'Offer Under the Fixed Ticket',
            style: brandSerif(
              fontSize: 15.5,
              color: kInkBrown,
              height: 1.45,
            ),
          ),
        ],
      ),
    );
  }

  Widget _sourceLine(String sourceNote) {
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Text(
        sourceNote,
        style: brandSerif(
          fontSize: 13,
          color: kInkBrown.withValues(alpha: 0.75),
          height: 1.4,
        ).copyWith(fontStyle: FontStyle.italic),
      ),
    );
  }

  /// The lines every roster offering's card carries: its
  /// price, its allotment, its role where the record confers
  /// one, its two mornings apart, and its date standing
  /// where the record stands at the bounded tier.
  List<Widget> _offeringLines(OfferingRecord offering) {
    return <Widget>[
      _cardLine(
        'Offering Price — ${formatCents(offering.offeringPriceCents)} '
        'a Share',
        emphasis: true,
      ),
      _allotmentLine(offering),
      if (offering.role != null)
        _cardLine('The Role the Record Confers — ${offering.role}'),
      _cardLine(
        'Offering Morning — ${formatDeskDate(offering.offeringDate)}'
        '${offering.offeringDate == _today ? ' · This Morning' : ''}',
      ),
      if (offering.firstTradingDate != null)
        _cardLine(
          'First Trading — ${formatDeskDate(offering.firstTradingDate!)}',
        ),
      if (offering.dateStanding == OfferingDateStanding.boundedClaim &&
          offering.dateStandingWords != null)
        _cardLine(
          'The Dates Stand at the Bounded Tier — '
          '${offering.dateStandingWords}',
        ),
    ];
  }

  /// One roster offering's card: open this morning, with its
  /// book rows standing under it, or standing ahead, with its
  /// mornings stated and no act upon it yet.
  Widget _offeringCard(
    OfferingRecord offering, {
    required OfferingBookState book,
    required bool open,
  }) {
    return _cardFrame(
      children: <Widget>[
        _cardTitle(
          offering.name,
          '${offering.tradeLine} · A New Company Coming to Market',
        ),
        ..._offeringLines(offering),
        if (open) ...<Widget>[
          if (offering.sizingForm == OfferingSizingForm.offerRange)
            _rangeStepper(offering),
          const SizedBox(height: 12),
          _bookRow(offering, book: book, clientID: null),
          ..._clientRows(offering, book),
        ],
        _sourceLine(offering.sourceNote),
      ],
    );
  }

  /// The client rows of an open card: one for each key
  /// account standing open in the book, each in that
  /// client's own name (Decision 236). The pooled book takes
  /// no allotment: it holds no name a taking could stand in.
  List<Widget> _clientRows(OfferingRecord offering, OfferingBookState book) {
    final ClientBookState? clientBook = _session.clientBook;
    if (clientBook == null) {
      return const <Widget>[];
    }
    return <Widget>[
      for (final ClientAccountState account in clientBook.openAccounts)
        _bookRow(offering, book: book, clientID: account.clientID),
    ];
  }

  /// One purse's row on an open card: its name line, and its
  /// standing — the taking where one stands, the pass where
  /// one stands, or the two plaques of the act.
  Widget _bookRow(
    OfferingRecord offering, {
    required OfferingBookState book,
    required String? clientID,
  }) {
    final OfferingParticipation? taking =
        book.participationFor(offering.id, clientID: clientID);
    final bool passed = book.passedOffering(offering.id, clientID: clientID);
    final String nameLine = clientID == null
        ? 'The Firm Book — Taken in the Firm Name'
        : 'The Client Book — ${_clientName(clientID)} — Taken in the '
            'Client Name';
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: <Widget>[
          Expanded(
            child: Text(
              nameLine,
              style: brandSerif(fontSize: 15, color: kInkBrown),
            ),
          ),
          if (taking != null)
            Text(
              'Taken — ${taking.shares} Shares · '
              '${formatCents(taking.totalCents)}',
              style: brandSerif(
                fontSize: 15,
                color: kInkBrown,
                fontWeight: FontWeight.w600,
              ),
            )
          else if (passed)
            Text(
              'Passed',
              style: brandSerif(
                fontSize: 15,
                color: kInkBrown.withValues(alpha: 0.75),
              ).copyWith(fontStyle: FontStyle.italic),
            )
          else ...<Widget>[
            DeskPlaque(
              label: 'Take',
              semanticsLabel: clientID == null
                  ? 'Take the Allotment in the Firm Name — ${offering.name}'
                  : 'Take the Allotment in the Name of '
                      '${_clientName(clientID)} — ${offering.name}',
              width: 92,
              height: 44,
              fontSize: 15,
              onPressed: () {
                _take(offering, clientID: clientID);
              },
            ),
            const SizedBox(width: 10),
            DeskPlaque(
              label: 'Pass',
              semanticsLabel: clientID == null
                  ? 'Pass on the Offering in the Firm Name — '
                      '${offering.name}'
                  : 'Pass on the Offering in the Name of '
                      '${_clientName(clientID)} — ${offering.name}',
              width: 92,
              height: 44,
              fontSize: 15,
              onPressed: () {
                _pass(offering, clientID: clientID);
              },
            ),
          ],
        ],
      ),
    );
  }

  /// The size control of an open offer-range card: the taking
  /// stands at a size inside the range the offer states,
  /// stepped by ten shares and clamped to the range, and the
  /// line states the size and its sum in words.
  Widget _rangeStepper(OfferingRecord offering) {
    final int minShares = offering.rangeMinShares ?? 0;
    final int maxShares = offering.rangeMaxShares ?? minShares;
    final int standing = (_rangeShares[offering.id] ?? minShares)
        .clamp(minShares, maxShares);
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Text(
              'The Taking Stands at $standing Shares · '
              '${formatCents(standing * offering.offeringPriceCents)}',
              style: brandSerif(fontSize: 15, color: kInkBrown),
            ),
          ),
          DeskPlaque(
            label: '–',
            semanticsLabel:
                'Ten Fewer Shares — ${offering.name}',
            width: 52,
            height: 44,
            fontSize: 17,
            onPressed: standing > minShares
                ? () {
                    setState(() {
                      _rangeShares[offering.id] =
                          (standing - 10).clamp(minShares, maxShares);
                    });
                  }
                : null,
          ),
          const SizedBox(width: 8),
          DeskPlaque(
            label: '+',
            semanticsLabel:
                'Ten More Shares — ${offering.name}',
            width: 52,
            height: 44,
            fontSize: 17,
            onPressed: standing < maxShares
                ? () {
                    setState(() {
                      _rangeShares[offering.id] =
                          (standing + 10).clamp(minShares, maxShares);
                    });
                  }
                : null,
          ),
        ],
      ),
    );
  }

  /// One held allotment's card: the two mornings apart in one
  /// standing, as the drawing carries it.
  Widget _heldCard(OfferingParticipation participation) {
    final OfferingRecord? offering = _pack.offering(participation.offeringID);
    if (offering == null) {
      return const SizedBox.shrink();
    }
    return _cardFrame(
      children: <Widget>[
        _cardTitle(offering.name, offering.tradeLine),
        _cardLine(
          'Offering Morning — ${formatDeskDate(offering.offeringDate)}',
        ),
        _cardLine(
          'The Allotment Stands Taken — ${participation.shares} Shares '
          'at ${formatCents(participation.priceCents)} a Share · '
          '${formatCents(participation.totalCents)}'
          '${participation.clientID == null ? ' · In the Firm Name' : ' · In the Client Name of ${_clientName(participation.clientID!)}'}',
          emphasis: true,
        ),
        if (offering.firstTradingDate != null)
          _cardLine(
            'First Trading — ${formatDeskDate(offering.firstTradingDate!)}',
          ),
        _cardLine('The Board Morning Is Still to Come.'),
        _sourceLine(offering.sourceNote),
      ],
    );
  }

  /// One off-roster offering's card: its morning, its staged
  /// standing, and — on its offering morning — the firm
  /// book's row alone: the staged form delivers no shares a
  /// client could hold, and the drawing seats no client row
  /// on it.
  Widget _offRosterCard(OfferingRecord offering, OfferingBookState book) {
    final OfferingParticipation? taking =
        book.participationFor(offering.id);
    final bool passed = book.passedOffering(offering.id);
    final bool open = offeringStandsOpen(offering, _today);
    return _cardFrame(
      children: <Widget>[
        _cardTitle(offering.name, offering.tradeLine),
        _cardLine(
          'Offering Morning — ${formatDeskDate(offering.offeringDate)}'
          '${open ? ' · This Morning' : ''}',
        ),
        _cardLine(
          'Offering Price — ${formatCents(offering.offeringPriceCents)} '
          'a Share',
          emphasis: true,
        ),
        _allotmentLine(offering),
        if (offering.role != null)
          _cardLine('The Role the Record Confers — ${offering.role}'),
        _cardLine(
          'This Name Joins No Board the Firm Follows — No First '
          'Trading Stands for This Name',
        ),
        _cardLine(
          'The Participation Resolves in Stages — Fees at the '
          'Closing, Marks as They Fall, Final Value at the Outcome',
        ),
        if (taking != null) ...<Widget>[
          _cardLine(
            'The Participation Stands Taken — ${taking.shares} Shares · '
            '${formatCents(taking.totalCents)} · Standing Value '
            '${formatCents(taking.valueCents)}',
            emphasis: true,
          ),
          _cardLine(_offRosterStageLine(offering, taking)),
        ],
        if (open && taking == null && !passed) ...<Widget>[
          if (offering.sizingForm == OfferingSizingForm.offerRange)
            _rangeStepper(offering),
          const SizedBox(height: 12),
          _bookRow(offering, book: book, clientID: null),
        ],
        if (open && passed)
          _cardLine('The Firm Stands Passed on This Offering.'),
        _cardLine('It Is Never a Held Position.'),
        _sourceLine(offering.sourceNote),
      ],
    );
  }

  /// The stage standing of one off-roster participation: the
  /// stages landed, and the next stage awaited with its
  /// month, or the settled word where the outcome has
  /// landed.
  String _offRosterStageLine(
    OfferingRecord offering,
    OfferingParticipation taking,
  ) {
    if (taking.settled) {
      return 'Settled — Its Last Value Stands Paid.';
    }
    if (taking.stagesLanded >= offering.stages.length) {
      return 'Every Stage the Record Carries Has Landed.';
    }
    final OfferingStage next = offering.stages[taking.stagesLanded];
    final String word = next.stageWord ?? next.kind.label;
    return 'Stages Landed — ${taking.stagesLanded} of '
        '${offering.stages.length} · Next — $word · '
        '${_kShortMonths[next.date.month - 1]} ${next.date.year}';
  }

  /// One withdrawn offering's card: its announced morning,
  /// its failure's morning and word, and the standing of any
  /// participation that stood on it — the money returned
  /// entire, and no share ever issued.
  Widget _withdrawnCard(OfferingRecord offering, OfferingBookState book) {
    final List<OfferingParticipation> takings =
        book.participationsFor(offering.id);
    return _cardFrame(
      children: <Widget>[
        _cardTitle(offering.name, offering.tradeLine),
        _cardLine(
          'Announced for ${formatDeskDate(offering.offeringDate)} · '
          '${offering.withdrawalWord ?? 'Withdrawn'} '
          '${formatDeskDate(offering.withdrawalDate!)}',
        ),
        if (takings.isEmpty)
          _cardLine('No Participation Stood on This Offering.')
        else
          for (final OfferingParticipation taking in takings) ...<Widget>[
            _cardLine(
              'The Participation Taken Stood at '
              '${formatCents(taking.totalCents)}'
              '${taking.clientID == null ? ' · In the Firm Name' : ' · In the Client Name of ${_clientName(taking.clientID!)}'}',
              emphasis: true,
            ),
            _cardLine(
              taking.refunded
                  ? 'The Money Stands Returned Entire · No Share Was '
                      'Ever Issued.'
                  : 'The Money Stands to Be Returned Entire · No Share '
                      'Was Ever Issued.',
            ),
          ],
        _sourceLine(offering.sourceNote),
      ],
    );
  }
}
